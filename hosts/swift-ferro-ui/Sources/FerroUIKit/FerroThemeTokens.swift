import Foundation

/// RGB color triplet with 8-bit channels matching `ferro-theme` semantics.
public struct FerroRgb: Equatable, Hashable, Codable, Sendable {
    public let r: UInt8
    public let g: UInt8
    public let b: UInt8

    public init(r: UInt8, g: UInt8, b: UInt8) {
        self.r = r
        self.g = g
        self.b = b
    }

    /// Parses `#RRGGBB`, `RRGGBB`, `#RGB`, or `RGB` hexadecimal color strings.
    public init?(hex: String) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") {
            cleaned.removeFirst()
        }
        let expanded: String
        switch cleaned.count {
        case 3:
            expanded = cleaned.map { "\($0)\($0)" }.joined()
        case 6:
            expanded = cleaned
        default:
            return nil
        }
        guard let value = UInt32(expanded, radix: 16) else {
            return nil
        }
        self.r = UInt8((value >> 16) & 0xFF)
        self.g = UInt8((value >> 8) & 0xFF)
        self.b = UInt8(value & 0xFF)
    }

    /// Lowercase `#rrggbb` hexadecimal representation.
    public var hexString: String {
        String(format: "#%02x%02x%02x", r, g, b)
    }
}

/// Semantic theme token bundle driving every `FerroUIAssistant` control.
public struct FerroThemeTokens: Equatable, Codable, Sendable {
    public let bgCanvas: FerroRgb
    public let bgSurface: FerroRgb
    public let bgElevated: FerroRgb
    public let borderSubtle: FerroRgb
    public let borderStrong: FerroRgb
    public let textPrimary: FerroRgb
    public let textSecondary: FerroRgb
    public let textMuted: FerroRgb
    public let accent: FerroRgb
    public let accentFg: FerroRgb
    public let success: FerroRgb
    public let warning: FerroRgb
    public let danger: FerroRgb
    public let radiusSm: Double
    public let isDark: Bool

    public init(
        bgCanvas: FerroRgb,
        bgSurface: FerroRgb,
        bgElevated: FerroRgb,
        borderSubtle: FerroRgb,
        borderStrong: FerroRgb,
        textPrimary: FerroRgb,
        textSecondary: FerroRgb,
        textMuted: FerroRgb,
        accent: FerroRgb,
        accentFg: FerroRgb,
        success: FerroRgb,
        warning: FerroRgb,
        danger: FerroRgb,
        radiusSm: Double,
        isDark: Bool
    ) {
        self.bgCanvas = bgCanvas
        self.bgSurface = bgSurface
        self.bgElevated = bgElevated
        self.borderSubtle = borderSubtle
        self.borderStrong = borderStrong
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.textMuted = textMuted
        self.accent = accent
        self.accentFg = accentFg
        self.success = success
        self.warning = warning
        self.danger = danger
        self.radiusSm = radiusSm
        self.isDark = isDark
    }

    /// Neutral dark fallback tokens for tests and previews.
    public static let dark = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 18, g: 19, b: 22),
        bgSurface: FerroRgb(r: 25, g: 27, b: 32),
        bgElevated: FerroRgb(r: 34, g: 37, b: 44),
        borderSubtle: FerroRgb(r: 49, g: 53, b: 63),
        borderStrong: FerroRgb(r: 77, g: 84, b: 99),
        textPrimary: FerroRgb(r: 238, g: 241, b: 246),
        textSecondary: FerroRgb(r: 188, g: 196, b: 210),
        textMuted: FerroRgb(r: 141, g: 150, b: 168),
        accent: FerroRgb(r: 74, g: 144, b: 226),
        accentFg: FerroRgb(r: 255, g: 255, b: 255),
        success: FerroRgb(r: 62, g: 184, b: 120),
        warning: FerroRgb(r: 228, g: 168, b: 62),
        danger: FerroRgb(r: 226, g: 88, b: 88),
        radiusSm: 6.0,
        isDark: true
    )

    /// Neutral light fallback tokens for tests and previews.
    public static let light = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 246, g: 247, b: 249),
        bgSurface: FerroRgb(r: 255, g: 255, b: 255),
        bgElevated: FerroRgb(r: 238, g: 241, b: 246),
        borderSubtle: FerroRgb(r: 214, g: 219, b: 228),
        borderStrong: FerroRgb(r: 158, g: 168, b: 184),
        textPrimary: FerroRgb(r: 22, g: 25, b: 31),
        textSecondary: FerroRgb(r: 67, g: 75, b: 89),
        textMuted: FerroRgb(r: 102, g: 112, b: 128),
        accent: FerroRgb(r: 30, g: 98, b: 196),
        accentFg: FerroRgb(r: 255, g: 255, b: 255),
        success: FerroRgb(r: 24, g: 128, b: 74),
        warning: FerroRgb(r: 164, g: 106, b: 14),
        danger: FerroRgb(r: 186, g: 48, b: 48),
        radiusSm: 6.0,
        isDark: false
    )
}
