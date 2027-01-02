import FerroUIKit
import SwiftUI
import Testing
@testable import FerroUIAssistant

@Suite("Theme accessors")
struct FerroThemeAccessorTests {
    @Test("Fonts fall back to the system font, and use an installed family when a theme names one")
    func fonts() {
        let system = FerroThemeTokens.ferro.withDetails {
            $0.fontSans = "No Such Family"
            $0.fontMono = "monospace"
        }
        #expect(system.textFont(size: 12, weight: .medium) == .system(size: 12, weight: .medium, design: .default))
        #expect(system.monoFont(size: 11) == .system(size: 11, weight: .regular, design: .monospaced))
        let named = FerroThemeTokens.ferro.withDetails { $0.fontDisplay = "No Such Family, Menlo" }
        #expect(named.displayFont(size: 14) == .custom("Menlo", fixedSize: 14).weight(.semibold))
    }

    @Test("Animation stops for a theme with no motion and for Reduce Motion")
    func motion() {
        let moving = FerroThemeTokens.ferro
        #expect(moving.disclosureDuration(reduceMotion: false) == 0.12)
        #expect(moving.disclosureDuration(reduceMotion: true) == 0)
        #expect(moving.reasoningDuration(reduceMotion: false) == 0.2)
        #expect(moving.animatesLoops(reduceMotion: false))
        #expect(!moving.animatesLoops(reduceMotion: true))
        let still = moving.withDetails { ($0.fastDuration, $0.mediumDuration, $0.slowDuration) = (0, 0, 0) }
        #expect(still.disclosureDuration(reduceMotion: false) == 0)
        #expect(still.reasoningDuration(reduceMotion: false) == 0)
        #expect(!still.animatesLoops(reduceMotion: false))
    }
}
