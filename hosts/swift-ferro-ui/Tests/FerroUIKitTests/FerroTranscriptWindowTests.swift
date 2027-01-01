import Foundation
import Testing
@testable import FerroUIKit

/// A message whose text is `lines` short lines.
private func message(_ id: String, lines: Int = 1, role: FerroChatRole = .assistant) -> FerroChatMessage {
    let text: [String] = (0..<lines).map { "Line \($0)" }
    return FerroChatMessage(id: id, role: role, author: "Someone", bodyMarkdown: text.joined(separator: "\n"))
}

/// A conversation of `count` messages, each one tenth of a page.
private func conversation(_ count: Int) -> [FerroChatMessage] {
    let lines = FerroTranscriptWindow.pageWeight / 10 - 1
    return (0..<count).map { message("m\($0)", lines: lines) }
}

private func ids(_ messages: ArraySlice<FerroChatMessage>) -> [String] {
    messages.map(\.id)
}

@Suite("FerroTranscriptWindow")
struct FerroTranscriptWindowTests {
    // MARK: Weight

    @Test("A message weighs one line for its header and one for each line it shows")
    func weightCountsLines() {
        #expect(FerroTranscriptWindow.weight(of: message("a", lines: 1)) == 2)
        #expect(FerroTranscriptWindow.weight(of: message("a", lines: 12)) == 13)
        #expect(FerroTranscriptWindow.weight(of: FerroChatMessage(id: "a", role: .assistant, author: "A")) == 1)
    }

    @Test("Blank lines weigh nothing, and a long line weighs as many lines as it wraps to")
    func weightCountsWrappedLines() {
        let spaced = FerroChatMessage(id: "a", role: .assistant, author: "A", bodyMarkdown: "One\n\n\nTwo\n")
        #expect(FerroTranscriptWindow.weight(of: spaced) == 3)

        let long = String(repeating: "x", count: FerroTranscriptWindow.lineLength * 3)
        let wrapped = FerroChatMessage(id: "a", role: .assistant, author: "A", bodyMarkdown: long)
        #expect(FerroTranscriptWindow.weight(of: wrapped) == 4)
    }

    @Test("Reasoning and tool calls weigh too")
    func weightCountsReasoningAndTools() {
        let reply = FerroChatMessage(
            id: "a",
            role: .assistant,
            author: "A",
            bodyMarkdown: "Done",
            thinkingMarkdown: "First\nSecond",
            toolCalls: [
                FerroChatToolTrace(id: "t1", toolName: "read_file", status: .succeeded),
                FerroChatToolTrace(id: "t2", toolName: "read_file", status: .succeeded)
            ]
        )
        #expect(FerroTranscriptWindow.weight(of: reply) == 1 + 1 + 2 + 2 * FerroTranscriptWindow.toolCallWeight)
    }

    // MARK: Opening

    @Test("A conversation that fits one page is laid out whole")
    func shortConversationIsWhole() {
        let messages = conversation(10)
        var window = FerroTranscriptWindow()
        window.open(messages)
        #expect(window.hiddenCount(in: messages) == 0)
        #expect(ids(window.shown(of: messages)) == messages.map(\.id))
    }

    @Test("A long conversation opens with its latest page")
    func longConversationOpensWithLatestPage() {
        let messages = conversation(35)
        var window = FerroTranscriptWindow()
        window.open(messages)
        #expect(window.hiddenCount(in: messages) == 25)
        #expect(ids(window.shown(of: messages)) == (25..<35).map { "m\($0)" })
    }

    @Test("A message heavier than a page is still laid out, alone")
    func heavyLatestMessageIsShown() {
        let messages = conversation(5) + [message("heavy", lines: FerroTranscriptWindow.pageWeight * 2)]
        var window = FerroTranscriptWindow()
        window.open(messages)
        #expect(ids(window.shown(of: messages)) == ["heavy"])
        #expect(window.hiddenCount(in: messages) == 5)
    }

    @Test("Before it opens, a window shows the latest page")
    func unopenedWindowShowsLatestPage() {
        let messages = conversation(35)
        let window = FerroTranscriptWindow()
        #expect(window.hiddenCount(in: messages) == 25)
    }

    @Test("An empty conversation shows nothing and hides nothing")
    func emptyConversation() {
        var window = FerroTranscriptWindow()
        window.open([])
        #expect(window.shown(of: []).isEmpty)
        #expect(window.hiddenCount(in: []) == 0)
    }

    // MARK: Staying in place

    @Test("New messages are laid out without moving where the window starts")
    func newMessagesKeepTheStart() {
        var messages = conversation(35)
        var window = FerroTranscriptWindow()
        window.open(messages)
        messages += (35..<60).map { message("m\($0)", lines: 11) }
        #expect(window.hiddenCount(in: messages) == 25)
        #expect(window.shown(of: messages).count == 35)
    }

    @Test("Opening again starts over at the latest page")
    func openingAgainTrims() {
        var messages = conversation(35)
        var window = FerroTranscriptWindow()
        window.open(messages)
        messages += (35..<60).map { message("m\($0)", lines: 11) }
        window.open(messages)
        #expect(window.hiddenCount(in: messages) == 50)
    }

    @Test("When the message the window starts at is gone, the window shows the latest page")
    func removedStartFallsBack() {
        let messages = conversation(35)
        var window = FerroTranscriptWindow()
        window.open(messages)
        let other = (0..<35).map { message("other\($0)", lines: 11) }
        #expect(window.hiddenCount(in: other) == 25)
    }

    // MARK: Earlier pages

    @Test("Showing earlier messages adds one page before the window")
    func showEarlierAddsAPage() {
        let messages = conversation(35)
        var window = FerroTranscriptWindow()
        window.open(messages)

        window.showEarlier(in: messages)
        #expect(window.hiddenCount(in: messages) == 15)
        #expect(window.shown(of: messages).first?.id == "m15")

        window.showEarlier(in: messages)
        window.showEarlier(in: messages)
        #expect(window.hiddenCount(in: messages) == 0)

        window.showEarlier(in: messages)
        #expect(window.hiddenCount(in: messages) == 0)
    }

    @Test("An earlier page that is one heavy message is added whole")
    func showEarlierAddsHeavyMessage() {
        let messages = [message("first"), message("heavy", lines: FerroTranscriptWindow.pageWeight * 3)] + conversation(10)
        var window = FerroTranscriptWindow()
        window.open(messages)
        #expect(window.shown(of: messages).first?.id == "m0")

        window.showEarlier(in: messages)
        #expect(window.shown(of: messages).first?.id == "heavy")

        window.showEarlier(in: messages)
        #expect(window.shown(of: messages).first?.id == "first")
    }
}
