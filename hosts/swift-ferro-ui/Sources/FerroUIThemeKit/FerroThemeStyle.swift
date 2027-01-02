import Foundation

/// What became of the optional style file next to an installed theme, and the values to draw with.
///
/// The values are complete whatever the status is: the engine derives the ones that no file sets.
/// Ask `sets(_:)` before you replace a look of your own, so an app without a style file keeps it.
public struct FerroThemeStyle: Decodable, Equatable, Sendable {
    public enum Status: String, Codable, Equatable, Sendable {
        /// There is no style file.
        case none
        case applied
        /// The file belongs to another theme.
        case mismatch
        /// The file cannot be read, or it breaks a rule of the format.
        case invalid
        /// A text color cannot be read on its background.
        case contrastFailed = "contrast-failed"
    }

    /// CSS shadows, from the smallest to the largest, made from the shadow color and strength.
    public struct Shadows: Decodable, Equatable, Sendable {
        public let extraSmall: String
        public let small: String
        public let medium: String
        public let large: String

        private enum CodingKeys: String, CodingKey {
            case extraSmall = "shadow_xs"
            case small = "shadow_sm"
            case medium = "shadow_md"
            case large = "shadow_lg"
        }
    }

    public let status: Status
    /// Why the file was ignored, in words for a log or a settings page. Empty if it was not.
    public let reason: String
    /// The variant that applies: dark, light or high contrast.
    public let mode: FerroThemePreferences.Mode
    public let tokens: FerroThemeStyleTokens
    public let shadows: Shadows
    /// The values that come from the style file, not from the engine. Empty unless it was applied.
    public let chosen: Set<FerroThemeStyleTokens.Key>

    /// Whether the style file chose this value.
    public func sets(_ key: FerroThemeStyleTokens.Key) -> Bool { chosen.contains(key) }

    private init(
        status: Status, reason: String, mode: FerroThemePreferences.Mode, tokens: FerroThemeStyleTokens,
        shadows: Shadows, chosen: Set<FerroThemeStyleTokens.Key>
    ) {
        self.status = status
        self.reason = reason
        self.mode = mode
        self.tokens = tokens
        self.shadows = shadows
        self.chosen = chosen
    }

    /// The same values, reported as the result of a file that was refused before the engine saw it.
    func refused(_ reason: String) -> FerroThemeStyle {
        .init(status: .invalid, reason: reason, mode: mode, tokens: tokens, shadows: shadows, chosen: [])
    }

    func choosing(_ keys: Set<FerroThemeStyleTokens.Key>) -> FerroThemeStyle {
        .init(status: status, reason: reason, mode: mode, tokens: tokens, shadows: shadows, chosen: keys)
    }

    private enum CodingKeys: String, CodingKey {
        case contractID = "contract_id"
        case status, reason, mode, tokens, shadows
        case chosen = "authored"
    }

    /// Reads the engine's `@ferro/theme-style-snapshot@1` JSON, and the `theme_style` member that
    /// Ferro UI adds to its SwiftUI interface JSON.
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        guard try values.decode(String.self, forKey: .contractID) == "@ferro/theme-style-snapshot@1" else {
            throw FerroThemeError.invalidSnapshot
        }
        let names = try values.decodeIfPresent([String].self, forKey: .chosen) ?? []
        self.init(
            status: try values.decode(Status.self, forKey: .status),
            reason: try values.decode(String.self, forKey: .reason),
            mode: try values.decode(FerroThemePreferences.Mode.self, forKey: .mode),
            tokens: try values.decode(FerroThemeStyleTokens.self, forKey: .tokens),
            shadows: try values.decode(Shadows.self, forKey: .shadows),
            chosen: Set(names.compactMap(FerroThemeStyleTokens.Key.init(rawValue:)))
        )
    }
}

/// The resolved values of a theme style. Colors are hex strings, and names give the unit of a number.
public struct FerroThemeStyleTokens: Decodable, Equatable, Sendable {
    public enum HeadingTracking: String, Codable, Equatable, Sendable { case tight, normal, wide }
    public enum IconCaps: String, Codable, Equatable, Sendable { case round, square }

    public typealias Key = CodingKeys

