import FerroUIKit
import SwiftUI
import Testing
@testable import FerroUIAssistant

@Suite("Theme style accessors")
struct FerroThemeStyleAccessorTests {
    private func styled(_ change: @escaping (inout FerroThemeStyleValues) -> Void) -> FerroThemeTokens {
        FerroThemeTokens.ferro.withDetails { $0.style = FerroThemeStyleValues(change) }
    }

    @Test("Without a style, every value is the one the controls used before")
    func withoutStyle() {
        for preset in FerroThemePreset.allCases {
            let tokens = preset.tokens
            #expect(tokens.cardCornerRadius == tokens.cornerRadius)
            #expect(tokens.outlineWidth == 1)
            #expect(tokens.overlayBgColor == tokens.bgElevatedColor)
            #expect(tokens.overlayAccentTextColor == tokens.accentTextColor)
            #expect(tokens.overlayBorderColor == tokens.borderStrongColor)
            #expect(tokens.overlayShadowColor == Color.black.opacity(tokens.isDark ? 0.36 : 0.14))
            #expect(tokens.hoverColor == tokens.bgElevatedColor)
            #expect(tokens.selectedBgColor == tokens.accentSoftColor)
            #expect(tokens.selectedFgColor == tokens.accentColor)
            #expect(tokens.linkColor == tokens.accentTextColor)
            #expect(tokens.disabledOpacity(0.6) == 0.6)
            #expect(tokens.bodySize == 13)
            #expect(tokens.codeSize(12) == 12)
            #expect([1, 2, 3, 4].map(tokens.headingSize(level:)) == [19, 16, 14, 13])
            #expect(tokens.headingWeight == .semibold)
            #expect(tokens.headingTracking(size: 19) == nil)
            #expect(tokens.bodyLineSpacing(size: 13) == nil)
            #expect(tokens.labelFont(size: 12, weight: .medium) == tokens.textFont(size: 12, weight: .medium))
            #expect(tokens.captionFont(size: 11) == tokens.textFont(size: 11))
            #expect(tokens.titleFont(size: 12) == tokens.displayFont(size: 12))
            #expect(tokens.iconFont(size: 10, weight: .medium) == .system(size: 10, weight: .medium))
            #expect(tokens.highlighted("let x = 1", language: "swift") == nil)
            #expect(tokens.animation(duration: 0.2) == .easeInOut(duration: 0.2))
            #expect(tokens.pressScale(reduceMotion: false) == 1)
        }
    }

    @Test("A style replaces the values it sets")
    func withStyle() {
        let tokens = styled {
            $0.radiusMd = 20
            $0.borderWidth = 2
            $0.overlayBg = FerroRgb(r: 1, g: 2, b: 3)
            $0.shadowColor = FerroRgb(r: 74, g: 26, b: 5)
            $0.headingSize = 24
            $0.headingWeight = 800
            $0.headingTracking = -0.02
            $0.bodySize = 15
            $0.bodyLineHeight = 1.6
            $0.captionSize = 12
            $0.labelWeight = 700
            $0.iconStroke = 2
            $0.disabledOpacity = 0.4
            $0.easing = FerroMotionCurve(x1: 0.2, y1: 0, x2: 0, y2: 1)
        }
        #expect(tokens.cardCornerRadius == 20)
        #expect(tokens.outlineWidth == 4)
        #expect(tokens.overlayBgColor == Color(ferro: FerroRgb(r: 1, g: 2, b: 3)))
        // The strength stays as it was, because the style sets the color only.
        #expect(tokens.overlayShadowColor == Color(ferro: FerroRgb(r: 74, g: 26, b: 5)).opacity(0.36))
        #expect([1, 2, 3, 4].map(tokens.headingSize(level:)) == [24, 20.4, 18, 15])
        #expect(tokens.titleFont(size: 12) == tokens.displayFont(size: 12, weight: .heavy))
        #expect(tokens.headingTracking(size: 20) == -0.4)
        #expect(abs((tokens.bodyLineSpacing(size: 15) ?? 0) - 6) < 0.001)
        #expect(tokens.captionFont(size: 11) == tokens.textFont(size: 12))
        #expect(tokens.labelFont(size: 12, weight: .medium) == tokens.textFont(size: 12, weight: .bold))
        #expect(tokens.iconFont(size: 10) == .system(size: 10, weight: .bold))
        #expect(tokens.disabledOpacity(0.6) == 0.4)
        #expect(tokens.animation(duration: 0.2) == .timingCurve(0.2, 0, 0, 1, duration: 0.2))
    }

    @Test("Reduce Motion stops the press effect and the animations")
    func reduceMotion() {
        let tokens = styled { ($0.pressScale, $0.easing) = (0.9, FerroMotionCurve(css: "ease-out")) }
        #expect(tokens.pressScale(reduceMotion: false) == 0.9)
        #expect(tokens.pressScale(reduceMotion: true) == 1)
        #expect(tokens.disclosureDuration(reduceMotion: true) == 0)
    }

    @Test("Code takes the colors of the style and keeps its text")
    func code() throws {
        let tokens = styled { $0.codeKeyword = FerroRgb(r: 200, g: 0, b: 0) }
        let text = try #require(tokens.highlighted("let x = 1", language: "swift"))
        #expect(String(text.characters) == "let x = 1")
        #expect(text.runs.first?.foregroundColor == Color(ferro: FerroRgb(r: 200, g: 0, b: 0)))
        #expect(tokens.highlighted(String(repeating: "x", count: 20_001), language: "swift") == nil)
    }

    @Test("The prompt and the search field keep their gray outline")
    func fieldFocus() {
        #expect(styled { $0.borderWidth = 3 }.fieldFocusColor == FerroThemeTokens.ferro.textMutedColor)
    }
}
