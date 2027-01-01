import AppKit
import SwiftUI

/// Marks where one row of a transcript is, for `FerroScrollViewportReader`. The reader keeps
/// the row the person reads in place when rows above it change height. Put it in the
/// background of the row.
struct FerroTranscriptRowAnchor: NSViewRepresentable {
    func makeNSView(context: Context) -> AnchorView {
        AnchorView()
    }

    func updateNSView(_ view: AnchorView, context: Context) {}

    final class AnchorView: NSView {
        // The anchor only marks a frame: clicks belong to the row in front of it.
        override func hitTest(_ point: NSPoint) -> NSView? {
            nil
        }
    }
}
