import FerroUIKit
import SwiftUI

/// Explicit approval prompt for pending tool calls with a single primary CTA.
public struct FerroToolApprovalCard: View {
    public let items: [FerroToolApprovalItem]
    public let tokens: FerroThemeTokens
    public let onApprove: () -> Void
    public let onDecline: () -> Void

    public init(
        items: [FerroToolApprovalItem],
        tokens: FerroThemeTokens,
        onApprove: @escaping () -> Void,
        onDecline: @escaping () -> Void
    ) {
        self.items = items
        self.tokens = tokens
        self.onApprove = onApprove
        self.onDecline = onDecline
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 13))
                    .foregroundStyle(tokens.warningColor)
                Text(items.count == 1 ? "Approval Required" : "Approval Required (\(items.count))")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tokens.textPrimaryColor)
                Spacer()
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(items) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(tokens.textPrimaryColor)
                            Text(item.toolName)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(tokens.textSecondaryColor)
                            if !item.arguments.isEmpty {
                                VStack(alignment: .leading, spacing: 2) {
                                    ForEach(Array(item.arguments.enumerated()), id: \.offset) { _, arg in
                                        HStack(alignment: .top, spacing: 8) {
                                            Text(arg.key)
                                                .font(.system(size: 11, design: .monospaced))
                                                .foregroundStyle(tokens.textMutedColor)
                                                .frame(minWidth: 72, alignment: .leading)
                                            Text(arg.value)
                                                .font(.system(size: 11, design: .monospaced))
                                                .foregroundStyle(tokens.textPrimaryColor)
                                                .textSelection(.enabled)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                }
                                .padding(8)
                                .background(tokens.bgCanvasColor)
                                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                            }
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(tokens.bgElevatedColor.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                    }
                }
            }
            .frame(maxHeight: 220)

            HStack(spacing: 8) {
                Spacer()
                Button(action: onDecline) {
                    Text("Decline")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(tokens.bgSurfaceColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                                .stroke(tokens.borderSubtleColor, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                }
                .buttonStyle(.plain)

                Button(action: onApprove) {
                    Text("Approve")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(tokens.accentFgColor)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(tokens.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(tokens.bgSurfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                .stroke(tokens.warningColor.opacity(0.55), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
    }
}
