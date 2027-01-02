import Foundation

/// The layout steps a theme sets, smallest first.
public enum FerroThemeSpaceStep: CaseIterable, Equatable, Hashable, Sendable {
    case xs, sm, md, lg

    /// The engine default, in points.
    public var defaultValue: Double {
        switch self {
        case .xs: 4
        case .sm: 8
        case .md: 12
        case .lg: 16
        }
    }
}

/// The theme values beyond the base palette that the assistant controls draw with: the
/// remaining surface and status colors, corners, spacing, motion and fonts.
public struct FerroThemeDetails: Equatable, Codable, Sendable {
    /// Background of a rail, such as a collapsed side pane.
    public var bgRail: FerroRgb
    /// Line between two rows of a table.
    public var borderRow: FerroRgb
    /// Fills that sit behind their own status color.
    public var accentSoft: FerroRgb
    public var successSoft: FerroRgb
    public var warningSoft: FerroRgb
    public var dangerSoft: FerroRgb
    /// Marks reasoning by the model.
    public var reason: FerroRgb
    public var focusRing: FerroRgb
    /// Code blocks, tool arguments and tool output.
    public var terminalBg: FerroRgb
    public var terminalFg: FerroRgb
    public var terminalCursor: FerroRgb
    public var terminalMuted: FerroRgb
    public var buttonRadius: Double
    public var inputRadius: Double
    public var badgeRadius: Double
    /// Spacing as the theme wrote it. Draw with `space(_:)`, which applies the cap.
    public var spaceXs: Double = FerroThemeSpaceStep.xs.defaultValue
    public var spaceSm: Double = FerroThemeSpaceStep.sm.defaultValue
    public var spaceMd: Double = FerroThemeSpaceStep.md.defaultValue
    public var spaceLg: Double = FerroThemeSpaceStep.lg.defaultValue
    /// Seconds. Zero means no animation.
    public var fastDuration: TimeInterval = 0.12
    public var mediumDuration: TimeInterval = 0.2
    public var slowDuration: TimeInterval = 0.4
    /// Font lists in CSS form, such as `"Syne", sans-serif`.
    public var fontSans: String = "-apple-system, BlinkMacSystemFont, \"Segoe UI\", Inter, sans-serif"
    public var fontDisplay: String = "\"Syne\", -apple-system, BlinkMacSystemFont, sans-serif"
    public var fontMono: String =
        "\"IBM Plex Mono\", ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
    /// What the theme's style file chose. `nil` without one, and every control keeps its own look.
    public var style: FerroThemeStyleValues?

    /// Spacing to draw with. A theme may set a step to as much as 128 points, which no control
    /// can hold, so a step stops at twice its default.
    public func space(_ step: FerroThemeSpaceStep) -> Double {
        let value = switch step {
        case .xs: spaceXs
        case .sm: spaceSm
        case .md: spaceMd
        case .lg: spaceLg
        }
        return min(max(0, value), 2 * step.defaultValue)
    }

    /// Details for tokens that were made from the base palette alone. They keep the look the
    /// controls had when that palette was all they read.
    init(
        bgCanvas: FerroRgb, bgSurface: FerroRgb, borderSubtle: FerroRgb, textPrimary: FerroRgb,
        textMuted: FerroRgb, accent: FerroRgb, success: FerroRgb, warning: FerroRgb, danger: FerroRgb,
        radiusSm: Double, isDark: Bool
    ) {
        let strength = isDark ? 0.14 : 0.10
        bgRail = bgSurface
        borderRow = borderSubtle
        accentSoft = accent.blended(over: bgSurface, opacity: strength)
        successSoft = success.blended(over: bgSurface, opacity: strength)
        warningSoft = warning.blended(over: bgSurface, opacity: strength)
        dangerSoft = danger.blended(over: bgSurface, opacity: strength)
        reason = textMuted
        focusRing = accent
        terminalBg = bgCanvas
        terminalFg = textPrimary
        terminalCursor = accent
        terminalMuted = textMuted
        buttonRadius = radiusSm
        inputRadius = radiusSm
        badgeRadius = radiusSm
    }
}

extension FerroThemeTokens {
    /// Outline of the prompt and search fields while the person types in them. It is gray because
    /// an accent color such as red reads as an error around a field.
    public var fieldFocus: FerroRgb { textMuted }
}

extension FerroRgb {
    /// This color at `opacity`, flattened onto `background`.
    func blended(over background: FerroRgb, opacity: Double) -> FerroRgb {
        func channel(_ top: UInt8, _ bottom: UInt8) -> UInt8 {
            UInt8((Double(top) * opacity + Double(bottom) * (1 - opacity)).rounded())
        }
        return FerroRgb(
            r: channel(r, background.r), g: channel(g, background.g), b: channel(b, background.b)
        )
    }
}

extension FerroRgb {
    /// This color when it is readable (4.5:1) on every background. Otherwise it takes in `text`,
    /// 5% at a time, until it is. The theme engine derives its accent text the same way.
    func readable(on backgrounds: [FerroRgb], mixing text: FerroRgb) -> FerroRgb {
        for step in 0..<20 {
            let candidate = text.blended(over: self, opacity: Double(step) / 20)
            if backgrounds.allSatisfy(candidate.meetsWCAGAA) { return candidate }
        }
        return text
    }
}

/// Reads a CSS font list, such as `"IBM Plex Mono", Menlo, monospace`.
public enum FerroThemeFontList {
    /// Names that stand for the font the system supplies.
    private static let systemNames: Set<String> = [
        "-apple-system", "blinkmacsystemfont", "system-ui", "ui-sans-serif", "ui-monospace", "ui-serif",
        "ui-rounded", "sfmono-regular", "sf mono", "sf pro", "sf pro text", "sans-serif", "serif", "monospace",
    ]

    /// The first family in `list` that is installed, or `nil` when the system font comes first.
    /// `installed` maps each family's lowercase name to its real name.
    public static func firstInstalled(in list: String, installed: [String: String]) -> String? {
        for entry in list.split(separator: ",") {
            let name = entry.trimmingCharacters(in: CharacterSet(charactersIn: " \t\n\"'")).lowercased()
            if systemNames.contains(name) { return nil }
            if let family = installed[name] { return family }
        }
        return nil
    }
}
