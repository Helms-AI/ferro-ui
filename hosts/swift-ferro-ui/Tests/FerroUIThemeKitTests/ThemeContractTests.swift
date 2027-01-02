import CryptoKit
import Foundation
import Testing
@testable import FerroUIThemeKit

func sampleSnapshot(id: String, contentRevision: UInt64) throws -> FerroThemeSnapshot {
    let json = ##"""
    {"schema_version":1,"contract_id":"@ferro/theme@2","id":"\##(id)","name":"Example","mode":"dark",
     "density":"touch","reduced_motion":true,"revision":4,"content_revision":\##(contentRevision),
     "tokens":{
      "bg_canvas":"#123456","bg_rail":"#123456","bg_surface":"#123456",
      "bg_elevated":"#123456","border_row":"#123456","border_subtle":"#123456",
      "border_strong":"#123456","text_primary":"#123456","text_secondary":"#123456",
      "text_muted":"#123456","accent":"#123456","accent_fg":"#123456",
      "accent_soft":"#123456","success":"#123456","success_soft":"#123456",
      "danger":"#123456","danger_soft":"#123456","info":"#123456",
      "info_soft":"#123456","warning":"#123456","warning_soft":"#123456",
      "reason":"#123456","reason_soft":"#123456","signal":"#123456",
      "signal_node":"#123456","signal_soft":"#123456","focus_ring":"#123456",
      "chart_series_1":"#123456","chart_series_2":"#123456","chart_series_3":"#123456",
      "chart_series_4":"#123456","chart_series_5":"#123456","chart_series_6":"#123456",
      "chart_series_7":"#123456","chart_series_8":"#123456","chart_grid":"#123456",
      "chart_axis":"#123456","chart_tick":"#123456","chart_tooltip_bg":"#123456",
      "chart_tooltip_fg":"#123456","chart_tooltip_border":"#123456","terminal_bg":"#123456",
      "terminal_fg":"#123456","terminal_cursor":"#123456","terminal_selection_bg":"#123456",
      "terminal_ansi_red":"#123456","terminal_ansi_green":"#123456","terminal_ansi_yellow":"#123456",
      "terminal_ansi_blue":"#123456","terminal_ansi_magenta":"#123456","terminal_ansi_cyan":"#123456",
      "terminal_ansi_muted":"#123456","radius_sm":0,"space_xs":0,
      "space_sm":0,"space_md":0,"space_lg":0,
      "space_xl":0,"dur_fast_ms":0,"dur_med_ms":0,
      "dur_slow_ms":0,"atom_button_radius_px":0,"atom_input_radius_px":0,
      "atom_badge_radius_px":0,"font_sans":"Sample","font_display":"Sample",
      "font_mono":"Sample"
     }}
    """##
    return try JSONDecoder().decode(FerroThemeSnapshot.self, from: Data(json.utf8))
}

struct ThemeContractTests {
    @Test func releasedEngineIsBundledUnchanged() throws {
        // ferro-theme v0.7.1, SHA256SUMS.txt
        let url = try #require(Bundle.module.url(forResource: "theme", withExtension: "wasm"))
        let digest = SHA256.hash(data: try Data(contentsOf: url))
        #expect(digest.map { String(format: "%02x", $0) }.joined() ==
                "b54393c1a3b97a952d127f036c6391ca131ec222fc05237ac7932c67970a8060")
    }

    @Test func typedSnapshot() throws {
        let snapshot = try sampleSnapshot(id: "ada.ink", contentRevision: .max)
        #expect(snapshot.contentRevision == UInt64.max)
        #expect(snapshot.tokens.bgCanvas == "#123456")
        #expect(snapshot.tokens.chartSeries8 == "#123456")
        #expect(snapshot.tokens.durFastMs == 0)
        #expect(snapshot.tokens.fontMono == "Sample")
        #expect(snapshot.mode == .dark)
        #expect(snapshot.density == .touch)
        #expect(snapshot.reducedMotion)
    }

    @Test func snapshotsWithoutAccentTextStayReadable() throws {
        let snapshot = try sampleSnapshot(id: "ada.ink", contentRevision: 1)
        #expect(snapshot.accentText == snapshot.tokens.textPrimary)
    }

    @Test func theEngineSuppliesAccentText() throws {
        let snapshot = try FerroThemeResolver.shared.resolve(
            preferences: .init(theme: "ferro"), system: .init(isDark: true)
        )
        #expect(snapshot.accentText == "#ff978b")
        #expect(snapshot.tokens.accent == "#dc2626")
    }

    @Test func preferencesWireFormat() throws {
        let json = #"{"schema_version":1,"theme":"ada.ink","mode":"high-contrast","density":"compact","motion":"full","revision":18446744073709551615}"#
        let value = FerroThemePreferences(theme: "ada.ink", mode: .highContrast, density: .compact, motion: .full, revision: .max)
        #expect(try JSONDecoder().decode(FerroThemePreferences.self, from: Data(json.utf8)) == value)
        #expect(try JSONDecoder().decode(FerroThemePreferences.self, from: JSONEncoder().encode(value)) == value)
        for bad in [json.replacing("version\":1", with: "version\":2"),
                    json.replacing("full", with: "sometimes"),
                    json.replacing("ada.ink", with: "../ink"),
                    json.replacing("{", with: "{\"other\":4,")] {
            #expect(throws: (any Error).self) {
                try JSONDecoder().decode(FerroThemePreferences.self, from: Data(bad.utf8))
            }
        }
    }
}
