import FerroUIKit
import SwiftUI
import Testing
@testable import FerroUIAssistant

/// Each view is drawn with green accent text and a red accent, so that the color shows which one it used.
@MainActor
@Suite("Accent text in views", .serialized)
struct FerroAccentTextTests {
    private static let green = FerroRgb(r: 0, g: 0xFF, b: 0)
    private static let red = FerroRgb(r: 0xFF, g: 0, b: 0)
    private static let size = CGSize(width: 420, height: 320)

    private let tokens: FerroThemeTokens = {
        let base = FerroThemeTokens.ferro
        let blue = FerroRgb(r: 0x60, g: 0x80, b: 0xFF)
        return FerroThemeTokens(
            bgCanvas: base.bgCanvas, bgSurface: base.bgSurface, bgElevated: base.bgElevated,
            borderSubtle: base.borderSubtle, borderStrong: base.borderStrong, textPrimary: base.textPrimary,
            textSecondary: base.textSecondary, textMuted: base.textMuted, accent: red,
            accentFg: base.accentFg, success: blue, warning: blue, danger: blue,
            radiusSm: 4, isDark: true, accentText: green
        )
    }()

    private func hues(_ view: some View) async -> (accentText: Bool, accent: Bool) {
        let harness = TranscriptHarness(size: Self.size, view)
        defer { harness.close() }
        await harness.settle()
        return (
            harness.bottomStrip(height: Self.size.height, showsHueOf: Self.green),
            harness.bottomStrip(height: Self.size.height, showsHueOf: Self.red)
        )
    }

    @Test("A Markdown link")
    func link() async {
        let seen = await hues(FerroMarkdownView(markdown: "Read [the long guide](https://example.com) now", tokens: tokens))
        #expect(seen.accentText && !seen.accent)
    }

    @Test("A citation number")
    func citation() async {
        let item = FerroCitationItem(id: "c1", index: 1, label: "Notes")
        let seen = await hues(FerroCitationInspector(citations: [item], tokens: tokens) { _ in })
        #expect(seen.accentText && !seen.accent)
    }

    @Test("A slash command")
    func slashCommand() async {
        let seen = await hues(FerroPromptComposer(
            draft: .constant("/"),
            slashCommands: [FerroSlashCommand(id: "s1", command: "/summarize", description: "Shorten")],
            tokens: tokens, onSend: {}, onStop: {}, leadingSlot: { EmptyView() }, trailingSlot: { EmptyView() }
        ))
        #expect(seen.accentText)
    }

    @Test("The word Helpful after a person chose it, and not before")
    func helpful() async {
        func thread(_ feedback: FerroMessageFeedback) -> some View {
            FerroChatThread(
                messages: [FerroChatMessage(
                    id: "m1", role: .assistant, author: "Ada", bodyMarkdown: "Done.", feedback: feedback
                )],
                tokens: tokens, onFeedback: { _, _ in },
                messageAttachment: { _ in EmptyView() }, trailingFeed: { EmptyView() }
            )
        }
        #expect(await hues(thread(.up)).accentText)
        #expect(await !hues(thread(.none)).accentText)
    }

    @Test("The status word of a running tool, while its dot keeps the accent")
    func runningTool() async {
        let trace = FerroChatToolTrace(id: "t1", toolName: "search", status: .running)
        let seen = await hues(FerroToolCallCard(trace: trace, tokens: tokens))
        #expect(seen.accentText && seen.accent)
    }
}
