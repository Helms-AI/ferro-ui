import FerroUIKit
import SwiftUI

/// Source citation inspector listing numbered references, paths, and excerpts.
public struct FerroCitationInspector: View {
    public let title: String
    public let citations: [FerroCitationItem]
    public let tokens: FerroThemeTokens
    public let onOpenCitation: (FerroCitationItem) -> Void

    public init(
        title: String = "Sources",
        citations: [FerroCitationItem],
        tokens: FerroThemeTokens,
        onOpenCitation: @escaping (FerroCitationItem) -> Void
    ) {
        self.title = title
        self.citations = citations
        self.tokens = tokens
        self.onOpenCitation = onOpenCitation
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: tokens.space(.sm)) {
            HStack {
                Text(title)
                    .font(tokens.titleFont(size: 12))
                    .headingTracking(tokens, size: 12)
                    .foregroundStyle(tokens.textPrimaryColor)
                Spacer()
                Text(citations.count == 1 ? "1 source" : "\(citations.count) sources")
                    .font(tokens.captionFont(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
            }

            if citations.isEmpty {
                Text("No citations attached")
                    .font(tokens.textFont(size: 12))
                    .foregroundStyle(tokens.textMutedColor)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(citations) { citation in
                        Button {
                            onOpenCitation(citation)
                        } label: {
                            HStack(alignment: .top, spacing: tokens.space(.sm)) {
                                Text("[\(citation.index)]")
                                    .font(tokens.monoFont(size: 11, weight: .semibold))
                                    .foregroundStyle(tokens.linkColor)
                                    .fixedSize()
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(citation.label)
                                        .font(tokens.labelFont(size: 12, weight: .medium))
                                        .foregroundStyle(tokens.textPrimaryColor)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    if !citation.sourcePath.isEmpty {
                                        Text(citation.sourcePath)
                                            .font(tokens.monoFont(size: 11))
                                            .foregroundStyle(tokens.textMutedColor)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                    }
                                    if !citation.excerpt.isEmpty {
                                        Text(citation.excerpt)
                                            .font(tokens.captionFont(size: 11))
                                            .foregroundStyle(tokens.textSecondaryColor)
                                            .lineLimit(2)
                                            .padding(.leading, tokens.space(.sm))
                                            .overlay(alignment: .leading) {
                                                Rectangle()
                                                    .fill(tokens.borderStrongColor)
                                                    .frame(width: 2)
                                            }
                                            .padding(.top, 2)
                                    }
                                }
                            }
                            .padding(tokens.space(.sm))
                            .ferroQuietFill(tokens, rest: tokens.bgElevatedColor.opacity(0.45))
                            .overlay(
                                RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                                    .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
                            .contentShape(Rectangle())
                        }
                        .ferroButtonStyle(tokens)
                        .accessibilityLabel("Open citation \(citation.index): \(citation.label)")
                    }
                }
            }
        }
        .padding(10)
        .background(tokens.bgSurfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
    }
}
