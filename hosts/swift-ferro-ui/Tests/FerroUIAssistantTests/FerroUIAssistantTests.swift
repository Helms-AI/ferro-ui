import FerroUIKit
import SwiftUI
import Testing
@testable import FerroUIAssistant

@Suite("FerroUIAssistant")
@MainActor
struct FerroUIAssistantTests {
    @Test("Instantiates atoms, molecules, and organisms across dark and light themes")
    func instantiateViewsAcrossThemes() {
        let themes: [FerroThemeTokens] = [.dark, .light]
        let sampleTrace = FerroChatToolTrace(
            id: "tc1",
            toolName: "lookup_symbol",
            status: .succeeded,
            durationMs: 24,
            inputJSON: "{\"name\":\"Dock\"}",
            outputJSON: "{\"found\":true}",
            open: true,
            requiresApproval: false
        )
        let sampleApproval = FerroToolApprovalItem(
            id: "ap1",
            title: "Run check",
            toolName: "shell_exec",
            arguments: [FerroToolApprovalArg(key: "cmd", value: "swift test")]
        )
        let sampleCitation = FerroCitationItem(
            id: "c1",
            index: 1,
            label: "Protocol",
            sourcePath: "src/ui/genui/assistant_stream.ferro",
            excerpt: "Eleven streaming event kinds",
            url: "/docs/protocol"
        )
        let sampleMessage = FerroChatMessage(
            id: "m1",
            role: .assistant,
            author: "Assistant",
            timestamp: "now",
            bodyMarkdown: "# Heading\n\n- [x] Done\n- [ ] Next\n\n```swift\nlet ok = true\n```",
            modelLabel: "Model A",
            streamState: .complete,
            streaming: false,
            thinkingMarkdown: "Checked layout rules.",
            thinkingMs: 420,
            toolCalls: [sampleTrace],
            citations: [sampleCitation],
            promptTokens: 32,
            completionTokens: 64,
            latencyMs: 180
        )

        for tokens in themes {
            _ = FerroSplitter(
                orientation: .vertical,
                inverted: false,
                value: .constant(320),
                range: 240...600,
                defaultValue: 360,
                tokens: tokens
            ).body
            _ = FerroEdgeTabHandle(title: "Assistant", count: 2, vertical: true, tokens: tokens) {}.body
            _ = FerroEdgeTabHandle(title: "Assistant", count: 0, vertical: false, tokens: tokens) {}.body
            _ = FerroExecutionAccessBadge(level: .workspace, tokens: tokens) {}.body
            _ = FerroActionMenu(title: "Model", systemImage: "cpu", accessibilityLabel: "Model", tokens: tokens) {
                Button("Default") {}
            }.body
            _ = FerroMarkdownView(markdown: sampleMessage.bodyMarkdown, streaming: true, tokens: tokens).body
            _ = FerroToolCallCard(trace: sampleTrace, tokens: tokens).body
            _ = FerroToolApprovalCard(items: [sampleApproval], tokens: tokens, onApprove: {}, onDecline: {}).body
            _ = FerroCitationInspector(citations: [sampleCitation], tokens: tokens, onOpenCitation: { _ in }).body
            _ = FerroPromptComposer(
                draft: .constant("/pl"),
                slashCommands: [FerroSlashCommand(id: "1", command: "/plan", description: "Plan")],
                attachments: ["notes.md"],
                modelOptions: [FerroComposerOption(id: "m", label: "Standard", isActive: true)],
                effortOptions: [FerroComposerOption(id: "e", label: "Balanced", isActive: true)],
                modeOptions: [FerroComposerOption(id: "d", label: "Edit", isActive: true)],
                disabledReason: nil,
                tokens: tokens,
                onSend: {},
                onStop: {}
            ).body
            _ = FerroChatThread(messages: [sampleMessage], tokens: tokens).body
            _ = FerroChatThread(
                messages: [],
                starterPrompts: ["Summarize changes"],
                tokens: tokens
            ).body
        }
    }

    @Test("Instantiates FerroAssistantDock across bottom, left, and right edges")
    func instantiateDockEdges() {
        for edge in FerroDockEdge.allCases {
            for collapsed in [false, true] {
                _ = FerroAssistantDock(
                    dockEdge: .constant(edge),
                    pinned: .constant(false),
                    collapsed: .constant(collapsed),
                    size: .constant(320),
                    sizeRange: 220...640,
                    defaultSize: 320,
                    accessLevel: .readOnly,
                    messages: [],
                    draft: .constant(""),
                    tokens: edge == .bottom ? .dark : .light,
                    onSend: {},
                    onStop: {}
                ).body
            }
        }
    }

    @Test("Instantiates FerroConversationScopeBar in wide and compact modes")
    func instantiateScopeBarModes() {
        for compact in [false, true] {
            _ = FerroConversationScopeBar(
                accessLevel: .unrestricted,
                dockEdge: compact ? .right : .bottom,
                isPinned: true,
                isCompact: compact,
                tokens: .dark,
                onSelectDockEdge: { _ in },
                onTogglePin: {},
                onCollapse: {},
                onAccessSettings: {}
            ).body
        }
    }
}
