import Foundation
import FerroUIThemeKit
import Testing
@testable import FerroUIKit

/// Verifies that every built-in theme preset in `FerroThemeTokens` matches
/// `Helms-AI/ferro-theme@v0.4.0` (`@ferro/theme@2`) verbatim across all
/// surfaces, borders, text hierarchy, accents, semantic intents, radii,
/// polarity, registry resolution, and WCAG 2.1 contrast invariants.
@Suite("FerroThemeContractParity")
struct FerroThemeContractParityTests {
    private struct ExpectedThemeVector {
        let id: String
        let isDark: Bool
        let radiusSm: Double
        let minContrastRatio: Double
        let bgCanvas: String
        let bgSurface: String
        let bgElevated: String
        let borderSubtle: String
        let borderStrong: String
        let textPrimary: String
        let textSecondary: String
        let textMuted: String
        let accent: String
        let accentFg: String
        let success: String
        let warning: String
        let danger: String
    }

    /// Exact hex palettes and radii extracted verbatim from
    /// `Helms-AI/ferro-theme@v0.4.0` (`src/theme/providers/*.ferro`).
    private static let officialV040Vectors: [ExpectedThemeVector] = [
        ExpectedThemeVector(
            id: "ferro",
            isDark: true,
            radiusSm: 4.0,
            minContrastRatio: 4.5,
            bgCanvas: "#0b0d12",
            bgSurface: "#131720",
            bgElevated: "#1c212e",
            borderSubtle: "#272e3f",
            borderStrong: "#3e4860",
            textPrimary: "#f1f5f9",
            textSecondary: "#a1adbf",
            textMuted: "#8a95aa",
            accent: "#dc2626",
            accentFg: "#ffffff",
            success: "#34d399",
            warning: "#fbbf24",
            danger: "#f87171"
        ),
        ExpectedThemeVector(
            id: "ferro-light",
            isDark: false,
            radiusSm: 4.0,
            minContrastRatio: 4.5,
            bgCanvas: "#f8fafc",
            bgSurface: "#ffffff",
            bgElevated: "#f1f5f9",
            borderSubtle: "#e2e8f0",
            borderStrong: "#94a3b8",
            textPrimary: "#0f172a",
            textSecondary: "#475569",
            textMuted: "#475569",
            accent: "#b91c1c",
            accentFg: "#ffffff",
            success: "#15803d",
            warning: "#92400e",
            danger: "#b91c1c"
        ),
        ExpectedThemeVector(
            id: "obsidian",
            isDark: true,
            radiusSm: 4.0,
            minContrastRatio: 4.5,
            bgCanvas: "#0b0f17",
            bgSurface: "#121826",
            bgElevated: "#1b2436",
            borderSubtle: "#243047",
            borderStrong: "#3b4c6e",
            textPrimary: "#e6edf3",
            textSecondary: "#9fb0c8",
            textMuted: "#7c8ea8",
            accent: "#38bdf8",
            accentFg: "#08121f",
            success: "#34d399",
            warning: "#fbbf24",
            danger: "#f87171"
        ),
        ExpectedThemeVector(
            id: "paper",
            isDark: false,
            radiusSm: 4.0,
            minContrastRatio: 4.5,
            bgCanvas: "#f8fafc",
            bgSurface: "#ffffff",
            bgElevated: "#f1f5f9",
            borderSubtle: "#e2e8f0",
            borderStrong: "#94a3b8",
            textPrimary: "#0f172a",
            textSecondary: "#475569",
            textMuted: "#475569",
            accent: "#1d4ed8",
            accentFg: "#ffffff",
            success: "#15803d",
            warning: "#92400e",
            danger: "#b91c1c"
        ),
        ExpectedThemeVector(
            id: "cobalt",
            isDark: true,
            radiusSm: 4.0,
            minContrastRatio: 4.5,
            bgCanvas: "#090d16",
            bgSurface: "#111827",
            bgElevated: "#1c2538",
            borderSubtle: "#263248",
            borderStrong: "#3f5273",
            textPrimary: "#f1f5f9",
            textSecondary: "#a5b4cf",
            textMuted: "#8a9bb8",
            accent: "#60a5fa",
            accentFg: "#07101f",
            success: "#22c55e",
            warning: "#f59e0b",
            danger: "#ef4444"
        ),
        ExpectedThemeVector(
            id: "cobalt-light",
            isDark: false,
            radiusSm: 4.0,
            minContrastRatio: 4.5,
            bgCanvas: "#f3f8ff",
            bgSurface: "#ffffff",
            bgElevated: "#e6effc",
            borderSubtle: "#c9d8ef",
            borderStrong: "#6e80a3",
            textPrimary: "#080f20",
            textSecondary: "#33435f",
            textMuted: "#4f6185",
            accent: "#1647ac",
            accentFg: "#ffffff",
            success: "#006e5e",
            warning: "#7f5e00",
            danger: "#b4234a"
        ),
        ExpectedThemeVector(
            id: "high-contrast",
            isDark: true,
            radiusSm: 2.0,
            minContrastRatio: 7.0,
            bgCanvas: "#000000",
            bgSurface: "#0a0a0a",
            bgElevated: "#161616",
            borderSubtle: "#767676",
            borderStrong: "#ffffff",
            textPrimary: "#ffffff",
            textSecondary: "#e5e5e5",
            textMuted: "#cccccc",
            accent: "#ffd400",
            accentFg: "#000000",
            success: "#4ade80",
            warning: "#fde047",
            danger: "#ff8a8a"
        ),
    ]

