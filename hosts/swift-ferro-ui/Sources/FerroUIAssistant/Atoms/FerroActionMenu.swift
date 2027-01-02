import FerroUIKit
import SwiftUI

/// AppKit-safe dropdown menu trigger preserving border, padding, icon, and chevron.
/// Renders the visible label beneath a full-hit-rect transparent `Menu` overlay so macOS
/// AppKit never strips styling when an icon sits beside text.
public struct FerroActionMenu<MenuContent: View>: View {
    public let title: String
    public let systemImage: String?
    public let accessibilityLabelText: String
    public let tokens: FerroThemeTokens
    public let isCompact: Bool
    public let isDisabled: Bool
    @ViewBuilder public let content: () -> MenuContent

    @State private var isHovering = false

    public init(
        title: String,
        systemImage: String? = nil,
        accessibilityLabel: String,
        tokens: FerroThemeTokens,
        isCompact: Bool = false,
        isDisabled: Bool = false,
        @ViewBuilder content: @escaping () -> MenuContent
    ) {
        self.title = title
        self.systemImage = systemImage
        self.accessibilityLabelText = accessibilityLabel
        self.tokens = tokens
        self.isCompact = isCompact
        self.isDisabled = isDisabled
        self.content = content
    }

    public var body: some View {
        HStack(spacing: isCompact ? 4 : 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(tokens.iconFont(size: isCompact ? 10 : 11, weight: .medium))
                    .foregroundStyle(isDisabled ? tokens.textMutedColor : tokens.textSecondaryColor)
            }
            if !title.isEmpty {
                Text(title)
                    .font(tokens.labelFont(size: isCompact ? 11 : 12, weight: .medium))
                    .foregroundStyle(isDisabled ? tokens.textMutedColor : tokens.textPrimaryColor)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Image(systemName: "chevron.down")
                .font(tokens.iconFont(size: 9, weight: .semibold))
                .foregroundStyle(tokens.textMutedColor)
        }
        .padding(.horizontal, isCompact ? 7 : 9)
        .padding(.vertical, isCompact ? 3 : 5)
        .background(isHovering && !isDisabled ? tokens.hoverColor : tokens.bgSurfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                .stroke(
                    isHovering && !isDisabled ? tokens.borderStrongColor : tokens.borderSubtleColor,
                    lineWidth: tokens.outlineWidth
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .overlay {
            Menu {
                content()
            } label: {
                Color.clear
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .disabled(isDisabled)
            .accessibilityLabel(accessibilityLabelText)
        }
        .onHover { isHovering = $0 }
        .opacity(isDisabled ? tokens.disabledOpacity(0.6) : 1.0)
    }
}
