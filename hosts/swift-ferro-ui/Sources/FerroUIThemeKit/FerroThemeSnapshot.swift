import Foundation

public struct FerroThemeSnapshot: Decodable, Equatable, Sendable {
    public let schemaVersion: Int
    public let contractID: String
    public let id: String
    public let name: String
    public let mode: FerroThemePreferences.Mode
    public let density: FerroThemePreferences.Density
    public let reducedMotion: Bool
    public let revision: UInt64
    public let contentRevision: UInt64
    public let tokens: FerroResolvedTokens
    /// `accent_text` as the engine sent it. Engines before ferro-theme v0.6 send none.
    package let engineAccentText: String?
    /// The optional style of an installed theme, and why it was ignored if it was. `FerroThemeReader`
    /// always supplies it. It is `nil` in decoded JSON and from a `resolve` call without `style:`.
    public private(set) var style: FerroThemeStyle? = nil

    /// Hex color for words and links in the accent color; the primary text color if the engine sent none.
    public var accentText: String { engineAccentText ?? tokens.textPrimary }

    /// This snapshot with another style, such as the one from `theme_style` in the SwiftUI interface JSON.
    public func withStyle(_ style: FerroThemeStyle?) -> FerroThemeSnapshot {
        var copy = self
        copy.style = style
        return copy
    }

    private enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case contractID = "contract_id"
        case id, name, mode, density, revision, tokens
        case reducedMotion = "reduced_motion"
        case contentRevision = "content_revision"
        case engineAccentText = "accent_text"
    }
}

/// Required resolved fields from @ferro/theme@2. Colors are hex strings from the engine.
public struct FerroResolvedTokens: Decodable, Equatable, Sendable {
    public let bgCanvas: String
    public let bgRail: String
    public let bgSurface: String
    public let bgElevated: String
    public let borderRow: String
    public let borderSubtle: String
    public let borderStrong: String
    public let textPrimary: String
    public let textSecondary: String
    public let textMuted: String
    public let accent: String
    public let accentFg: String
    public let accentSoft: String
    public let success: String
    public let successSoft: String
    public let danger: String
    public let dangerSoft: String
    public let info: String
    public let infoSoft: String
    public let warning: String
    public let warningSoft: String
    public let reason: String
    public let reasonSoft: String
    public let signal: String
    public let signalNode: String
    public let signalSoft: String
    public let focusRing: String
    public let chartSeries1: String
    public let chartSeries2: String
    public let chartSeries3: String
    public let chartSeries4: String
    public let chartSeries5: String
    public let chartSeries6: String
    public let chartSeries7: String
    public let chartSeries8: String
    public let chartGrid: String
    public let chartAxis: String
    public let chartTick: String
    public let chartTooltipBg: String
    public let chartTooltipFg: String
    public let chartTooltipBorder: String
    public let terminalBg: String
    public let terminalFg: String
    public let terminalCursor: String
    public let terminalSelectionBg: String
    public let terminalAnsiRed: String
    public let terminalAnsiGreen: String
    public let terminalAnsiYellow: String
    public let terminalAnsiBlue: String
    public let terminalAnsiMagenta: String
    public let terminalAnsiCyan: String
    public let terminalAnsiMuted: String
    public let radiusSm: Int
    public let spaceXs: Int
    public let spaceSm: Int
    public let spaceMd: Int
    public let spaceLg: Int
    public let spaceXl: Int
    public let durFastMs: Int
    public let durMedMs: Int
    public let durSlowMs: Int
    public let atomButtonRadiusPx: Int
    public let atomInputRadiusPx: Int
    public let atomBadgeRadiusPx: Int
    public let fontSans: String
    public let fontDisplay: String
    public let fontMono: String

    private enum CodingKeys: String, CodingKey {
        case bgCanvas = "bg_canvas"
        case bgRail = "bg_rail"
        case bgSurface = "bg_surface"
        case bgElevated = "bg_elevated"
        case borderRow = "border_row"
        case borderSubtle = "border_subtle"
        case borderStrong = "border_strong"
        case textPrimary = "text_primary"
        case textSecondary = "text_secondary"
        case textMuted = "text_muted"
        case accent
        case accentFg = "accent_fg"
        case accentSoft = "accent_soft"
        case success
        case successSoft = "success_soft"
        case danger
        case dangerSoft = "danger_soft"
        case info
        case infoSoft = "info_soft"
        case warning
        case warningSoft = "warning_soft"
        case reason
        case reasonSoft = "reason_soft"
        case signal
        case signalNode = "signal_node"
        case signalSoft = "signal_soft"
        case focusRing = "focus_ring"
        case chartSeries1 = "chart_series_1"
        case chartSeries2 = "chart_series_2"
        case chartSeries3 = "chart_series_3"
        case chartSeries4 = "chart_series_4"
        case chartSeries5 = "chart_series_5"
        case chartSeries6 = "chart_series_6"
        case chartSeries7 = "chart_series_7"
        case chartSeries8 = "chart_series_8"
        case chartGrid = "chart_grid"
        case chartAxis = "chart_axis"
        case chartTick = "chart_tick"
        case chartTooltipBg = "chart_tooltip_bg"
        case chartTooltipFg = "chart_tooltip_fg"
        case chartTooltipBorder = "chart_tooltip_border"
        case terminalBg = "terminal_bg"
        case terminalFg = "terminal_fg"
        case terminalCursor = "terminal_cursor"
        case terminalSelectionBg = "terminal_selection_bg"
        case terminalAnsiRed = "terminal_ansi_red"
        case terminalAnsiGreen = "terminal_ansi_green"
        case terminalAnsiYellow = "terminal_ansi_yellow"
        case terminalAnsiBlue = "terminal_ansi_blue"
        case terminalAnsiMagenta = "terminal_ansi_magenta"
        case terminalAnsiCyan = "terminal_ansi_cyan"
        case terminalAnsiMuted = "terminal_ansi_muted"
        case radiusSm = "radius_sm"
        case spaceXs = "space_xs"
        case spaceSm = "space_sm"
        case spaceMd = "space_md"
        case spaceLg = "space_lg"
        case spaceXl = "space_xl"
        case durFastMs = "dur_fast_ms"
        case durMedMs = "dur_med_ms"
        case durSlowMs = "dur_slow_ms"
        case atomButtonRadiusPx = "atom_button_radius_px"
        case atomInputRadiusPx = "atom_input_radius_px"
        case atomBadgeRadiusPx = "atom_badge_radius_px"
        case fontSans = "font_sans"
        case fontDisplay = "font_display"
        case fontMono = "font_mono"
    }
}
