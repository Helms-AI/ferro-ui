import SwiftUI

/// Lets a disclosure inside a transcript tell the transcript that the person opened it.
///
/// A transcript that follows its latest message keeps the end in view whenever its content
/// grows. Content that grows because the person opened something is different: what they
/// opened must stay where it is. A view shown inside `FerroChatThread`, such as a message
/// attachment, reads this value from the environment and calls `personOpened(settlingAfter:)`
/// just before it opens. Closing needs no call, and neither does a disclosure that opens
/// without the person asking for it.
public struct FerroTranscriptDisclosure {
    /// Time allowed, after a disclosure has grown, for its new size to be measured.
    static var settleMargin: TimeInterval { 0.12 }

    private let onPersonOpened: @MainActor (TimeInterval) -> Void

    init(onPersonOpened: @escaping @MainActor (TimeInterval) -> Void) {
        self.onPersonOpened = onPersonOpened
    }

    /// Call just before the disclosure opens. `duration` is how long its content takes to
    /// grow: the length of the opening animation, or zero when it opens at once.
    @MainActor
    public func personOpened(settlingAfter duration: TimeInterval = 0) {
        onPersonOpened(max(0, duration))
    }
}

private struct FerroTranscriptDisclosureKey: EnvironmentKey {
    static var defaultValue: FerroTranscriptDisclosure? { nil }
}

public extension EnvironmentValues {
    /// The enclosing transcript's disclosure reporter, or `nil` outside a transcript.
    internal(set) var ferroTranscriptDisclosure: FerroTranscriptDisclosure? {
        get { self[FerroTranscriptDisclosureKey.self] }
        set { self[FerroTranscriptDisclosureKey.self] = newValue }
    }
}
