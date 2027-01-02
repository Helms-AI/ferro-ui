import AppKit
import FerroUIKit
import SwiftUI
import Testing
@testable import FerroUIAssistant

@Suite("FerroChatThread scrolling", .serialized)
@MainActor
struct FerroChatThreadScrollTests {
    private static let atLatest: CGFloat = 2

    private func thread(
        _ messages: [FerroChatMessage],
        feedRows: Int = 0,
        openDisclosureIn openID: String? = nil
    ) -> some View {
        FerroChatThread(
            messages: messages,
            tokens: .dark,
            onExportMarkdown: { _ in },
            onClear: {},
            messageAttachment: { message in
                TranscriptRowMarker(id: message.id).frame(height: 1)
                if message.id == openID || message.id.hasPrefix("disclosure") {
                    HostDisclosure(isOpen: message.id == openID)
                }
            },
            trailingFeed: { HostFeed(rows: feedRows) }
        )
    }

    /// Opens a long conversation, lets it settle and returns the harness.
    private func openLongConversation(count: Int = 60) async -> (TranscriptHarness, [FerroChatMessage]) {
        let messages = TranscriptFixtures.conversation(count: count)
        let harness = TranscriptHarness(thread(messages))
        await harness.settle()
        return (harness, messages)
    }

    /// Scrolls up with the wheel, as a person does, and returns the offset the view rests at.
    private func scrollUp(_ harness: TranscriptHarness, by points: Int32 = 400) async -> CGFloat {
        harness.wheel(deltaY: points)
        await harness.settle()
        return harness.offset
    }

    // MARK: Opening

