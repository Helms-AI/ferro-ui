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
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tokens.textPrimaryColor)
                Spacer()
                Text(citations.count == 1 ? "1 source" : "\(citations.count) sources")
                    .font(.system(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
            }

            if citations.isEmpty {
                Text("No citations attached")
                    .font(.system(size: 12))
                    .foregroundStyle(tokens.textMutedColor)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(citations) { citation in
                        Button {
                            onOpenCitation(citation)
                        } label: {
                            HStack(alignment: .top, spacing: 8) {
                                Text("[\(citation.index)]")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(tokens.accentColor)
                                    .fixedSize()
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(citation.label)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(tokens.textPrimaryColor)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    if !citation.sourcePath.isEmpty {
                                        Text(citation.sourcePath)
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundStyle(tokens.textMutedColor)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                    }
                                    if !citation.excerpt.isEmpty {
                                        Text(citation.excerpt)
                                            .font(.system(size: 11))
                                            .foregroundStyle(tokens.textSecondaryColor)
                                            .lineLimit(2)
                                            .padding(.leading, 8)
                                            .overlay(alignment: .leading) {
                                                Rectangle()
                                                    .fill(tokens.borderStrongColor)
                                                    .frame(width: 2)
                                            }
                                            .padding(.top, 2)
                                    }
                                }
                            }
                            .padding(8)
                            .background(tokens.bgElevatedColor.opacity(0.45))
                            .overlay(
                                RoundedRectangle(cornerRadius: tokens.cornerRadius)
                                    .stroke(tokens.borderSubtleColor, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Open citation \(citation.index): \(citation.label)")
                    }
                }
            }
        }
        .padding(10)
        .background(tokens.bgSurfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
    }
}
