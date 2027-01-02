import AppKit
import SwiftUI

/// The version that `ferro-kit` built into an app, as people read it.
public struct FerroAppVersion: Equatable, Sendable {
    /// Everything that identifies the build, such as `0.6.0-preview.9+g7011a35`.
    public let full: String

    public init(_ full: String) {
        self.full = full.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var withoutCommit: String { String(full.prefix { $0 != "+" }) }

    public var isPreview: Bool { withoutCommit.contains("-preview") }

    public var short: String {
        if full.isEmpty { return "Unknown version" }
        guard isPreview else { return withoutCommit }
        return withoutCommit.prefix { $0 != "-" } + " Preview"
    }

    public var spoken: String { full.isEmpty ? short : "Version \(short)" }
}

/// The app's version as quiet text, for the end of a sidebar or a settings page.
/// A click copies the full version, which names the exact build in a bug report.
///
/// The font and the color come from the surrounding view, in a lighter tone, so the label follows the app's theme.
public struct FerroVersionLabel: View {
    private let version: FerroAppVersion
    @State private var copied = false

    /// - Parameter version: `BuildIdentity.version`. Never type a number here.
    public init(_ version: String) {
        self.version = FerroAppVersion(version)
    }

    public var body: some View {
        Button(action: copy) {
            // The hidden text keeps the width, so nothing beside the label moves.
            Text(version.short)
                .opacity(copied ? 0 : 1)
                .overlay(alignment: .leading) { if copied { Text("Copied") } }
                .monospacedDigit()
                .lineLimit(1)
                .truncationMode(.middle)
                .foregroundStyle(.secondary)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("\(version.full.isEmpty ? version.short : version.full). Click to copy.")
        .accessibilityLabel(version.spoken)
        .accessibilityHint("Copies the full version")
        .task(id: copied) {
            guard copied else { return }
            try? await Task.sleep(for: .seconds(1.5))
            copied = false
        }
    }

    private func copy() {
        guard !version.full.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(version.full, forType: .string)
        copied = true
    }
}
