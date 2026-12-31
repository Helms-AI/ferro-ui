import Foundation

/// Measured geometry of a transcript's scroll view, in points.
package struct FerroTranscriptViewport: Equatable, Sendable {
    /// Height of everything the transcript can scroll through.
    package var contentHeight: Double
    /// Height of the part of the transcript that is on screen.
    package var viewportHeight: Double
    /// How far the top of the viewport is below the top of the content.
    package var offset: Double

    package init(contentHeight: Double, viewportHeight: Double, offset: Double) {
        self.contentHeight = contentHeight
        self.viewportHeight = viewportHeight
        self.offset = offset
    }

    /// How much content lies below the viewport. Zero at the end of the content, past it
    /// (an elastic bounce) and when the content is shorter than the viewport.
    package var distanceFromLatest: Double {
        max(0, contentHeight - viewportHeight - offset)
    }
}

/// Who moved or resized a transcript's viewport.
package enum FerroTranscriptViewportCause: Equatable, Sendable {
    /// The person scrolled: wheel, trackpad or scroller. `from` is the offset their move
    /// began at, when the scroll view knows it. Other changes may have been measured together
    /// with the move, so the offset of the last measurement is not always where it began.
    case person(from: Double? = nil)
    /// Anything else: content or viewport changed size, or the view scrolled itself.
    case layout
}

/// Something that happened to a transcript and may change whether it follows its latest message.
package enum FerroTranscriptFollowEvent: Equatable, Sendable {
    /// The transcript shows a list of messages for the first time: it appeared, or it shows
    /// another conversation or the matches of another search.
    case opened
    /// A new user message appeared.
    case promptSent
    /// A new message, or more of the latest one, arrived.
    case contentArrived
    /// The person pressed the Latest control.
    case latestRequested
    /// The person opened a disclosure inside the transcript. Always followed by `disclosureSettled`.
    case disclosureOpened
    /// A disclosure the person opened has finished growing.
    case disclosureSettled
    /// The scroll view reported new geometry.
    case viewportChanged(FerroTranscriptViewport, by: FerroTranscriptViewportCause)
}

/// What the transcript view must do after an event. Scrolling is never animated.
package enum FerroTranscriptScrollCommand: Equatable, Sendable {
    /// Put the end of the transcript at the bottom of the viewport.
    case scrollToLatest
}

