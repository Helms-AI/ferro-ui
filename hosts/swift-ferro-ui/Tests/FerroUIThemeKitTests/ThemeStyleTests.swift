import Foundation
import Testing
@testable import FerroUIThemeKit

/// The strong sample theme in `examples/themes`.
enum Sunset {
    static func file(_ name: String) throws -> Data {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        return try Data(contentsOf: tests.appending(path: "../../../../examples/themes/\(name)"))
    }

    static func theme() throws -> Data { try file("sunset.ferro-theme.json") }
    static func style() throws -> Data { try file("sunset.ferro-style.json") }
}

struct ThemeStyleTests {
    private let resolver = FerroThemeResolver.shared
    private let dark = FerroThemeSystem(isDark: true)
    private let preferences = FerroThemePreferences(theme: "ada.sunset")

    /// A style for the dark variant with these token values.
    private func style(_ tokens: String, id: String = "sunset") -> Data {
        Data(#"{"schema_version":1,"contract_id":"@ferro/theme-style@1","id":"\#(id)","version":"1.0.0","variants":[{"mode":"dark","tokens":{\#(tokens)}}]}"#.utf8)
    }

    private func resolve(_ style: Data?, system: FerroThemeSystem? = nil) throws -> FerroThemeSnapshot {
        try resolver.resolve(
            preferences: preferences, source: Sunset.theme(), style: style, system: system ?? dark, contentRevision: 3
        )
    }

    @Test func aFullStyleArrivesTyped() throws {
        let snapshot = try resolve(Sunset.style())
        let style = try #require(snapshot.style)
        #expect(style.status == .applied)
        #expect(style.reason.isEmpty)
        #expect(style.chosen == Set(FerroThemeStyleTokens.Key.allCases))
        #expect(FerroThemeStyleTokens.Key.allCases.count == 62)
        #expect(style.tokens.overlayBg == "#2b1a12")
        #expect(style.tokens.radiusLg == 20)
        #expect(style.tokens.headingWeight == 800)
        #expect(style.tokens.headingTracking == .tight)
        #expect(style.tokens.iconCaps == .square)
        #expect(style.tokens.motionEasing == "cubic-bezier(0.34,1.3,0.64,1)")
        #expect(style.tokens.terminalAnsiBrightWhite == "#fff6ef")
        #expect(style.shadows.medium.contains("74"))
    }

    @Test func noStyleFileGivesDerivedValuesThatNobodyChose() throws {
        let plain = try resolve(nil)
        let style = try #require(plain.style)
        #expect(style.status == .none)
        #expect(style.chosen.isEmpty)
        #expect(!style.sets(.hoverBg))
        for id in FerroThemeResolver.builtInIDs {
            let builtIn = try resolver.resolve(preferences: .init(theme: id), source: nil, style: nil, system: dark)
            #expect(builtIn.style?.status == FerroThemeStyle.Status.none)
            #expect(builtIn.style?.chosen.isEmpty == true)
        }
    }

    @Test func onlyTheValuesInTheFileCountAsChosen() throws {
        let style = try #require(try resolve(style(##""radius_lg":18,"hover_bg":"#33231a""##)).style)
        #expect(style.status == .applied)
        #expect(style.chosen == [.radiusLg, .hoverBg])
        // The engine fits the other half of a pair, so both halves belong to the choice.
        let pair = try #require(try resolve(self.style(##""selected_bg":"#6b2d0c""##)).style)
        #expect(pair.chosen == [.selectedBg, .selectedFg])
    }

    @Test func aBadStyleNeverChangesTheTheme() throws {
        let plain = try resolve(nil)
        let cases: [(Data, FerroThemeStyle.Status)] = [
            (Data("{".utf8), .invalid),
            (Data([0xff]), .invalid),
            (Data(), .invalid),
            (Data(repeating: 32, count: 262_145), .invalid),
            (style(#""radius_lg":900"#), .invalid),
            (style(#""radius_lg":18"#, id: "other"), .mismatch),
            (style(##""selected_bg":"#6b2d0c","selected_fg":"#6b2d0c""##), .contrastFailed),
        ]
        for (bytes, status) in cases {
            let snapshot = try resolve(bytes)
            #expect(snapshot.tokens == plain.tokens)
            #expect(snapshot.style?.status == status)
            #expect(snapshot.style?.reason.isEmpty == false)
            #expect(snapshot.style?.chosen.isEmpty == true)
            #expect(snapshot.style?.tokens == plain.style?.tokens)
        }
    }

    @Test func reducedMotionStopsThePressEffect() throws {
        #expect(try resolve(Sunset.style()).style?.tokens.pressScalePercent == 96)
        let still = try resolve(Sunset.style(), system: .init(isDark: true, reducedMotion: true))
        #expect(still.style?.tokens.pressScalePercent == 100)
    }

    @Test func theCallWithoutAStyleKeepsItsResult() throws {
        let before = try resolver.resolve(
            preferences: preferences, source: Sunset.theme(), system: dark, contentRevision: 3
        )
        #expect(before.style == nil)
        #expect(try resolve(nil).withStyle(nil) == before)
    }

    @Test func snapshotsSavedBeforeStylesStillDecode() throws {
        #expect(try sampleSnapshot(id: "ada.ink", contentRevision: 1).style == nil)
    }

    @Test func aHostCanAttachTheStyleFromTheInterfaceJSON() throws {
        let json = Data(#"{"status":"mismatch","reason":"Wrong id"}"#.utf8)
        #expect(throws: (any Error).self) { try JSONDecoder().decode(FerroThemeStyle.self, from: json) }
        let style = try #require(try resolve(Sunset.style()).style)
        let snapshot = try sampleSnapshot(id: "ada.ink", contentRevision: 1).withStyle(style)
        #expect(snapshot.style == style)
        #expect(snapshot.withStyle(nil).style == nil)
    }
}

@MainActor
struct ThemeStyleReaderTests {
    private let system = FerroThemeSystem(isDark: true)

    private func makeReader(_ files: ThemeFolder) throws -> FerroThemeReader {
        try FerroThemeReader(home: files.home, resolver: FerroThemeResolver.shared, system: { [system] in system })
    }

    private func install(_ files: ThemeFolder) throws {
        try Sunset.theme().write(to: files.home.appending(path: "themes/ada.sunset.ferro-theme.json"))
        try files.select("ada.sunset")
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(3)
        while !condition(), ContinuousClock.now < deadline { try await Task.sleep(for: .milliseconds(25)) }
        try #require(condition())
    }

    @Test func aStyleAloneRefreshesTheLook() async throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        try install(files)
        let file = files.home.appending(path: "themes/ada.sunset.ferro-style.json")
        let reader = try makeReader(files)
        let plain = reader.snapshot
        #expect(plain.id == "ada.sunset")
        #expect(plain.style?.status == FerroThemeStyle.Status.none)
        try Sunset.style().write(to: file, options: .atomic)
        try await waitUntil { reader.snapshot.style?.status == .applied }
        let styled = reader.snapshot
        #expect(styled.contentRevision != plain.contentRevision)
        #expect(styled.tokens == plain.tokens)
        // An edit in place, without a new file.
        let edited = String(decoding: try Sunset.style(), as: UTF8.self).replacing("\"radius_lg\": 20", with: "\"radius_lg\": 22")
        try Data(edited.utf8).write(to: file)
        try await waitUntil { reader.snapshot.style?.tokens.radiusLg == 22 }
        #expect(reader.snapshot.contentRevision != styled.contentRevision)
        try FileManager.default.removeItem(at: file)
        try await waitUntil { reader.snapshot == plain }
        #expect(reader.lastError == nil)
    }

    @Test func anUnsafeStyleFileIsIgnoredWithAReason() throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        try install(files)
        let file = files.home.appending(path: "themes/ada.sunset.ferro-style.json")
        let reader = try makeReader(files)
        let plain = reader.snapshot
        let outside = files.home.appending(path: "outside.json")
        try Sunset.style().write(to: outside)

        func expectIgnored() {
            reader.refresh()
            #expect(reader.snapshot.style?.status == .invalid)
            #expect(reader.snapshot.style?.reason.isEmpty == false)
            #expect(reader.snapshot.style?.tokens == plain.style?.tokens)
            #expect(reader.snapshot.tokens == plain.tokens)
            #expect(reader.lastError == nil)
        }
        try FileManager.default.createSymbolicLink(at: file, withDestinationURL: outside)
        expectIgnored()
        try FileManager.default.removeItem(at: file)
        try FileManager.default.createDirectory(at: file, withIntermediateDirectories: false)
        expectIgnored()
        try FileManager.default.removeItem(at: file)
        try Data(repeating: 32, count: 262_145).write(to: file)
        expectIgnored()
        try Data().write(to: file)
        expectIgnored()
        try Sunset.style().write(to: file)
        reader.refresh()
        #expect(reader.snapshot.style?.status == .applied)
    }

    @Test func aBuiltInThemeReadsNoStyleFile() throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        try files.select("ferro")
        try Sunset.style().write(to: files.home.appending(path: "themes/ferro.ferro-style.json"))
        let reader = try makeReader(files)
        #expect(reader.snapshot.id == "ferro")
        #expect(reader.snapshot.style?.status == FerroThemeStyle.Status.none)
    }
}
