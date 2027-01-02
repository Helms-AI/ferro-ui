import FerroUIKit
import SwiftUI

/// Layout-stable execution access level indicator with an optional quiet settings trigger.
public struct FerroExecutionAccessBadge: View {
    public let level: FerroExecutionAccessLevel
    public let tokens: FerroThemeTokens
    public let action: (() -> Void)?

    @State private var isHoveringAction = false

    public init(
        level: FerroExecutionAccessLevel,
        tokens: FerroThemeTokens,
        action: (() -> Void)? = nil
    ) {
        self.level = level
        self.tokens = tokens
        self.action = action
    }

    private var indicatorColor: Color {
        switch level {
        case .readOnly: tokens.successColor
        case .workspace: tokens.warningColor
        case .unrestricted: tokens.dangerColor
        }
    }

    private var fillColor: Color {
        switch level {
        case .readOnly: tokens.successSoftColor
        case .workspace: tokens.warningSoftColor
        case .unrestricted: tokens.dangerSoftColor
        }
    }

    public var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 5) {
                Circle()
                    .fill(indicatorColor)
                    .frame(width: 6, height: 6)
                Text(level.label)
                    .font(tokens.labelFont(size: 11, weight: .medium))
                    .foregroundStyle(tokens.textPrimaryColor)
                    .lineLimit(1)
            }
            .padding(.horizontal, tokens.space(.sm))
            .padding(.vertical, 3)
            .background(fillColor)
            .overlay(
                RoundedRectangle(cornerRadius: tokens.badgeCornerRadius)
                    .stroke(indicatorColor.opacity(0.45), lineWidth: tokens.outlineWidth)
            )
            .clipShape(RoundedRectangle(cornerRadius: tokens.badgeCornerRadius))
            .fixedSize()
            .help(level.shortDescription)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Execution access: \(level.label). \(level.shortDescription)")

            if let action {
                Button(action: action) {
                    Image(systemName: "gearshape")
                        .font(tokens.iconFont(size: 11, weight: .medium))
                        .foregroundStyle(isHoveringAction ? tokens.textPrimaryColor : tokens.textSecondaryColor)
                        .padding(tokens.space(.xs))
                        .ferroQuietFill(tokens, rest: .clear, isHovering: isHoveringAction)
                        .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                }
                .ferroButtonStyle(tokens)
                .fixedSize()
                .onHover { isHoveringAction = $0 }
                .help("Configure execution access")
                .accessibilityLabel("Configure execution access")
            }
        }
        .fixedSize()
    }
}
