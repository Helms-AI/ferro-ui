import FerroUIAssistant
import FerroUIKit
import SwiftUI

// What a host app puts in and around a transcript. This file imports the library the way a
// host does, without access to its internals, so everything here uses public API only.

/// A host-supplied block after the conversation whose height the test controls.
struct HostFeed: View {
    /// How tall each row of the feed is.
    static let rowHeight: CGFloat = 40

    let rows: Int

    var body: some View {
        ForEach(0..<rows, id: \.self) { row in
            Text("Feed row \(row)")
                .foregroundStyle(.white)
                .frame(height: Self.rowHeight)
                .background(TranscriptRowMarker(id: Self.rowID(row)))
        }
    }

    /// The identifier a feed row marks itself with, so a test can find it on screen.
    static func rowID(_ row: Int) -> String {
        "feed-\(row)"
    }
}

/// A host-supplied disclosure under one message. Opening it reports to the transcript the
/// way the built-in disclosures do.
struct HostDisclosure: View {
    let isOpen: Bool

    @Environment(\.ferroTranscriptDisclosure) private var disclosure

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Details")
            if isOpen {
                Color.clear.frame(height: 500)
            }
        }
        .onChange(of: isOpen) { _, opened in
            if opened {
                disclosure?.personOpened()
            }
        }
    }
}

/// A host that keeps the transcript alive in one tab while another tab is shown.
struct TabbedHost: View {
    let selection: Int
    let messages: [FerroChatMessage]

    var body: some View {
        TabView(selection: .constant(selection)) {
            FerroChatThread(messages: messages, tokens: .dark, onExportMarkdown: { _ in }, onClear: {})
                .tabItem { Text("Assistant") }
                .tag(0)
            Text("Inspector")
                .tabItem { Text("Inspector") }
                .tag(1)
        }
    }
}

/// A host that shows the assistant dock on most screens and, on one screen, a dock it builds
/// itself around a new transcript: a tab bar, the transcript and a composer.
struct ScreenSwitchingHost: View {
    let messages: [FerroChatMessage]
    let showsOwnDock: Bool
    var feedRows = 0

    var body: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            if showsOwnDock {
                VStack(spacing: 0) {
                    Text("Assistant   Inspector").frame(height: 34)
                    FerroChatThread(
                        messages: messages,
                        tokens: .dark,
                        onExportMarkdown: { _ in },
                        onClear: {},
                        messageAttachment: { TranscriptRowMarker(id: $0.id).frame(height: 1) },
                        trailingFeed: { HostFeed(rows: feedRows) }
                    )
                    FerroPromptComposer(
                        draft: .constant(""),
                        isBusy: false,
                        isExpanded: false,
                        hasDrawerContent: false,
                        isCompact: true,
                        tokens: .dark,
                        onSend: {},
                        onStop: {}
                    )
                }
                .frame(width: 460)
            } else {
                DockHost(messages: messages, width: 460)
            }
        }
    }
}

/// A host's assistant dock at the right edge of a window.
struct DockHost: View {
    let messages: [FerroChatMessage]
    var collapsed = false
    var width: Double = 320
    var approvals: [FerroToolApprovalItem] = []

    var body: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            FerroAssistantDock(
                dockEdge: .constant(.right),
                pinned: .constant(true),
                collapsed: .constant(collapsed),
                size: .constant(width),
                sizeRange: 240...600,
                defaultSize: 320,
                accessLevel: .workspace,
                messages: messages,
                pendingApprovals: approvals,
                draft: .constant(""),
                tokens: .dark,
                onSend: {},
                onStop: {}
            )
        }
    }
}
