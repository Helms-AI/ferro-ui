import FerroUIThemeKit
import Foundation
import Testing
@testable import FerroUIKit

@Suite("Theme details")
struct FerroThemeDetailsTests {

    /// Midnight with its accent text replaced, or left out.
    private func snapshot(accentText: String?) throws -> FerroThemeSnapshot {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let file = tests.appendingPathComponent("../../../../examples/themes/midnight.snapshot.json")
        var root = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        #expect(root["accent_text"] != nil)
        root["accent_text"] = accentText
        return try JSONDecoder().decode(FerroThemeSnapshot.self, from: JSONSerialization.data(withJSONObject: root))
    }

    /// Midnight, with some of its token values replaced.
    private func snapshot(_ changes: [String: Any] = [:], reducedMotion: Bool = false) throws -> FerroThemeSnapshot {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let file = tests.appendingPathComponent("../../../../examples/themes/midnight.snapshot.json")
        var root = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        var tokens = try #require(root["tokens"] as? [String: Any])
        for (key, value) in changes {
            #expect(tokens[key] != nil, "\(key) is not a token")
            tokens[key] = value
        }
        root["tokens"] = tokens
        root["reduced_motion"] = reducedMotion
        return try JSONDecoder().decode(FerroThemeSnapshot.self, from: JSONSerialization.data(withJSONObject: root))
    }

    @Test("A square theme sets every corner to zero")
    func squareTheme() throws {
        let tokens = try FerroThemeTokens(snapshot: snapshot([
            "radius_sm": 0, "atom_button_radius_px": 0, "atom_input_radius_px": 0, "atom_badge_radius_px": 0,
        ]))
        #expect(tokens.radiusSm == 0)
        #expect(tokens.details.buttonRadius == 0)
        #expect(tokens.details.inputRadius == 0)
        #expect(tokens.details.badgeRadius == 0)
    }

    @Test("A round theme with wide spacing keeps its corners and caps its spacing at twice the default")
    func roundWideTheme() throws {
        let details = try FerroThemeTokens(snapshot: snapshot([
            "radius_sm": 12, "atom_button_radius_px": 16, "atom_input_radius_px": 13, "atom_badge_radius_px": 11,
            "space_xs": 6, "space_sm": 16, "space_md": 128, "space_lg": 128,
        ])).details
        #expect(details.buttonRadius == 16)
        #expect(details.inputRadius == 13)
        #expect(details.badgeRadius == 11)
        #expect(details.space(.xs) == 6)
        #expect(details.space(.sm) == 16)
        #expect(details.space(.md) == 24)
        #expect(details.space(.lg) == 32)
    }

    @Test("Zero durations and reduced motion both stop animation")
    func motion() throws {
        let still = try FerroThemeTokens(snapshot: snapshot(["dur_fast_ms": 0, "dur_med_ms": 0, "dur_slow_ms": 0])).details
        #expect(still.fastDuration == 0)
        #expect(still.mediumDuration == 0)
        #expect(still.slowDuration == 0)
        let reduced = try FerroThemeTokens(
            snapshot: snapshot(["dur_fast_ms": 120, "dur_slow_ms": 400], reducedMotion: true)
        ).details
        #expect(reduced.fastDuration == 0)
        #expect(reduced.slowDuration == 0)
        let moving = try FerroThemeTokens(snapshot: snapshot(["dur_fast_ms": 90, "dur_med_ms": 250, "dur_slow_ms": 500])).details
        #expect(moving.fastDuration == 0.09)
        #expect(moving.mediumDuration == 0.25)
        #expect(moving.slowDuration == 0.5)
    }

    @Test("Each color comes from its own snapshot value")
    func colors() throws {
        let details = try FerroThemeTokens(snapshot: snapshot([
            "bg_rail": "#000001", "border_row": "#000002", "accent_soft": "#000003", "success_soft": "#000004",
            "warning_soft": "#000005", "danger_soft": "#000006", "reason": "#000007", "focus_ring": "#000008",
            "terminal_bg": "#000009", "terminal_fg": "#00000a", "terminal_cursor": "#00000b",
            "terminal_ansi_muted": "#00000c",
        ])).details
        let actual = [
            details.bgRail, details.borderRow, details.accentSoft, details.successSoft, details.warningSoft,
            details.dangerSoft, details.reason, details.focusRing, details.terminalBg, details.terminalFg,
            details.terminalCursor, details.terminalMuted,
        ]
        #expect(actual.map(\.b) == Array(1...12))
    }

