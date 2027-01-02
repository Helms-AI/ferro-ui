import FerroUIThemeKit
import Foundation

/// The values that the style file of a theme chose and that the Ferro controls draw with.
/// A control keeps its own look for each value that is `nil`.
public struct FerroThemeStyleValues: Equatable, Codable, Sendable {
    public var shadowColor: FerroRgb?
    /// From 0 to 1, as are the other opacities.
    public var shadowOpacity: Double?
    public var overlayBg: FerroRgb?
    public var overlayBorder: FerroRgb?
    /// Corners of cards, panels and lists that open above the content.
    public var radiusMd: Double?
    public var borderWidth: Double?
    public var bodySize: Double?
    public var captionSize: Double?
    public var codeSize: Double?
    public var headingSize: Double?
    /// Font weights as in CSS, from 100 to 900.
    public var headingWeight: Int?
    public var labelWeight: Int?
    /// Line heights as a multiple of the font size.
    public var bodyLineHeight: Double?
    public var headingLineHeight: Double?
    /// Space between the letters of a heading, as a multiple of the font size.
    public var headingTracking: Double?
    /// Line width of icons. The usual width is 1.5.
    public var iconStroke: Double?
    public var disabledOpacity: Double?
    /// Size of a control while it is pressed, as a multiple of its usual size.
    public var pressScale: Double?
    public var easing: FerroMotionCurve?
    public var hoverBg: FerroRgb?
    public var pressedBg: FerroRgb?
    public var selectedBg: FerroRgb?
    public var selectedFg: FerroRgb?
    public var link: FerroRgb?
    public var codeKeyword: FerroRgb?
    public var codeString: FerroRgb?
    public var codeComment: FerroRgb?
    public var codeType: FerroRgb?
    public var codeFunction: FerroRgb?
    public var codeNumber: FerroRgb?

    public init(_ change: (inout FerroThemeStyleValues) -> Void = { _ in }) {
        change(&self)
    }

    /// The color for a part of a line of code.
    public func code(_ role: FerroCodeRole) -> FerroRgb? {
        switch role {
        case .keyword: codeKeyword
        case .string: codeString
        case .comment: codeComment
        case .type: codeType
        case .function: codeFunction
        case .number: codeNumber
        }
    }

    /// Whether the style colors any part of a line of code.
    public var colorsCode: Bool { FerroCodeRole.allCases.contains { code($0) != nil } }

    /// `nil` unless the style was applied and chose at least one of these values.
    init?(_ style: FerroThemeStyle?) {
        guard let style, style.status == .applied else { return nil }
        let tokens = style.tokens
        func color(_ key: FerroThemeStyleTokens.Key, _ value: String) -> FerroRgb? {
            style.sets(key) ? FerroRgb(hex: value) : nil
        }
        func number(_ key: FerroThemeStyleTokens.Key, _ value: Int, per unit: Double = 1) -> Double? {
            style.sets(key) ? Double(value) / unit : nil
        }
        shadowColor = color(.shadowColor, tokens.shadowColor)
        shadowOpacity = number(.shadowStrength, tokens.shadowStrength, per: 100)
        overlayBg = color(.overlayBg, tokens.overlayBg)
        overlayBorder = color(.overlayBorder, tokens.overlayBorder)
        radiusMd = number(.radiusMd, tokens.radiusMd)
        borderWidth = number(.borderWidthPx, tokens.borderWidthPx)
        bodySize = number(.bodySizePx, tokens.bodySizePx)
        captionSize = number(.captionSizePx, tokens.captionSizePx)
        codeSize = number(.codeSizePx, tokens.codeSizePx)
        headingSize = number(.headingSizePx, tokens.headingSizePx)
        headingWeight = style.sets(.headingWeight) ? tokens.headingWeight : nil
        labelWeight = style.sets(.labelWeight) ? tokens.labelWeight : nil
        bodyLineHeight = number(.bodyLineHeightPercent, tokens.bodyLineHeightPercent, per: 100)
        headingLineHeight = number(.headingLineHeightPercent, tokens.headingLineHeightPercent, per: 100)
        if style.sets(.headingTracking) {
            // The same steps as the engine's CSS.
            headingTracking = switch tokens.headingTracking {
            case .tight: -0.02
            case .normal: 0
            case .wide: 0.04
            }
        }
        iconStroke = number(.iconStrokePercent, tokens.iconStrokePercent, per: 100)
        disabledOpacity = number(.disabledOpacityPercent, tokens.disabledOpacityPercent, per: 100)
        pressScale = number(.pressScalePercent, tokens.pressScalePercent, per: 100)
        easing = style.sets(.motionEasing) ? FerroMotionCurve(css: tokens.motionEasing) : nil
        hoverBg = color(.hoverBg, tokens.hoverBg)
        pressedBg = color(.pressedBg, tokens.pressedBg)
        selectedBg = color(.selectedBg, tokens.selectedBg)
        selectedFg = color(.selectedFg, tokens.selectedFg)
        link = color(.link, tokens.link)
        codeKeyword = color(.codeKeyword, tokens.codeKeyword)
        codeString = color(.codeString, tokens.codeString)
        codeComment = color(.codeComment, tokens.codeComment)
        codeType = color(.codeType, tokens.codeType)
        codeFunction = color(.codeFunction, tokens.codeFunction)
        codeNumber = color(.codeNumber, tokens.codeNumber)
        if self == FerroThemeStyleValues() { return nil }
    }
}

/// How an animation speeds up and slows down: the two control points of a CSS `cubic-bezier`.
public struct FerroMotionCurve: Equatable, Codable, Sendable {
    public let x1: Double
    public let y1: Double
    public let x2: Double
    public let y2: Double

    public init(x1: Double, y1: Double, x2: Double, y2: Double) {
        self.x1 = x1
        self.y1 = y1
        self.x2 = x2
        self.y2 = y2
    }

    /// Reads a CSS timing function. `nil` for steps and for text that is not a timing function.
    public init?(css: String) {
        let text = css.trimmingCharacters(in: .whitespaces).lowercased()
        switch text {
        case "linear": self.init(x1: 0, y1: 0, x2: 1, y2: 1)
        case "ease": self.init(x1: 0.25, y1: 0.1, x2: 0.25, y2: 1)
        case "ease-in": self.init(x1: 0.42, y1: 0, x2: 1, y2: 1)
        case "ease-out": self.init(x1: 0, y1: 0, x2: 0.58, y2: 1)
        case "ease-in-out": self.init(x1: 0.42, y1: 0, x2: 0.58, y2: 1)
        default:
            guard text.hasPrefix("cubic-bezier("), text.hasSuffix(")") else { return nil }
            let parts = text.dropFirst(13).dropLast().split(separator: ",", omittingEmptySubsequences: false)
            let values = parts.compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
            guard parts.count == 4, values.count == 4, values.allSatisfy(\.isFinite),
                  (0...1).contains(values[0]), (0...1).contains(values[2]) else { return nil }
            self.init(x1: values[0], y1: values[1], x2: values[2], y2: values[3])
        }
    }
}