    @Test("Contract metadata and official preset registry match ferro-theme@v0.4.0")
    func contractMetadataAndRegistryParity() {
        #expect(FerroThemeTokens.themeContractID == "@ferro/theme@2")
        #expect(FerroThemeTokens.themeContractVersion == "0.4.0")
        #expect(FerroThemeTokens.officialPresetIDs == [
            "ferro",
            "ferro-light",
            "obsidian",
            "paper",
            "cobalt",
            "cobalt-light",
            "high-contrast",
        ])
        #expect(FerroThemePreset.allCases.count == 7)
        #expect(FerroThemeTokens.dark == FerroThemeTokens.ferro)
        #expect(FerroThemeTokens.light == FerroThemeTokens.ferroLight)
        #expect(FerroThemeTokens.preset(id: "unknown-theme") == nil)
        #expect(FerroThemeTokens.resolve(id: "unknown-theme") == FerroThemeTokens.ferro)
    }

    @Test("All 7 built-in presets match ferro-theme@v0.4.0 colors, surfaces, borders, text, intents, and radii verbatim")
    func allSevenPresetsMatchFerroThemeV040Verbatim() {
        let staticPresets: [String: FerroThemeTokens] = [
            "ferro": .ferro,
            "ferro-light": .ferroLight,
            "obsidian": .obsidian,
            "paper": .paper,
            "cobalt": .cobalt,
            "cobalt-light": .cobaltLight,
            "high-contrast": .highContrast,
        ]
        #expect(staticPresets.count == Self.officialV040Vectors.count)

        for expected in Self.officialV040Vectors {
            guard let resolved = FerroThemeTokens.preset(id: expected.id),
                  let direct = staticPresets[expected.id] else {
                Issue.record("Missing preset for \(expected.id)")
                continue
            }
            #expect(resolved == direct, "\(expected.id): preset(id:) must match static preset")
            #expect(FerroThemeTokens.resolve(id: expected.id) == direct, "\(expected.id): resolve(id:) must match static preset")

            #expect(direct.isDark == expected.isDark, "\(expected.id): isDark")
            #expect(direct.radiusSm == expected.radiusSm, "\(expected.id): radiusSm")
            #expect(direct.bgCanvas.hexString == expected.bgCanvas, "\(expected.id): bgCanvas")
            #expect(direct.bgSurface.hexString == expected.bgSurface, "\(expected.id): bgSurface")
            #expect(direct.bgElevated.hexString == expected.bgElevated, "\(expected.id): bgElevated")
            #expect(direct.borderSubtle.hexString == expected.borderSubtle, "\(expected.id): borderSubtle")
            #expect(direct.borderStrong.hexString == expected.borderStrong, "\(expected.id): borderStrong")
            #expect(direct.textPrimary.hexString == expected.textPrimary, "\(expected.id): textPrimary")
            #expect(direct.textSecondary.hexString == expected.textSecondary, "\(expected.id): textSecondary")
            #expect(direct.textMuted.hexString == expected.textMuted, "\(expected.id): textMuted")
            #expect(direct.accent.hexString == expected.accent, "\(expected.id): accent")
            #expect(direct.accentFg.hexString == expected.accentFg, "\(expected.id): accentFg")
            #expect(direct.success.hexString == expected.success, "\(expected.id): success")
            #expect(direct.warning.hexString == expected.warning, "\(expected.id): warning")
            #expect(direct.danger.hexString == expected.danger, "\(expected.id): danger")
        }
    }

    @Test("All 7 presets pass WCAG 2.1 AA (>= 4.5:1) and high-contrast passes AAA (>= 7.0:1)")
    func allSevenPresetsPassWCAGContrastGates() {
        for expected in Self.officialV040Vectors {
            guard let tokens = FerroThemeTokens.preset(id: expected.id) else {
                Issue.record("Missing preset for \(expected.id)")
                continue
            }
            let minRatio = expected.minContrastRatio
            #expect(
                tokens.textPrimary.contrastRatio(against: tokens.bgCanvas) >= minRatio,
                "\(expected.id): textPrimary on bgCanvas must be >= \(minRatio):1"
            )
            #expect(
                tokens.textPrimary.contrastRatio(against: tokens.bgSurface) >= minRatio,
                "\(expected.id): textPrimary on bgSurface must be >= \(minRatio):1"
            )
            #expect(
                tokens.textSecondary.contrastRatio(against: tokens.bgSurface) >= minRatio,
                "\(expected.id): textSecondary on bgSurface must be >= \(minRatio):1"
            )
            #expect(
                tokens.textMuted.contrastRatio(against: tokens.bgElevated) >= minRatio,
                "\(expected.id): textMuted on bgElevated must be >= \(minRatio):1"
            )
            #expect(
                tokens.accentFg.contrastRatio(against: tokens.accent) >= minRatio,
                "\(expected.id): accentFg on accent must be >= \(minRatio):1"
            )

            #expect(tokens.textPrimary.meetsWCAGAA(against: tokens.bgCanvas), "\(expected.id): AA textPrimary/bgCanvas")
            #expect(tokens.textPrimary.meetsWCAGAA(against: tokens.bgSurface), "\(expected.id): AA textPrimary/bgSurface")
            #expect(tokens.textSecondary.meetsWCAGAA(against: tokens.bgSurface), "\(expected.id): AA textSecondary/bgSurface")
            #expect(tokens.textMuted.meetsWCAGAA(against: tokens.bgElevated), "\(expected.id): AA textMuted/bgElevated")
            #expect(tokens.accentFg.meetsWCAGAA(against: tokens.accent), "\(expected.id): AA accentFg/accent")

            if expected.id == "high-contrast" {
                #expect(tokens.textPrimary.meetsWCAGAAA(against: tokens.bgCanvas))
                #expect(tokens.textPrimary.meetsWCAGAAA(against: tokens.bgSurface))
                #expect(tokens.textSecondary.meetsWCAGAAA(against: tokens.bgSurface))
                #expect(tokens.textMuted.meetsWCAGAAA(against: tokens.bgElevated))
                #expect(tokens.accentFg.meetsWCAGAAA(against: tokens.accent))
            }
        }
    }

    @Test("WCAG contrast helper rejects low-contrast drifted pairs")
    func wcagHelperRejectsDriftedLowContrastPairs() throws {
        let driftedAccent = try #require(FerroRgb(hex: "#4a90e2"))
        let white = try #require(FerroRgb(hex: "#ffffff"))
        #expect(!white.meetsWCAGAA(against: driftedAccent))

        let driftedMuted = try #require(FerroRgb(hex: "#667080"))
        let driftedElevated = try #require(FerroRgb(hex: "#eef1f6"))
        #expect(!driftedMuted.meetsWCAGAA(against: driftedElevated))

        let black = try #require(FerroRgb(hex: "#000000"))
        #expect(abs(white.contrastRatio(against: black) - 21.0) < 0.001)
    }

    @Test("All 7 presets round-trip JSON cleanly")
    func allPresetsCodableRoundTrip() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        for preset in FerroThemePreset.allCases {
            let data = try encoder.encode(preset.tokens)
            let decoded = try decoder.decode(FerroThemeTokens.self, from: data)
            #expect(decoded == preset.tokens, "\(preset.rawValue): JSON round-trip")
        }
    }
}

