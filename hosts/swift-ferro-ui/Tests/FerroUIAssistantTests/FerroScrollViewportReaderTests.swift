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
    private var rows: [FerroTranscriptRowAnchor.AnchorView] = []
    private(set) var reports: [Report] = []
    /// What the transcript answers when the reader asks whether rows keep their place.
    var holdsPlace = false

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
        probe.holdsPlace = { [weak self] in self?.holdsPlace ?? false }
        probe.onChange = { [weak self] viewport, cause in
            self?.reports.append(Report(viewport: viewport, cause: cause))
        }
    }

    /// How far the top of the viewport is below the top of the content.
    var offset: CGFloat {
        scrollView.contentView.bounds.minY
    }

    func growContent(to height: CGFloat) {
        document.setFrameSize(NSSize(width: document.frame.width, height: height))
    }

    /// Stacks rows of these heights from the top of the content, as a transcript lays out
    /// its messages, and makes the content as tall as the rows together.
    func layOutRows(heights: [CGFloat]) {
        while rows.count < heights.count {
            let row = FerroTranscriptRowAnchor.AnchorView()
            document.addSubview(row)
            rows.append(row)
        }
        while rows.count > heights.count {
            rows.removeLast().removeFromSuperview()
        }
        var top: CGFloat = 0
        for (row, height) in zip(rows, heights) {
            row.frame = NSRect(x: 0, y: top, width: document.frame.width, height: height)
            top += height
        }
        growContent(to: top)
    }

    /// Takes one row out of the content, as a transcript does with a message it no longer
    /// lays out. The rows below it stay where they are until they are laid out again.
    func removeRow(at index: Int) {
        rows.remove(at: index).removeFromSuperview()
    }

    func resizeViewport(width: CGFloat) {
        window.setContentSize(NSSize(width: width, height: scrollView.frame.height))
        document.setFrameSize(NSSize(width: width, height: document.frame.height))
    }

    /// Runs the layout pass that comes before the next frame is drawn.
    func layOutBeforeDrawing() {
        scrollView.layoutSubtreeIfNeeded()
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

    /// Ten rows of 200 pt, with the top of the viewport 100 pt into the fifth row.
    private func readingTheFifthRow(holdsPlace: Bool) async -> (ProbedScrollView, [CGFloat]) {
        let probed = ProbedScrollView()
        probed.holdsPlace = holdsPlace
        let heights = Array(repeating: CGFloat(200), count: 10)
        probed.layOutRows(heights: heights)
        probed.scroll(to: 900)
        await probed.nextTurn()
        return (probed, heights)
    }

    @Test("A row that is read keeps its place when rows above it change height")
    func readRowKeepsItsPlace() async {
        var (probed, heights) = await readingTheFifthRow(holdsPlace: true)

        heights[1] = 350
        probed.layOutRows(heights: heights)
        await probed.nextTurn()
        #expect(probed.offset == 1_050)
        #expect(probed.reports.last == .init(viewport: viewport(content: 2_150, offset: 1_050), cause: .layout))

        heights[0] = 80
        probed.layOutRows(heights: heights)
        await probed.nextTurn()
        #expect(probed.offset == 930)
    }

    @Test("The row is put back in the layout pass, before the next frame is drawn")
    func placeIsRestoredBeforeDrawing() async {
        var (probed, heights) = await readingTheFifthRow(holdsPlace: true)

        heights[1] = 350
        probed.layOutRows(heights: heights)
        probed.layOutBeforeDrawing()
        #expect(probed.offset == 1_050)
    }

    @Test("A transcript that follows its end moves no row back")
    func followingTranscriptIsLeftAlone() async {
        var (probed, heights) = await readingTheFifthRow(holdsPlace: false)

        heights[1] = 350
        probed.layOutRows(heights: heights)
        await probed.nextTurn()
        #expect(probed.offset == 900)
    }

    @Test("Rows that change at or below the top of the viewport move nothing")
    func changesBelowTheTopMoveNothing() async {
        var (probed, heights) = await readingTheFifthRow(holdsPlace: true)

        // The row that is read grows, as a streaming reply does, and so does a row below it.
        heights[4] = 520
        heights[7] = 60
        probed.layOutRows(heights: heights)
        await probed.nextTurn()
        #expect(probed.offset == 900)
    }

    @Test("A new width keeps the same part of a long row at the top of the viewport")
    func newWidthKeepsThePartOfTheRow() async {
        let probed = ProbedScrollView()
        probed.holdsPlace = true
        probed.layOutRows(heights: [200, 1_000, 200, 200])
        // Half of the second row is above the viewport.
        probed.scroll(to: 700)
        await probed.nextTurn()

        // Half as wide, every row wraps to twice its height.
        probed.resizeViewport(width: 150)
        probed.layOutRows(heights: [400, 2_000, 400, 400])
        await probed.nextTurn()
        #expect(probed.offset == 1_400)
    }

    @Test("After the person scrolls, the row then at the top keeps its place")
    func personScrollChoosesTheRow() async {
        var (probed, heights) = await readingTheFifthRow(holdsPlace: true)

        // 100 pt into the second row.
        probed.scrollByHand(to: 300)
        heights[0] = 250
        probed.layOutRows(heights: heights)
        await probed.nextTurn()
        #expect(probed.offset == 350)
    }

    @Test("A scroll that moves no row is kept")
    func scrollWithoutRowChangeIsKept() async {
        var (probed, heights) = await readingTheFifthRow(holdsPlace: true)

        probed.scroll(to: 500)
        await probed.nextTurn()
        #expect(probed.offset == 500)

        // The row at the top after that scroll is the one that keeps its place.
        heights[0] = 260
        probed.layOutRows(heights: heights)
        await probed.nextTurn()
        #expect(probed.offset == 560)
    }

    @Test("Content that gets shorter near its end stops at the end")
    func shorterContentStopsAtTheEnd() async {
        let probed = ProbedScrollView()
        probed.holdsPlace = true
        probed.layOutRows(heights: Array(repeating: 200, count: 10))
        // 100 pt into the eighth row, 100 pt above the end.
        probed.scroll(to: 1_500)
        await probed.nextTurn()

        // The row now starts at 1,000 pt. Its place would leave 300 pt of content for a 400 pt
        // viewport, so the view stops at the end of the content instead.
        probed.layOutRows(heights: [100, 100, 100, 100, 200, 200, 200, 200, 100, 100])
        await probed.nextTurn()
        #expect(probed.offset == 1_000)
    }

    @Test("A row that left the content keeps nothing in place")
    func removedRowIsForgotten() async {
        let (probed, _) = await readingTheFifthRow(holdsPlace: true)

        probed.removeRow(at: 4)
        probed.layOutRows(heights: Array(repeating: 200, count: 9))
        await probed.nextTurn()
        #expect(probed.offset == 900)
    }
}
