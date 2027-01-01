import AppKit
import FerroUIKit
import SwiftUI
import Testing
@testable import FerroUIAssistant

/// What a person sees in a dock that is short or narrow: the composer stays inside the dock,
/// the list of slash commands leaves the prompt box readable and a table fits the panel.
@Suite("The assistant panel fits its dock", .serialized)
@MainActor
struct FerroAssistantPanelFitTests {
    private static let sendRow = "send-row"
    private static let models = [FerroComposerOption(id: "m", label: "Model A", isActive: true)]
    private static let commands: [FerroSlashCommand] = (1...8).map { index in
        FerroSlashCommand(id: "cmd-\(index)", command: "/command\(index)", description: "Run workflow step \(index)")
    }

    /// A window with a page above an assistant docked at its bottom edge. The row of the
    /// composer that holds Send is marked, so a test can find it.
    private func bottomDock(
        height: Double,
        draft: String = "",
        starterPrompts: [String] = [],
        feedRows: Int = 0
    ) -> some View {
        VStack(spacing: 0) {
            Color.clear
            FerroAssistantDock(
                dockEdge: .constant(.bottom),
                pinned: .constant(true),
                collapsed: .constant(false),
                size: .constant(height),
                sizeRange: 160...600,
                defaultSize: 260,
                accessLevel: .workspace,
                messages: [],
                draft: .constant(draft),
                starterPrompts: starterPrompts,
                slashCommands: Self.commands,
                modelOptions: Self.models,
                tokens: .dark,
                onSend: {},
                onStop: {},
                scopeSlot: { EmptyView() },
                filterSlot: { EmptyView() },
                scopeTrailingSlot: { EmptyView() },
                messageAttachment: { _ in EmptyView() },
                trailingFeed: { HostFeed(rows: feedRows) },
                composerLeadingSlot: { EmptyView() },
                composerTrailingSlot: { TranscriptRowMarker(id: Self.sendRow).frame(width: 1, height: 1) }
            )
        }
    }

    private func promptBoxHeight(_ harness: TranscriptHarness) throws -> CGFloat {
        let box = try #require(harness.promptBox, "The composer has a prompt box")
        return harness.frameFromTop(of: box).height
    }

    // MARK: The prompt box

    @Test("An empty prompt box stays short in a tall dock")
    func emptyPromptBoxStaysShort() async throws {
        let harness = TranscriptHarness(size: CGSize(width: 720, height: 700), bottomDock(height: 420))
        defer { harness.close() }
        await harness.settle()
        #expect(try promptBoxHeight(harness) <= 40, "An empty prompt box takes room from the conversation")
    }

    @Test("The prompt box grows with its text and stops at its maximum height")
    func promptBoxGrowsWithItsText() async throws {
        let sixLines = (1...6).map { "Line \($0)" }.joined(separator: "\n")
        let harness = TranscriptHarness(
            size: CGSize(width: 720, height: 700),
            bottomDock(height: 420, draft: sixLines)
        )
        defer { harness.close() }
        await harness.settle()
        let sixLineHeight = try promptBoxHeight(harness)
        #expect((88...126).contains(sixLineHeight), "Six lines need about six lines of room, got \(sixLineHeight)")

        let sixtyLines = (1...60).map { "Line \($0)" }.joined(separator: "\n")
        harness.show(bottomDock(height: 420, draft: sixtyLines))
        await harness.settle()
        let sixtyLineHeight = try promptBoxHeight(harness)
        #expect((118...140).contains(sixtyLineHeight), "A long prompt gets a box of at most 140 points, got \(sixtyLineHeight)")
        let textHeight = harness.promptBox?.documentView?.frame.height ?? 0
        #expect(textHeight > sixtyLineHeight * 3, "The rest of a long prompt scrolls inside the box")
    }

    // MARK: The list of slash commands

