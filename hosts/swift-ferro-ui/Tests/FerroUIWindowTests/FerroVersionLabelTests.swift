import Testing

@testable import FerroUIWindow

@Suite struct FerroVersionLabelTests {
    @Test func aReleaseShowsItsNumber() {
        let version = FerroAppVersion("0.5.0")
        #expect(version.short == "0.5.0")
        #expect(!version.isPreview)
        #expect(version.spoken == "Version 0.5.0")
    }

    @Test func aPreviewSaysSoAndKeepsTheFullVersion() {
        let version = FerroAppVersion("0.6.0-preview.9+g7011a35")
        #expect(version.short == "0.6.0 Preview")
        #expect(version.isPreview)
        #expect(version.spoken == "Version 0.6.0 Preview")
        #expect(version.full == "0.6.0-preview.9+g7011a35")
    }

    @Test func otherBuildsKeepTheirNumber() {
        #expect(FerroAppVersion("0.6.0+g7011a35").short == "0.6.0")
        #expect(FerroAppVersion("0.6.0-preview.chat-redesign.42+g1a2b3c4.dirty").short == "0.6.0 Preview")
        #expect(FerroAppVersion("1.0.0-beta.2").short == "1.0.0-beta.2")
        #expect(FerroAppVersion("  ").short == "Unknown version")
    }
}
