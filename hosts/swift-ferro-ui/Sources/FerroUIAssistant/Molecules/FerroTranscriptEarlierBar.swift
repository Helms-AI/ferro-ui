import FerroUIKit
import SwiftUI

/// First row of a transcript that has earlier messages it does not lay out. It says how many
/// there are and lays out one more page of them.
struct FerroTranscriptEarlierBar: View {
    let hiddenCount: Int
    let tokens: FerroThemeTokens
    let onShowEarlier: () -> Void

    static func summary(hiddenCount: Int) -> String {
        hiddenCount == 1 ? "1 earlier message" : "\(hiddenCount) earlier messages"
    }

    var body: some View {
        HStack(spacing: tokens.space(.sm)) {
            // Narrow docks drop the count instead of clipping it.
            ViewThatFits(in: .horizontal) {
                Text(Self.summary(hiddenCount: hiddenCount))
                    .font(tokens.captionFont(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
                    .lineLimit(1)
                    .fixedSize()
                Color.clear.frame(width: 0, height: 0)
            }
            .accessibilityHidden(true)
            Spacer(minLength: 0)
            Button(action: onShowEarlier) {
                HStack(spacing: tokens.space(.xs)) {
                    Image(systemName: "arrow.up")
                        .font(tokens.iconFont(size: 10, weight: .medium))
                    Text("Show earlier")
                        .font(tokens.labelFont(size: 11, weight: .medium))
                }
                .foregroundStyle(tokens.textPrimaryColor)
                .padding(.horizontal, tokens.space(.sm))
                .padding(.vertical, tokens.space(.xs))
                .ferroQuietFill(tokens, rest: tokens.bgSurfaceColor)
                .overlay(
                    RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                        .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                )
                .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                .contentShape(Rectangle())
            }
            .ferroButtonStyle(tokens)
            .fixedSize()
            .help("Show earlier messages")
            .accessibilityLabel("Show earlier messages")
            .accessibilityValue(Self.summary(hiddenCount: hiddenCount))
        }
        .frame(maxWidth: .infinity)
    }
}