/// Decides when a transcript keeps its latest message in view.
///
/// At the end of the transcript it follows: new content and a smaller viewport keep the end
/// in view. Once the person scrolls up, or opens a disclosure that pushes the end out of view,
/// it stops following and nothing moves the view until the person returns to the end, presses
/// the Latest control or sends a prompt, or until the transcript opens another list of
/// messages: another conversation, or the matches of another search.
package struct FerroTranscriptFollow: Equatable, Sendable {
    /// Distance above the end of the content that still counts as showing the latest message.
    package static let latestTolerance: Double = 2
    /// Smallest change in offset or size that counts as a change.
    private static let changeThreshold: Double = 0.5

    /// Whether new content keeps the latest message in view.
    package private(set) var isFollowing = true
    /// Whether content arrived below while the person was not following.
    package private(set) var hasNewContentBelow = false
    /// The last geometry the scroll view reported, if any.
    package private(set) var viewport: FerroTranscriptViewport?

    private var openingDisclosures = 0
    private var arrivedWhileDisclosureOpened = false

    package init() {}

    /// Whether the last reported viewport shows the end of the transcript.
    package var isAtLatest: Bool {
        (viewport?.distanceFromLatest ?? 0) <= Self.latestTolerance
    }

    /// Whether the Latest control is shown: only while the end of the transcript is out of
    /// view. A transcript stops following only when its end leaves the view, and follows again
    /// with the first measurement that shows the end.
    package var showsLatestControl: Bool {
        !isFollowing
    }

    /// Applies one event and returns the scroll the view must make, if any.
    @discardableResult
    package mutating func handle(_ event: FerroTranscriptFollowEvent) -> FerroTranscriptScrollCommand? {
        switch event {
        case .opened:
            self = FerroTranscriptFollow()
            return .scrollToLatest

        case .promptSent, .latestRequested:
            isFollowing = true
            hasNewContentBelow = false
            openingDisclosures = 0
            arrivedWhileDisclosureOpened = false
            return .scrollToLatest

        case .contentArrived:
            guard isFollowing else {
                hasNewContentBelow = true
                return nil
            }
            guard openingDisclosures == 0 else {
                arrivedWhileDisclosureOpened = true
                return nil
            }
            return .scrollToLatest

        case .disclosureOpened:
            openingDisclosures += 1
            return nil

        case .disclosureSettled:
            return settleDisclosure()

        case .viewportChanged(let measured, let cause):
            return measure(measured, cause: cause)
        }
    }

    private mutating func settleDisclosure() -> FerroTranscriptScrollCommand? {
        guard openingDisclosures > 0 else { return nil }
        openingDisclosures -= 1
        guard openingDisclosures == 0 else { return nil }
        let arrived = arrivedWhileDisclosureOpened
        arrivedWhileDisclosureOpened = false
        guard isFollowing else { return nil }
        if isAtLatest {
            return arrived ? .scrollToLatest : nil
        }
        // The person's disclosure pushed the end out of view: keep what they opened in place.
        isFollowing = false
        hasNewContentBelow = arrived
        return nil
    }

    private mutating func measure(
        _ measured: FerroTranscriptViewport,
        cause: FerroTranscriptViewportCause
    ) -> FerroTranscriptScrollCommand? {
        let previous = viewport
        viewport = measured

        guard measured.distanceFromLatest > Self.latestTolerance else {
            isFollowing = true
            hasNewContentBelow = false
            return nil
        }
        guard isFollowing else { return nil }

        // A person's move is measured from where it began, when that is known: the view may
        // have grown and scrolled itself to its new end since the last measurement.
        let byPerson: Bool
        let start: Double?
        switch cause {
        case .person(let from):
            byPerson = true
            start = from ?? previous?.offset
        case .layout:
            byPerson = false
            start = previous?.offset
        }
        let movedUp = start.map { measured.offset < $0 - Self.changeThreshold } ?? false
        let resized = previous.map {
            abs(measured.contentHeight - $0.contentHeight) > Self.changeThreshold
                || abs(measured.viewportHeight - $0.viewportHeight) > Self.changeThreshold
        } ?? true

        // A move up is the person's when a wheel, trackpad or scroller made it, and also when
        // nothing changed size: keyboard and accessibility scrolling. The view itself only
        // ever scrolls towards the end.
        if movedUp, byPerson || !resized {
            isFollowing = false
            return nil
        }
        guard openingDisclosures == 0 else { return nil }
        return resized ? .scrollToLatest : nil
    }
}

/// The end of a transcript, reduced to what following needs to compare two message lists.
package struct FerroTranscriptTail: Equatable, Sendable {
    private struct LatestMessage: Equatable, Sendable {
        let id: String
        let bodyLength: Int
        let thinkingLength: Int
        let toolStatuses: [FerroToolStatus]
        let toolOutputLength: Int
        let citationCount: Int
        let artifactCount: Int
        let streamState: FerroStreamState
        let isStreaming: Bool
        let errorLength: Int

        init(_ message: FerroChatMessage) {
            id = message.id
            bodyLength = message.bodyMarkdown.utf8.count
            thinkingLength = message.thinkingMarkdown.utf8.count
            toolStatuses = message.toolCalls.map(\.status)
            toolOutputLength = message.toolCalls.reduce(0) { $0 + $1.outputJSON.utf8.count }
            citationCount = message.citations.count
            artifactCount = message.artifacts.count
            streamState = message.streamState
            isStreaming = message.streaming
            errorLength = message.errorMessage.utf8.count
        }
    }

    private let messageCount: Int
    private let firstMessageID: String?
    private let latestPromptID: String?
    private let latest: LatestMessage?

    package init(messages: [FerroChatMessage]) {
        messageCount = messages.count
        firstMessageID = messages.first?.id
        latestPromptID = messages.last(where: { $0.role == .user })?.id
        latest = messages.last.map(LatestMessage.init)
    }

    /// Names what changed since `previous` as a follow event, or `nil` when nothing did.
    ///
    /// A transcript whose first message changed shows another conversation. A new latest user
    /// message is a sent prompt. Any other growth, and any change to the content or stream
    /// state of the latest message, is arriving content. Removed messages and changes to
    /// earlier messages are not events.
    package func followEvent(after previous: FerroTranscriptTail) -> FerroTranscriptFollowEvent? {
        guard let latest else { return nil }
        guard let previousLatest = previous.latest else { return .opened }
        if firstMessageID != previous.firstMessageID { return .opened }
        if messageCount < previous.messageCount { return nil }
        if let latestPromptID, latestPromptID != previous.latestPromptID { return .promptSent }
        if messageCount != previous.messageCount || latest != previousLatest { return .contentArrived }
        return nil
    }
}
