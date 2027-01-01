import AppKit
import FerroUIKit
import SwiftUI

/// Reports the geometry of the scroll view it is placed in, and whether the person moved it.
/// It also keeps the row the person reads in place.
///
/// Put it in the background of a scroll view's content. It measures AppKit's scroll view
/// directly, because that is the only place that tells a wheel, trackpad or scroller move
/// apart from content that grew or a scroll the view made itself.
///
/// A move the person makes is reported at once, with the offset it began at, so that nothing
/// that arrives in the same turn of the run loop can be mistaken for it or undo it. Every
/// other change is reported once for each turn of the run loop, after layout has finished.
///
/// Rows marked with `FerroTranscriptRowAnchor` keep their place while `holdsPlace` answers
/// yes. When rows above the row at the top of the viewport change height, or a new width
/// wraps that row differently, the reader scrolls so that the same part of that row stays at
/// the top of the viewport. It does this in the layout pass, before the next frame is drawn.
struct FerroScrollViewportReader: NSViewRepresentable {
    /// Whether rows keep their place now. Asked before each correction, so the answer can
    /// change without a view update.
    let holdsPlace: @MainActor () -> Bool
    /// Called once for each scroll view the reader is created in, before its first report.
    let onCreate: @MainActor () -> Void
    let onChange: @MainActor (FerroTranscriptViewport, FerroTranscriptViewportCause) -> Void

