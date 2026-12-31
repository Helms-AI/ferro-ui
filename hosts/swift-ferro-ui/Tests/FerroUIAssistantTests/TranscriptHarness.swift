import AppKit
import FerroUIKit
import SwiftUI
@testable import FerroUIAssistant

/// Hosts a transcript view in an off-screen window and drives it the way a person would:
/// wheel events through AppKit's own scroll handling and mouse clicks through the window.
@MainActor
final class TranscriptHarness {
    private let window: NSWindow
    private let host: NSHostingView<AnyView>
    private(set) var size: CGSize

    init(size: CGSize = CGSize(width: 320, height: 420), _ content: some View) {
        self.size = size
        host = NSHostingView(rootView: AnyView(content.frame(width: size.width, height: size.height)))
        window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        // The window must be on a display for AppKit to deliver wheel scrolling, so it stays
        // on screen but invisible, behind every other window and out of reach of real clicks.
        window.alphaValue = 0
        window.ignoresMouseEvents = true
        window.contentView = host
        window.orderBack(nil)
    }

    func close() {
        window.orderOut(nil)
    }

    /// Replaces the hosted view, keeping its state, as a host does when its data changes.
    func show(_ content: some View) {
        host.rootView = AnyView(content.frame(width: size.width, height: size.height))
    }

    /// Resizes the hosted view and its window, as a dock resize or a growing composer does.
    func resize(to newSize: CGSize, _ content: some View) {
        size = newSize
        window.setContentSize(newSize)
        show(content)
    }

    /// The transcript's scroll view: the tallest scroll view that is not inside another one.
    var scrollView: NSScrollView? {
        var found: [NSScrollView] = []
        Self.collectScrollViews(in: host, into: &found)
        return found
            .filter { $0.superview?.enclosingScrollView == nil }
            .max { $0.frame.height < $1.frame.height }
    }

    private static func collectScrollViews(in view: NSView, into found: inout [NSScrollView]) {
        if let scrollView = view as? NSScrollView {
            found.append(scrollView)
        }
        for subview in view.subviews {
            collectScrollViews(in: subview, into: &found)
        }
    }

    var offset: CGFloat { scrollView?.contentView.bounds.minY ?? 0 }
    var contentHeight: CGFloat { scrollView?.documentView?.frame.height ?? 0 }
    var viewportHeight: CGFloat { scrollView?.contentView.bounds.height ?? 0 }
    /// The offset at which the end of the content is at the bottom of the viewport.
    var latestOffset: CGFloat { max(0, contentHeight - viewportHeight) }
    /// How far the view is from showing exactly the end of the content: short of it, or
    /// resting past it with empty space under the latest message.
    var distanceFromLatest: CGFloat { abs(latestOffset - offset) }

    /// Sends one wheel event to the transcript. Positive `deltaY` scrolls up, towards older messages.
    func wheel(deltaY: Int32) {
        guard let scrollView,
              let event = CGEvent(
                  scrollWheelEvent2Source: nil,
                  units: .pixel,
                  wheelCount: 1,
                  wheel1: deltaY,
                  wheel2: 0,
                  wheel3: 0
              ).flatMap(NSEvent.init(cgEvent:))
        else { return }
        scrollView.scrollWheel(with: event)
    }

    /// Sends one wheel event to whatever is under the middle of `view`, the way AppKit routes
    /// the wheel to the view under the pointer. Returns whether something took the event.
    @discardableResult
    func wheel(deltaY: Int32, overMiddleOf view: NSView) -> Bool {
        let frame = view.convert(view.bounds, to: host)
        guard let target = host.hitTest(NSPoint(x: frame.midX, y: frame.midY)),
              let event = CGEvent(
                  scrollWheelEvent2Source: nil,
                  units: .pixel,
                  wheelCount: 1,
                  wheel1: deltaY,
                  wheel2: 0,
                  wheel3: 0
              ).flatMap(NSEvent.init(cgEvent:))
        else { return false }
        target.scrollWheel(with: event)
        return true
    }

    /// Scrolls by a page without wheel or pointer, as the Page Up and Page Down keys and
    /// assistive scrolling do. AppKit animates the move.
    func page(up: Bool) {
        if up {
            scrollView?.pageUp(nil)
        } else {
            scrollView?.pageDown(nil)
        }
    }

    /// The scroll views inside the transcript, such as a code block that scrolls sideways.
    var nestedScrollViews: [NSScrollView] {
        var found: [NSScrollView] = []
        Self.collectScrollViews(in: host, into: &found)
        let transcript = scrollView
        return found.filter { $0 !== transcript }
    }

    /// How far below the top of the transcript's viewport each marked row is, for the rows
    /// that exist. A row marks itself with `TranscriptRowMarker`.
    var markedRows: [String: CGFloat] {
        guard let scrollView else { return [:] }
        let viewport = scrollView.convert(scrollView.bounds, to: nil)
        var rows: [String: CGFloat] = [:]
        Self.collectMarkers(in: host) { id, marker in
            rows[id] = viewport.maxY - marker.convert(marker.bounds, to: nil).maxY
        }
        return rows
    }

    /// The marked rows whose marker is inside the transcript's viewport.
    var rowsInView: Set<String> {
        let height = scrollView?.frame.height ?? 0
        return Set(markedRows.filter { $0.value >= 0 && $0.value <= height }.keys)
    }

    private static func collectMarkers(in view: NSView, _ visit: (String, NSView) -> Void) {
        if let id = view.identifier?.rawValue, id.hasPrefix(TranscriptRowMarker.prefix) {
            visit(String(id.dropFirst(TranscriptRowMarker.prefix.count)), view)
        }
        for subview in view.subviews {
            collectMarkers(in: subview, visit)
        }
    }

