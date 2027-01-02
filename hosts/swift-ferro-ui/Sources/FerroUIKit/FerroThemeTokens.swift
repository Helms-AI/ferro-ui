import Foundation

/// RGB color triplet with 8-bit channels matching `ferro-theme` (`@ferro/theme@2`) semantics.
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

    /// Exact WCAG 2.1 relative luminance matching `ferro-theme/src/theme/core/wcag.ferro`.
    public var relativeLuminance: Double {
        0.2126 * Self.srgbChannelLinear(r)
            + 0.7152 * Self.srgbChannelLinear(g)
            + 0.0722 * Self.srgbChannelLinear(b)
    }

    /// Exact WCAG 2.1 contrast ratio against `other` (`1.0` to `21.0`).
    public func contrastRatio(against other: FerroRgb) -> Double {
        let la = relativeLuminance
        let lb = other.relativeLuminance
        let hi = max(la, lb)
        let lo = min(la, lb)
        return (hi + 0.05) / (lo + 0.05)
    }

    /// Returns `true` when contrast meets WCAG 2.1 AA normal text (`>= 4.5:1`).
    public func meetsWCAGAA(against other: FerroRgb) -> Bool {
        contrastRatio(against: other) >= 4.5
    }

    /// Returns `true` when contrast meets WCAG 2.1 AAA normal text (`>= 7.0:1`).
    public func meetsWCAGAAA(against other: FerroRgb) -> Bool {
        contrastRatio(against: other) >= 7.0
    }

    private static func srgbChannelLinear(_ channel: UInt8) -> Double {
        let s = Double(channel) / 255.0
        if s <= 0.04045 {
            return s / 12.92
        }
        return pow((s + 0.055) / 1.055, 2.4)
    }
}

/// Official `Helms-AI/ferro-theme@v0.7.0` (`@ferro/theme@2`) theme preset identifiers.
public enum FerroThemePreset: String, CaseIterable, Equatable, Hashable, Codable, Sendable {
    case ferro = "ferro"
    case ferroLight = "ferro-light"
    case obsidian = "obsidian"
    case paper = "paper"
    case cobalt = "cobalt"
    case cobaltLight = "cobalt-light"
    case highContrast = "high-contrast"

    /// Canonical token bundle mirrored verbatim from `ferro-theme@v0.7.0`.
    public var tokens: FerroThemeTokens {
        switch self {
        case .ferro:
            return .ferro
        case .ferroLight:
            return .ferroLight
        case .obsidian:
            return .obsidian
        case .paper:
            return .paper
        case .cobalt:
            return .cobalt
        case .cobaltLight:
            return .cobaltLight
        case .highContrast:
            return .highContrast
        }
    }
}

/// Semantic theme token bundle driving every `FerroUIAssistant` control.
/// Built-in presets mirror `Helms-AI/ferro-theme@v0.7.0` (`@ferro/theme@2`) verbatim.
public struct FerroThemeTokens: Equatable, Codable, Sendable {
    public static let themeContractID = "@ferro/theme@2"
    public static let themeContractVersion = "0.7.0"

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
    /// Color for words and links in the accent color. Use `accent` for fills, borders and icons.
    public let accentText: FerroRgb
    /// Corners, spacing, motion, fonts and the remaining colors.
    public let details: FerroThemeDetails

