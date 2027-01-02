import FerroUIKit
import SwiftUI

/// Streaming-safe Markdown renderer driven strictly by `FerroThemeTokens`.
/// Renders headings, rich inline text, monospace code blocks with copy, clean task lists
/// without strikethrough, blockquotes, tables, and horizontal rules.
public struct FerroMarkdownView: View {
    public let markdown: String
    public let streaming: Bool
    public let tokens: FerroThemeTokens

    /// The spacing of the app, which code keeps when a style changes the spacing of prose.
    @Environment(\.lineSpacing) private var appLineSpacing

    public init(markdown: String, streaming: Bool = false, tokens: FerroThemeTokens) {
        self.markdown = markdown
        self.streaming = streaming
        self.tokens = tokens
    }

    public var body: some View {
        let blocks = FerroMarkdownParser.parseBlocks(markdown, streaming: streaming)
        VStack(alignment: .leading, spacing: tokens.space(.sm)) {
            if blocks.isEmpty && streaming {
                FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
            } else {
                ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                    blockView(block, showCursor: streaming && index == blocks.count - 1)
                }
            }
        }
        .ferroLineSpacing(tokens.bodyLineSpacing(size: tokens.bodySize))
        .frame(maxWidth: .infinity, alignment: .leading)
        .textSelection(.enabled)
    }

    @ViewBuilder
    private func blockView(_ block: FerroMarkdownBlock, showCursor: Bool) -> some View {
        switch block {
        case .heading(let level, let inlines):
            let text = Text(
                attributed(
                    from: inlines, size: tokens.headingSize(level: level), weight: tokens.headingWeight,
                    color: tokens.textPrimaryColor, isHeading: true
                )
            )
            .ferroLineSpacing(tokens.headingLineSpacing(size: tokens.headingSize(level: level)))
            if showCursor {
                HStack(alignment: .lastTextBaseline, spacing: 3) {
                    text
                    FerroStreamingCursor(height: tokens.headingSize(level: level) * 0.85, tokens: tokens)
                }
                .padding(.top, level == 1 ? 4 : 2)
            } else {
                text
                    .padding(.top, level == 1 ? 4 : 2)
            }

        case .paragraph(let inlines):
            let text = Text(
                attributed(from: inlines, size: tokens.bodySize, weight: .regular, color: tokens.textPrimaryColor)
            )
            .fixedSize(horizontal: false, vertical: true)
            if showCursor {
                HStack(alignment: .lastTextBaseline, spacing: 3) {
                    text
                    FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
                }
            } else {
                text
            }

        case .codeBlock(let language, let code, let isClosed):
            FerroCodeBlockView(
                language: language,
                code: code,
                isStreamingOpen: streaming && !isClosed,
                showCursor: showCursor,
                tokens: tokens
            )
            .lineSpacing(appLineSpacing)

        case .unorderedList(let items):
            VStack(alignment: .leading, spacing: tokens.space(.xs)) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    let isTrailingItem = showCursor && index == items.count - 1
                    HStack(alignment: .top, spacing: tokens.space(.sm)) {
                        Text("•")
                            .font(tokens.textFont(size: tokens.bodySize, weight: .semibold))
                            .foregroundStyle(tokens.textMutedColor)
                        if isTrailingItem {
                            HStack(alignment: .lastTextBaseline, spacing: 3) {
                                Text(attributed(from: item, size: tokens.bodySize, weight: .regular, color: tokens.textPrimaryColor))
                                    .fixedSize(horizontal: false, vertical: true)
                                FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
                            }
                        } else {
                            Text(attributed(from: item, size: tokens.bodySize, weight: .regular, color: tokens.textPrimaryColor))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

        case .orderedList(let items):
            VStack(alignment: .leading, spacing: tokens.space(.xs)) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    let isTrailingItem = showCursor && idx == items.count - 1
                    HStack(alignment: .top, spacing: tokens.space(.sm)) {
                        Text("\(idx + 1).")
                            .font(tokens.monoFont(size: 12, weight: .medium))
                            .foregroundStyle(tokens.textMutedColor)
                            .frame(minWidth: 18, alignment: .trailing)
                        if isTrailingItem {
                            HStack(alignment: .lastTextBaseline, spacing: 3) {
                                Text(attributed(from: item, size: tokens.bodySize, weight: .regular, color: tokens.textPrimaryColor))
                                    .fixedSize(horizontal: false, vertical: true)
                                FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
                            }
                        } else {
                            Text(attributed(from: item, size: tokens.bodySize, weight: .regular, color: tokens.textPrimaryColor))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

        case .taskList(let items):
            VStack(alignment: .leading, spacing: 5) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    let isTrailingItem = showCursor && idx == items.count - 1
                    HStack(alignment: .top, spacing: tokens.space(.sm)) {
                        ZStack {
                            RoundedRectangle(cornerRadius: min(4, tokens.cornerRadius))
                                .fill(item.isDone ? tokens.accentSoftColor : Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: min(4, tokens.cornerRadius))
                                        .stroke(
                                            item.isDone ? tokens.accentColor : tokens.borderStrongColor,
                                            lineWidth: 1
                                        )
                                )
                                .frame(width: 14, height: 14)
                            if item.isDone {
                                Image(systemName: "checkmark")
                                    .font(tokens.iconFont(size: 9, weight: .bold))
                                    .foregroundStyle(tokens.accentColor)
                            }
                        }
                        .padding(.top, 2)
                        .accessibilityHidden(true)

                        let taskText = Text(
                            attributed(
                                from: item.inlines,
                                size: tokens.bodySize,
                                weight: .regular,
                                color: item.isDone ? tokens.textSecondaryColor : tokens.textPrimaryColor
                            )
                        )
                        .fixedSize(horizontal: false, vertical: true)
                        if isTrailingItem {
                            HStack(alignment: .lastTextBaseline, spacing: 3) {
                                taskText
                                FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
                            }
                        } else {
                            taskText
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(item.isDone ? "Completed task" : "Open task")
                }
            }

        case .blockquote(let lines):
            VStack(alignment: .leading, spacing: tokens.space(.xs)) {
                ForEach(Array(lines.enumerated()), id: \.offset) { idx, line in
                    let lineText = Text(
                        attributed(from: line, size: tokens.bodySize, weight: .regular, color: tokens.textSecondaryColor)
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    if showCursor && idx == lines.count - 1 {
                        HStack(alignment: .lastTextBaseline, spacing: 3) {
                            lineText
                            FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
                        }
                    } else {
                        lineText
                    }
                }
            }
            .padding(.leading, 10)
            .padding(.vertical, 6)
            .padding(.trailing, tokens.space(.sm))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tokens.bgElevatedColor.opacity(0.55))
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(tokens.accentColor)
                    .frame(width: 3)
            }
            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))

        case .table(let table):
            VStack(alignment: .leading, spacing: 6) {
                FerroMarkdownTableView(table: table, tokens: tokens) { inlines, weight in
                    attributed(from: inlines, size: tokens.bodySize - 1, weight: weight, color: tokens.textPrimaryColor)
                }
                if showCursor {
                    FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
                }
            }

        case .horizontalRule:
            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .fill(tokens.borderSubtleColor)
                    .frame(height: 1)
                    .padding(.vertical, tokens.space(.xs))
                if showCursor {
                    FerroStreamingCursor(height: tokens.bodySize, tokens: tokens)
                }
            }
        }
    }

    private func attributed(
        from inlines: [FerroMarkdownInline],
        size: CGFloat,
        weight: Font.Weight,
        color: Color,
        isHeading: Bool = false
    ) -> AttributedString {
        func proseFont(_ weight: Font.Weight) -> Font {
            isHeading ? tokens.displayFont(size: size, weight: weight) : tokens.textFont(size: size, weight: weight)
        }
        var result = AttributedString()
        let baseFont = proseFont(weight)

        for inline in inlines {
            switch inline {
            case .text(let value):
                var part = AttributedString(value)
                part.font = baseFont
                part.foregroundColor = color
                result.append(part)

            case .bold(let value):
                var part = AttributedString(value)
                part.font = proseFont(.bold)
                part.foregroundColor = color
                result.append(part)

            case .italic(let value):
                var part = AttributedString(value)
                part.font = baseFont.italic()
                part.foregroundColor = color
                result.append(part)

            case .strikethrough(let value):
                var part = AttributedString(value)
                part.font = baseFont
                part.foregroundColor = tokens.textMutedColor
                part.strikethroughStyle = .single
                result.append(part)

            case .code(let value):
                var part = AttributedString(" \(value) ")
                part.font = tokens.monoFont(size: isHeading ? max(11, size - 1) : tokens.codeSize(max(11, size - 1)))
                part.foregroundColor = tokens.textPrimaryColor
                part.backgroundColor = tokens.bgElevatedColor
                result.append(part)

            case .link(let label, let url):
                var part = AttributedString(label)
                part.font = baseFont
                part.foregroundColor = tokens.linkColor
                part.underlineStyle = .single
                if let parsed = URL(string: url) {
                    part.link = parsed
                }
                result.append(part)
            }
        }
        if isHeading, let tracking = tokens.headingTracking(size: size) { result.tracking = tracking }
        return result
    }
}

