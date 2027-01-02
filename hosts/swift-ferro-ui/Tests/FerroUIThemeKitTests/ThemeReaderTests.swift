import AppKit
import Foundation
import Testing
@testable import FerroUIThemeKit

@MainActor
private final class FakeResolver: FerroThemeResolving {
    var calls = 0
    var received: Data?
    var system = FerroThemeSystem(isDark: true)

    func resolve(
        preferences: FerroThemePreferences, source: Data?, style: FerroThemeStyleSource?,
        system: FerroThemeSystem, contentRevision: UInt64
    ) throws -> FerroThemeSnapshot {
        calls += 1
        received = source
        self.system = system
        if source == Data("invalid".utf8) { throw FerroThemeError.invalidTheme }
        return try sampleSnapshot(id: preferences.theme, contentRevision: contentRevision)
    }
}

struct ThemeFolder {
    let home = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    var appearance: URL { home.appending(path: "appearance.json") }
    var installed: URL { home.appending(path: "themes/ada.ink.ferro-theme.json") }

    init() throws {
        try FileManager.default.createDirectory(at: home.appending(path: "themes"), withIntermediateDirectories: true)
    }

    func select(_ id: String) throws {
        try JSONEncoder().encode(FerroThemePreferences(theme: id)).write(to: appearance, options: .atomic)
    }

    func remove() throws {
        try FileManager.default.removeItem(at: home)
    }
}

@MainActor
struct ThemeReaderTests {
    @Test func followOverrideAndSystemChanges() throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        let fake = FakeResolver()
        var system = FerroThemeSystem(isDark: true)
        let reader = try FerroThemeReader(home: files.home, resolver: fake, system: { system })
        #expect(reader.snapshot.id == "ferro")
        #expect(reader.lastError == nil)
        try files.select("paper")
        reader.refresh()
        #expect(reader.snapshot.id == "paper")
        reader.override = FerroThemePreferences(theme: "obsidian")
        try files.select("cobalt")
        reader.refresh()
        #expect(reader.snapshot.id == "obsidian")
        system = .init(isDark: false, highContrast: true, reducedMotion: true)
        reader.refresh()
        #expect(fake.system == system)
        reader.override = nil
        #expect(reader.snapshot.id == "cobalt")
        let calls = fake.calls
        reader.refresh()
        #expect(fake.calls == calls)
    }

    @Test func observesAtomicReplacementAndKeepsSourceBytes() async throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        let fake = FakeResolver()
        let reader = try FerroThemeReader(home: files.home, resolver: fake, system: { .init(isDark: true) })
        let first = Data("  first  ".utf8)
        let next = Data("  other  ".utf8)
        try first.write(to: files.installed, options: .atomic)
        try files.select("ada.ink")
        try await waitUntil { reader.snapshot.id == "ada.ink" }
        #expect(fake.received == first)
        let revision = reader.snapshot.contentRevision
        try next.write(to: files.installed, options: .atomic)
        try await waitUntil { reader.snapshot.contentRevision != revision }
        #expect(fake.received == next)
        #expect(reader.snapshot.id == "ada.ink")
        try first.write(to: files.installed)
        try await waitUntil { fake.received == first }
    }

    @Test func retainsLastGoodOnMissingRejectedAndInvalidInputs() throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        let fake = FakeResolver()
        try files.select("ada.ink")
        let reader = try FerroThemeReader(home: files.home, resolver: fake, system: { .init(isDark: true) })
        #expect(reader.snapshot.id == "ferro")
        #expect(reader.lastError != nil)
        try Data("good".utf8).write(to: files.installed)
        reader.refresh()
        #expect(reader.lastError == nil)
        let previous = reader.snapshot
        #expect(previous.id == "ada.ink")
        try Data("invalid".utf8).write(to: files.installed)
        reader.refresh()
        #expect(reader.lastError == .invalidTheme)
        #expect(reader.snapshot == previous)
        let calls = fake.calls
        try Data(repeating: 65, count: 262_145).write(to: files.installed)
        reader.refresh()
        #expect(reader.lastError != nil)
        try FileManager.default.removeItem(at: files.installed)
        reader.refresh()
        #expect(reader.snapshot == previous)
        try files.select("../outside")
        reader.refresh()
        #expect(reader.lastError == .invalidPreferences)
        try Data("{}".utf8).write(to: files.appearance)
        reader.refresh()
        #expect(reader.snapshot == previous)
        #expect(fake.calls == calls)
        #expect(try Data(contentsOf: files.appearance) == Data("{}".utf8))
        try files.select("paper")
        reader.refresh()
        #expect(reader.snapshot.id == "paper")
        #expect(reader.lastError == nil)
    }

    @Test func sourceSizeLimitAndSymlinks() throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        try files.select("ada.ink")
        let boundary = Data(repeating: 65, count: 262_144)
        try boundary.write(to: files.installed)
        let fake = FakeResolver()
        let reader = try FerroThemeReader(home: files.home, resolver: fake, system: { .init(isDark: true) })
        #expect(fake.received == boundary)
        try FileManager.default.removeItem(at: files.installed)
        try FileManager.default.createSymbolicLink(at: files.installed, withDestinationURL: files.appearance)
        reader.refresh()
        #expect(reader.lastError == .invalidTheme)
        #expect(fake.received == boundary)
    }

    @Test func accessibilityStillAppliesWhilePreferencesAreBroken() async throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        let fake = FakeResolver()
        try files.select("obsidian")
        var system = FerroThemeSystem(isDark: true)
        let reader = try FerroThemeReader(home: files.home, resolver: fake, system: { system })
        try FileManager.default.removeItem(at: files.appearance)
        reader.refresh()
        #expect(reader.snapshot.id == "obsidian")
        #expect(reader.lastError == .invalidPreferences)
        system = .init(isDark: false, highContrast: true, reducedMotion: true)
        NSWorkspace.shared.notificationCenter.post(
            name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil
        )
        try await waitUntil { fake.system == system }
        #expect(reader.lastError == .invalidPreferences)
        #expect(reader.snapshot.id == "obsidian")
        try files.select("paper")
        try await waitUntil { reader.snapshot.id == "paper" }
        system = .init(isDark: true)
        NSWorkspace.shared.notificationCenter.post(
            name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil
        )
        try await waitUntil { fake.system == system }
    }

    @Test func lateInstallAndReadOnlyOverride() async throws {
        let files = try ThemeFolder()
        defer { try? files.remove() }
        let home = files.home.appending(path: "missing/home")
        let reader = try FerroThemeReader(home: home, override: .init(theme: "paper"),
                                          resolver: FakeResolver(), system: { .init(isDark: false) })
        #expect(reader.snapshot.id == "paper")
        reader.override = nil
        #expect(reader.snapshot.id == "ferro")
        #expect(!FileManager.default.fileExists(atPath: home.path))
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(FerroThemePreferences(theme: "obsidian"))
        try data.write(to: home.appending(path: "appearance.json"), options: .atomic)
        try await waitUntil { reader.snapshot.id == "obsidian" }
        reader.override = .init(theme: "../../outside")
        #expect(reader.lastError == .invalidPreferences)
        #expect(reader.snapshot.id == "obsidian")
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(3)
        while !condition(), ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(25))
        }
        try #require(condition())
    }
}