    /// Makes tokens from the base palette. The details follow from it, and so does `accentText`
    /// unless it is given.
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
        isDark: Bool,
        accentText: FerroRgb? = nil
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
        self.accentText = accentText ?? accent.readable(
            on: [bgCanvas, bgSurface, bgElevated], mixing: textPrimary
        )
        self.details = FerroThemeDetails(
            bgCanvas: bgCanvas, bgSurface: bgSurface, borderSubtle: borderSubtle, textPrimary: textPrimary,
            textMuted: textMuted, accent: accent, success: success, warning: warning, danger: danger,
            radiusSm: radiusSm, isDark: isDark
        )
    }

    private init(base: FerroThemeTokens, details: FerroThemeDetails) {
        bgCanvas = base.bgCanvas
        bgSurface = base.bgSurface
        bgElevated = base.bgElevated
        borderSubtle = base.borderSubtle
        borderStrong = base.borderStrong
        textPrimary = base.textPrimary
        textSecondary = base.textSecondary
        textMuted = base.textMuted
        accent = base.accent
        accentFg = base.accentFg
        success = base.success
        warning = base.warning
        danger = base.danger
        radiusSm = base.radiusSm
        isDark = base.isDark
        accentText = base.accentText
        self.details = details
    }

    /// The same palette with other details.
    public func withDetails(_ change: (inout FerroThemeDetails) -> Void) -> FerroThemeTokens {
        var changed = details
        change(&changed)
        return FerroThemeTokens(base: self, details: changed)
    }

    /// Tokens saved before `details` or `accentText` existed lack them, so theirs follow from the palette.
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        func color(_ key: CodingKeys) throws -> FerroRgb { try values.decode(FerroRgb.self, forKey: key) }
        let base = try FerroThemeTokens(
            bgCanvas: color(.bgCanvas), bgSurface: color(.bgSurface), bgElevated: color(.bgElevated),
            borderSubtle: color(.borderSubtle), borderStrong: color(.borderStrong),
            textPrimary: color(.textPrimary), textSecondary: color(.textSecondary), textMuted: color(.textMuted),
            accent: color(.accent), accentFg: color(.accentFg),
            success: color(.success), warning: color(.warning), danger: color(.danger),
            radiusSm: values.decode(Double.self, forKey: .radiusSm), isDark: values.decode(Bool.self, forKey: .isDark),
            accentText: values.decodeIfPresent(FerroRgb.self, forKey: .accentText)
        )
        let details = try values.decodeIfPresent(FerroThemeDetails.self, forKey: .details)
        self.init(base: base, details: details ?? base.details)
    }

    /// Flagship Dark (`ferro`, `ferro-theme@v0.7.0`).
    public static let ferro = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 0x0B, g: 0x0D, b: 0x12),
        bgSurface: FerroRgb(r: 0x13, g: 0x17, b: 0x20),
        bgElevated: FerroRgb(r: 0x1C, g: 0x21, b: 0x2E),
        borderSubtle: FerroRgb(r: 0x27, g: 0x2E, b: 0x3F),
        borderStrong: FerroRgb(r: 0x3E, g: 0x48, b: 0x60),
        textPrimary: FerroRgb(r: 0xF1, g: 0xF5, b: 0xF9),
        textSecondary: FerroRgb(r: 0xA1, g: 0xAD, b: 0xBF),
        textMuted: FerroRgb(r: 0x8A, g: 0x95, b: 0xAA),
        accent: FerroRgb(r: 0xDC, g: 0x26, b: 0x26),
        accentFg: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        success: FerroRgb(r: 0x34, g: 0xD3, b: 0x99),
        warning: FerroRgb(r: 0xFB, g: 0xBF, b: 0x24),
        danger: FerroRgb(r: 0xF8, g: 0x71, b: 0x71),
        radiusSm: 4.0,
        isDark: true,
        accentText: FerroRgb(r: 0xFF, g: 0x97, b: 0x8B)
    ).withDetails {
        $0.bgRail = FerroRgb(r: 0x10, g: 0x13, b: 0x19)
        $0.borderRow = FerroRgb(r: 0x23, g: 0x29, b: 0x38)
        $0.accentSoft = FerroRgb(r: 0x2C, g: 0x11, b: 0x14)
        $0.successSoft = FerroRgb(r: 0x0B, g: 0x29, b: 0x20)
        $0.warningSoft = FerroRgb(r: 0x2B, g: 0x21, b: 0x09)
        $0.dangerSoft = FerroRgb(r: 0x2E, g: 0x11, b: 0x14)
        $0.reason = FerroRgb(r: 0xA7, g: 0x8B, b: 0xFA)
    }

    /// Flagship Light (`ferro-light`, `ferro-theme@v0.7.0`).
    public static let ferroLight = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 0xF8, g: 0xFA, b: 0xFC),
        bgSurface: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        bgElevated: FerroRgb(r: 0xF1, g: 0xF5, b: 0xF9),
        borderSubtle: FerroRgb(r: 0xE2, g: 0xE8, b: 0xF0),
        borderStrong: FerroRgb(r: 0x94, g: 0xA3, b: 0xB8),
        textPrimary: FerroRgb(r: 0x0F, g: 0x17, b: 0x2A),
        textSecondary: FerroRgb(r: 0x47, g: 0x55, b: 0x69),
        textMuted: FerroRgb(r: 0x47, g: 0x55, b: 0x69),
        accent: FerroRgb(r: 0xB9, g: 0x1C, b: 0x1C),
        accentFg: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        success: FerroRgb(r: 0x15, g: 0x80, b: 0x3D),
        warning: FerroRgb(r: 0x92, g: 0x40, b: 0x0E),
        danger: FerroRgb(r: 0xB9, g: 0x1C, b: 0x1C),
        radiusSm: 4.0,
        isDark: false
    ).withDetails {
        $0.bgRail = FerroRgb(r: 0xF3, g: 0xF6, b: 0xFA)
        $0.borderRow = FerroRgb(r: 0xEA, g: 0xEF, b: 0xF5)
        $0.accentSoft = FerroRgb(r: 0xFE, g: 0xE2, b: 0xE2)
        $0.successSoft = FerroRgb(r: 0xDC, g: 0xFC, b: 0xE7)
        $0.warningSoft = FerroRgb(r: 0xFE, g: 0xF3, b: 0xC7)
        $0.dangerSoft = FerroRgb(r: 0xFE, g: 0xE2, b: 0xE2)
        $0.reason = FerroRgb(r: 0x7C, g: 0x3A, b: 0xED)
    }

    /// Deep Slate Dark (`obsidian`, `ferro-theme@v0.7.0`).
    public static let obsidian = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 0x0B, g: 0x0F, b: 0x17),
        bgSurface: FerroRgb(r: 0x12, g: 0x18, b: 0x26),
        bgElevated: FerroRgb(r: 0x1B, g: 0x24, b: 0x36),
        borderSubtle: FerroRgb(r: 0x24, g: 0x30, b: 0x47),
        borderStrong: FerroRgb(r: 0x3B, g: 0x4C, b: 0x6E),
        textPrimary: FerroRgb(r: 0xE6, g: 0xED, b: 0xF3),
        textSecondary: FerroRgb(r: 0x9F, g: 0xB0, b: 0xC8),
        textMuted: FerroRgb(r: 0x7C, g: 0x8E, b: 0xA8),
        accent: FerroRgb(r: 0x38, g: 0xBD, b: 0xF8),
        accentFg: FerroRgb(r: 0x08, g: 0x12, b: 0x1F),
        success: FerroRgb(r: 0x34, g: 0xD3, b: 0x99),
        warning: FerroRgb(r: 0xFB, g: 0xBF, b: 0x24),
        danger: FerroRgb(r: 0xF8, g: 0x71, b: 0x71),
        radiusSm: 4.0,
        isDark: true
    ).withDetails {
        $0.bgRail = FerroRgb(r: 0x0F, g: 0x14, b: 0x1F)
        $0.borderRow = FerroRgb(r: 0x1E, g: 0x28, b: 0x3B)
        $0.accentSoft = FerroRgb(r: 0x0F, g: 0x27, b: 0x40)
        $0.successSoft = FerroRgb(r: 0x0C, g: 0x2A, b: 0x22)
        $0.warningSoft = FerroRgb(r: 0x2A, g: 0x22, b: 0x0C)
        $0.dangerSoft = FerroRgb(r: 0x2E, g: 0x12, b: 0x18)
        $0.reason = FerroRgb(r: 0xA7, g: 0x8B, b: 0xFA)
    }

    /// Crisp Editorial Light (`paper`, `ferro-theme@v0.7.0`).
    public static let paper = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 0xF8, g: 0xFA, b: 0xFC),
        bgSurface: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        bgElevated: FerroRgb(r: 0xF1, g: 0xF5, b: 0xF9),
        borderSubtle: FerroRgb(r: 0xE2, g: 0xE8, b: 0xF0),
        borderStrong: FerroRgb(r: 0x94, g: 0xA3, b: 0xB8),
        textPrimary: FerroRgb(r: 0x0F, g: 0x17, b: 0x2A),
        textSecondary: FerroRgb(r: 0x47, g: 0x55, b: 0x69),
        textMuted: FerroRgb(r: 0x47, g: 0x55, b: 0x69),
        accent: FerroRgb(r: 0x1D, g: 0x4E, b: 0xD8),
        accentFg: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        success: FerroRgb(r: 0x15, g: 0x80, b: 0x3D),
        warning: FerroRgb(r: 0x92, g: 0x40, b: 0x0E),
        danger: FerroRgb(r: 0xB9, g: 0x1C, b: 0x1C),
        radiusSm: 4.0,
        isDark: false
    ).withDetails {
        $0.bgRail = FerroRgb(r: 0xF3, g: 0xF6, b: 0xFA)
        $0.borderRow = FerroRgb(r: 0xEA, g: 0xEF, b: 0xF5)
        $0.accentSoft = FerroRgb(r: 0xDB, g: 0xEA, b: 0xFE)
        $0.successSoft = FerroRgb(r: 0xDC, g: 0xFC, b: 0xE7)
        $0.warningSoft = FerroRgb(r: 0xFE, g: 0xF3, b: 0xC7)
        $0.dangerSoft = FerroRgb(r: 0xFE, g: 0xE2, b: 0xE2)
        $0.reason = FerroRgb(r: 0x7C, g: 0x3A, b: 0xED)
    }

    /// Cool Blue-Slate Dark (`cobalt`, `ferro-theme@v0.7.0`).
    public static let cobalt = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 0x09, g: 0x0D, b: 0x16),
        bgSurface: FerroRgb(r: 0x11, g: 0x18, b: 0x27),
        bgElevated: FerroRgb(r: 0x1C, g: 0x25, b: 0x38),
        borderSubtle: FerroRgb(r: 0x26, g: 0x32, b: 0x48),
        borderStrong: FerroRgb(r: 0x3F, g: 0x52, b: 0x73),
        textPrimary: FerroRgb(r: 0xF1, g: 0xF5, b: 0xF9),
        textSecondary: FerroRgb(r: 0xA5, g: 0xB4, b: 0xCF),
        textMuted: FerroRgb(r: 0x8A, g: 0x9B, b: 0xB8),
        accent: FerroRgb(r: 0x60, g: 0xA5, b: 0xFA),
        accentFg: FerroRgb(r: 0x07, g: 0x10, b: 0x1F),
        success: FerroRgb(r: 0x22, g: 0xC5, b: 0x5E),
        warning: FerroRgb(r: 0xF5, g: 0x9E, b: 0x0B),
        danger: FerroRgb(r: 0xEF, g: 0x44, b: 0x44),
        radiusSm: 4.0,
        isDark: true
    ).withDetails {
        $0.bgRail = FerroRgb(r: 0x0E, g: 0x13, b: 0x20)
        $0.borderRow = FerroRgb(r: 0x1F, g: 0x2A, b: 0x40)
        $0.accentSoft = FerroRgb(r: 0x0E, g: 0x24, b: 0x52)
        $0.successSoft = FerroRgb(r: 0x0C, g: 0x2A, b: 0x28)
        $0.warningSoft = FerroRgb(r: 0x2B, g: 0x25, b: 0x10)
        $0.dangerSoft = FerroRgb(r: 0x2E, g: 0x0F, b: 0x1B)
        $0.reason = FerroRgb(r: 0xA7, g: 0x8B, b: 0xFA)
    }

    /// Cool Blue-Slate Light (`cobalt-light`, `ferro-theme@v0.7.0`).
    public static let cobaltLight = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 0xF3, g: 0xF8, b: 0xFF),
        bgSurface: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        bgElevated: FerroRgb(r: 0xE6, g: 0xEF, b: 0xFC),
        borderSubtle: FerroRgb(r: 0xC9, g: 0xD8, b: 0xEF),
        borderStrong: FerroRgb(r: 0x6E, g: 0x80, b: 0xA3),
        textPrimary: FerroRgb(r: 0x08, g: 0x0F, b: 0x20),
        textSecondary: FerroRgb(r: 0x33, g: 0x43, b: 0x5F),
        textMuted: FerroRgb(r: 0x4F, g: 0x61, b: 0x85),
        accent: FerroRgb(r: 0x16, g: 0x47, b: 0xAC),
        accentFg: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        success: FerroRgb(r: 0x00, g: 0x6E, b: 0x5E),
        warning: FerroRgb(r: 0x7F, g: 0x5E, b: 0x00),
        danger: FerroRgb(r: 0xB4, g: 0x23, b: 0x4A),
        radiusSm: 4.0,
        isDark: false
    ).withDetails {
        $0.bgRail = FerroRgb(r: 0xEA, g: 0xF2, b: 0xFE)
        $0.borderRow = FerroRgb(r: 0xDC, g: 0xE7, b: 0xF7)
        $0.accentSoft = FerroRgb(r: 0xE0, g: 0xEA, b: 0xFF)
        $0.successSoft = FerroRgb(r: 0xDC, g: 0xF4, b: 0xF0)
        $0.warningSoft = FerroRgb(r: 0xFF, g: 0xF3, b: 0xC7)
        $0.dangerSoft = FerroRgb(r: 0xFC, g: 0xE4, b: 0xEA)
        $0.reason = FerroRgb(r: 0x7C, g: 0x3A, b: 0xED)
    }

    /// WCAG 2.1 AAA (`>= 7.0:1`) High Contrast (`high-contrast`, `ferro-theme@v0.7.0`).
    public static let highContrast = FerroThemeTokens(
        bgCanvas: FerroRgb(r: 0x00, g: 0x00, b: 0x00),
        bgSurface: FerroRgb(r: 0x0A, g: 0x0A, b: 0x0A),
        bgElevated: FerroRgb(r: 0x16, g: 0x16, b: 0x16),
        borderSubtle: FerroRgb(r: 0x76, g: 0x76, b: 0x76),
        borderStrong: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        textPrimary: FerroRgb(r: 0xFF, g: 0xFF, b: 0xFF),
        textSecondary: FerroRgb(r: 0xE5, g: 0xE5, b: 0xE5),
        textMuted: FerroRgb(r: 0xCC, g: 0xCC, b: 0xCC),
        accent: FerroRgb(r: 0xFF, g: 0xD4, b: 0x00),
        accentFg: FerroRgb(r: 0x00, g: 0x00, b: 0x00),
        success: FerroRgb(r: 0x4A, g: 0xDE, b: 0x80),
        warning: FerroRgb(r: 0xFD, g: 0xE0, b: 0x47),
        danger: FerroRgb(r: 0xFF, g: 0x8A, b: 0x8A),
        radiusSm: 2.0,
        isDark: true
    ).withDetails {
        $0.bgRail = FerroRgb(r: 0x05, g: 0x05, b: 0x05)
        $0.borderRow = FerroRgb(r: 0x4A, g: 0x4A, b: 0x4A)
        $0.accentSoft = FerroRgb(r: 0x2E, g: 0x26, b: 0x00)
        $0.successSoft = FerroRgb(r: 0x05, g: 0x2E, b: 0x16)
        $0.warningSoft = FerroRgb(r: 0x2E, g: 0x25, b: 0x00)
        $0.dangerSoft = FerroRgb(r: 0x33, g: 0x0A, b: 0x0A)
        $0.reason = FerroRgb(r: 0xC4, g: 0xB5, b: 0xFD)
    }

    /// Canonical default dark theme (`ferro`, `ferro-theme@v0.7.0`).
    public static let dark: FerroThemeTokens = .ferro

    /// Canonical default light theme (`ferro-light`, `ferro-theme@v0.7.0`).
    public static let light: FerroThemeTokens = .ferroLight

    /// Official preset IDs in `ferro-theme@v0.7.0` `list_official_theme_ids()` order.
    public static let officialPresetIDs: [String] = FerroThemePreset.allCases.map(\.rawValue)

    /// Returns exact preset tokens for an official `ferro-theme@v0.7.0` ID, or `nil` if unknown.
    public static func preset(id: String) -> FerroThemeTokens? {
        FerroThemePreset(rawValue: id)?.tokens
    }

    /// Resolves an official theme ID, defaulting to `.ferro` (matching `resolve_theme_by_id`).
    public static func resolve(id: String) -> FerroThemeTokens {
        preset(id: id) ?? .ferro
    }
}