private struct FerroStreamingCursor: View {
    let height: CGFloat
    let tokens: FerroThemeTokens
    var color: Color?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDimmed = false

    private var isMoving: Bool { tokens.animatesLoops(reduceMotion: reduceMotion) }

    var body: some View {
        RoundedRectangle(cornerRadius: min(1.5, tokens.cornerRadius))
            .fill(color ?? tokens.accentColor)
            .frame(width: 2.5, height: height)
            .opacity(isMoving ? (isDimmed ? 0.25 : 1.0) : 0.85)
            .animation(
                isMoving ? .easeInOut(duration: 0.6).repeatForever(autoreverses: true) : nil,
                value: isDimmed
            )
            .accessibilityHidden(true)
            .onAppear {
                isDimmed = isMoving
            }
            .onChange(of: isMoving) { _, moving in
                isDimmed = moving
            }
    }
}

private struct FerroCodeBlockView: View {
    let language: String
    let code: String
    let isStreamingOpen: Bool
    let showCursor: Bool
    let tokens: FerroThemeTokens

    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: tokens.space(.sm)) {
                Text(language)
                    .font(tokens.monoFont(size: 11))
                    .foregroundStyle(tokens.textSecondaryColor)
                if isStreamingOpen {
                    Text("Streaming…")
                        .font(tokens.captionFont(size: 10))
                        .foregroundStyle(tokens.textMutedColor)
                }
                Spacer()
                Button {
                    FerroPasteboard.copy(code)
                    copied = true
                    Task { @MainActor in
                        try? await Task.sleep(for: .seconds(1.4))
                        copied = false
                    }
                } label: {
                    HStack(spacing: tokens.space(.xs)) {
                        Image(systemName: copied ? "checkmark" : "doc.on.doc")
                            .font(tokens.iconFont(size: 10))
                        Text(copied ? "Copied" : "Copy")
                            .font(tokens.captionFont(size: 11))
                    }
                    .foregroundStyle(copied ? tokens.successColor : tokens.textSecondaryColor)
                }
                .ferroButtonStyle(tokens)
                .accessibilityLabel("Copy \(language) code")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tokens.bgElevatedColor)

            Rectangle()
                .fill(tokens.borderSubtleColor)
                .frame(height: 1)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 3) {
                    Text(tokens.highlighted(code, language: language) ?? AttributedString(code))
                        .font(tokens.monoFont(size: tokens.codeSize(12)))
                        .foregroundStyle(tokens.terminalFgColor)
                        .textSelection(.enabled)
                    if showCursor {
                        FerroStreamingCursor(height: tokens.codeSize(12), tokens: tokens, color: tokens.terminalCursorColor)
                            .padding(.bottom, 1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
            }
            .background(tokens.terminalBgColor)
        }
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
    }
}
