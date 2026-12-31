import Foundation
import Testing
@testable import FerroUIKit

/// A viewport 400 pt tall over 2 000 pt of content, `distance` points above the end.
private func viewport(
    fromLatest distance: Double,
    content: Double = 2_000,
    height: Double = 400
) -> FerroTranscriptViewport {
    FerroTranscriptViewport(
        contentHeight: content,
        viewportHeight: height,
        offset: content - height - distance
    )
}

/// A follow state that has opened a transcript and measured it at the latest message.
private func followingAtLatest() -> FerroTranscriptFollow {
    var follow = FerroTranscriptFollow()
    #expect(follow.handle(.opened) == .scrollToLatest)
    #expect(follow.handle(.viewportChanged(viewport(fromLatest: 0), by: .layout)) == nil)
    return follow
}

/// A follow state after the person scrolled up 300 pt from the latest message.
private func scrolledUp() -> FerroTranscriptFollow {
    var follow = followingAtLatest()
    #expect(follow.handle(.viewportChanged(viewport(fromLatest: 300), by: .person())) == nil)
    return follow
}

@Suite("FerroTranscriptFollow")
struct FerroTranscriptFollowTests {
    // MARK: Viewport

    @Test("Viewport measures how far it is above the end of the content")
    func viewportDistance() {
        #expect(viewport(fromLatest: 0).distanceFromLatest == 0)
        #expect(viewport(fromLatest: 120).distanceFromLatest == 120)
        // Overscrolled past the end (elastic bounce) and content shorter than the viewport both count as the end.
        #expect(FerroTranscriptViewport(contentHeight: 2_000, viewportHeight: 400, offset: 1_640).distanceFromLatest == 0)
        #expect(FerroTranscriptViewport(contentHeight: 120, viewportHeight: 400, offset: 0).distanceFromLatest == 0)
    }

    // MARK: Opening

    @Test("A new state follows and shows no Latest control")
    func startsFollowing() {
        let follow = FerroTranscriptFollow()
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
        #expect(!follow.hasNewContentBelow)
    }

    @Test("Opening a transcript goes to the latest message and follows")
    func openingGoesToLatest() {
        var follow = scrolledUp()
        #expect(follow.handle(.contentArrived) == nil)
        #expect(follow.hasNewContentBelow)

        #expect(follow.handle(.opened) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
        #expect(!follow.hasNewContentBelow)
    }

    @Test("The first measurement after opening goes to the latest message when it is not in view")
    func firstMeasurementAfterOpeningPins() {
        var follow = FerroTranscriptFollow()
        #expect(follow.handle(.opened) == .scrollToLatest)
        // The scroll view first lays out at the top of a long transcript.
        #expect(follow.handle(.viewportChanged(viewport(fromLatest: 1_600), by: .layout)) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
    }

    // MARK: Following

    @Test("While following, new content keeps the latest message in view")
    func followingPinsOnNewContent() {
        var follow = followingAtLatest()
        #expect(follow.handle(.contentArrived) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(!follow.hasNewContentBelow)
    }

    @Test("While following, content growth is not mistaken for the person scrolling up")
    func growthIsNotAPersonScroll() {
        var follow = followingAtLatest()
        // The content grew by 180 pt; the offset did not move.
        let grown = FerroTranscriptViewport(contentHeight: 2_180, viewportHeight: 400, offset: 1_600)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
    }

    @Test("While following, a shorter viewport keeps the latest message in view")
    func shorterViewportPins() {
        var follow = followingAtLatest()
        // The composer grew by 60 pt, so the viewport lost 60 pt at its bottom edge.
        let shorter = FerroTranscriptViewport(contentHeight: 2_000, viewportHeight: 340, offset: 1_600)
        #expect(follow.handle(.viewportChanged(shorter, by: .layout)) == .scrollToLatest)
        #expect(follow.isFollowing)
    }

    @Test("Content that is measured again and moves the offset up is not the person scrolling")
    func remeasuredContentIsNotAPersonScroll() {
        var follow = followingAtLatest()
        // Rows above were measured again: the content lost 150 pt, the offset moved up with
        // it, and a row at the end grew by 60 pt in the same pass.
        let remeasured = FerroTranscriptViewport(contentHeight: 1_910, viewportHeight: 400, offset: 1_450)
        #expect(follow.handle(.viewportChanged(remeasured, by: .layout)) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
    }

