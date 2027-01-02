import FerroUIKit
import SwiftUI

/// What the controls draw with when the theme may have a style file. Each value falls back to the
/// look that the control has without one.
extension FerroThemeTokens {
    private var style: FerroThemeStyleValues? { details.style }

    private func color(_ value: FerroRgb?, or fallback: Color) -> Color {
        value.map { Color(ferro: $0) } ?? fallback
    }

    // MARK: Surfaces

    /// Corners of cards, panels and lists that open above the content.
    var cardCornerRadius: CGFloat { style?.radiusMd.map { CGFloat($0) } ?? cornerRadius }
    /// Line width of an outline that is drawn in full.
    var borderWidth: CGFloat { style?.borderWidth.map { CGFloat($0) } ?? 1 }
    /// Line width of an outline whose outer half is clipped away.
    var outlineWidth: CGFloat { style?.borderWidth.map { 2 * CGFloat($0) } ?? 1 }
    var overlayBgColor: Color { color(style?.overlayBg, or: bgElevatedColor) }
    var overlayBorderColor: Color { color(style?.overlayBorder, or: borderStrongColor) }

    /// Words in the accent color on an overlay. The engine keeps the link color readable on the
    /// overlay color of a style, and does not check the accent.
    var overlayAccentTextColor: Color { style?.overlayBg == nil ? accentTextColor : linkColor }

    var overlayShadowColor: Color {
        let color = style?.shadowColor.map { Color(ferro: $0) } ?? .black
        return color.opacity(style?.shadowOpacity ?? (isDark ? 0.36 : 0.14))
    }

    // MARK: States

    var hoverColor: Color { color(style?.hoverBg, or: bgElevatedColor) }
    var selectedBgColor: Color { color(style?.selectedBg, or: accentSoftColor) }
    var selectedFgColor: Color { color(style?.selectedFg, or: accentColor) }
    var linkColor: Color { color(style?.link, or: accentTextColor) }
    func disabledOpacity(_ usual: Double) -> Double { style?.disabledOpacity ?? usual }

    // MARK: Text

    var bodySize: CGFloat { style?.bodySize.map { CGFloat($0) } ?? 13 }
    func codeSize(_ usual: CGFloat) -> CGFloat { style?.codeSize.map { CGFloat($0) } ?? usual }

    /// Supporting text in the theme's font.
    func captionFont(size: CGFloat) -> Font { textFont(size: style?.captionSize.map { CGFloat($0) } ?? size) }

    /// The words on a button or a label.
    func labelFont(size: CGFloat, weight: Font.Weight) -> Font {
        textFont(size: size, weight: style?.labelWeight.map(Font.Weight.init(css:)) ?? weight)
    }

    var headingWeight: Font.Weight { style?.headingWeight.map(Font.Weight.init(css:)) ?? .semibold }

    /// The title of a panel in the theme's display font.
    func titleFont(size: CGFloat) -> Font { displayFont(size: size, weight: headingWeight) }

    /// Size of a Markdown heading. A style gives the size of the first level.
    func headingSize(level: Int) -> CGFloat {
        guard let size = style?.headingSize.map({ CGFloat($0) }) else {
            return switch level {
            case 1: 19
            case 2: 16
            case 3: 14
            default: 13
            }
        }
        return switch level {
        case 1: size
        case 2: size * 0.85
        case 3: size * 0.75
        default: bodySize
        }
    }

    /// `nil` leaves the spacing between letters as it is.
    func headingTracking(size: CGFloat) -> CGFloat? { style?.headingTracking.map { CGFloat($0) * size } }

    /// Space between two lines. `nil` leaves the spacing that the app set.
    func bodyLineSpacing(size: CGFloat) -> CGFloat? { Self.spacing(style?.bodyLineHeight, size: size) }
    func headingLineSpacing(size: CGFloat) -> CGFloat? { Self.spacing(style?.headingLineHeight, size: size) }

    /// A font already takes about 1.2 times its size for a line.
    private static func spacing(_ lineHeight: Double?, size: CGFloat) -> CGFloat? {
        lineHeight.map { max(0, (CGFloat($0) - 1.2) * size) }
    }

    /// Symbols take their line width from the font weight.
    func iconFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: style?.iconStroke.map(Font.Weight.init(iconStroke:)) ?? weight)
    }

    /// Code with the colors of the style, or `nil` when the style sets none.
    func highlighted(_ code: String, language: String) -> AttributedString? {
        // Each redraw splits the code again, so a very long block stays plain.
        guard let style, style.colorsCode, code.utf8.count <= 20_000 else { return nil }
        return FerroCodeTokenizer.parts(of: code, language: language).reduce(into: AttributedString()) { text, part in
            var run = AttributedString(part.text)
            if let color = part.role.flatMap(style.code) { run.foregroundColor = Color(ferro: color) }
            text.append(run)
        }
    }

    // MARK: Motion

    /// An animation with the theme's speed curve.
    func animation(duration: TimeInterval) -> Animation {
        guard let curve = style?.easing else { return .easeInOut(duration: duration) }
        return .timingCurve(curve.x1, curve.y1, curve.x2, curve.y2, duration: duration)
    }

    func pressScale(reduceMotion: Bool) -> CGFloat { reduceMotion ? 1 : CGFloat(style?.pressScale ?? 1) }
}

extension Font.Weight {
    /// The closest weight to a CSS weight from 100 to 900.
    init(css weight: Int) {
        self = switch weight {
        case ..<150: .ultraLight
        case ..<250: .thin
        case ..<350: .light
        case ..<450: .regular
        case ..<550: .medium
        case ..<650: .semibold
        case ..<750: .bold
        case ..<850: .heavy
        default: .black
        }
    }

    /// The closest weight to a line width, where 1.5 is the usual one.
    init(iconStroke width: Double) {
        self = switch width {
        case ..<1.25: .light
        case ..<1.45: .regular
        case ..<1.65: .medium
        case ..<1.9: .semibold
        case ..<2.2: .bold
        default: .heavy
        }
    }
}

extension Text {
    /// Letter spacing for a heading in the display font.
    func headingTracking(_ tokens: FerroThemeTokens, size: CGFloat) -> Text {
        tokens.headingTracking(size: size).map(tracking) ?? self
    }
}

private struct FerroLineSpacing: ViewModifier {
    @Environment(\.lineSpacing) private var inherited
    let spacing: CGFloat?

    func body(content: Content) -> some View { content.lineSpacing(spacing ?? inherited) }
}

extension View {
    /// `nil` keeps the spacing that the app set.
    func ferroLineSpacing(_ spacing: CGFloat?) -> some View { modifier(FerroLineSpacing(spacing: spacing)) }
}