@Suite("Resolved appearance")
struct FerroThemeSnapshotTests {
    private func midnight(_ file: String = "midnight.snapshot.json") throws -> Data {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        return try Data(contentsOf: tests.appendingPathComponent("../../../../examples/themes/").appendingPathComponent(file))
    }

    @Test("The host keeps the resolved Midnight palette and both revisions")
    func resolvedPalette() throws {
        let appearance = try JSONDecoder().decode(FerroThemeSnapshot.self, from: midnight())
        #expect(appearance.id == "ada.midnight")
        #expect(appearance.name == "Midnight")
        #expect(appearance.mode == .dark)
        let tokens = try FerroThemeTokens(snapshot: appearance)
        #expect(tokens.isDark)
        #expect(tokens.accent.hexString == "#1d4ed8")
        #expect(tokens.radiusSm == 6)
        #expect(appearance.density == .touch)
        #expect(appearance.reducedMotion)
        #expect(appearance.revision == 11)
        #expect(appearance.contentRevision == 17)
    }

    @Test("The shared resolver and SwiftUI IR supply the same Midnight snapshot")
    func sharedResolverParity() throws {
        let source = try midnight("midnight.ferro-theme.json")
        let resolved = try FerroThemeResolver.shared.resolve(
            preferences: .init(theme: "ada.midnight", density: .touch, motion: .reduced, revision: 11),
            source: source, system: .init(isDark: true), contentRevision: 17
        )
        let emitted = try JSONDecoder().decode(FerroThemeSnapshot.self, from: midnight())
        #expect(resolved == emitted)
    }