    @Test("A scroll the view made itself is not mistaken for the person scrolling")
    func ownScrollIsNotAPersonScroll() {
        var follow = followingAtLatest()
        let grown = FerroTranscriptViewport(contentHeight: 2_300, viewportHeight: 400, offset: 1_600)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == .scrollToLatest)
        // The scroll lands in steps: every step moves towards the latest message.
        let halfway = FerroTranscriptViewport(contentHeight: 2_300, viewportHeight: 400, offset: 1_750)
        #expect(follow.handle(.viewportChanged(halfway, by: .layout)) == nil)
        #expect(follow.isFollowing)
        let landed = FerroTranscriptViewport(contentHeight: 2_300, viewportHeight: 400, offset: 1_900)
        #expect(follow.handle(.viewportChanged(landed, by: .layout)) == nil)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
    }

    @Test("A person's scroll up is judged from where it began, not from an older measurement")
    func personScrollUpIsJudgedFromItsStart() {
        var follow = followingAtLatest()
        #expect(follow.handle(.contentArrived) == .scrollToLatest)
        // In one turn the content grew by 200 pt, the view scrolled itself to the new end at
        // 1 800, and the person scrolled up 100 pt from there. Measured together, the view
        // ends lower than the last measurement although the person scrolled up.
        let together = FerroTranscriptViewport(contentHeight: 2_200, viewportHeight: 400, offset: 1_700)
        #expect(follow.handle(.viewportChanged(together, by: .person(from: 1_800))) == nil)
        #expect(!follow.isFollowing)
        #expect(follow.showsLatestControl)
        #expect(follow.handle(.contentArrived) == nil)
    }

    @Test("A person scrolling down while new content is still being placed keeps following")
    func personScrollingDownKeepsFollowing() {
        var follow = followingAtLatest()
        #expect(follow.handle(.contentArrived) == .scrollToLatest)
        // Content grew by 200 pt and the person nudged 10 pt further down before the scroll landed.
        let nudged = FerroTranscriptViewport(contentHeight: 2_200, viewportHeight: 400, offset: 1_610)
        #expect(follow.handle(.viewportChanged(nudged, by: .person())) == .scrollToLatest)
        #expect(follow.isFollowing)
    }

    @Test("Content that shrinks under a following viewport still counts as the latest message")
    func shrinkingContentStaysFollowing() {
        var follow = followingAtLatest()
        // A disclosure closed: the content lost 300 pt and the scroll view moved the offset back with it.
        let shrunk = FerroTranscriptViewport(contentHeight: 1_700, viewportHeight: 400, offset: 1_300)
        #expect(follow.handle(.viewportChanged(shrunk, by: .layout)) == nil)
        #expect(follow.isFollowing)
    }

    @Test("A transcript shorter than its viewport always follows")
    func shortTranscriptAlwaysFollows() {
        var follow = FerroTranscriptFollow()
        _ = follow.handle(.opened)
        let short = FerroTranscriptViewport(contentHeight: 180, viewportHeight: 400, offset: 0)
        #expect(follow.handle(.viewportChanged(short, by: .layout)) == nil)
        #expect(follow.handle(.viewportChanged(short, by: .person())) == nil)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
    }

    // MARK: Scrolled up

    @Test("The person scrolling up stops following and shows the Latest control")
    func personScrollingUpStopsFollowing() {
        let follow = scrolledUp()
        #expect(!follow.isFollowing)
        #expect(follow.showsLatestControl)
        #expect(!follow.hasNewContentBelow)
    }

    @Test("A small scroll up is enough to stop following")
    func smallScrollUpStopsFollowing() {
        var follow = followingAtLatest()
        #expect(follow.handle(.viewportChanged(viewport(fromLatest: 2), by: .person())) == nil)
        #expect(follow.isFollowing, "Within the tolerance the viewport still shows the latest message")
        #expect(follow.handle(.viewportChanged(viewport(fromLatest: 3), by: .person())) == nil)
        #expect(!follow.isFollowing)
        #expect(follow.showsLatestControl)
    }

    @Test("While scrolled up, nothing moves the view")
    func scrolledUpNeverScrolls() {
        var follow = scrolledUp()
        #expect(follow.handle(.contentArrived) == nil)
        // New message, streamed text, thinking text, tool rows and the trailing feed all grow the content.
        let grown = FerroTranscriptViewport(contentHeight: 2_600, viewportHeight: 400, offset: 1_300)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == nil)
        // The composer grows and the dock is resized.
        let resized = FerroTranscriptViewport(contentHeight: 2_600, viewportHeight: 310, offset: 1_300)
        #expect(follow.handle(.viewportChanged(resized, by: .layout)) == nil)
        #expect(follow.handle(.contentArrived) == nil)
        #expect(!follow.isFollowing)
        #expect(follow.showsLatestControl)
    }

    @Test("While scrolled up, the control says when new content arrived below")
    func scrolledUpNotesNewContent() {
        var follow = scrolledUp()
        #expect(!follow.hasNewContentBelow)
        _ = follow.handle(.contentArrived)
        #expect(follow.hasNewContentBelow)
    }

    @Test("Scrolling up with the keyboard or an accessibility action also stops following")
    func offsetOnlyMoveUpStopsFollowing() {
        var follow = followingAtLatest()
        // No wheel or trackpad was involved: the offset moved up and nothing changed size.
        #expect(follow.handle(.viewportChanged(viewport(fromLatest: 340), by: .layout)) == nil)
        #expect(!follow.isFollowing)
        #expect(follow.showsLatestControl)
    }

    // MARK: Coming back

    @Test("Scrolling back to the end by hand follows again and hides the control")
    func scrollingBackFollowsAgain() {
        var follow = scrolledUp()
        _ = follow.handle(.contentArrived)
        #expect(follow.handle(.viewportChanged(viewport(fromLatest: 140), by: .person())) == nil)
        #expect(!follow.isFollowing, "Part of the way down is still scrolled up")

        #expect(follow.handle(.viewportChanged(viewport(fromLatest: 0), by: .person())) == nil)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
        #expect(!follow.hasNewContentBelow)
        #expect(follow.handle(.contentArrived) == .scrollToLatest)
    }

    @Test("Pressing Latest goes to the end and follows again")
    func latestRequestedFollowsAgain() {
        var follow = scrolledUp()
        _ = follow.handle(.contentArrived)
        #expect(follow.handle(.latestRequested) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
        #expect(!follow.hasNewContentBelow)
    }

    @Test("Sending a prompt always goes to the end and follows again")
    func promptSentFollowsAgain() {
        var follow = scrolledUp()
        #expect(follow.handle(.promptSent) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)

        var following = followingAtLatest()
        #expect(following.handle(.promptSent) == .scrollToLatest)
        #expect(following.isFollowing)
    }

    @Test("While scrolled up, content that shrinks until the end is in view follows again")
    func shrinkingContentReachesLatest() {
        var follow = scrolledUp()
        let short = FerroTranscriptViewport(contentHeight: 380, viewportHeight: 400, offset: 0)
        #expect(follow.handle(.viewportChanged(short, by: .layout)) == nil)
        #expect(follow.isFollowing)
        #expect(!follow.showsLatestControl)
    }

    // MARK: Disclosures the person opens

    @Test("A disclosure the person opens stays where it is and stops following")
    func openedDisclosureHoldsThePosition() {
        var follow = followingAtLatest()
        #expect(follow.handle(.disclosureOpened) == nil)
        // The disclosure grows the content by 320 pt over a short animation.
        let growing = FerroTranscriptViewport(contentHeight: 2_090, viewportHeight: 400, offset: 1_600)
        #expect(follow.handle(.viewportChanged(growing, by: .layout)) == nil)
        let grown = FerroTranscriptViewport(contentHeight: 2_320, viewportHeight: 400, offset: 1_600)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == nil)
        #expect(follow.handle(.disclosureSettled) == nil)

        #expect(!follow.isFollowing)
        #expect(follow.showsLatestControl)
        #expect(!follow.hasNewContentBelow)
    }

    @Test("Content that arrives while a disclosure opens is reported as new below")
    func arrivalsWhileDisclosureOpens() {
        var follow = followingAtLatest()
        _ = follow.handle(.disclosureOpened)
        #expect(follow.handle(.contentArrived) == nil)
        let grown = FerroTranscriptViewport(contentHeight: 2_400, viewportHeight: 400, offset: 1_600)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == nil)
        #expect(follow.handle(.disclosureSettled) == nil)

        #expect(!follow.isFollowing)
        #expect(follow.hasNewContentBelow)
    }

    @Test("A disclosure that leaves the end in view keeps following")
    func openedDisclosureThatFitsKeepsFollowing() {
        var follow = FerroTranscriptFollow()
        _ = follow.handle(.opened)
        let short = FerroTranscriptViewport(contentHeight: 180, viewportHeight: 400, offset: 0)
        _ = follow.handle(.viewportChanged(short, by: .layout))

        _ = follow.handle(.disclosureOpened)
        #expect(follow.handle(.contentArrived) == nil)
        let stillShort = FerroTranscriptViewport(contentHeight: 300, viewportHeight: 400, offset: 0)
        #expect(follow.handle(.viewportChanged(stillShort, by: .layout)) == nil)
        // Content arrived while the disclosure opened, so settling catches up with it.
        #expect(follow.handle(.disclosureSettled) == .scrollToLatest)
        #expect(follow.isFollowing)
        #expect(follow.handle(.contentArrived) == .scrollToLatest)
    }

    @Test("Two disclosures opening at once settle together")
    func overlappingDisclosures() {
        var follow = followingAtLatest()
        _ = follow.handle(.disclosureOpened)
        _ = follow.handle(.disclosureOpened)
        let grown = FerroTranscriptViewport(contentHeight: 2_500, viewportHeight: 400, offset: 1_600)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == nil)
        #expect(follow.handle(.disclosureSettled) == nil)
        #expect(follow.isFollowing, "The second disclosure is still opening")
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == nil)
        #expect(follow.handle(.disclosureSettled) == nil)
        #expect(!follow.isFollowing)
    }

    @Test("Opening a disclosure while scrolled up changes nothing")
    func disclosureWhileScrolledUp() {
        var follow = scrolledUp()
        #expect(follow.handle(.disclosureOpened) == nil)
        let grown = FerroTranscriptViewport(contentHeight: 2_300, viewportHeight: 400, offset: 1_300)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == nil)
        #expect(follow.handle(.disclosureSettled) == nil)
        #expect(!follow.isFollowing)
        #expect(follow.showsLatestControl)
    }

    @Test("Sending a prompt while a disclosure opens still goes to the end")
    func promptWhileDisclosureOpens() {
        var follow = followingAtLatest()
        _ = follow.handle(.disclosureOpened)
        #expect(follow.handle(.promptSent) == .scrollToLatest)
        let grown = FerroTranscriptViewport(contentHeight: 2_400, viewportHeight: 400, offset: 1_600)
        #expect(follow.handle(.viewportChanged(grown, by: .layout)) == .scrollToLatest)
        #expect(follow.handle(.disclosureSettled) == nil)
        #expect(follow.isFollowing)
    }
}

