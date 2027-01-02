import FerroUIThemeKit
import Foundation
import Testing
@testable import FerroUIKit

@Suite("Theme style values")
struct FerroThemeStyleValuesTests {
    private func snapshot(style: String?, system: FerroThemeSystem = .init(isDark: true)) throws -> FerroThemeSnapshot {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let themes = tests.appending(path: "../../../../examples/themes")
        return try FerroThemeResolver.shared.resolve(
            preferences: .init(theme: "ada.sunset"),
            source: Data(contentsOf: themes.appending(path: "sunset.ferro-theme.json")),
            style: style.map { $0 == "sunset" ? try Data(contentsOf: themes.appending(path: "sunset.ferro-style.json")) : Data($0.utf8) },
            system: system
        )
    }

    private func file(_ tokens: String) -> String {
        #"{"schema_version":1,"contract_id":"@ferro/theme-style@1","id":"sunset","version":"1.0.0","variants":[{"mode":"dark","tokens":{\#(tokens)}}]}"#
    }

    @Test("Tokens without a style file carry no style values, for the sample and every built-in theme")
    func withoutStyle() throws {
        let plain = try FerroThemeTokens(snapshot: snapshot(style: nil))
        #expect(plain.details.style == nil)
        #expect(try FerroThemeTokens(snapshot: snapshot(style: "{")) == plain)
        for preset in FerroThemePreset.allCases {
            let built = try FerroThemeResolver.shared.resolve(
                preferences: .init(theme: preset.rawValue), source: nil, style: nil, system: .init(isDark: true)
            )
            #expect(try FerroThemeTokens(snapshot: built).details.style == nil)
            #expect(preset.tokens.details.style == nil)
        }
    }

    @Test("Only the values that the file sets arrive")
    func chosenValues() throws {
        let style = try #require(
            FerroThemeTokens(snapshot: snapshot(style: file(##""hover_bg":"#33231a","radius_md":14"##))).details.style
        )
        #expect(style == FerroThemeStyleValues { ($0.hoverBg, $0.radiusMd) = (FerroRgb(hex: "#33231a"), 14) })
    }

    @Test("The strong sample fills every value")
    func fullStyle() throws {
        let tokens = try FerroThemeTokens(snapshot: snapshot(style: "sunset"))
        let style = try #require(tokens.details.style)
        for child in Mirror(reflecting: style).children {
            #expect(Mirror(reflecting: child.value).children.count == 1, "\(child.label ?? "") is empty")
        }
        #expect(style.overlayBg == FerroRgb(hex: "#2b1a12"))
        #expect(style.shadowOpacity == 0.7)
        #expect(style.bodyLineHeight == 1.65)
        #expect(style.headingTracking == -0.02)
        #expect(style.easing == FerroMotionCurve(x1: 0.34, y1: 1.3, x2: 0.64, y2: 1))
        #expect(style.pressScale == 0.96)
        // The gray outline of the prompt is a fixed choice, also when a style sets focus values.
        #expect(tokens.fieldFocus == tokens.textMuted)
    }

    @Test("Reduced motion stops the press effect, whatever the file says")
    func reducedMotion() throws {
        let tokens = try FerroThemeTokens(snapshot: snapshot(style: "sunset", system: .init(isDark: true, reducedMotion: true)))
        #expect(tokens.details.style?.pressScale == 1)
        #expect(tokens.details.mediumDuration == 0)
    }

    @Test("Saved tokens keep working in both directions")
    func codable() throws {
        let plain = try JSONEncoder().encode(FerroThemeTokens.ferro)
        #expect(!String(decoding: plain, as: UTF8.self).contains("\"style\""))
        #expect(try JSONDecoder().decode(FerroThemeTokens.self, from: plain) == .ferro)
        let styled = try FerroThemeTokens(snapshot: snapshot(style: "sunset"))
        #expect(try JSONDecoder().decode(FerroThemeTokens.self, from: JSONEncoder().encode(styled)) == styled)
    }

    @Test("Timing functions")
    func easing() {
        #expect(FerroMotionCurve(css: "cubic-bezier(0.2, 0, 0, 1)") == FerroMotionCurve(x1: 0.2, y1: 0, x2: 0, y2: 1))
        #expect(FerroMotionCurve(css: "linear") == FerroMotionCurve(x1: 0, y1: 0, x2: 1, y2: 1))
        #expect(FerroMotionCurve(css: "ease-out") == FerroMotionCurve(x1: 0, y1: 0, x2: 0.58, y2: 1))
        for bad in ["", "steps(4)", "cubic-bezier(1,2,3)", "cubic-bezier(2,0,0,1)", "cubic-bezier(a,0,0,1)"] {
            #expect(FerroMotionCurve(css: bad) == nil)
        }
    }
}

@Suite("Code parts")
struct FerroCodeTokenizerTests {
    private func parts(_ code: String, _ language: String) -> [String] {
        FerroCodeTokenizer.parts(of: code, language: language).compactMap { part in
            part.role.map { "\($0.rawValue):\(part.text)" }
        }
    }

    @Test("Parts of a line get their role, and the text stays whole")
    func roles() {
        let code = "// Count\npub fn total(names: Vec) { let n = 4.2; log(\"a \\\" b\") }"
        #expect(parts(code, "ferro") == [
            "comment:// Count", "keyword:pub", "keyword:fn", "function:total", "type:Vec",
            "keyword:let", "number:4.2", "function:log", "string:\"a \\\" b\"",
        ])
        #expect(FerroCodeTokenizer.parts(of: code, language: "ferro").map(\.text).joined() == code)
    }

    @Test("A comment ends with its line, and a lone quote is not a string")
    func edges() {
        #expect(parts("x = 1 # don't\ny = 'z'", "Python") == ["number:1", "comment:# don't", "string:'z'"])
        #expect(parts("it's 3", "swift") == ["number:3"])
        #expect(parts("let é = \"ü\"", "swift") == ["keyword:let", "string:\"ü\""])
    }

    @Test("An unknown language stays plain")
    func unknown() {
        #expect(parts("let x = 1", "log").isEmpty)
        #expect(FerroCodeTokenizer.parts(of: "let x = 1", language: "log").map(\.text) == ["let x = 1"])
    }
}
