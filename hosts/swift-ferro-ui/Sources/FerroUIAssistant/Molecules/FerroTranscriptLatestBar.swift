import FerroUIKit
import SwiftUI

/// Docked bar under a transcript that returns to its latest message. It takes its own row,
/// so it never covers the transcript or the composer, and says when new content arrived below.
struct FerroTranscriptLatestBar: View {
    let hasNewContent: Bool
    let tokens: FerroThemeTokens
    let onLatest: () -> Void

    var body: some View {
        HStack(spacing: tokens.space(.sm)) {
            if hasNewContent {
                // Narrow docks drop words instead of clipping them.
                ViewThatFits(in: .horizontal) {
                    notice("New messages below")
                    notice("New")
                    newContentDot
                }
                .layoutPriority(1)
            }
            Spacer(minLength: 0)
            Button(action: onLatest) {
                HStack(spacing: tokens.space(.xs)) {
                    Image(systemName: "arrow.down")
                        .font(tokens.iconFont(size: 10, weight: .medium))
                    Text("Latest")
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
            .help("Go to the latest message")
            .accessibilityLabel("Go to the latest message")
            .accessibilityValue(hasNewContent ? "New messages below" : "")
        }
        .padding(.horizontal, tokens.space(.md))
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .background(tokens.bgSurfaceColor)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(tokens.borderSubtleColor)
                .frame(height: 1)
        }
    }

    private var newContentDot: some View {
        Circle()
            .fill(tokens.accentColor)
            .frame(width: 6, height: 6)
            .accessibilityHidden(true)
    }

    private func notice(_ text: String) -> some View {
        HStack(spacing: 5) {
            newContentDot
            Text(text)
                .font(tokens.captionFont(size: 11))
                .foregroundStyle(tokens.textSecondaryColor)
                .lineLimit(1)
                .fixedSize()
        }
        .accessibilityHidden(true)
    }
}