@Suite("FerroTranscriptTail")
struct FerroTranscriptTailTests {
    private func user(_ id: String, _ body: String = "Question") -> FerroChatMessage {
        FerroChatMessage(id: id, role: .user, author: "You", bodyMarkdown: body)
    }

    private func assistant(
        _ id: String,
        _ body: String = "Answer",
        streaming: Bool = false
    ) -> FerroChatMessage {
        FerroChatMessage(
            id: id,
            role: .assistant,
            author: "Assistant",
            bodyMarkdown: body,
            streamState: streaming ? .streaming : .complete,
            streaming: streaming
        )
    }

    private func event(
        from old: [FerroChatMessage],
        to new: [FerroChatMessage]
    ) -> FerroTranscriptFollowEvent? {
        FerroTranscriptTail(messages: new).followEvent(after: FerroTranscriptTail(messages: old))
    }

    @Test("An unchanged transcript reports nothing")
    func unchanged() {
        let messages = [user("u1"), assistant("a1")]
        #expect(event(from: messages, to: messages) == nil)
        #expect(event(from: [], to: []) == nil)
    }

    @Test("The first messages of a transcript open it")
    func firstMessagesOpen() {
        #expect(event(from: [], to: [user("u1"), assistant("a1")]) == .opened)
    }

    @Test("Another conversation opens")
    func anotherConversationOpens() {
        let first = [user("u1"), assistant("a1"), user("u2"), assistant("a2")]
        let second = [user("x1"), assistant("y1")]
        #expect(event(from: first, to: second) == .opened)
        #expect(event(from: second, to: first) == .opened)
    }

