import AppKit
import FerroUIKit
import Testing
@testable import FerroUIAssistant

private final class FlippedDocumentView: NSView {
    override var isFlipped: Bool { true }
}

/// A plain AppKit scroll view with the reader's probe in its content, as SwiftUI places it.
@MainActor
private final class ProbedScrollView {
    struct Report: Equatable {
        let viewport: FerroTranscriptViewport
        let cause: FerroTranscriptViewportCause
    }

    let scrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: 300, height: 400))
    private let document = FlippedDocumentView(frame: NSRect(x: 0, y: 0, width: 300, height: 2_000))
    private let window: NSWindow
    private(set) var reports: [Report] = []

    init() {
        let probe = FerroScrollViewportReader.ProbeView(frame: document.bounds)
        probe.autoresizingMask = [.width, .height]
        document.addSubview(probe)
        scrollView.documentView = document
        window = NSWindow(
            contentRect: scrollView.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = scrollView
        probe.onChange = { [weak self] viewport, cause in
            self?.reports.append(Report(viewport: viewport, cause: cause))
        }
    }

    func growContent(to height: CGFloat) {
        document.setFrameSize(NSSize(width: 300, height: height))
    }

    /// Scrolls the way the scroll view scrolls itself: nobody says a person did it.
    func scroll(to offset: CGFloat) {
        scrollView.contentView.scroll(to: NSPoint(x: 0, y: offset))
        scrollView.reflectScrolledClipView(scrollView.contentView)
    }

    /// Scrolls the way AppKit does for a wheel, trackpad or scroller: the content moves, then
    /// the scroll view says a person moved it.
    func scrollByHand(to offset: CGFloat) {
        scroll(to: offset)
        NotificationCenter.default.post(name: NSScrollView.didLiveScrollNotification, object: scrollView)
    }

    /// Lets the changes of this turn of the run loop be reported.
    func nextTurn() async {
        try? await Task.sleep(for: .milliseconds(30))
    }
}

@Suite("FerroScrollViewportReader", .serialized)
@MainActor
struct FerroScrollViewportReaderTests {
    private func viewport(content: Double, offset: Double) -> FerroTranscriptViewport {
        FerroTranscriptViewport(contentHeight: content, viewportHeight: 400, offset: offset)
    }

    @Test("Growing content and a scroll the view makes itself are reported once, after the turn")
    func layoutIsReportedOnceATurn() async {
        let probed = ProbedScrollView()
        probed.scroll(to: 1_600)
        await probed.nextTurn()
        #expect(probed.reports.last == .init(viewport: viewport(content: 2_000, offset: 1_600), cause: .layout))

        let before = probed.reports.count
        probed.growContent(to: 2_200)
        probed.scroll(to: 1_800)
        #expect(probed.reports.count == before, "Nothing is reported in the middle of a layout")
        await probed.nextTurn()
        #expect(probed.reports.count == before + 1)
        #expect(probed.reports.last == .init(viewport: viewport(content: 2_200, offset: 1_800), cause: .layout))
    }

    @Test("A move the person makes is reported at once, with the offset it began at")
    func personMoveIsReportedAtOnce() async {
        let probed = ProbedScrollView()
        probed.scroll(to: 1_600)
        await probed.nextTurn()

        // In one turn the content grows, the view scrolls itself to the new end, and the
        // person scrolls up 100 pt from there.
        probed.growContent(to: 2_200)
        probed.scroll(to: 1_800)
        probed.scrollByHand(to: 1_700)
        #expect(
            probed.reports.last == .init(
                viewport: viewport(content: 2_200, offset: 1_700),
                cause: .person(from: 1_800)
            ),
            "The person's move must not wait for the end of the turn"
        )

        let afterMove = probed.reports.count
        await probed.nextTurn()
        #expect(probed.reports.count == afterMove, "The same geometry is not reported again")
    }

    @Test("A person's scroll that moves nothing names no starting offset")
    func personScrollAtALimitHasNoStart() async {
        let probed = ProbedScrollView()
        probed.scroll(to: 1_600)
        await probed.nextTurn()

        probed.scrollByHand(to: 1_600)
        #expect(
            probed.reports.last == .init(viewport: viewport(content: 2_000, offset: 1_600), cause: .person(from: nil))
        )
    }
}
