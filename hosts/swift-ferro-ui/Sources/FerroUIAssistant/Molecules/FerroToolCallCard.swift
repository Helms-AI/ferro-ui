import FerroUIKit
import SwiftUI

/// Collapsible trace card showing tool name, semantic status dot, duration, and JSON payloads.
public struct FerroToolCallCard: View {
    public let trace: FerroChatToolTrace
    public let tokens: FerroThemeTokens

    @State private var isOpen: Bool
    @State private var copiedInput = false
    @State private var copiedOutput = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.ferroTranscriptDisclosure) private var transcriptDisclosure

    private var disclosureDuration: TimeInterval {
        tokens.disclosureDuration(reduceMotion: reduceMotion)
    }

    public init(trace: FerroChatToolTrace, tokens: FerroThemeTokens) {
        self.trace = trace
        self.tokens = tokens
        self._isOpen = State(initialValue: trace.open)
    }

    private var statusColor: Color {
        switch trace.status {
        case .running: tokens.accentColor
        case .succeeded: tokens.successColor
        case .failed: tokens.dangerColor
        case .denied: tokens.warningColor
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                if !isOpen {
                    transcriptDisclosure?.personOpened(settlingAfter: disclosureDuration)
                }
                if disclosureDuration == 0 {
                    isOpen.toggle()
                } else {
                    withAnimation(tokens.animation(duration: disclosureDuration)) {
                        isOpen.toggle()
                    }
                }
            } label: {
                HStack(spacing: tokens.space(.sm)) {
                    Image(systemName: "terminal")
                        .font(tokens.iconFont(size: 11))
                        .foregroundStyle(tokens.textSecondaryColor)
                    Text(trace.toolName)
                        .font(tokens.monoFont(size: 12, weight: .medium))
                        .foregroundStyle(tokens.textPrimaryColor)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Spacer(minLength: 6)
                    if trace.durationMs > 0 {
                        Text("\(trace.durationMs) ms")
                            .font(tokens.monoFont(size: 11))
                            .foregroundStyle(tokens.textMutedColor)
                            .fixedSize()
                    }
                    HStack(spacing: tokens.space(.xs)) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 6, height: 6)
                        Text(trace.status.label)
                            .font(tokens.labelFont(size: 11, weight: .medium))
                            .foregroundStyle(trace.status == .running ? tokens.accentTextColor : statusColor)
                    }
                    .fixedSize()
                    Image(systemName: "chevron.down")
                        .font(tokens.iconFont(size: 10, weight: .semibold))
                        .foregroundStyle(tokens.textMutedColor)
                        .rotationEffect(.degrees(isOpen ? 0 : -90))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .contentShape(Rectangle())
            }
            .ferroButtonStyle(tokens)
            .accessibilityLabel("\(trace.toolName), \(trace.status.label)")

            if isOpen {
                Rectangle()
                    .fill(tokens.borderSubtleColor)
                    .frame(height: 1)

                VStack(alignment: .leading, spacing: tokens.space(.sm)) {
                    if !trace.inputJSON.isEmpty {
                        payloadSection(
                            label: "Input",
                            payload: trace.inputJSON,
                            copied: copiedInput
                        ) {
                            FerroPasteboard.copy(trace.inputJSON)
                            copiedInput = true
                            Task { @MainActor in
                                try? await Task.sleep(for: .seconds(1.4))
                                copiedInput = false
                            }
                        }
                    }
                    if !trace.outputJSON.isEmpty {
                        payloadSection(
                            label: "Output",
                            payload: trace.outputJSON,
                            copied: copiedOutput
                        ) {
                            FerroPasteboard.copy(trace.outputJSON)
                            copiedOutput = true
                            Task { @MainActor in
                                try? await Task.sleep(for: .seconds(1.4))
                                copiedOutput = false
                            }
                        }
                    }
                }
                .padding(10)
                .background(tokens.bgCanvasColor.opacity(0.65))
            }
        }
        .background(tokens.bgSurfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
    }

    private func payloadSection(
        label: String,
        payload: String,
        copied: Bool,
        onCopy: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: tokens.space(.xs)) {
            HStack {
                Text(label)
                    .font(tokens.labelFont(size: 11, weight: .medium))
                    .foregroundStyle(tokens.textSecondaryColor)
                Spacer()
                Button(action: onCopy) {
                    HStack(spacing: tokens.space(.xs)) {
                        Image(systemName: copied ? "checkmark" : "doc.on.doc")
                            .font(tokens.iconFont(size: 10))
                        Text(copied ? "Copied" : "Copy")
                            .font(tokens.captionFont(size: 10))
                    }
                    .foregroundStyle(copied ? tokens.successColor : tokens.textMutedColor)
                }
                .ferroButtonStyle(tokens)
                .accessibilityLabel("Copy \(label.lowercased()) JSON for \(trace.toolName)")
            }
            ScrollView(.horizontal, showsIndicators: false) {
                Text(tokens.highlighted(payload, language: "json") ?? AttributedString(payload))
                    .font(tokens.monoFont(size: tokens.codeSize(11)))
                    .foregroundStyle(tokens.terminalFgColor)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(tokens.space(.sm))
            }
            .background(tokens.terminalBgColor)
            .overlay(
                RoundedRectangle(cornerRadius: tokens.cornerRadius)
                    .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
            )
            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
        }
    }
}
