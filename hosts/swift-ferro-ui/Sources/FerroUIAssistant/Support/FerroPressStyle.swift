import FerroUIKit
import SwiftUI

private struct FerroIsPressedKey: EnvironmentKey {
    static let defaultValue = false
}

private extension EnvironmentValues {
    var ferroIsPressed: Bool {
        get { self[FerroIsPressedKey.self] }
        set { self[FerroIsPressedKey.self] = newValue }
    }
}

/// Shrinks a pressed button and tells the fill behind its label.
private struct FerroPressStyle: ButtonStyle {
    let tokens: FerroThemeTokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .environment(\.ferroIsPressed, configuration.isPressed)
            .scaleEffect(configuration.isPressed ? tokens.pressScale(reduceMotion: reduceMotion) : 1)
            .contentShape(Rectangle())
    }
}

/// The fill of a quiet button. Only a theme style changes it under the pointer, unless the button
/// passes the hover state that it already tracks.
private struct FerroQuietFill: ViewModifier {
    let tokens: FerroThemeTokens
    let rest: Color
    let isHovering: Bool

    @Environment(\.ferroIsPressed) private var isPressed
    @Environment(\.isEnabled) private var isEnabled
    @State private var isUnderPointer = false

    private var fill: Color {
        guard isEnabled else { return rest }
        let style = tokens.details.style
        if isPressed, let pressed = style?.pressedBg { return Color(ferro: pressed) }
        if isHovering || (isUnderPointer && style?.hoverBg != nil) { return tokens.hoverColor }
        return rest
    }

    func body(content: Content) -> some View {
        content
            .background(fill)
            .onHover { isUnderPointer = $0 }
    }
}

extension View {
    /// The plain style, unless the theme's style file says how a pressed control looks.
    @ViewBuilder
    func ferroButtonStyle(_ tokens: FerroThemeTokens) -> some View {
        if tokens.details.style?.pressScale != nil || tokens.details.style?.pressedBg != nil {
            buttonStyle(FerroPressStyle(tokens: tokens))
        } else {
            buttonStyle(.plain)
        }
    }

    func ferroQuietFill(_ tokens: FerroThemeTokens, rest: Color, isHovering: Bool = false) -> some View {
        modifier(FerroQuietFill(tokens: tokens, rest: rest, isHovering: isHovering))
    }
}
