import AppKit
import SwiftUI
import XCTest
@testable import FerroUIWindow

/// The tests use a real window that is never shown.
@MainActor
final class FerroTitlebarChromeTests: XCTestCase {
    private func makeWindow() -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: 900, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered, defer: false
        )
        window.isReleasedWhenClosed = false
        return window
    }

    private func buttons(of window: NSWindow) throws -> [NSButton] {
        try [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton].map {
            try XCTUnwrap(window.standardWindowButton($0))
        }
    }

    private func assertButtonsCentered(
        in window: NSWindow, barHeight: CGFloat, file: StaticString = #filePath, line: UInt = #line
    ) throws {
        let found = try buttons(of: window)
        XCTAssertEqual(found.map(\.frame.minX), FerroTitlebarMetrics.buttonOrigins, file: file, line: line)
        for button in found {
            let fromTop = window.frame.height - button.convert(button.bounds, to: nil).midY
            XCTAssertEqual(fromTop, barHeight / 2, accuracy: 1, file: file, line: line)
        }
    }

    func testTheContentInsetClearsTheLastButton() throws {
        let zoom = try XCTUnwrap(buttons(of: makeWindow()).last)
        let lastOrigin = try XCTUnwrap(FerroTitlebarMetrics.buttonOrigins.last)
        XCTAssertGreaterThan(FerroTitlebarMetrics.contentInset, lastOrigin + zoom.frame.width)
    }

    func testTheWindowLetsItsContentDrawBehindTheTitlebar() {
        let window = makeWindow()
        let coordinator = FerroTitlebarChrome.Coordinator(barHeight: 50)
        coordinator.attach(to: window)
        XCTAssertTrue(window.styleMask.contains(.fullSizeContentView))
        XCTAssertTrue(window.titlebarAppearsTransparent)
        XCTAssertEqual(window.titleVisibility, .hidden)
        XCTAssertFalse(window.isMovableByWindowBackground)
        coordinator.detach()
    }

    func testTheButtonsAreCenteredInTheBar() throws {
        let window = makeWindow()
        let coordinator = FerroTitlebarChrome.Coordinator(barHeight: FerroTitlebarMetrics.barHeight)
        coordinator.attach(to: window)
        try assertButtonsCentered(in: window, barHeight: 50)
        coordinator.detach()
    }

    func testANewBarHeightMovesTheButtons() throws {
        let window = makeWindow()
        let coordinator = FerroTitlebarChrome.Coordinator(barHeight: 50)
        coordinator.attach(to: window)
        coordinator.barHeight = 64
        coordinator.attach(to: window)
        try assertButtonsCentered(in: window, barHeight: 64)
        coordinator.detach()
    }

    func testTheButtonsStayCenteredAfterTheWindowIsResized() async throws {
        let window = makeWindow()
        let coordinator = FerroTitlebarChrome.Coordinator(barHeight: 50)
        coordinator.attach(to: window)
        window.setContentSize(NSSize(width: 1_200, height: 760))
        // The layout runs in a main-actor task after the notification.
        for _ in 0..<50 {
            if try buttons(of: window).map(\.frame.minX) == FerroTitlebarMetrics.buttonOrigins { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try await Task.sleep(for: .milliseconds(20))
        try assertButtonsCentered(in: window, barHeight: 50)
        coordinator.detach()
    }

    func testAWindowWithoutButtonsIsLeftAlone() {
        let window = NSWindow(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let coordinator = FerroTitlebarChrome.Coordinator(barHeight: 50)
        coordinator.attach(to: window)
        XCTAssertNil(window.standardWindowButton(.closeButton))
        coordinator.detach()
    }
}