    @Test("The list of slash commands opens above the prompt box, not over it")
    func slashListOpensAboveThePromptBox() async throws {
        let harness = TranscriptHarness(
            size: CGSize(width: 720, height: 500),
            VStack(spacing: 0) {
                Color.clear
                FerroPromptComposer(
                    draft: .constant("/"),
                    slashCommands: Self.commands,
                    modelOptions: Self.models,
                    tokens: .dark,
                    onSend: {},
                    onStop: {}
                )
            }
        )
        defer { harness.close() }
        await harness.settle()

        let box = try #require(harness.promptBox, "The composer has a prompt box")
        let list = try #require(harness.allScrollViews.first { $0 !== box }, "The slash commands are listed")
        let boxFrame = harness.frameFromTop(of: box)
        let listFrame = harness.frameFromTop(of: list)
        #expect(listFrame.height > 40)
        #expect(
            listFrame.maxY <= boxFrame.minY,
            "The list ends at \(listFrame.maxY) and the prompt box starts at \(boxFrame.minY)"
        )
        #expect(listFrame.minY >= 0, "The list is inside the window")

        // Eight commands are more than the list shows at once. The list ends after a whole
        // row: no command is cut in half.
        let contentHeight = try #require(list.documentView?.frame.height)
        #expect(contentHeight > listFrame.height, "The list scrolls to the commands it does not show")
        let padding: CGFloat = 4
        let spacing: CGFloat = 2
        let rowPitch = (contentHeight - 2 * padding + spacing) / CGFloat(Self.commands.count)
        let rowsShown = (listFrame.height - 2 * padding + spacing) / rowPitch
        #expect(rowsShown >= 4)
        #expect(abs(rowsShown - rowsShown.rounded()) < 0.05, "The list shows \(rowsShown) rows")
    }

    // MARK: A new conversation in a short dock

    private static let starterPrompts = (1...8).map { "Starter prompt \($0)" }

    @Test("The composer stays inside a dock that is shorter than a new conversation's prompts and feed")
    func composerStaysInsideAShortDock() async throws {
        let size = CGSize(width: 720, height: 520)
        let dockHeight: CGFloat = 220
        let harness = TranscriptHarness(
            size: size,
            bottomDock(height: dockHeight, starterPrompts: Self.starterPrompts, feedRows: 12)
        )
        defer { harness.close() }
        await harness.settle()

        let sendRow = try #require(harness.frameFromTop(ofMarker: Self.sendRow), "The composer shows its Send row")
        #expect(sendRow.maxY <= size.height - 8, "Send is at \(sendRow.maxY) in a window \(size.height) high")
        let box = try #require(harness.promptBox, "The composer has a prompt box")
        let boxFrame = harness.frameFromTop(of: box)
        #expect(boxFrame.minY >= size.height - dockHeight, "The prompt box is inside the dock")
        #expect(boxFrame.maxY <= sendRow.minY + 1, "The prompt box is above the Send row")
    }

    @Test("A new conversation scrolls when its prompts and feed are taller than the dock")
    func newConversationScrolls() async throws {
        let lastFeedRow = HostFeed.rowID(11)
        // The dock is tall enough to show a whole row of the feed whatever the composer's
        // height on this system, and much shorter than the prompts and the feed.
        let harness = TranscriptHarness(
            size: CGSize(width: 720, height: 620),
            bottomDock(height: 320, starterPrompts: Self.starterPrompts, feedRows: 12)
        )
        defer { harness.close() }
        await harness.settle()

        #expect(harness.contentHeight > harness.viewportHeight, "The prompts and feed are taller than the dock")
        #expect(harness.offset == 0, "A new conversation opens at its top")
        #expect(!harness.rowsInView.contains(lastFeedRow))
        try await harness.wheel(deltaY: -160) { harness.distanceFromLatest < 1 }
        #expect(harness.offset > 0, "The wheel moves the conversation")
        #expect(harness.distanceFromLatest < 1, "Scrolling reaches the end of the conversation")

        // The room a dock leaves the conversation depends on the system's control sizes, and
        // can be less than one row of the feed. So look for the row's lower edge, not its top.
        let lastRowTop = try #require(harness.markedRows[lastFeedRow], "The last row of the feed is laid out")
        let lastRowEnd = lastRowTop + HostFeed.rowHeight
        #expect(
            lastRowEnd > 0 && lastRowEnd <= harness.viewportHeight,
            "The last row of the feed ends at \(lastRowEnd) in a viewport \(harness.viewportHeight) high"
        )
    }

    // MARK: Tables

    private static let wideTable = """
    | Area | Now |
    | --- | --- |
    | Which harness runs a turn | The harness that reported the model. If it is not installed the turn fails with a reason. Another harness no longer answers for it. |
    | Effort | Passed to the harness when the model lists the chosen level. A model that lists none shows no effort menu. |
    """

    @Test("A table with long cells wraps its text to the panel's width")
    func wideTableWrapsToThePanel() async {
        let panelWidth: CGFloat = 296
        let height = NSHostingView(
            rootView: FerroMarkdownView(markdown: Self.wideTable, tokens: .dark).frame(width: panelWidth)
        ).fittingSize.height
        // Three rows of one line each are about 80 points high. Wrapped text needs more.
        #expect(height > 130, "The long cells wrap onto more lines, got a table \(height) high")

        let harness = TranscriptHarness(
            size: CGSize(width: 320, height: 420),
            VStack(spacing: 0) {
                FerroMarkdownView(markdown: Self.wideTable, tokens: .dark)
                    .padding(12)
                Spacer(minLength: 0)
            }
        )
        defer { harness.close() }
        await harness.settle()
        for scroll in harness.allScrollViews {
            let contentWidth = scroll.documentView?.frame.width ?? 0
            #expect(contentWidth <= scroll.frame.width + 1, "No part of the table is off to the side")
        }
    }

    @Test("A table with more columns than the panel has room for scrolls sideways at the narrowest column width")
    func tableOfManyColumnsScrollsSideways() async throws {
        let columns = 9
        let header = "| " + (1...columns).map { "Column \($0) heading" }.joined(separator: " | ") + " |"
        let rule = "| " + Array(repeating: "---", count: columns).joined(separator: " | ") + " |"
        let row = "| " + (1...columns).map { "A cell with enough words to need wrapping \($0)" }.joined(separator: " | ") + " |"
        let harness = TranscriptHarness(
            size: CGSize(width: 320, height: 420),
            VStack(spacing: 0) {
                FerroMarkdownView(markdown: [header, rule, row].joined(separator: "\n"), tokens: .dark)
                    .padding(12)
                Spacer(minLength: 0)
            }
        )
        defer { harness.close() }
        await harness.settle()

        let scroll = try #require(harness.allScrollViews.first, "A table that cannot fit scrolls sideways")
        let contentWidth = scroll.documentView?.frame.width ?? 0
        let narrowest = CGFloat(columns) * CGFloat(FerroTableColumnFit.minimumColumnWidth)
        #expect(abs(contentWidth - narrowest) <= 1, "Each column is as narrow as it may be, got \(contentWidth) for \(narrowest)")
        #expect(scroll.hasHorizontalScroller, "The table shows that it scrolls")
    }

    // MARK: The model menu

    @Test("The composer builds a model menu with a heading for each provider")
    func modelMenuWithProviderHeadings() {
        let grouped = [
            FerroComposerOption(id: "a", label: "Model A", group: "Provider one", isActive: true),
            FerroComposerOption(id: "b", label: "Model B", group: "Provider one"),
            FerroComposerOption(id: "c", label: "Model C", group: "Provider two"),
        ]
        for tokens in [FerroThemeTokens.dark, .light] {
            _ = FerroPromptComposer(
                draft: .constant(""),
                modelOptions: grouped,
                tokens: tokens,
                onSend: {},
                onStop: {}
            ).body
        }
        #expect(FerroComposerOptionSection.sections(of: grouped).map(\.title) == ["Provider one", "Provider two"])
    }
}