    @Test("A cleared transcript reports nothing")
    func cleared() {
        #expect(event(from: [user("u1"), assistant("a1")], to: []) == nil)
    }

    @Test("A new user message is a sent prompt")
    func newUserMessage() {
        let before = [user("u1"), assistant("a1")]
        #expect(event(from: before, to: before + [user("u2")]) == .promptSent)
        // The host may add the prompt and the empty reply in one update.
        #expect(event(from: before, to: before + [user("u2"), assistant("a2", "", streaming: true)]) == .promptSent)
    }

    @Test("A new reply and its streamed text are arriving content")
    func streamedReply() {
        let before = [user("u1")]
        let started = before + [assistant("a1", "", streaming: true)]
        #expect(event(from: before, to: started) == .contentArrived)

        let streamed = before + [assistant("a1", "Partial", streaming: true)]
        #expect(event(from: started, to: streamed) == .contentArrived)

        let done = before + [assistant("a1", "Partial", streaming: false)]
        #expect(event(from: streamed, to: done) == .contentArrived)
    }

    @Test("Thinking text, tool rows, tool results, citations, artifacts and errors are arriving content")
    func otherStreamedParts() {
        let base = [user("u1"), assistant("a1", "", streaming: true)]

        var thinking = base
        thinking[1].thinkingMarkdown = "Checking the layout."
        thinking[1].streamState = .thinking
        #expect(event(from: base, to: thinking) == .contentArrived)

        var toolStarted = base
        toolStarted[1].toolCalls = [FerroChatToolTrace(id: "t1", toolName: "read_file", status: .running)]
        #expect(event(from: base, to: toolStarted) == .contentArrived)

        var toolFinished = toolStarted
        toolFinished[1].toolCalls[0].status = .succeeded
        toolFinished[1].toolCalls[0].outputJSON = "{\"ok\":true}"
        #expect(event(from: toolStarted, to: toolFinished) == .contentArrived)

        var cited = base
        cited[1].citations = [FerroCitationItem(id: "c1", index: 1, label: "Source")]
        #expect(event(from: base, to: cited) == .contentArrived)

        var withArtifact = base
        withArtifact[1].artifacts = [FerroChatArtifactCard(id: "x1", kind: "card", title: "Preview")]
        #expect(event(from: base, to: withArtifact) == .contentArrived)

        var failed = base
        failed[1].streamState = .error
        failed[1].streaming = false
        failed[1].errorMessage = "Stream interrupted"
        #expect(event(from: base, to: failed) == .contentArrived)
    }

    @Test("A regenerated reply is arriving content")
    func regeneratedReply() {
        let before = [user("u1"), assistant("a1")]
        let after = [user("u1"), assistant("a2", "", streaming: true)]
        #expect(event(from: before, to: after) == .contentArrived)
    }

    @Test("Removing the latest messages reports nothing")
    func removedMessages() {
        let before = [user("u1"), assistant("a1"), user("u2"), assistant("a2")]
        #expect(event(from: before, to: Array(before.prefix(2))) == nil)
        #expect(event(from: before, to: Array(before.prefix(3))) == nil)
    }

    @Test("A change to an earlier message reports nothing")
    func earlierMessageChange() {
        let before = [user("u1"), assistant("a1"), user("u2"), assistant("a2")]
        var after = before
        after[1].feedback = .up
        after[1].bodyMarkdown = "Edited answer"
        #expect(event(from: before, to: after) == nil)
    }

    @Test("Feedback and usage on the latest message are not arriving content")
    func latestMessageMetadata() {
        let before = [user("u1"), assistant("a1")]
        var after = before
        after[1].feedback = .down
        after[1].promptTokens = 12
        after[1].completionTokens = 40
        after[1].latencyMs = 900
        #expect(event(from: before, to: after) == nil)
    }
}
