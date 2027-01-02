import AppKit
import FerroUIKit
import SwiftUI
import Testing
@testable import FerroUIAssistant

/// Hosts a transcript view in an off-screen window and drives it the way a person would:
/// wheel events through AppKit's own scroll handling and mouse clicks through the window.
@MainActor
final class TranscriptHarness {
    private let window: NSWindow
    private let host: NSHostingView<AnyView>
    private let watch: TestRunWatchdog.Watch
    private(set) var size: CGSize

    init(size: CGSize = CGSize(width: 320, height: 420), _ content: some View) {
        watch = TestRunWatchdog.shared.begin(Test.current?.name ?? "A test in a window")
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

    deinit {
        TestRunWatchdog.shared.end(watch)
    }

    func close() {
        window.orderOut(nil)
        TestRunWatchdog.shared.end(watch)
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

    /// Runs the layout pass that comes before the next frame is drawn, in this turn of the
    /// run loop.
    func layOutBeforeDrawing() {
        host.layoutSubtreeIfNeeded()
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

    /// AppKit can defer a wheel tick. Give it a turn between ticks, then let any pending
    /// movement finish before measuring. A stuck view still fails the caller's assertions.
    func wheel(deltaY: Int32, until reached: () -> Bool) async throws {
        for _ in 0..<16 {
            wheel(deltaY: deltaY)
            try await Task.sleep(for: .milliseconds(25))
            if reached() { break }
        }
        await settle()
    }

    /// Sends one wheel event to the transcript. Positive `deltaY` scrolls up, towards older messages.
    func wheel(deltaY: Int32) {
        guard let scrollView, scrollView.window === window, scrollView.documentView != nil else {
            Issue.record("The transcript needs an attached scroll view before a wheel event")
            return
        }
        guard let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .pixel,
            wheelCount: 1,
            wheel1: deltaY,
            wheel2: 0,
            wheel3: 0
        ).flatMap(NSEvent.init(cgEvent:)) else {
            Issue.record("Could not create the transcript wheel event")
            return
        }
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

    /// Every scroll view in the hosted view, the transcript's included.
    var allScrollViews: [NSScrollView] {
        var found: [NSScrollView] = []
        Self.collectScrollViews(in: host, into: &found)
        return found
    }

    /// The prompt box: the scroll view around the text a person types.
    var promptBox: NSScrollView? {
        allScrollViews.first { $0.documentView is NSTextView }
    }

    /// Where a view is in the hosted view, measured from the hosted view's top-left corner.
    func frameFromTop(of view: NSView) -> CGRect {
        let frame = view.convert(view.bounds, to: host)
        guard !host.isFlipped else { return frame }
        return CGRect(x: frame.minX, y: host.bounds.height - frame.maxY, width: frame.width, height: frame.height)
    }

    /// Where a marked view is in the hosted view, measured from the hosted view's top-left
    /// corner. A view marks itself with `TranscriptRowMarker`.
    func frameFromTop(ofMarker id: String) -> CGRect? {
        var frame: CGRect?
        Self.collectMarkers(in: host) { markerID, marker in
            if markerID == id {
                frame = frameFromTop(of: marker)
            }
        }
        return frame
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

    /// Whether the lowest `height` points of the transcript's viewport draw anything besides
    /// their background: text, a border or a row's fill.
    func drawsContent(inBottom height: CGFloat) -> Bool {
        guard let scrollView else { return false }
        let viewport = scrollView.convert(scrollView.bounds, to: host)
        let strip = NSRect(
            x: viewport.minX,
            y: host.isFlipped ? viewport.maxY - height : viewport.minY,
            width: viewport.width - 24,
            height: height
        )
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: strip) else { return false }
        host.cacheDisplay(in: strip, to: bitmap)
        guard let background = bitmap.colorAt(x: 2, y: bitmap.pixelsHigh - 2)?.usingColorSpace(.sRGB) else { return false }
        var differing = 0
        for y in stride(from: 0, to: bitmap.pixelsHigh, by: 2) {
            for x in stride(from: 0, to: bitmap.pixelsWide, by: 2) {
                guard let pixel = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                let distance = abs(pixel.redComponent - background.redComponent)
                    + abs(pixel.greenComponent - background.greenComponent)
                    + abs(pixel.blueComponent - background.blueComponent)
                if distance > 0.2 {
                    differing += 1
                }
            }
        }
        return differing > 40
    }

    /// Clicks a point given from the bottom-left corner of the hosted view.
    ///
    /// Only for SwiftUI controls, which take the press and the release as two events. An
    /// AppKit control such as a text field follows the mouse inside the press and waits there
    /// for a release from the event queue. That release cannot be queued here: posting an
    /// event stops the main run loop, and a test process whose main run loop stops exits.
    func click(x: CGFloat, yFromBottom: CGFloat) {
        let point = NSPoint(x: x, y: yFromBottom)
        let now = ProcessInfo.processInfo.systemUptime
        guard let press = mouseEvent(.leftMouseDown, at: point, time: now, pressure: 1),
              let release = mouseEvent(.leftMouseUp, at: point, time: now + 0.01, pressure: 0)
        else { return }
        window.sendEvent(press)
        window.sendEvent(release)
    }

    private func mouseEvent(_ type: NSEvent.EventType, at point: NSPoint, time: TimeInterval, pressure: Float) -> NSEvent? {
        NSEvent.mouseEvent(
            with: type,
            location: point,
            modifierFlags: [],
            timestamp: time,
            windowNumber: window.windowNumber,
            context: nil,
            eventNumber: 0,
            clickCount: 1,
            pressure: pressure
        )
    }

    /// Clicks the trailing end of the row directly under the transcript's scroll view, where
    /// the Latest bar has its button. `barHeight` is the height of that row.
    func clickTrailingEndUnderTranscript(barHeight: CGFloat) {
        guard let scrollView else { return }
        let viewport = scrollView.convert(scrollView.bounds, to: host)
        let lowerEdgeFromBottom = host.isFlipped ? host.bounds.height - viewport.maxY : viewport.minY
        click(x: viewport.maxX - 40, yFromBottom: lowerEdgeFromBottom - barHeight / 2)
    }

    /// Types into the text field at a point given from the bottom-left corner of the hosted
    /// view: gives it the keyboard focus, then replaces its text through the field editor, as
    /// typing does. It sends no click, because a field editor follows the mouse after a press
    /// until the button comes up.
    @discardableResult
    func type(_ text: String, intoFieldAtX x: CGFloat, yFromBottom: CGFloat) -> Bool {
        let point = NSPoint(x: x, y: yFromBottom)
        var fields: [NSTextField] = []
        Self.collectTextFields(in: host, into: &fields)
        guard let field = fields.first(where: { $0.convert($0.bounds, to: nil).contains(point) }),
              window.makeFirstResponder(field),
              let editor = field.currentEditor() as? NSTextView
        else { return false }
        editor.selectAll(nil)
        editor.insertText(text, replacementRange: editor.selectedRange())
        return true
    }

    private static func collectTextFields(in view: NSView, into found: inout [NSTextField]) {
        if let field = view as? NSTextField {
            found.append(field)
        }
        for subview in view.subviews {
            collectTextFields(in: subview, into: &found)
        }
    }

    /// Clicks the trailing end of the first row of the transcript's content, where the bar that
    /// offers earlier messages has its button. The transcript must be scrolled to its top.
    func clickTrailingEndOfFirstRow(inset: CGFloat = 12, rowHeight: CGFloat = 26) {
        guard let scrollView else { return }
        let viewport = scrollView.convert(scrollView.bounds, to: host)
        let upperEdgeFromBottom = host.isFlipped ? host.bounds.height - viewport.minY : viewport.maxY
        click(x: viewport.maxX - inset - 40, yFromBottom: upperEdgeFromBottom - inset - rowHeight / 2)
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

    /// Waits until the Latest control takes height from the transcript. It appears after the
    /// content has settled, and a busy computer can need longer for that than `settle()` waits.
    func showsLatestControl(below fullHeight: CGFloat, timeout: Duration = .seconds(4)) async -> Bool {
        let clock = ContinuousClock()
        let deadline = clock.now + timeout
        while (scrollView?.frame.height ?? 0) >= fullHeight {
            guard clock.now < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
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

/// A random number generator that gives the same numbers for the same seed, so a test that
/// draws its cases at random draws the same cases on every run.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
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

    /// A conversation whose rows differ widely in height, as real replies do: short prompts,
    /// one-line answers, long answers, lists and code. A lazy list cannot guess its length.
    static func unevenConversation(prefix: String = "u", count: Int) -> [FerroChatMessage] {
        (0..<count).map { index in
            let isPrompt = index.isMultiple(of: 2)
            let body: String
            if isPrompt {
                body = "Prompt \(index)"
            } else {
                switch (index / 2) % 4 {
                case 0:
                    body = "Done."
                case 1:
                    let paragraphs: [String] = (0..<14).map { "Paragraph \($0) of answer \(index), long enough to wrap in a dock." }
                    body = paragraphs.joined(separator: "\n\n")
                case 2:
                    let items: [String] = (0..<9).map { "- Item \($0) of answer \(index)" }
                    body = "A list:\n\n" + items.joined(separator: "\n")
                default:
                    let lines: [String] = (0..<24).map { "let value\($0) = compute(\($0))" }
                    body = "Code:\n\n```swift\n" + lines.joined(separator: "\n") + "\n```"
                }
            }
            return FerroChatMessage(
                id: "\(prefix)\(index)",
                role: isPrompt ? .user : .assistant,
                author: isPrompt ? "You" : "Assistant",
                bodyMarkdown: body
            )
        }
    }

    /// A conversation of a random length whose messages are a few lines or many, at random.
    static func randomConversation(
        prefix: String,
        using generator: inout some RandomNumberGenerator
    ) -> [FerroChatMessage] {
        let count = Int.random(in: 8...70, using: &generator)
        return (0..<count).map { index in
            let isShort = Bool.random(using: &generator)
            let lines = isShort ? Int.random(in: 1...3, using: &generator) : Int.random(in: 10...60, using: &generator)
            let paragraphs: [String] = (0..<lines).map { "Line \($0) of message \(index), with enough words to wrap." }
            return FerroChatMessage(
                id: "\(prefix)\(index)",
                role: index.isMultiple(of: 2) ? .user : .assistant,
                author: index.isMultiple(of: 2) ? "You" : "Assistant",
                bodyMarkdown: paragraphs.joined(separator: "\n\n")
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