    /// Whether a strip of the hosted view, `height` points up from its bottom edge, draws
    /// anything in the hue of `color`. Hue is compared, not the exact color, because a drawn
    /// pixel is in the display's color space.
    func bottomStrip(height: CGFloat, showsHueOf color: FerroRgb) -> Bool {
        let strip = NSRect(
            x: 0,
            y: host.isFlipped ? host.bounds.height - height : 0,
            width: host.bounds.width,
            height: height
        )
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: strip) else { return false }
        host.cacheDisplay(in: strip, to: bitmap)
        let wanted = NSColor(
            srgbRed: CGFloat(color.r) / 255,
            green: CGFloat(color.g) / 255,
            blue: CGFloat(color.b) / 255,
            alpha: 1
        ).hueComponent
        for y in 0..<bitmap.pixelsHigh {
            for x in 0..<bitmap.pixelsWide {
                guard let pixel = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                let hueDistance = abs(pixel.hueComponent - wanted)
                if pixel.saturationComponent > 0.35, min(hueDistance, 1 - hueDistance) < 0.05 {
                    return true
                }
            }
        }
        return false
    }

    /// Clicks a point given from the bottom-left corner of the hosted view.
    func click(x: CGFloat, yFromBottom: CGFloat) {
        let point = NSPoint(x: x, y: yFromBottom)
        let now = ProcessInfo.processInfo.systemUptime
        for (type, pressure, time) in [(NSEvent.EventType.leftMouseDown, Float(1), now), (.leftMouseUp, Float(0), now + 0.01)] {
            guard let event = NSEvent.mouseEvent(
                with: type,
                location: point,
                modifierFlags: [],
                timestamp: time,
                windowNumber: window.windowNumber,
                context: nil,
                eventNumber: 0,
                clickCount: 1,
                pressure: pressure
            ) else { continue }
            window.sendEvent(event)
        }
    }

    /// Types into the text field at a point given from the bottom-left corner of the hosted
    /// view: clicks it, then replaces its text through the field editor, as typing does.
    @discardableResult
    func type(_ text: String, intoFieldAtX x: CGFloat, yFromBottom: CGFloat) -> Bool {
        click(x: x, yFromBottom: yFromBottom)
        guard let editor = window.firstResponder as? NSTextView else { return false }
        editor.selectAll(nil)
        editor.insertText(text, replacementRange: editor.selectedRange())
        return true
    }

    /// Waits until the scroll geometry has stopped changing.
    func settle(quietFor quiet: Duration = .milliseconds(200), timeout: Duration = .seconds(4)) async {
        let clock = ContinuousClock()
        let deadline = clock.now + timeout
        var last = geometry
        var quietSince = clock.now
        while clock.now < deadline {
            try? await Task.sleep(for: .milliseconds(20))
            let current = geometry
            if current != last {
                last = current
                quietSince = clock.now
            } else if clock.now - quietSince >= quiet {
                return
            }
        }
    }

    private var geometry: [CGFloat] {
        [offset, contentHeight, viewportHeight, scrollView?.frame.height ?? 0]
    }
}

/// Marks one message's row with an AppKit view, so a test can find where the row is on screen.
/// Put it in the message's attachment slot.
struct TranscriptRowMarker: NSViewRepresentable {
    static let prefix = "transcript-row-"

    let id: String

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        view.identifier = NSUserInterfaceItemIdentifier(Self.prefix + id)
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        view.identifier = NSUserInterfaceItemIdentifier(Self.prefix + id)
    }
}

enum TranscriptFixtures {
    static func conversation(prefix: String = "m", count: Int) -> [FerroChatMessage] {
        (0..<count).map { index in
            FerroChatMessage(
                id: "\(prefix)\(index)",
                role: index.isMultiple(of: 2) ? .user : .assistant,
                author: index.isMultiple(of: 2) ? "You" : "Assistant",
                bodyMarkdown: "Message \(index)\n\nA paragraph long enough to wrap onto a few lines in a narrow dock."
            )
        }
    }

    static func reply(id: String, lines: Int, streaming: Bool = true) -> FerroChatMessage {
        FerroChatMessage(
            id: id,
            role: .assistant,
            author: "Assistant",
            bodyMarkdown: (0..<lines).map { "Line \($0)" }.joined(separator: "\n\n"),
            streamState: streaming ? .streaming : .complete,
            streaming: streaming
        )
    }

    /// A reply that is still thinking: its reasoning trace is open and grows.
    static func thinkingReply(id: String, paragraphs: Int) -> FerroChatMessage {
        FerroChatMessage(
            id: id,
            role: .assistant,
            author: "Assistant",
            streamState: .thinking,
            streaming: true,
            thinkingMarkdown: (0..<paragraphs).map { "Thought \($0)" }.joined(separator: "\n\n")
        )
    }

    /// A reply that has called tools: one row for each call.
    static func toolReply(id: String, tools: Int) -> FerroChatMessage {
        FerroChatMessage(
            id: id,
            role: .assistant,
            author: "Assistant",
            streamState: .streaming,
            streaming: true,
            toolCalls: (0..<tools).map { index in
                FerroChatToolTrace(
                    id: "\(id)-tool-\(index)",
                    toolName: "read_file",
                    status: index == tools - 1 ? .running : .succeeded
                )
            }
        )
    }

    static func prompt(id: String) -> FerroChatMessage {
        FerroChatMessage(id: id, role: .user, author: "You", bodyMarkdown: "A new prompt")
    }
}
