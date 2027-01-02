import Foundation
import Testing
import FerroUIThemeKit

struct ThemeResolverTests {
    private let resolver = FerroThemeResolver.shared
    private let dark = FerroThemeSystem(isDark: true)
    private let light = FerroThemeSystem(isDark: false)
    private let source = Data(##"""
    {"schema_version":1,"contract_id":"@ferro/theme-schema@1","id":"ink","name":"Ink","version":"1.0.0",
     "variants":[{"mode":"dark","base":"ferro","tokens":{"accent":"#1d4ed8","accent_fg":"#ffffff","radius_sm":6}}]}
    """##.utf8)

    @Test func builtInsAndFallback() throws {
        #expect(FerroThemeResolver.builtInIDs == [
            "ferro", "ferro-light", "obsidian", "paper", "cobalt", "cobalt-light", "high-contrast"
        ])
        for id in FerroThemeResolver.builtInIDs {
            let mode: FerroThemePreferences.Mode = switch id {
            case "paper", "ferro-light", "cobalt-light": .light
            case "high-contrast": .highContrast
            default: .dark
            }
            let snapshot = try resolver.resolve(preferences: .init(theme: id, mode: mode), system: dark)
            #expect(snapshot.id == id)
            #expect(snapshot.mode == mode)
            #expect(snapshot.contractID == "@ferro/theme@2")
            #expect(snapshot.schemaVersion == 1)
        }
        #expect(try resolver.fallback(system: dark).id == "ferro")
        #expect(try resolver.resolve(preferences: .init(theme: "cobalt"), system: light).id == "cobalt-light")
        let contrast = FerroThemeSystem(isDark: false, highContrast: true)
        #expect(try resolver.resolve(preferences: .init(theme: "paper"), system: contrast).id == "high-contrast")
    }

    @Test func portableThemePreservesRevisionsAndUsesEngineVariants() throws {
        let preferences = FerroThemePreferences(theme: "ada.ink", density: .touch, revision: 9_007_199_254_740_993)
        let snapshot = try resolver.resolve(
            preferences: preferences, source: source, system: .init(isDark: true, reducedMotion: true),
            contentRevision: .max
        )
        #expect(snapshot.id == "ada.ink")
        #expect(snapshot.name == "Ink")
        #expect(snapshot.tokens.accent == "#1d4ed8")
        #expect(snapshot.tokens.durFastMs == 0)
        #expect(snapshot.reducedMotion)
        #expect(snapshot.density == .touch)
        #expect(snapshot.contentRevision == UInt64.max)
        #expect(snapshot.revision == preferences.revision)
        #expect(try resolver.resolve(preferences: preferences, source: source, system: light).mode == .light)
    }

    @Test func invalidInputDoesNotPoisonNextCall() throws {
        for data in [nil, Data(), Data("{}".utf8), Data([0xff]), Data(repeating: 32, count: 262_145)] {
            #expect(throws: FerroThemeError.invalidTheme) {
                try resolver.resolve(preferences: .init(theme: "ada.ink"), source: data, system: dark)
            }
        }
        #expect(throws: FerroThemeError.invalidTheme) {
            try resolver.resolve(preferences: .init(theme: "ada.wrong"), source: source, system: dark)
        }
        #expect(try resolver.resolve(preferences: .init(), system: dark).id == "ferro")
    }

    @MainActor @Test func installedReaderUsesTheBundledEngine() throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        try files.select("ada.ink")
        try source.write(to: files.installed)
        let reader = try FerroThemeReader(home: files.home, override: .init(theme: "ada.ink", mode: .dark))
        let first = reader.snapshot
        #expect(reader.lastError == nil)
        #expect(first.contentRevision != 0)
        #expect(first.mode == (FerroThemeSystem.current.highContrast ? .highContrast : .dark))
        if first.mode == .dark { #expect(first.tokens.accent == "#1d4ed8") }
        try Data("{}".utf8).write(to: files.installed, options: .atomic)
        reader.refresh()
        #expect(reader.lastError == .invalidTheme)
        #expect(reader.snapshot == first)
        let edited = String(decoding: source, as: UTF8.self).replacing("1.0.0", with: "1.0.1")
        try Data(edited.utf8).write(to: files.installed, options: .atomic)
        reader.refresh()
        #expect(reader.lastError == nil)
        #expect(reader.snapshot.contentRevision != first.contentRevision)
        #expect(reader.snapshot.revision == first.revision)
        reader.override = nil
        let expected = try resolver.resolve(
            preferences: .init(theme: "ada.ink"), source: Data(edited.utf8), style: nil,
            system: .current, contentRevision: reader.snapshot.contentRevision
        )
        #expect(reader.snapshot == expected)
    }

    @Test func concurrentCallsKeepPreferencesSeparate() async throws {
        try await withThrowingTaskGroup(of: Void.self) { group in
            for revision in 1...12 {
                group.addTask {
                    let id = revision.isMultiple(of: 2) ? "ferro" : "cobalt"
                    let result = try resolver.resolve(
                        preferences: .init(theme: id, revision: UInt64(revision)), system: dark
                    )
                    #expect(result.revision == UInt64(revision))
                    #expect(result.id == id)
                }
            }
            try await group.waitForAll()
        }
    }
}