    @Test("A conversation opens at its latest message")
    func opensAtLatest() async {
        let (harness, _) = await openLongConversation()
        defer { harness.close() }
        #expect(harness.contentHeight > harness.viewportHeight * 3, "The conversation must be long enough to scroll")
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("The first messages of an empty transcript open at the latest message")
    func firstMessagesOpenAtLatest() async {
        let harness = TranscriptHarness(thread([]))
        defer { harness.close() }
        await harness.settle()
        harness.show(thread(TranscriptFixtures.conversation(count: 40)))
        await harness.settle()
        #expect(harness.contentHeight > harness.viewportHeight)
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("Switching to another conversation opens it at its latest message")
    func switchingConversationOpensAtLatest() async {
        let (harness, _) = await openLongConversation()
        defer { harness.close() }
        _ = await scrollUp(harness, by: 1_200)

        harness.show(thread(TranscriptFixtures.conversation(prefix: "other", count: 44)))
        await harness.settle()
        #expect(harness.contentHeight > harness.viewportHeight * 2)
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("A conversation is at its latest message from the first frame, without a scroll into place")
    func opensWithoutAScrollIntoPlace() async {
        let (harness, _) = await openLongConversation()
        defer { harness.close() }
        _ = await scrollUp(harness, by: 1_200)

        // Each frame of the next conversation is either not laid out yet or already at its end.
        harness.show(thread(TranscriptFixtures.conversation(prefix: "other", count: 44)))
        var framesAwayFromLatest = 0
        var framesLaidOut = 0
        for _ in 0..<25 {
            try? await Task.sleep(for: .milliseconds(8))
            guard harness.rowsInView.contains(where: { $0.hasPrefix("other") }) else { continue }
            framesLaidOut += 1
            if harness.distanceFromLatest > Self.atLatest {
                framesAwayFromLatest += 1
            }
        }
        #expect(framesLaidOut > 0, "The other conversation was shown")
        #expect(framesAwayFromLatest == 0, "The conversation was seen away from its end for \(framesAwayFromLatest) frames")
    }

    // MARK: Following

    @Test("While following, a streamed reply, a new message and the trailing feed stay in view")
    func followsNewContent() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }

        for lines in [1, 4, 9, 20] {
            harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: lines)]))
            await harness.settle()
            #expect(harness.distanceFromLatest <= Self.atLatest, "Streamed reply of \(lines) lines")
        }

        let finished = messages + [TranscriptFixtures.reply(id: "reply", lines: 20, streaming: false)]
        harness.show(thread(finished, feedRows: 3))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest, "Trailing feed appeared")

        harness.show(thread(finished, feedRows: 9))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest, "Trailing feed grew")
    }

    @Test("While following, thinking text and tool rows stay in view")
    func followsThinkingAndToolRows() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }

        for paragraphs in [2, 8, 16] {
            harness.show(thread(messages + [TranscriptFixtures.thinkingReply(id: "reply", paragraphs: paragraphs)]))
            await harness.settle()
            #expect(harness.distanceFromLatest <= Self.atLatest, "Thinking text of \(paragraphs) paragraphs")
        }
        for tools in [1, 3, 6] {
            harness.show(thread(messages + [TranscriptFixtures.toolReply(id: "reply", tools: tools)]))
            await harness.settle()
            #expect(harness.distanceFromLatest <= Self.atLatest, "\(tools) tool rows")
        }
    }

    @Test("A streamed chunk is in view at once, without an animated scroll")
    func streamedChunkLandsAtOnce() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        let before = harness.contentHeight

        harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: 30)]))
        // An animated scroll takes many frames to reach the end. Without one, the end is in
        // view as soon as the content has grown.
        var samplesBehind = 0
        for _ in 0..<20 {
            try? await Task.sleep(for: .milliseconds(8))
            if harness.contentHeight > before, harness.distanceFromLatest > Self.atLatest {
                samplesBehind += 1
            }
        }
        #expect(harness.contentHeight > before + 400, "The reply must be long enough to need a scroll")
        #expect(samplesBehind <= 2, "The view trailed the end for \(samplesBehind) of 20 samples")
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("While following, a shorter viewport keeps the latest message in view")
    func followsThroughShorterViewport() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        // A growing composer or a resized dock takes height from the transcript.
        harness.resize(to: CGSize(width: 320, height: 300), thread(messages))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)

        harness.resize(to: CGSize(width: 320, height: 460), thread(messages))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    // MARK: Scrolled up

    @Test("After the person scrolls up, nothing moves the view")
    func scrolledUpStaysPut() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        let resting = await scrollUp(harness)
        #expect(harness.distanceFromLatest > 100)

        for lines in [1, 6, 18] {
            harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: lines)]))
            await harness.settle()
            #expect(abs(harness.offset - resting) <= 1, "Streamed reply of \(lines) lines moved the view")
        }

        harness.show(thread(messages + [TranscriptFixtures.thinkingReply(id: "reply", paragraphs: 12)]))
        await harness.settle()
        #expect(abs(harness.offset - resting) <= 1, "Thinking text moved the view")

        harness.show(thread(messages + [TranscriptFixtures.toolReply(id: "reply", tools: 5)]))
        await harness.settle()
        #expect(abs(harness.offset - resting) <= 1, "Tool rows moved the view")

        let grown = messages + [TranscriptFixtures.reply(id: "reply", lines: 18, streaming: false)]
        harness.show(thread(grown + [TranscriptFixtures.reply(id: "second", lines: 3)], feedRows: 6))
        await harness.settle()
        #expect(abs(harness.offset - resting) <= 1, "A new message and the trailing feed moved the view")

        harness.resize(to: CGSize(width: 320, height: 340), thread(grown, feedRows: 6))
        await harness.settle()
        #expect(abs(harness.offset - resting) <= 1, "A shorter viewport moved the view")
    }

    @Test("Scrolling up while a reply streams stops following")
    func scrollingUpDuringAStreamStopsFollowing() async throws {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }

        var resting: CGFloat = 0
        for lines in 1...24 {
            harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: lines)]))
            if lines == 8 {
                harness.layOutBeforeDrawing()
                let beforeWheel = harness.offset
                let fullHeight = harness.viewportHeight
                try await harness.wheel(deltaY: 160) { harness.offset < beforeWheel }
                try #require(harness.offset < beforeWheel, "The wheel moves the transcript up during the reply")
                try #require(harness.viewportHeight < fullHeight, "The Latest bar takes its space")
            }
            try await Task.sleep(for: .milliseconds(25))
            if lines == 9 {
                resting = harness.offset
            }
        }
        await harness.settle()
        #expect(harness.distanceFromLatest > 300, "The rest of the reply arrived below")
        #expect(abs(harness.offset - resting) <= 1, "The stream moved the view after the person scrolled up")
    }

    @Test("Scrolling up without the wheel, as keyboard and assistive scrolling do, stops following")
    func scrollingUpWithoutWheelStopsFollowing() async throws {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        let scrollView = try #require(harness.scrollView)
        let fullHeight = scrollView.frame.height

        let target = harness.offset - 500
        scrollView.contentView.scroll(to: NSPoint(x: 0, y: target))
        scrollView.reflectScrolledClipView(scrollView.contentView)
        await harness.settle()
        #expect(abs(harness.offset - target) <= 1, "The transcript stays where it was put")
        #expect((harness.scrollView?.frame.height ?? 0) < fullHeight, "The Latest control shows")

        harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: 12)]))
        await harness.settle()
        #expect(abs(harness.offset - target) <= 1, "New content does not move it")
    }

    // MARK: The Latest control

    @Test("The Latest control takes its own space, and only while scrolled up")
    func latestControlClaimsSpace() async {
        let (harness, _) = await openLongConversation()
        defer { harness.close() }
        let fullHeight = harness.scrollView?.frame.height ?? 0
        #expect(fullHeight > 0)

        _ = await scrollUp(harness)
        let withControl = harness.scrollView?.frame.height ?? 0
        #expect(fullHeight - withControl >= 20, "The control must take height from the transcript, not cover it")
        #expect(fullHeight - withControl <= 44, "The control is one quiet row")

        harness.wheel(deltaY: -4_000)
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
        #expect(harness.scrollView?.frame.height == fullHeight, "The control leaves once the latest message is in view")
    }

    @Test("The Latest control says when new content arrived below, and only then")
    func latestControlSaysWhenContentArrived() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        let fullHeight = harness.scrollView?.frame.height ?? 0
        _ = await scrollUp(harness)
        let barHeight = fullHeight - (harness.scrollView?.frame.height ?? 0)
        #expect(barHeight >= 20)
        // The notice is the only thing in the bar drawn in the accent color.
        let accent = FerroThemeTokens.dark.accent
        #expect(!harness.bottomStrip(height: barHeight, showsHueOf: accent), "Nothing arrived yet")

        harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: 6)]))
        await harness.settle()
        #expect(harness.bottomStrip(height: barHeight, showsHueOf: accent), "A reply arrived below")

        harness.wheel(deltaY: -8_000)
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
        _ = await scrollUp(harness)
        #expect(!harness.bottomStrip(height: barHeight, showsHueOf: accent), "The person has seen it")
    }

    @Test("Scrolling back to the end by hand follows again")
    func scrollingBackFollowsAgain() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        _ = await scrollUp(harness)

        harness.wheel(deltaY: -4_000)
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)

        harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: 12)]))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("Pressing Latest goes to the end and follows again")
    func pressingLatestFollowsAgain() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        let fullHeight = harness.scrollView?.frame.height ?? 0
        _ = await scrollUp(harness)
        let barHeight = fullHeight - (harness.scrollView?.frame.height ?? 0)
        #expect(barHeight >= 20)

        // The control is the button at the trailing end of the bar under the transcript.
        harness.click(x: harness.size.width - 40, yFromBottom: barHeight / 2)
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
        #expect(harness.scrollView?.frame.height == fullHeight)

        harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: 12)]))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("Pressing Latest from far above the end shows the latest messages")
    func pressingLatestFromFarAboveShowsLatest() async throws {
        // A dock as large as a real one, and rows of very different heights.
        let messages = TranscriptFixtures.unevenConversation(count: 90)
        let last = try #require(messages.last)
        let harness = TranscriptHarness(size: CGSize(width: 460, height: 700), thread(messages, feedRows: 8))
        defer { harness.close() }
        await harness.settle()
        let fullHeight = harness.scrollView?.frame.height ?? 0
        #expect(harness.contentHeight > harness.viewportHeight * 3)

        // By the page, as assistive scrolling does, to the top of what is laid out.
        for _ in 0..<8 {
            harness.page(up: true)
            await harness.settle()
        }
        let barHeight = fullHeight - (harness.scrollView?.frame.height ?? 0)
        #expect(barHeight >= 20)
        #expect(harness.offset <= 1, "The view is at the top of the page")
        #expect(!harness.rowsInView.contains(last.id))

        harness.click(x: harness.size.width - 40, yFromBottom: barHeight / 2)
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
        #expect(harness.rowsInView.contains(last.id), "The latest message is drawn, not only scrolled to")
        #expect(harness.drawsContent(inBottom: 300), "The end of the transcript is not blank")
    }

    @Test("A dock the host builds on another screen draws the latest messages, also after Latest")
    func dockBuiltOnAnotherScreenDrawsLatest() async throws {
        let messages = TranscriptFixtures.unevenConversation(count: 90)
        let last = try #require(messages.last)
        let size = CGSize(width: 900, height: 760)
        let harness = TranscriptHarness(size: size, ScreenSwitchingHost(messages: messages, showsOwnDock: false))
        defer { harness.close() }
        await harness.settle()

        harness.show(ScreenSwitchingHost(messages: messages, showsOwnDock: true))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
        #expect(harness.rowsInView.contains(last.id), "The new dock opens with its latest message drawn")
        #expect(harness.drawsContent(inBottom: 300), "The new dock does not open blank")

        let fullHeight = harness.scrollView?.frame.height ?? 0
        _ = await scrollUp(harness, by: 60)
        let barHeight = fullHeight - (harness.scrollView?.frame.height ?? 0)
        #expect(barHeight >= 20)
        #expect(harness.drawsContent(inBottom: 300), "Scrolled up, the transcript is not blank")

        harness.clickTrailingEndUnderTranscript(barHeight: barHeight)
        await harness.settle()
        #expect(harness.scrollView?.frame.height == fullHeight, "The Latest bar is gone")
        #expect(harness.distanceFromLatest <= Self.atLatest)
        #expect(harness.rowsInView.contains(last.id), "The latest message is drawn after Latest")
        #expect(harness.drawsContent(inBottom: 300), "The transcript is not blank after Latest")
    }

    @Test("Conversations with rows of any height open with their latest row drawn")
    func unevenConversationsOpenDrawn() async throws {
        // The same shapes on every run. A transcript that guesses its length rests below
        // every row for about half of them, at an end that is only guessed.
        var generator = SeededGenerator(seed: 2026)
        var failures: [String] = []
        for round in 0..<10 {
            let messages = TranscriptFixtures.randomConversation(prefix: "r\(round)-", using: &generator)
            let feedRows = Int.random(in: 0...8, using: &generator)
            let height = CGFloat(Int.random(in: 500...900, using: &generator))
            let lastID = feedRows > 0 ? HostFeed.rowID(feedRows - 1) : try #require(messages.last).id

            let size = CGSize(width: 900, height: height)
            let harness = TranscriptHarness(size: size, ScreenSwitchingHost(messages: messages, showsOwnDock: false))
            await harness.settle()
            harness.show(ScreenSwitchingHost(messages: messages, showsOwnDock: true, feedRows: feedRows))
            await harness.settle()

            let atLatest = harness.distanceFromLatest <= Self.atLatest
            let lastIsInView = harness.rowsInView.contains(lastID)
            let drawn = harness.drawsContent(inBottom: 200)
            if !atLatest || !lastIsInView || !drawn {
                failures.append(
                    "round \(round): \(messages.count) messages, \(feedRows) feed rows, at latest \(atLatest), "
                        + "last row in view \(lastIsInView), drawn \(drawn)"
                )
            }
            harness.close()
        }
        #expect(failures.isEmpty, "\(failures.joined(separator: "\n"))")
    }

    // MARK: Long conversations

    /// Opens a conversation of several pages in a dock as large as a real one.
    private func openSeveralPages() async -> (TranscriptHarness, [FerroChatMessage]) {
        let messages = TranscriptFixtures.unevenConversation(count: 90)
        let harness = TranscriptHarness(size: CGSize(width: 460, height: 700), thread(messages))
        await harness.settle()
        return (harness, messages)
    }

    /// Scrolls to the top of what is laid out, where the button that shows earlier messages is.
    private func scrollToEarlierBar(_ harness: TranscriptHarness) async {
        harness.wheel(deltaY: 200_000)
        await harness.settle()
    }

    /// Scrolls to the top of what is laid out and presses the button that shows earlier messages.
    private func showEarlier(_ harness: TranscriptHarness) async {
        await scrollToEarlierBar(harness)
        harness.clickTrailingEndOfFirstRow()
        await harness.settle()
    }

    @Test("A long conversation lays out its latest page, and new messages do not move where it starts")
    func longConversationLaysOutLatestPage() async throws {
        let (harness, messages) = await openSeveralPages()
        defer { harness.close() }
        let laidOut = harness.markedRows
        #expect(laidOut.count >= 8 && laidOut.count < 40, "A page, not all 90 messages: \(laidOut.count)")
        #expect(laidOut["u89"] != nil, "The latest message is laid out")
        #expect(laidOut["u0"] == nil, "The first message is not")
        #expect(harness.contentHeight > harness.viewportHeight * 3, "A page is several screens long")
        #expect(harness.distanceFromLatest <= Self.atLatest)

        let first = try #require(messages.first { laidOut[$0.id] != nil })
        harness.show(thread(messages + [TranscriptFixtures.reply(id: "reply", lines: 4, streaming: false)]))
        await harness.settle()
        let grown = harness.markedRows
        #expect(grown.count == laidOut.count + 1)
        #expect(grown[first.id] != nil, "The page still starts at the same message")
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("Showing earlier messages lays out one more page and leaves the message being read where it is")
    func showingEarlierKeepsPlace() async throws {
        let (harness, messages) = await openSeveralPages()
        defer { harness.close() }
        let fullHeight = harness.scrollView?.frame.height ?? 0
        let firstIndex = try #require(messages.firstIndex { harness.markedRows[$0.id] != nil })
        try #require(firstIndex > 0, "Earlier messages are not laid out")

        await scrollToEarlierBar(harness)
        let before = harness.markedRows
        let placeBefore = try #require(before[messages[firstIndex].id])
        harness.clickTrailingEndOfFirstRow()
        await harness.settle()

        let after = harness.markedRows
        #expect(after.count > before.count, "More messages are laid out")
        #expect(after.count < messages.count, "One page more, not the whole conversation")

        // The message that was first has not moved, and the earlier ones are above it.
        let place = try #require(after[messages[firstIndex].id])
        #expect(abs(place - placeBefore) <= 1, "It moved from \(placeBefore) pt to \(place) pt below the top of the view")
        let earlier = try #require(after[messages[firstIndex - 1].id], "The message before the page is laid out now")
        #expect(earlier < place)
        let newFirst = try #require(messages.first { after[$0.id] != nil })
        #expect((after[newFirst.id] ?? 0) < 0, "The start of the earlier page is a scroll away, above")
        #expect((harness.scrollView?.frame.height ?? 0) < fullHeight, "The transcript still does not follow")
        #expect(harness.drawsContent(inBottom: 300))
    }

    @Test("Sending a prompt starts over at the latest page")
    func promptStartsOverAtLatestPage() async throws {
        let (harness, messages) = await openSeveralPages()
        defer { harness.close() }
        let page = harness.markedRows.count
        await showEarlier(harness)
        let extended = harness.markedRows
        #expect(extended.count > page)
        let firstExtended = try #require(messages.first { extended[$0.id] != nil })

        harness.show(thread(messages + [TranscriptFixtures.prompt(id: "prompt")]))
        await harness.settle()
        let afterPrompt = harness.markedRows
        #expect(afterPrompt.count < extended.count)
        #expect(afterPrompt[firstExtended.id] == nil, "The earlier page is no longer laid out")
        #expect(harness.rowsInView.contains("prompt"))
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("A search finds a message that is not laid out")
    func searchFindsMessagesOutsideThePage() async {
        let (harness, _) = await openSeveralPages()
        defer { harness.close() }
        #expect(harness.markedRows["u3"] == nil, "Message 3 is on an earlier page")

        // Only message 3 says "answer 3,".
        let fieldY = harness.size.height - 18
        #expect(harness.type("answer 3,", intoFieldAtX: 110, yFromBottom: fieldY), "The search field takes the typing")
        await harness.settle()
        #expect(harness.rowsInView == ["u3"])
    }

    @Test("Sending a prompt while scrolled up goes to the end and follows again")
    func promptGoesToLatest() async {
        let (harness, messages) = await openLongConversation()
        defer { harness.close() }
        _ = await scrollUp(harness)

        let sent = messages + [TranscriptFixtures.prompt(id: "prompt")]
        harness.show(thread(sent))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)

        harness.show(thread(sent + [TranscriptFixtures.reply(id: "reply", lines: 10)]))
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    // MARK: Search

    @Test("A search shows its latest match, without the trailing feed, and clearing it returns to the latest message")
    func searchShowsLatestMatch() async {
        // Every sixth message mentions the word searched for.
        let messages = TranscriptFixtures.conversation(count: 60).map { message in
            guard let index = Int(message.id.dropFirst()), index.isMultiple(of: 6) else { return message }
            return FerroChatMessage(
                id: message.id,
                role: message.role,
                author: message.author,
                bodyMarkdown: message.bodyMarkdown + "\n\nThis one mentions the harbour."
            )
        }
        let harness = TranscriptHarness(thread(messages, feedRows: 6))
        defer { harness.close() }
        await harness.settle()
        let fullHeight = harness.contentHeight
        _ = await scrollUp(harness, by: 1_500)
        #expect(harness.distanceFromLatest > 400)

        // The search field is the first control of the transcript's toolbar.
        let fieldY = harness.size.height - 18
        #expect(harness.type("harbour", intoFieldAtX: 110, yFromBottom: fieldY), "The search field takes the typing")
        await harness.settle()
        #expect(harness.contentHeight < fullHeight * 0.6, "Only the matches are listed")
        #expect(harness.contentHeight > harness.viewportHeight, "The matches must be long enough to scroll")
        #expect(harness.distanceFromLatest <= Self.atLatest, "The latest match is in view")
        #expect(harness.rowsInView.contains("m54"), "The latest match is message 54")

        harness.type("no such word", intoFieldAtX: 110, yFromBottom: fieldY)
        await harness.settle()
        #expect(harness.contentHeight < 80, "No match leaves one line, and the trailing feed stays hidden")

        harness.type("", intoFieldAtX: 110, yFromBottom: fieldY)
        await harness.settle()
        #expect(abs(harness.contentHeight - fullHeight) < fullHeight * 0.5, "The whole conversation is listed again")
        #expect(harness.contentHeight > harness.viewportHeight * 3)
        #expect(harness.distanceFromLatest <= Self.atLatest, "Clearing the search returns to the latest message")
    }

    // MARK: Disclosures the person opens

    @Test("A disclosure a host view opens for the person while following stays where it is")
    func openedDisclosureStaysPut() async {
        let messages = TranscriptFixtures.conversation(count: 40)
            + [FerroChatMessage(id: "disclosure", role: .assistant, author: "Assistant", bodyMarkdown: "Done.")]
        let harness = TranscriptHarness(thread(messages))
        defer { harness.close() }
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
        let resting = harness.offset
        let fullHeight = harness.scrollView?.frame.height ?? 0

        harness.show(thread(messages, openDisclosureIn: "disclosure"))
        await harness.waitUntilShorter(than: fullHeight)
        #expect(abs(harness.offset - resting) <= 1, "Opening a disclosure must not scroll the transcript")
        #expect(harness.distanceFromLatest > 400)
        #expect((harness.scrollView?.frame.height ?? 0) < fullHeight, "The end is out of view, so the Latest control shows")
    }

    /// Opens the first disclosure of a transcript's only message with a click and checks that
    /// the transcript did not move. The header of that disclosure is the second line of the
    /// message, about 88 pt under the top of the thread.
    private func openFirstDisclosure(of message: FerroChatMessage) async {
        let harness = TranscriptHarness(thread([message]))
        defer { harness.close() }
        await harness.settle()
        let closedHeight = harness.contentHeight
        let fullHeight = harness.scrollView?.frame.height ?? 0
        #expect(closedHeight < harness.viewportHeight, "Closed, the message fits the viewport")
        #expect(harness.offset == 0)

        harness.click(x: 60, yFromBottom: harness.size.height - 88)
        await harness.waitUntilShorter(than: fullHeight)
        #expect(harness.contentHeight > harness.viewportHeight + 200, "Open, the message is taller than the viewport")
        #expect(harness.offset == 0, "The header the person pressed must stay under the pointer")
        #expect((harness.scrollView?.frame.height ?? 0) < fullHeight, "The end is out of view, so the Latest control shows")
    }

    @Test("A reasoning trace the person opens while following stays where it is")
    func openedReasoningStaysPut() async {
        await openFirstDisclosure(of: FerroChatMessage(
            id: "reasoned",
            role: .assistant,
            author: "Assistant",
            bodyMarkdown: "Done.",
            thinkingMarkdown: (0..<30).map { "Thought \($0)" }.joined(separator: "\n\n"),
            thinkingMs: 1_200
        ))
    }

    @Test("A tool call the person opens while following stays where it is")
    func openedToolCallStaysPut() async {
        await openFirstDisclosure(of: FerroChatMessage(
            id: "tooled",
            role: .assistant,
            author: "Assistant",
            bodyMarkdown: "Done.",
            toolCalls: [
                FerroChatToolTrace(
                    id: "t1",
                    toolName: "read_file",
                    status: .succeeded,
                    inputJSON: (0..<24).map { "\"input \($0)\"" }.joined(separator: ",\n"),
                    outputJSON: (0..<24).map { "\"output \($0)\"" }.joined(separator: ",\n")
                ),
            ]
        ))
    }

    // MARK: Hosts

    @Test("A transcript a host keeps alive behind another tab keeps its place")
    func keptAliveTranscriptKeepsItsPlace() async {
        let messages = TranscriptFixtures.conversation(count: 60)
        let harness = TranscriptHarness(
            size: CGSize(width: 360, height: 480),
            TabbedHost(selection: 0, messages: messages)
        )
        defer { harness.close() }
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)
        let resting = await scrollUp(harness, by: 700)
        #expect(harness.distanceFromLatest > 400)

        harness.show(TabbedHost(selection: 1, messages: messages))
        await harness.settle()
        #expect(harness.scrollView == nil, "The other tab is showing")

        harness.show(TabbedHost(selection: 0, messages: messages))
        await harness.settle()
        #expect(abs(harness.offset - resting) <= 1, "Coming back to the tab must not move the transcript")

        harness.show(TabbedHost(selection: 0, messages: messages + [TranscriptFixtures.reply(id: "reply", lines: 12)]))
        await harness.settle()
        #expect(abs(harness.offset - resting) <= 1, "It is still scrolled up, so new content does not move it")
    }

    @Test("A dock that is collapsed and reopened shows the latest message")
    func reopenedDockShowsLatest() async {
        let messages = TranscriptFixtures.conversation(count: 60)
        let harness = TranscriptHarness(size: CGSize(width: 520, height: 560), DockHost(messages: messages))
        defer { harness.close() }
        await harness.settle()
        #expect(harness.contentHeight > harness.viewportHeight * 3)
        #expect(harness.distanceFromLatest <= Self.atLatest)

        harness.show(DockHost(messages: messages, collapsed: true))
        await harness.settle()
        #expect(harness.scrollView == nil, "The dock is collapsed")

        let grown = messages + [TranscriptFixtures.reply(id: "reply", lines: 12, streaming: false)]
        harness.show(DockHost(messages: grown))
        await harness.settle()
        #expect(harness.contentHeight > harness.viewportHeight * 3)
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("Resizing the dock and a prompt for approval keep the latest message in view")
    func dockChangesKeepLatestInView() async {
        let messages = TranscriptFixtures.conversation(count: 60)
        let harness = TranscriptHarness(size: CGSize(width: 640, height: 560), DockHost(messages: messages))
        defer { harness.close() }
        await harness.settle()
        #expect(harness.distanceFromLatest <= Self.atLatest)

        for width in [280.0, 460.0, 320.0] {
            harness.show(DockHost(messages: messages, width: width))
            await harness.settle()
            #expect(harness.distanceFromLatest <= Self.atLatest, "Dock \(Int(width)) pt wide")
        }

        let viewport = harness.viewportHeight
        let approval = FerroToolApprovalItem(
            id: "approval",
            title: "Run check",
            toolName: "shell_exec",
            arguments: [FerroToolApprovalArg(key: "cmd", value: "swift test")]
        )
        harness.show(DockHost(messages: messages, approvals: [approval]))
        await harness.settle()
        #expect(harness.viewportHeight < viewport - 40, "The approval prompt takes height from the transcript")
        #expect(harness.distanceFromLatest <= Self.atLatest)
    }

    @Test("Resizing the dock while scrolled up keeps the message being read in view")
    func dockResizeKeepsTheMessageBeingRead() async throws {
        // Messages of different lengths, so that a width change moves rows by different amounts.
        let messages = TranscriptFixtures.conversation(count: 60).enumerated().map { index, message in
            FerroChatMessage(
                id: message.id,
                role: message.role,
                author: message.author,
                bodyMarkdown: (0...(index % 5)).map { _ in message.bodyMarkdown }.joined(separator: "\n\n")
            )
        }
        let harness = TranscriptHarness(size: CGSize(width: 320, height: 520), thread(messages))
        defer { harness.close() }
        await harness.settle()
        _ = await scrollUp(harness, by: 2_400)
        #expect(harness.distanceFromLatest > 1_500)
        // The message whose end is nearest the middle of the viewport.
        let middle = harness.viewportHeight / 2
        let inView = harness.rowsInView
        let reading = try #require(
            harness.markedRows
                .filter { inView.contains($0.key) }
                .min { abs($0.value - middle) < abs($1.value - middle) }?
                .key
        )

        for width in [460.0, 280.0, 320.0] {
            harness.resize(to: CGSize(width: width, height: 520), thread(messages))
            // No frame may show the message somewhere else: it is back in place when the
            // layout pass ends, not a turn of the run loop later. Some systems lay out in
            // the pass that is forced here and some a turn later, so each turn is looked at.
            var framesOutOfView = 0
            for _ in 0..<20 {
                harness.layOutBeforeDrawing()
                if !harness.rowsInView.contains(reading) {
                    framesOutOfView += 1
                }
                try? await Task.sleep(for: .milliseconds(5))
            }
            #expect(framesOutOfView == 0, "\(reading) was out of the viewport for a frame at \(Int(width)) pt")
            await harness.settle()
            #expect(harness.rowsInView.contains(reading), "\(reading) left the viewport at \(Int(width)) pt")
            #expect(harness.distanceFromLatest > 1_000, "Still scrolled up at \(Int(width)) pt")
        }
    }

    // MARK: Scroll areas inside the transcript

    @Test("A vertical wheel over a code block or a table scrolls the transcript")
    func verticalWheelOverNestedScrollAreas() async throws {
        // Each piece has a stated type: one long concatenation takes the compiler too long to check.
        let wide = String(repeating: "let value = compute(a, b, c) + another(d, e, f) ", count: 6)
        let codeLines: [String] = (0..<10).map { "\($0): \(wide)" }
        let code: String = "```swift\n\(codeLines.joined(separator: "\n"))\n```"

        let columns: [String] = (0..<14).map { "Column \($0)" }
        let header: String = "| \(columns.joined(separator: " | ")) |"
        let divider: String = "|\(String(repeating: " --- |", count: columns.count))"
        let rows: [String] = (0..<8).map { (row: Int) -> String in
            let cells: [String] = columns.map { "\($0) row \(row)" }
            return "| \(cells.joined(separator: " | ")) |"
        }
        let table: String = ([header, divider] + rows).joined(separator: "\n")

        for (name, block) in [("code block", code), ("table", table)] {
            let messages = TranscriptFixtures.conversation(count: 30)
                + [FerroChatMessage(id: "wide", role: .assistant, author: "Assistant", bodyMarkdown: block)]
            let harness = TranscriptHarness(thread(messages))
            defer { harness.close() }
            await harness.settle()
            #expect(harness.distanceFromLatest <= Self.atLatest)
            let nested = try #require(
                harness.nestedScrollViews.first { ($0.documentView?.frame.width ?? 0) > $0.frame.width + 100 },
                "The \(name) scrolls sideways"
            )

            let before = harness.offset
            #expect(harness.wheel(deltaY: 180, overMiddleOf: nested))
            await harness.settle()
            #expect(harness.offset <= before - 150, "The \(name) kept a vertical wheel to itself")
        }
    }
}