    func makeNSView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.holdsPlace = holdsPlace
        view.onChange = onChange
        onCreate()
        return view
    }

    func updateNSView(_ view: ProbeView, context: Context) {
        view.holdsPlace = holdsPlace
        view.onChange = onChange
    }

    final class ProbeView: NSView {
        /// Where a row is in the content: how far its top is below the top of the content.
        private struct RowPosition {
            let row: NSView
            let top: Double
            let height: Double

            var bottom: Double { top + height }
        }

        /// The row the person reads, as it was when the viewport last came to rest.
        private struct ReadingPlace {
            weak var row: NSView?
            var rowTop: Double
            var rowHeight: Double
            /// How far the top of the viewport is below the top of the row. Negative when
            /// the row starts below the top of the viewport.
            var depth: Double
            var viewportWidth: Double
        }

        /// Smallest change in a position or a size that counts as a change.
        private static let changeThreshold: Double = 0.5

        var holdsPlace: (@MainActor () -> Bool)?
        var onChange: (@MainActor (FerroTranscriptViewport, FerroTranscriptViewportCause) -> Void)?

        private weak var observedScrollView: NSScrollView?
        private var reportIsScheduled = false
        private var lastReported: FerroTranscriptViewport?
        /// The offset the content was last seen at.
        private var lastSeenOffset: Double?
        /// The offset the content had before its latest move, until that move is reported.
        private var offsetBeforeLatestMove: Double?
        private var readingPlace: ReadingPlace?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            observeEnclosingScrollView()
        }

        override func viewDidMoveToSuperview() {
            super.viewDidMoveToSuperview()
            observeEnclosingScrollView()
        }

        // The probe is as tall as the content, so this is where growing content shows first.
        override func setFrameSize(_ newSize: NSSize) {
            super.setFrameSize(newSize)
            scheduleReport()
        }

        // The content is laid out before the probe, which is as large as the content. So the
        // rows are where the next frame draws them, and a row that moved can be put back
        // before anyone sees it somewhere else.
        override func layout() {
            super.layout()
            restorePlace()
        }

        private func observeEnclosingScrollView() {
            let scrollView = window == nil ? nil : enclosingScrollView
            guard scrollView !== observedScrollView else { return }
            NotificationCenter.default.removeObserver(self)
            observedScrollView = scrollView
            lastReported = nil
            lastSeenOffset = nil
            offsetBeforeLatestMove = nil
            readingPlace = nil
            guard let scrollView else { return }

            // The clip view's bounds move when the content scrolls; its frame changes when the
            // viewport is resized; the document view's frame changes when the content grows.
            let clipView = scrollView.contentView
            clipView.postsBoundsChangedNotifications = true
            let center = NotificationCenter.default
            center.addObserver(
                self,
                selector: #selector(contentDidMove(_:)),
                name: NSView.boundsDidChangeNotification,
                object: clipView
            )
            for resizedView in [clipView, scrollView.documentView].compactMap({ $0 }) {
                resizedView.postsFrameChangedNotifications = true
                center.addObserver(
                    self,
                    selector: #selector(geometryDidChange(_:)),
                    name: NSView.frameDidChangeNotification,
                    object: resizedView
                )
            }
            center.addObserver(
                self,
                selector: #selector(personDidScroll(_:)),
                name: NSScrollView.didLiveScrollNotification,
                object: scrollView
            )
            scheduleReport()
        }

        @objc private func geometryDidChange(_ notification: Notification) {
            scheduleReport()
        }

        @objc private func contentDidMove(_ notification: Notification) {
            if let offset = measure()?.offset {
                if let lastSeenOffset, lastSeenOffset != offset {
                    offsetBeforeLatestMove = lastSeenOffset
                }
                lastSeenOffset = offset
            }
            scheduleReport()
        }

        /// AppKit moves the content and then says that a person moved it, so the latest move
        /// is theirs. It is reported now, outside any layout pass.
        @objc private func personDidScroll(_ notification: Notification) {
            report(by: .person(from: offsetBeforeLatestMove))
        }

        private func scheduleReport() {
            guard !reportIsScheduled, observedScrollView != nil else { return }
            reportIsScheduled = true
            Task { @MainActor [weak self] in
                self?.reportIsScheduled = false
                self?.report(by: .layout)
            }
        }

        private func report(by cause: FerroTranscriptViewportCause) {
            // Where the person scrolls to is their new place. Any other change may have moved
            // the row they read, if a layout pass did not already put it back.
            if cause == .layout {
                restorePlace()
            }
            guard let viewport = measure() else { return }
            notePlace(in: viewport)
            lastSeenOffset = viewport.offset
            offsetBeforeLatestMove = nil
            guard viewport != lastReported || cause != .layout else { return }
            lastReported = viewport
            onChange?(viewport, cause)
        }

        private func measure() -> FerroTranscriptViewport? {
            // A scroll view that has left its window has nothing on screen to measure.
            guard window != nil,
                  let scrollView = observedScrollView,
                  let documentView = scrollView.documentView
            else { return nil }
            let visible = scrollView.contentView.bounds
            let insets = scrollView.contentInsets
            let contentHeight = documentView.frame.height
            let viewportHeight = visible.height - insets.top - insets.bottom
            let top = documentView.isFlipped ? visible.minY + insets.top : contentHeight - visible.maxY + insets.top
            return FerroTranscriptViewport(
                contentHeight: Double(contentHeight),
                viewportHeight: Double(viewportHeight),
                offset: Double(top)
            )
        }

        // MARK: The row the person reads

        /// Remembers the first row that reaches below the top of the viewport. When every row
        /// is above the viewport, it remembers the last row.
        private func notePlace(in viewport: FerroTranscriptViewport) {
            guard let scrollView = observedScrollView, let documentView = scrollView.documentView else {
                readingPlace = nil
                return
            }
            let positions = Self.rowPositions(in: documentView)
            let read = positions
                .filter { $0.bottom > viewport.offset }
                .min { $0.top < $1.top }
                ?? positions.max { $0.bottom < $1.bottom }
            readingPlace = read.map {
                ReadingPlace(
                    row: $0.row,
                    rowTop: $0.top,
                    rowHeight: $0.height,
                    depth: viewport.offset - $0.top,
                    viewportWidth: Double(scrollView.contentView.bounds.width)
                )
            }
        }

        /// Puts the row the person reads back where it was in the viewport, when it moved in
        /// the content or a new width gave it another height. A scroll that moved no row, and
        /// a row that only grew, are left alone.
        private func restorePlace() {
            guard holdsPlace?() == true,
                  var place = readingPlace,
                  let row = place.row,
                  let scrollView = observedScrollView,
                  let documentView = scrollView.documentView,
                  window != nil,
                  row.window != nil,
                  row.isDescendant(of: documentView)
            else { return }
            let position = Self.position(of: row, in: documentView)
            let width = Double(scrollView.contentView.bounds.width)
            let isRewrapped = abs(width - place.viewportWidth) > Self.changeThreshold
            let hasMoved = abs(position.top - place.rowTop) > Self.changeThreshold
            let hasNewHeight = abs(position.height - place.rowHeight) > Self.changeThreshold
            guard hasMoved || (isRewrapped && hasNewHeight) else { return }

            if isRewrapped, place.rowHeight > 0 {
                if place.depth >= place.rowHeight {
                    // The whole row is above the viewport: keep the distance below its end.
                    place.depth += position.height - place.rowHeight
                } else if place.depth > 0 {
                    // The viewport begins inside the row: keep the same part of it at the top.
                    place.depth *= position.height / place.rowHeight
                }
            }
            place.rowTop = position.top
            place.rowHeight = position.height
            place.viewportWidth = width
            readingPlace = place
            scroll(toOffset: position.top + place.depth, in: scrollView, documentView: documentView)
        }

        /// Scrolls so that the top of the viewport is `offset` below the top of the content,
        /// or as near to that as the content allows.
        private func scroll(toOffset offset: Double, in scrollView: NSScrollView, documentView: NSView) {
            let clipView = scrollView.contentView
            let insets = scrollView.contentInsets
            let contentHeight = documentView.frame.height
            let viewportHeight = clipView.bounds.height - insets.top - insets.bottom
            let top = min(max(0, CGFloat(offset)), max(0, contentHeight - viewportHeight))
            let originY = documentView.isFlipped
                ? top - insets.top
                : contentHeight - top + insets.top - clipView.bounds.height
            guard abs(originY - clipView.bounds.minY) > Self.changeThreshold else { return }
            clipView.scroll(to: NSPoint(x: clipView.bounds.minX, y: originY))
            scrollView.reflectScrolledClipView(clipView)
        }

        private static func rowPositions(in documentView: NSView) -> [RowPosition] {
            var rows: [FerroTranscriptRowAnchor.AnchorView] = []
            collectRows(in: documentView, into: &rows)
            return rows.map { position(of: $0, in: documentView) }
        }

        // A scroll view inside the content has its own content, so none of these rows.
        private static func collectRows(in view: NSView, into rows: inout [FerroTranscriptRowAnchor.AnchorView]) {
            for subview in view.subviews {
                if let row = subview as? FerroTranscriptRowAnchor.AnchorView {
                    rows.append(row)
                } else if !(subview is NSScrollView) {
                    collectRows(in: subview, into: &rows)
                }
            }
        }

        private static func position(of row: NSView, in documentView: NSView) -> RowPosition {
            let frame = row.convert(row.bounds, to: documentView)
            let top = documentView.isFlipped ? frame.minY : documentView.bounds.maxY - frame.maxY
            return RowPosition(row: row, top: Double(top), height: Double(frame.height))
        }
    }
}
