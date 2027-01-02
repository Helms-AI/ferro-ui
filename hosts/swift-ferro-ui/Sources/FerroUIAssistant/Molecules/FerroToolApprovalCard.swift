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
            HStack(spacing: tokens.space(.sm)) {
                Image(systemName: "shield.lefthalf.filled")
                    .font(tokens.iconFont(size: 13))
                    .foregroundStyle(tokens.warningColor)
                Text(items.count == 1 ? "Approval Required" : "Approval Required (\(items.count))")
                    .font(tokens.titleFont(size: 12))
                    .headingTracking(tokens, size: 12)
                    .foregroundStyle(tokens.textPrimaryColor)
                Spacer()
            }

            ScrollView {
                VStack(alignment: .leading, spacing: tokens.space(.sm)) {
                    ForEach(items) { item in
                        VStack(alignment: .leading, spacing: tokens.space(.xs)) {
                            Text(item.title)
                                .font(tokens.labelFont(size: 12, weight: .medium))
                                .foregroundStyle(tokens.textPrimaryColor)
                            Text(item.toolName)
                                .font(tokens.monoFont(size: 11))
                                .foregroundStyle(tokens.textSecondaryColor)
                            if !item.arguments.isEmpty {
                                VStack(alignment: .leading, spacing: 2) {
                                    ForEach(Array(item.arguments.enumerated()), id: \.offset) { _, arg in
                                        HStack(alignment: .top, spacing: tokens.space(.sm)) {
                                            Text(arg.key)
                                                .font(tokens.monoFont(size: 11))
                                                .foregroundStyle(tokens.terminalMutedColor)
                                                .frame(minWidth: 72, alignment: .leading)
                                            Text(arg.value)
                                                .font(tokens.monoFont(size: 11))
                                                .foregroundStyle(tokens.terminalFgColor)
                                                .textSelection(.enabled)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                }
                                .padding(tokens.space(.sm))
                                .background(tokens.terminalBgColor)
                                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                            }
                        }
                        .padding(tokens.space(.sm))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(tokens.bgElevatedColor.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                    }
                }
            }
            .frame(maxHeight: 220)

            HStack(spacing: tokens.space(.sm)) {
                Spacer()
                Button(action: onDecline) {
                    Text("Decline")
                        .font(tokens.labelFont(size: 12, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                        .padding(.horizontal, tokens.space(.md))
                        .padding(.vertical, 6)
                        .ferroQuietFill(tokens, rest: tokens.bgSurfaceColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                }
                .ferroButtonStyle(tokens)

                Button(action: onApprove) {
                    Text("Approve")
                        .font(tokens.labelFont(size: 12, weight: .semibold))
                        .foregroundStyle(tokens.accentFgColor)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(tokens.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                }
                .ferroButtonStyle(tokens)
            }
        }
        .padding(tokens.space(.md))
        .background(tokens.bgSurfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                .stroke(tokens.warningColor.opacity(0.55), lineWidth: tokens.outlineWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
    }
}