@Suite("Transcript controls", .serialized)
@MainActor
struct TranscriptControlTests {
    @Test("The Latest bar fits the narrowest dock and keeps one height")
    func latestBarFitsNarrowDock() {
        for tokens in [FerroThemeTokens.dark, .light] {
            let quiet = NSHostingView(
                rootView: FerroTranscriptLatestBar(hasNewContent: false, tokens: tokens, onLatest: {})
            ).fittingSize
            let withNews = NSHostingView(
                rootView: FerroTranscriptLatestBar(hasNewContent: true, tokens: tokens, onLatest: {})
            ).fittingSize
            #expect(withNews.width <= 280, "The full label must fit a 280 pt dock (needs \(withNews.width))")
            #expect(quiet.width <= withNews.width)
            #expect(abs(quiet.height - withNews.height) < 0.5, "The bar must not change height when news arrives")
            #expect(withNews.height <= 40)

            let narrow = NSHostingView(
                rootView: FerroTranscriptLatestBar(hasNewContent: true, tokens: tokens, onLatest: {})
                    .frame(width: 150)
            ).fittingSize
            #expect(abs(narrow.height - withNews.height) < 0.5, "A narrow bar drops words, it does not wrap or clip")
        }
    }

    @Test("Pressing the Latest bar's button calls its action")
    func latestBarButton() async {
        var presses = 0
        let harness = TranscriptHarness(
            size: CGSize(width: 280, height: 30),
            FerroTranscriptLatestBar(hasNewContent: true, tokens: .dark, onLatest: { presses += 1 })
        )
        defer { harness.close() }
        try? await Task.sleep(for: .milliseconds(150))
        harness.click(x: 280 - 40, yFromBottom: 15)
        try? await Task.sleep(for: .milliseconds(150))
        #expect(presses == 1)
    }

    @Test("A tool call the person opens reports it to the transcript")
    func toolCallReportsOpening() async {
        var opened = 0
        let trace = FerroChatToolTrace(
            id: "t1",
            toolName: "read_file",
            status: .succeeded,
            inputJSON: "{\"path\":\"a\"}",
            outputJSON: "{\"ok\":true}"
        )
        let harness = TranscriptHarness(
            size: CGSize(width: 320, height: 300),
            VStack(spacing: 0) {
                FerroToolCallCard(trace: trace, tokens: .dark)
                Spacer(minLength: 0)
            }
            .environment(\.ferroTranscriptDisclosure, FerroTranscriptDisclosure { _ in opened += 1 })
        )
        defer { harness.close() }
        try? await Task.sleep(for: .milliseconds(150))

        harness.click(x: 100, yFromBottom: 300 - 15)
        try? await Task.sleep(for: .milliseconds(300))
        #expect(opened == 1, "Opening reports once")

        harness.click(x: 100, yFromBottom: 300 - 15)
        try? await Task.sleep(for: .milliseconds(300))
        #expect(opened == 1, "Closing does not report")
    }
}