    public let shadowColor: String
    public let shadowStrength: Int
    public let overlayBg: String
    public let overlayBorder: String
    public let scrimColor: String
    public let scrimOpacityPercent: Int
    public let radiusMd: Int
    public let radiusLg: Int
    public let radiusXl: Int
    public let borderWidthPx: Int
    public let focusRingWidthPx: Int
    public let focusRingOffsetPx: Int
    public let bodySizePx: Int
    public let captionSizePx: Int
    public let codeSizePx: Int
    public let headingSizePx: Int
    public let headingWeight: Int
    public let labelWeight: Int
    public let bodyLineHeightPercent: Int
    public let headingLineHeightPercent: Int
    public let headingTracking: HeadingTracking
    public let iconStrokePercent: Int
    public let iconCaps: IconCaps
    public let disabledOpacityPercent: Int
    public let pressScalePercent: Int
    /// A CSS timing function, such as `cubic-bezier(0.2, 0, 0, 1)`.
    public let motionEasing: String
    public let hoverBg: String
    public let pressedBg: String
    public let selectedBg: String
    public let selectedFg: String
    public let link: String
    public let linkVisited: String
    public let chartSequential1: String
    public let chartSequential2: String
    public let chartSequential3: String
    public let chartSequential4: String
    public let chartSequential5: String
    public let chartDiverging1: String
    public let chartDiverging2: String
    public let chartDiverging3: String
    public let chartDiverging4: String
    public let chartDiverging5: String
    public let codeKeyword: String
    public let codeString: String
    public let codeComment: String
    public let codeType: String
    public let codeFunction: String
    public let codeNumber: String
    public let diffAdded: String
    public let diffAddedBg: String
    public let diffRemoved: String
    public let diffRemovedBg: String
    public let terminalAnsiBlack: String
    public let terminalAnsiWhite: String
    public let terminalAnsiBrightBlack: String
    public let terminalAnsiBrightRed: String
    public let terminalAnsiBrightGreen: String
    public let terminalAnsiBrightYellow: String
    public let terminalAnsiBrightBlue: String
    public let terminalAnsiBrightMagenta: String
    public let terminalAnsiBrightCyan: String
    public let terminalAnsiBrightWhite: String

    /// The name of each value in a style file.
    public enum CodingKeys: String, CodingKey, CaseIterable, Equatable, Hashable, Sendable {
        case shadowColor = "shadow_color"
        case shadowStrength = "shadow_strength"
        case overlayBg = "overlay_bg"
        case overlayBorder = "overlay_border"
        case scrimColor = "scrim_color"
        case scrimOpacityPercent = "scrim_opacity_percent"
        case radiusMd = "radius_md"
        case radiusLg = "radius_lg"
        case radiusXl = "radius_xl"
        case borderWidthPx = "border_width_px"
        case focusRingWidthPx = "focus_ring_width_px"
        case focusRingOffsetPx = "focus_ring_offset_px"
        case bodySizePx = "body_size_px"
        case captionSizePx = "caption_size_px"
        case codeSizePx = "code_size_px"
        case headingSizePx = "heading_size_px"
        case headingWeight = "heading_weight"
        case labelWeight = "label_weight"
        case bodyLineHeightPercent = "body_line_height_percent"
        case headingLineHeightPercent = "heading_line_height_percent"
        case headingTracking = "heading_tracking"
        case iconStrokePercent = "icon_stroke_percent"
        case iconCaps = "icon_caps"
        case disabledOpacityPercent = "disabled_opacity_percent"
        case pressScalePercent = "press_scale_percent"
        case motionEasing = "motion_easing"
        case hoverBg = "hover_bg"
        case pressedBg = "pressed_bg"
        case selectedBg = "selected_bg"
        case selectedFg = "selected_fg"
        case link
        case linkVisited = "link_visited"
        case chartSequential1 = "chart_sequential_1"
        case chartSequential2 = "chart_sequential_2"
        case chartSequential3 = "chart_sequential_3"
        case chartSequential4 = "chart_sequential_4"
        case chartSequential5 = "chart_sequential_5"
        case chartDiverging1 = "chart_diverging_1"
        case chartDiverging2 = "chart_diverging_2"
        case chartDiverging3 = "chart_diverging_3"
        case chartDiverging4 = "chart_diverging_4"
        case chartDiverging5 = "chart_diverging_5"
        case codeKeyword = "code_keyword"
        case codeString = "code_string"
        case codeComment = "code_comment"
        case codeType = "code_type"
        case codeFunction = "code_function"
        case codeNumber = "code_number"
        case diffAdded = "diff_added"
        case diffAddedBg = "diff_added_bg"
        case diffRemoved = "diff_removed"
        case diffRemovedBg = "diff_removed_bg"
        case terminalAnsiBlack = "terminal_ansi_black"
        case terminalAnsiWhite = "terminal_ansi_white"
        case terminalAnsiBrightBlack = "terminal_ansi_bright_black"
        case terminalAnsiBrightRed = "terminal_ansi_bright_red"
        case terminalAnsiBrightGreen = "terminal_ansi_bright_green"
        case terminalAnsiBrightYellow = "terminal_ansi_bright_yellow"
        case terminalAnsiBrightBlue = "terminal_ansi_bright_blue"
        case terminalAnsiBrightMagenta = "terminal_ansi_bright_magenta"
        case terminalAnsiBrightCyan = "terminal_ansi_bright_cyan"
        case terminalAnsiBrightWhite = "terminal_ansi_bright_white"
    }
}
