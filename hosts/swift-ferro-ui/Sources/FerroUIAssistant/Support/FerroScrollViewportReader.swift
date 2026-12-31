import AppKit
import FerroUIKit
import SwiftUI

/// Reports the geometry of the scroll view it is placed in, and whether the person moved it.
///
/// Put it in the background of a scroll view's content. It measures AppKit's scroll view
/// directly, because that is the only place that tells a wheel, trackpad or scroller move
/// apart from content that grew or a scroll the view made itself.
///
/// A move the person makes is reported at once, with the offset it began at, so that nothing
/// that arrives in the same turn of the run loop can be mistaken for it or undo it. Every
/// other change is reported once for each turn of the run loop, after layout has finished.
struct FerroScrollViewportReader: NSViewRepresentable {
    /// Called once for each scroll view the reader is created in, before its first report.
    let onCreate: @MainActor () -> Void
    let onChange: @MainActor (FerroTranscriptViewport, FerroTranscriptViewportCause) -> Void

    func makeNSView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.onChange = onChange
        onCreate()
        return view
    }

    func updateNSView(_ view: ProbeView, context: Context) {
        view.onChange = onChange
    }

    final class ProbeView: NSView {
        var onChange: (@MainActor (FerroTranscriptViewport, FerroTranscriptViewportCause) -> Void)?

        private weak var observedScrollView: NSScrollView?
        private var reportIsScheduled = false
        private var lastReported: FerroTranscriptViewport?
        /// The offset the content was last seen at.
        private var lastSeenOffset: Double?
        /// The offset the content had before its latest move, until that move is reported.
        private var offsetBeforeLatestMove: Double?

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

        private func observeEnclosingScrollView() {
            let scrollView = window == nil ? nil : enclosingScrollView
            guard scrollView !== observedScrollView else { return }
            NotificationCenter.default.removeObserver(self)
            observedScrollView = scrollView
            lastReported = nil
            lastSeenOffset = nil
            offsetBeforeLatestMove = nil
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
            guard let viewport = measure() else { return }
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
    }
}
