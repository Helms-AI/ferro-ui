import AppKit
import FerroUIKit
import os
import SwiftUI

public extension Color {
    /// Creates an sRGB SwiftUI color from a `FerroRgb` token.
    init(ferro rgb: FerroRgb, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double(rgb.r) / 255.0,
            green: Double(rgb.g) / 255.0,
            blue: Double(rgb.b) / 255.0,
            opacity: opacity
        )
    }
}

public extension FerroThemeTokens {
    var bgCanvasColor: Color { Color(ferro: bgCanvas) }
    var bgSurfaceColor: Color { Color(ferro: bgSurface) }
    var bgElevatedColor: Color { Color(ferro: bgElevated) }
    var borderSubtleColor: Color { Color(ferro: borderSubtle) }
    var borderStrongColor: Color { Color(ferro: borderStrong) }
    var textPrimaryColor: Color { Color(ferro: textPrimary) }
    var textSecondaryColor: Color { Color(ferro: textSecondary) }
    var textMutedColor: Color { Color(ferro: textMuted) }
    var accentColor: Color { Color(ferro: accent) }
    /// Words and links in the accent color. Use `accentColor` for fills, borders and icons.
    var accentTextColor: Color { Color(ferro: accentText) }
    var accentFgColor: Color { Color(ferro: accentFg) }
    var successColor: Color { Color(ferro: success) }
    var warningColor: Color { Color(ferro: warning) }
    var dangerColor: Color { Color(ferro: danger) }
    var cornerRadius: CGFloat { CGFloat(radiusSm) }
    var bgRailColor: Color { Color(ferro: details.bgRail) }
    var borderRowColor: Color { Color(ferro: details.borderRow) }
    var accentSoftColor: Color { Color(ferro: details.accentSoft) }
    var successSoftColor: Color { Color(ferro: details.successSoft) }
    var warningSoftColor: Color { Color(ferro: details.warningSoft) }
    var dangerSoftColor: Color { Color(ferro: details.dangerSoft) }
    var reasonColor: Color { Color(ferro: details.reason) }
    var focusRingColor: Color { Color(ferro: details.focusRing) }
    var fieldFocusColor: Color { Color(ferro: fieldFocus) }
    var terminalBgColor: Color { Color(ferro: details.terminalBg) }
    var terminalFgColor: Color { Color(ferro: details.terminalFg) }
    var terminalCursorColor: Color { Color(ferro: details.terminalCursor) }
    var terminalMutedColor: Color { Color(ferro: details.terminalMuted) }
    var buttonCornerRadius: CGFloat { CGFloat(details.buttonRadius) }
    var inputCornerRadius: CGFloat { CGFloat(details.inputRadius) }
    var badgeCornerRadius: CGFloat { CGFloat(details.badgeRadius) }

    /// Spacing for a layout step, already capped.
    func space(_ step: FerroThemeSpaceStep) -> CGFloat { CGFloat(details.space(step)) }

    /// How long a disclosure takes to open or close. Zero means it opens at once.
    func disclosureDuration(reduceMotion: Bool) -> TimeInterval {
        reduceMotion ? 0 : details.fastDuration
    }

    /// How long reasoning takes to open or close. Zero means it opens at once.
    func reasoningDuration(reduceMotion: Bool) -> TimeInterval {
        reduceMotion ? 0 : details.mediumDuration
    }

    /// Whether looping indicators move.
    func animatesLoops(reduceMotion: Bool) -> Bool {
        !reduceMotion && details.slowDuration > 0
    }

    /// Body text in the theme's font.
    func textFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        FerroThemeFonts.font(list: details.fontSans, size: size, weight: weight, design: .default)
    }

    /// Headings in the theme's display font.
    func displayFont(size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        FerroThemeFonts.font(list: details.fontDisplay, size: size, weight: weight, design: .default)
    }

    /// Code, numbers and paths in the theme's monospaced font.
    func monoFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        FerroThemeFonts.font(list: details.fontMono, size: size, weight: weight, design: .monospaced)
    }
}

/// Finds the installed font for a theme's font list. Transcripts ask for fonts on every
/// redraw, so the answer for each list is kept.
private enum FerroThemeFonts {
    private static let installed = Dictionary(
        NSFontManager.shared.availableFontFamilies.map { ($0.lowercased(), $0) },
        uniquingKeysWith: { first, _ in first }
    )
    private static let families = OSAllocatedUnfairLock(initialState: [String: String?]())

    static func font(list: String, size: CGFloat, weight: Font.Weight, design: Font.Design) -> Font {
        let family = families.withLock { known in
            if let answer = known[list] { return answer }
            let answer = FerroThemeFontList.firstInstalled(in: list, installed: installed)
            known.updateValue(answer, forKey: list)
            return answer
        }
        guard let family else { return .system(size: size, weight: weight, design: design) }
        return .custom(family, fixedSize: size).weight(weight)
    }
}

@MainActor
enum FerroPasteboard {
    static func copy(_ text: String) {
        let board = NSPasteboard.general
        board.clearContents()
        board.setString(text, forType: .string)
    }
}
