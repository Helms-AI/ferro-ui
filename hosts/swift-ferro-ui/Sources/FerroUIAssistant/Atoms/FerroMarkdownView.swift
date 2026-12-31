import FerroUIKit
import SwiftUI

/// Streaming-safe Markdown renderer driven strictly by `FerroThemeTokens`.
/// Renders headings, rich inline text, monospace code blocks with copy, clean task lists
/// without strikethrough, blockquotes, tables, and horizontal rules.
public struct FerroMarkdownView: View {
    public let markdown: String
    public let streaming: Bool
    public let tokens: FerroThemeTokens

    public init(markdown: String, streaming: Bool = false, tokens: FerroThemeTokens) {
        self.markdown = markdown
        self.streaming = streaming
        self.tokens = tokens
    }

    public var body: some View {
        let blocks = FerroMarkdownParser.parseBlocks(markdown, streaming: streaming)
        VStack(alignment: .leading, spacing: 8) {
            if blocks.isEmpty && streaming {
                FerroStreamingCursor(height: 13, tokens: tokens)
            } else {
                ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                    blockView(block, showCursor: streaming && index == blocks.count - 1)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .textSelection(.enabled)
    }

    @ViewBuilder
    private func blockView(_ block: FerroMarkdownBlock, showCursor: Bool) -> some View {
        switch block {
        case .heading(let level, let inlines):
            let text = Text(
                attributed(from: inlines, size: headingSize(level), weight: .semibold, color: tokens.textPrimaryColor)
            )
            if showCursor {
                HStack(alignment: .lastTextBaseline, spacing: 3) {
                    text
                    FerroStreamingCursor(height: headingSize(level) * 0.85, tokens: tokens)
                }
                .padding(.top, level == 1 ? 4 : 2)
            } else {
                text
                    .padding(.top, level == 1 ? 4 : 2)
            }

        case .paragraph(let inlines):
            let text = Text(
                attributed(from: inlines, size: 13, weight: .regular, color: tokens.textPrimaryColor)
            )
            .fixedSize(horizontal: false, vertical: true)
            if showCursor {
                HStack(alignment: .lastTextBaseline, spacing: 3) {
                    text
                    FerroStreamingCursor(height: 13, tokens: tokens)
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

        case .unorderedList(let items):
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    let isTrailingItem = showCursor && index == items.count - 1
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(tokens.textMutedColor)
                        if isTrailingItem {
                            HStack(alignment: .lastTextBaseline, spacing: 3) {
                                Text(attributed(from: item, size: 13, weight: .regular, color: tokens.textPrimaryColor))
                                    .fixedSize(horizontal: false, vertical: true)
                                FerroStreamingCursor(height: 13, tokens: tokens)
                            }
                        } else {
                            Text(attributed(from: item, size: 13, weight: .regular, color: tokens.textPrimaryColor))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

        case .orderedList(let items):
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    let isTrailingItem = showCursor && idx == items.count - 1
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(idx + 1).")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundStyle(tokens.textMutedColor)
                            .frame(minWidth: 18, alignment: .trailing)
                        if isTrailingItem {
                            HStack(alignment: .lastTextBaseline, spacing: 3) {
                                Text(attributed(from: item, size: 13, weight: .regular, color: tokens.textPrimaryColor))
                                    .fixedSize(horizontal: false, vertical: true)
                                FerroStreamingCursor(height: 13, tokens: tokens)
                            }
                        } else {
                            Text(attributed(from: item, size: 13, weight: .regular, color: tokens.textPrimaryColor))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

        case .taskList(let items):
            VStack(alignment: .leading, spacing: 5) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    let isTrailingItem = showCursor && idx == items.count - 1
                    HStack(alignment: .top, spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(item.isDone ? tokens.accentColor.opacity(0.18) : Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(
                                            item.isDone ? tokens.accentColor : tokens.borderStrongColor,
                                            lineWidth: 1
                                        )
                                )
                                .frame(width: 14, height: 14)
                            if item.isDone {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(tokens.accentColor)
                            }
                        }
                        .padding(.top, 2)
                        .accessibilityHidden(true)

                        let taskText = Text(
                            attributed(
                                from: item.inlines,
                                size: 13,
                                weight: .regular,
                                color: item.isDone ? tokens.textSecondaryColor : tokens.textPrimaryColor
                            )
                        )
                        .fixedSize(horizontal: false, vertical: true)
                        if isTrailingItem {
                            HStack(alignment: .lastTextBaseline, spacing: 3) {
                                taskText
                                FerroStreamingCursor(height: 13, tokens: tokens)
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
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(lines.enumerated()), id: \.offset) { idx, line in
                    let lineText = Text(
                        attributed(from: line, size: 13, weight: .regular, color: tokens.textSecondaryColor)
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    if showCursor && idx == lines.count - 1 {
                        HStack(alignment: .lastTextBaseline, spacing: 3) {
                            lineText
                            FerroStreamingCursor(height: 13, tokens: tokens)
                        }
                    } else {
                        lineText
                    }
                }
            }
            .padding(.leading, 10)
            .padding(.vertical, 6)
            .padding(.trailing, 8)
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
                ScrollView(.horizontal, showsIndicators: false) {
                    Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
                        GridRow {
                            ForEach(Array(table.headers.enumerated()), id: \.offset) { col, header in
                                Text(attributed(from: header, size: 12, weight: .semibold, color: tokens.textPrimaryColor))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(tokens.bgElevatedColor)
                                    .overlay(alignment: .trailing) {
                                        if col < table.headers.count - 1 {
                                            Rectangle().fill(tokens.borderSubtleColor).frame(width: 1)
                                        }
                                    }
                            }
                        }
                        ForEach(Array(table.rows.enumerated()), id: \.offset) { _, row in
                            Divider().overlay(tokens.borderSubtleColor)
                            GridRow {
                                ForEach(Array(row.enumerated()), id: \.offset) { col, cell in
                                    Text(attributed(from: cell, size: 12, weight: .regular, color: tokens.textPrimaryColor))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(tokens.bgSurfaceColor)
                                        .overlay(alignment: .trailing) {
                                            if col < row.count - 1 {
                                                Rectangle().fill(tokens.borderSubtleColor).frame(width: 1)
                                            }
                                        }
                                }
                            }
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: tokens.cornerRadius)
                            .stroke(tokens.borderSubtleColor, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                }
                if showCursor {
                    FerroStreamingCursor(height: 13, tokens: tokens)
                }
            }

        case .horizontalRule:
            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .fill(tokens.borderSubtleColor)
                    .frame(height: 1)
                    .padding(.vertical, 4)
                if showCursor {
                    FerroStreamingCursor(height: 13, tokens: tokens)
                }
            }
        }
    }

    private func headingSize(_ level: Int) -> CGFloat {
        switch level {
        case 1: 19
        case 2: 16
        case 3: 14
        default: 13
        }
    }

    private func attributed(
        from inlines: [FerroMarkdownInline],
        size: CGFloat,
        weight: Font.Weight,
        color: Color
    ) -> AttributedString {
        var result = AttributedString()
        let baseFont = Font.system(size: size, weight: weight)

        for inline in inlines {
            switch inline {
            case .text(let value):
                var part = AttributedString(value)
                part.font = baseFont
                part.foregroundColor = color
                result.append(part)

            case .bold(let value):
                var part = AttributedString(value)
                part.font = .system(size: size, weight: .bold)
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
                part.font = .system(size: max(11, size - 1), design: .monospaced)
                part.foregroundColor = tokens.textPrimaryColor
                part.backgroundColor = tokens.bgElevatedColor
                result.append(part)

            case .link(let label, let url):
                var part = AttributedString(label)
                part.font = baseFont
                part.foregroundColor = tokens.accentColor
                part.underlineStyle = .single
                if let parsed = URL(string: url) {
                    part.link = parsed
                }
                result.append(part)
            }
        }
        return result
    }
}

private struct FerroStreamingCursor: View {
    let height: CGFloat
    let tokens: FerroThemeTokens

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDimmed = false

    var body: some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(tokens.accentColor)
            .frame(width: 2.5, height: height)
            .opacity(reduceMotion ? 0.85 : (isDimmed ? 0.25 : 1.0))
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 0.6).repeatForever(autoreverses: true),
                value: isDimmed
            )
            .accessibilityHidden(true)
            .onAppear {
                if !reduceMotion {
                    isDimmed = true
                }
            }
            .onChange(of: reduceMotion) { _, reduced in
                isDimmed = !reduced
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
            HStack(spacing: 8) {
                Text(language)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(tokens.textSecondaryColor)
                if isStreamingOpen {
                    Text("Streaming…")
                        .font(.system(size: 10))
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
                    HStack(spacing: 4) {
                        Image(systemName: copied ? "checkmark" : "doc.on.doc")
                            .font(.system(size: 10))
                        Text(copied ? "Copied" : "Copy")
                            .font(.system(size: 11))
                    }
                    .foregroundStyle(copied ? tokens.successColor : tokens.textSecondaryColor)
                }
                .buttonStyle(.plain)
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
                    Text(code)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(tokens.textPrimaryColor)
                        .textSelection(.enabled)
                    if showCursor {
                        FerroStreamingCursor(height: 12, tokens: tokens)
                            .padding(.bottom, 1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
            }
            .background(tokens.bgCanvasColor)
        }
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
    }
}