    @Test("Tokens made without details keep the look they had before")
    func missingSnapshot() {
        let base = FerroThemeTokens.cobalt
        let tokens = FerroThemeTokens(
            bgCanvas: base.bgCanvas, bgSurface: base.bgSurface, bgElevated: base.bgElevated,
            borderSubtle: base.borderSubtle, borderStrong: base.borderStrong, textPrimary: base.textPrimary,
            textSecondary: base.textSecondary, textMuted: base.textMuted, accent: base.accent,
            accentFg: base.accentFg, success: base.success, warning: base.warning, danger: base.danger,
            radiusSm: 5, isDark: true
        )
        #expect(tokens.details.buttonRadius == 5)
        #expect(tokens.details.inputRadius == 5)
        #expect(tokens.details.badgeRadius == 5)
        #expect(tokens.details.borderRow == base.borderSubtle)
        #expect(tokens.details.terminalBg == base.bgCanvas)
        #expect(tokens.details.terminalFg == base.textPrimary)
        #expect(tokens.details.focusRing == base.accent)
        #expect(FerroThemeSpaceStep.allCases.map(tokens.details.space) == [4, 8, 12, 16])
    }

    @Test("Tokens saved by an earlier version still decode")
    func earlierJSON() throws {
        var saved = try #require(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(FerroThemeTokens.ferro)) as? [String: Any]
        )
        saved["details"] = nil
        let decoded = try JSONDecoder().decode(
            FerroThemeTokens.self, from: JSONSerialization.data(withJSONObject: saved)
        )
        #expect(decoded.accent == FerroThemeTokens.ferro.accent)
        #expect(decoded.details.buttonRadius == 4)
    }

    @Test("Text stays readable on every background the components changed to")
    func contrast() {
        for preset in FerroThemePreset.allCases {
            let tokens = preset.tokens
            let details = tokens.details
            let needed = preset == .highContrast ? 7.0 : 4.5
            let pairs: [(FerroRgb, FerroRgb)] = [
                (tokens.textPrimary, details.bgRail), (tokens.textMuted, details.bgRail),
                (tokens.textPrimary, details.successSoft), (tokens.textPrimary, details.warningSoft),
                (tokens.textPrimary, details.dangerSoft), (tokens.danger, details.dangerSoft),
                (details.terminalFg, details.terminalBg), (details.terminalMuted, details.terminalBg),
            ]
            for (index, pair) in pairs.enumerated() {
                #expect(pair.0.contrastRatio(against: pair.1) >= needed, "\(preset.rawValue) pair \(index)")
            }
        }
    }

    @Test("Accent text is readable on every background of every built-in theme")
    func accentTextContrast() {
        #expect(FerroThemeTokens.ferro.accentText.hexString == "#ff978b")
        for preset in FerroThemePreset.allCases {
            let tokens = preset.tokens
            let needed = preset == .highContrast ? 7.0 : 4.5
            if preset != .ferro { #expect(tokens.accentText == tokens.accent, "\(preset.rawValue)") }
            for background in [tokens.bgCanvas, tokens.bgSurface, tokens.bgElevated] {
                #expect(tokens.accentText.contrastRatio(against: background) >= needed, "\(preset.rawValue)")
            }
        }
    }

    @Test("Accent text comes from the snapshot, and is derived when an earlier engine left it out")
    func accentTextFromSnapshot() throws {
        let current = try snapshot()
        #expect(try FerroThemeTokens(snapshot: current).accentText.hexString == current.accentText)
        let chosen = try snapshot(accentText: "#abcdef")
        #expect(chosen.accentText == "#abcdef")
        #expect(try FerroThemeTokens(snapshot: chosen).accentText.hexString == "#abcdef")

        // Blue #1d4ed8 is too dark to read on Midnight.
        let earlier = try FerroThemeTokens(snapshot: snapshot(accentText: nil))
        #expect(earlier.accentText != earlier.accent)
        #expect(earlier.accentText.hexString == current.accentText, "The same color the engine derives")
        for background in [earlier.bgCanvas, earlier.bgSurface, earlier.bgElevated] {
            #expect(earlier.accentText.meetsWCAGAA(against: background))
        }
    }

    @Test("Accent text that is not a color is rejected like any other bad color")
    func malformedAccentText() throws {
        let bad = try snapshot(accentText: "coral")
        #expect(throws: FerroThemeError.invalidSnapshot) { try FerroThemeTokens(snapshot: bad) }
    }

    @Test("Tokens made without accent text get a readable one, and a given one is kept")
    func accentTextInitializer() {
        func make(accent: FerroRgb, accentText: FerroRgb? = nil) -> FerroThemeTokens {
            let base = FerroThemeTokens.ferro
            return FerroThemeTokens(
                bgCanvas: base.bgCanvas, bgSurface: base.bgSurface, bgElevated: base.bgElevated,
                borderSubtle: base.borderSubtle, borderStrong: base.borderStrong, textPrimary: base.textPrimary,
                textSecondary: base.textSecondary, textMuted: base.textMuted, accent: accent,
                accentFg: base.accentFg, success: base.success, warning: base.warning, danger: base.danger,
                radiusSm: 4, isDark: true, accentText: accentText
            )
        }
        let dark = make(accent: FerroThemeTokens.ferro.accent)
        #expect(dark.accentText != dark.accent)
        #expect(dark.accentText.meetsWCAGAA(against: dark.bgElevated))
        #expect(dark.accentText.r > dark.accentText.b, "It keeps the hue of the accent")
        let light = make(accent: FerroRgb(r: 0xFF, g: 0xD4, b: 0x00))
        #expect(light.accentText == light.accent, "A readable accent is used as is")
        let own = FerroRgb(r: 1, g: 2, b: 3)
        let given = make(accent: own, accentText: own)
        #expect(given.accentText == own)
        #expect(given.withDetails { $0.buttonRadius = 9 }.accentText == own)
    }

    @Test("Tokens saved before accent text existed still decode")
    func earlierAccentTextJSON() throws {
        let data = try JSONEncoder().encode(FerroThemeTokens.ferro)
        #expect(try JSONDecoder().decode(FerroThemeTokens.self, from: data).accentText == FerroThemeTokens.ferro.accentText)
        var saved = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        saved["accentText"] = nil
        let decoded = try JSONDecoder().decode(
            FerroThemeTokens.self, from: JSONSerialization.data(withJSONObject: saved)
        )
        #expect(decoded.details == FerroThemeTokens.ferro.details)
        #expect(decoded.accentText.meetsWCAGAA(against: decoded.bgElevated))
    }

    @Test("A font list gives its first installed family, or the system font")
    func fontFamilies() {
        let installed = ["menlo": "Menlo", "georgia": "Georgia", "ibm plex mono": "IBM Plex Mono"]
        #expect(FerroThemeFontList.firstInstalled(in: "Menlo", installed: installed) == "Menlo")
        #expect(FerroThemeFontList.firstInstalled(in: "\"Syne\", 'georgia', serif", installed: installed) == "Georgia")
        #expect(FerroThemeFontList.firstInstalled(in: "\"IBM Plex Mono\", monospace", installed: installed) == "IBM Plex Mono")
        #expect(FerroThemeFontList.firstInstalled(in: "-apple-system, Georgia", installed: installed) == nil)
        #expect(FerroThemeFontList.firstInstalled(in: "Missing", installed: installed) == nil)
        #expect(FerroThemeFontList.firstInstalled(in: "", installed: installed) == nil)
    }
}

@Suite("Field focus outline")
struct FerroFieldFocusTests {
    /// The outline is one point wide and must show on the field and on the bar behind it.
    @Test("The outline is visible and never looks like an error", arguments: FerroThemePreset.allCases)
    func outlineIsVisibleAndNeutral(preset: FerroThemePreset) {
        let tokens = preset.tokens
        #expect(tokens.fieldFocus.contrastRatio(against: tokens.bgCanvas) >= 3)
        #expect(tokens.fieldFocus.contrastRatio(against: tokens.bgSurface) >= 3)
        #expect(tokens.fieldFocus != tokens.accent)
        #expect(tokens.fieldFocus != tokens.danger)
    }
}