    @Test("Every resolved built-in maps to the corresponding native control tokens")
    func controlTokenParity() throws {
        for id in FerroThemeResolver.builtInIDs {
            let expected = try #require(FerroThemeTokens.preset(id: id))
            let snapshot = try FerroThemeResolver.shared.resolve(
                preferences: .init(theme: id), system: .init(isDark: expected.isDark)
            )
            #expect(snapshot.id == id)
            #expect(try FerroThemeTokens(snapshot: snapshot) == expected)
        }
    }

    @Test("The native bridge rejects incompatible contracts and malformed tokens")
    func invalidPayloads() throws {
        let fixture = String(decoding: try midnight(), as: UTF8.self)
        for invalid in [
            fixture.replacingOccurrences(of: "@ferro/theme@2", with: "@ferro/theme@3"),
            fixture.replacingOccurrences(of: "\"schema_version\":1", with: "\"schema_version\":2"),
            fixture.replacingOccurrences(of: "\"radius_sm\":6", with: "\"radius_sm\":25"),
            fixture.replacingOccurrences(of: "#1d4ed8", with: "#abc"),
            fixture.replacingOccurrences(of: "\"mode\":\"dark\"", with: "\"mode\":\"system\""),
        ] {
            let snapshot = try JSONDecoder().decode(FerroThemeSnapshot.self, from: Data(invalid.utf8))
            #expect(throws: FerroThemeError.invalidSnapshot) {
                try FerroThemeTokens(snapshot: snapshot)
            }
        }
    }
}
