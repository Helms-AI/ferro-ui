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

    public var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 5) {
                Circle()
                    .fill(indicatorColor)
                    .frame(width: 6, height: 6)
                Text(level.label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(tokens.textPrimaryColor)
                    .lineLimit(1)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(indicatorColor.opacity(tokens.isDark ? 0.14 : 0.10))
            .overlay(
                RoundedRectangle(cornerRadius: tokens.cornerRadius)
                    .stroke(indicatorColor.opacity(0.45), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
            .fixedSize()
            .help(level.shortDescription)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Execution access: \(level.label). \(level.shortDescription)")

            if let action {
                Button(action: action) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(isHoveringAction ? tokens.textPrimaryColor : tokens.textSecondaryColor)
                        .padding(4)
                        .background(isHoveringAction ? tokens.bgElevatedColor : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                }
                .buttonStyle(.plain)
                .fixedSize()
                .onHover { isHoveringAction = $0 }
                .help("Configure execution access")
                .accessibilityLabel("Configure execution access")
            }
        }
        .fixedSize()
    }
}
