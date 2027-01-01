import Foundation

/// The part of a transcript that is laid out: its latest page of messages, the messages that
/// arrived since, and the earlier pages the person asked for.
///
/// A transcript lays out every row it shows, so that its length is measured and never
/// guessed: a list that loads rows as they scroll into view can only guess its length, and
/// when it guesses too long, scrolling to the end shows no row at all. Laying out every row of
/// a long conversation costs too much, so the window bounds it.
///
/// The window starts at one message and keeps that start while messages arrive, so nothing
/// above what the person reads changes. It starts over at the latest page when it opens.
package struct FerroTranscriptWindow: Equatable, Sendable {
    /// How much one page holds, in lines of text: about six screens of a side dock.
    package static let pageWeight = 120
    /// The number of characters counted as one line of text.
    package static let lineLength = 80
    /// What one tool call weighs, in lines of text.
    package static let toolCallWeight = 2

    /// The first message that is laid out. `nil` until the window opens on a message.
    package private(set) var firstShownID: String?

    package init() {}

    /// Starts over at the latest page of `messages`.
    package mutating func open(_ messages: [FerroChatMessage]) {
        let start = Self.pageStart(endingAt: messages.count, in: messages)
        firstShownID = messages.indices.contains(start) ? messages[start].id : nil
    }

    /// Adds the page before the first message that is laid out.
    package mutating func showEarlier(in messages: [FerroChatMessage]) {
        let start = Self.pageStart(endingAt: firstShownIndex(in: messages), in: messages)
        firstShownID = messages.indices.contains(start) ? messages[start].id : nil
    }

    /// The messages that are laid out: from the one the window starts at to the latest.
    package func shown(of messages: [FerroChatMessage]) -> ArraySlice<FerroChatMessage> {
        messages[firstShownIndex(in: messages)...]
    }

    /// How many messages come before the ones that are laid out.
    package func hiddenCount(in messages: [FerroChatMessage]) -> Int {
        firstShownIndex(in: messages)
    }

    /// Where the window starts in `messages`. A window that has not opened, or whose first
    /// message is no longer in the list, starts at the latest page.
    private func firstShownIndex(in messages: [FerroChatMessage]) -> Int {
        if let firstShownID, let index = messages.firstIndex(where: { $0.id == firstShownID }) {
            return index
        }
        return Self.pageStart(endingAt: messages.count, in: messages)
    }

    /// The index at which the page that ends before `end` starts. A page holds as many
    /// messages as fit its weight, and always at least one.
    private static func pageStart(endingAt end: Int, in messages: [FerroChatMessage]) -> Int {
        var start = min(max(end, 0), messages.count)
        var total = 0
        while start > 0 {
            let next = weight(of: messages[start - 1])
            if total > 0, total + next > pageWeight { break }
            total += next
            start -= 1
        }
        return start
    }

    /// What laying out a message costs, in lines of text: one for its header, one for each
    /// line its text and reasoning wrap to, and a fixed amount for each tool call.
    package static func weight(of message: FerroChatMessage) -> Int {
        1 + lineCount(of: message.bodyMarkdown)
            + lineCount(of: message.thinkingMarkdown)
            + message.toolCalls.count * toolCallWeight
    }

    private static func lineCount(of text: String) -> Int {
        var lines = 0
        for line in text.utf8.split(separator: UInt8(ascii: "\n"), omittingEmptySubsequences: true) {
            lines += max(1, (line.count + lineLength - 1) / lineLength)
        }
        return lines
    }
}
