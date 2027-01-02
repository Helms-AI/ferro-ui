import FerroUIKit
import SwiftUI

/// Edge handle tab shown when a docked assistant pane is collapsed.
public struct FerroEdgeTabHandle: View {
    public let title: String
    public let count: Int
    public let vertical: Bool
    public let tokens: FerroThemeTokens
    public let action: () -> Void

    @State private var isHovering = false

    public init(
        title: String,
        count: Int = 0,
        vertical: Bool = false,
        tokens: FerroThemeTokens,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.count = count
        self.vertical = vertical
        self.tokens = tokens
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            if vertical {
                VStack(spacing: tokens.space(.sm)) {
                    Image(systemName: "line.3.horizontal")
                        .font(tokens.iconFont(size: 10, weight: .medium))
                        .foregroundStyle(tokens.textMutedColor)
                    Text(title)
                        .font(tokens.labelFont(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textPrimaryColor)
                        .fixedSize()
                        .rotationEffect(.degrees(-90))
                        .frame(width: 16, height: max(56, CGFloat(title.count) * 7.2))
                    if count > 0 {
                        Text("\(count)")
                            .font(tokens.monoFont(size: 10))
                            .foregroundStyle(tokens.textMutedColor)
                            .fixedSize()
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 6)
                .frame(maxHeight: .infinity)
                .ferroQuietFill(tokens, rest: tokens.bgRailColor, isHovering: isHovering)
                .overlay(
                    Rectangle()
                        .stroke(tokens.borderSubtleColor, lineWidth: tokens.borderWidth)
                )
            } else {
                HStack(spacing: tokens.space(.sm)) {
                    Image(systemName: "line.3.horizontal")
                        .font(tokens.iconFont(size: 10, weight: .medium))
                        .foregroundStyle(tokens.textMutedColor)
                    Text(title)
                        .font(tokens.labelFont(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textPrimaryColor)
                        .fixedSize()
                    if count > 0 {
                        Text("\(count)")
                            .font(tokens.monoFont(size: 10))
                            .foregroundStyle(tokens.textMutedColor)
                            .fixedSize()
                    }
                }
                .padding(.horizontal, tokens.space(.md))
                .padding(.vertical, 6)
                .ferroQuietFill(tokens, rest: tokens.bgRailColor, isHovering: isHovering)
                .overlay(
                    RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                        .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                )
                .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
            }
        }
        .ferroButtonStyle(tokens)
        .onHover { isHovering = $0 }
        .accessibilityLabel(count > 0 ? "Expand \(title), \(count) items" : "Expand \(title)")
    }
}
