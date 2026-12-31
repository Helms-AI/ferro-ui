import AppKit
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

    @Test("FerroThinkingIndicator resolves labels and instantiates across themes and stream states")
    func thinkingIndicatorAcrossThemesAndStates() {
        #expect(FerroThinkingIndicator.statusLabel(for: .thinking, isEmptyContent: false) == "Thinking…")
        #expect(FerroThinkingIndicator.statusLabel(for: .thinking, isEmptyContent: true) == "Thinking…")
        #expect(FerroThinkingIndicator.statusLabel(for: .streaming, isEmptyContent: false) == "Streaming…")
        #expect(FerroThinkingIndicator.statusLabel(for: .streaming, isEmptyContent: true) == "Working…")
        #expect(FerroThinkingIndicator.statusLabel(for: .complete, isEmptyContent: true) == "Working…")
        #expect(FerroThinkingIndicator.statusLabel(for: .complete, isEmptyContent: false) == "")
        #expect(FerroThinkingIndicator.statusLabel(for: .cancelled, isEmptyContent: false) == "")
        #expect(FerroThinkingIndicator.statusLabel(for: .error, isEmptyContent: false) == "")

        let states: [FerroStreamState] = [.thinking, .streaming, .complete, .cancelled, .error]
        for tokens in [FerroThemeTokens.dark, .light] {
            for state in states {
                for isEmpty in [false, true] {
                    _ = FerroThinkingIndicator(
                        streamState: state,
                        isEmptyContent: isEmpty,
                        tokens: tokens
                    ).body
                }
            }
        }
    }

    @Test("FerroChatThread exposes bottom anchor and renders streaming and thinking messages")
    func streamingChatThreadVariants() {
        #expect(FerroChatThread<EmptyView, EmptyView>.bottomAnchorID == "ferro-chat-bottom-anchor")

        let trace = FerroChatToolTrace(id: "t1", toolName: "read_file", status: .running, open: false)
        let messages: [FerroChatMessage] = [
            FerroChatMessage(id: "m1", role: .user, author: "User", bodyMarkdown: "Explain this diff."),
            FerroChatMessage(
                id: "m2",
                role: .assistant,
                author: "Assistant",
                bodyMarkdown: "",
                streamState: .streaming,
                streaming: true,
                thinkingMarkdown: ""
            ),
            FerroChatMessage(
                id: "m3",
                role: .assistant,
                author: "Assistant",
                bodyMarkdown: "",
                streamState: .thinking,
                streaming: true,
                thinkingMarkdown: "Inspecting layout constraints."
            ),
            FerroChatMessage(
                id: "m4",
                role: .assistant,
                author: "Assistant",
                bodyMarkdown: "Streaming response body",
                streamState: .streaming,
                streaming: true,
                thinkingMarkdown: "Analyzed scroll behavior.",
                toolCalls: [trace]
            ),
            FerroChatMessage(
                id: "m5",
                role: .assistant,
                author: "Assistant",
                bodyMarkdown: "Finished response.",
                streamState: .complete,
                streaming: false,
                thinkingMarkdown: "Done thinking.",
                thinkingMs: 850
            ),
            FerroChatMessage(
                id: "m6",
                role: .assistant,
                author: "Assistant",
                bodyMarkdown: "Partial output",
                streamState: .cancelled,
                streaming: false
            ),
            FerroChatMessage(
                id: "m7",
                role: .assistant,
                author: "Assistant",
                streamState: .error,
                streaming: false,
                errorMessage: "Stream interrupted"
            ),
        ]

        for tokens in [FerroThemeTokens.dark, .light] {
            for message in messages {
                _ = FerroChatThread(messages: [message], tokens: tokens).body
            }
            _ = FerroChatThread(messages: messages, tokens: tokens).body
        }
    }

    @Test("FerroMarkdownView renders streaming cursor across all block variants")
    func markdownViewStreamingCursorBlocks() {
        let samples: [String] = [
            "",
            "Plain streaming paragraph",
            "# Streaming Heading",
            "- First item\n- Second item",
            "1. First\n2. Second",
            "- [x] Completed\n- [ ] Pending",
            "> Quoted reasoning line",
            "```swift\nlet streaming = true",
            "```swift\nlet closed = true\n```",
            "| Col A | Col B |\n| --- | --- |\n| 1 | 2 |",
            "---",
        ]

        for tokens in [FerroThemeTokens.dark, .light] {
            for markdown in samples {
                _ = FerroMarkdownView(markdown: markdown, streaming: true, tokens: tokens).body
                _ = FerroMarkdownView(markdown: markdown, streaming: false, tokens: tokens).body
            }
        }
    }

    @Test("FerroPromptComposer floats slash suggestions without expanding layout height")
    func promptComposerWithActiveSlashSuggestions() {
        let commands = (1...8).map { idx in
            FerroSlashCommand(
                id: "cmd-\(idx)",
                command: "/command\(idx)",
                description: "Run workflow step \(idx)"
            )
        }
        let models = [FerroComposerOption(id: "m1", label: "Model A", isActive: true)]
        let efforts = [FerroComposerOption(id: "e1", label: "Balanced", isActive: true)]
        let modes = [FerroComposerOption(id: "d1", label: "Edit", isActive: true)]

        for tokens in [FerroThemeTokens.dark, .light] {
            for compact in [false, true] {
                let closedHeight = NSHostingView(
                    rootView: FerroPromptComposer(
                        draft: .constant(""),
                        isCompact: compact,
                        slashCommands: commands,
                        modelOptions: models,
                        effortOptions: efforts,
                        modeOptions: modes,
                        tokens: tokens,
                        onSend: {},
                        onStop: {}
                    )
                    .frame(width: compact ? 280 : 720)
                ).fittingSize.height

                let openHeight = NSHostingView(
                    rootView: FerroPromptComposer(
                        draft: .constant("/"),
                        isCompact: compact,
                        slashCommands: commands,
                        modelOptions: models,
                        effortOptions: efforts,
                        modeOptions: modes,
                        tokens: tokens,
                        onSend: {},
                        onStop: {}
                    )
                    .frame(width: compact ? 280 : 720)
                ).fittingSize.height

                #expect(
                    abs(openHeight - closedHeight) < 1.0,
                    "Slash popover must float above composer without changing height (compact=\(compact), closed=\(closedHeight), open=\(openHeight))"
                )

                _ = FerroPromptComposer(
                    draft: .constant("/c"),
                    isCompact: compact,
                    slashCommands: commands,
                    modelOptions: models,
                    effortOptions: efforts,
                    modeOptions: modes,
                    tokens: tokens,
                    onSend: {},
                    onStop: {}
                ).body
            }
        }

        // Wide non-compact mode keeps editorMinHeight tightened to 34 even when expanded or with drawer content.
        let wideBase = NSHostingView(
            rootView: FerroPromptComposer(
                draft: .constant(""),
                isExpanded: false,
                hasDrawerContent: false,
                isCompact: false,
                slashCommands: commands,
                modelOptions: models,
                effortOptions: efforts,
                modeOptions: modes,
                tokens: .dark,
                onSend: {},
                onStop: {}
            )
            .frame(width: 720)
        ).fittingSize.height

        let wideExpanded = NSHostingView(
            rootView: FerroPromptComposer(
                draft: .constant(""),
                isExpanded: true,
                hasDrawerContent: true,
                isCompact: false,
                slashCommands: commands,
                modelOptions: models,
                effortOptions: efforts,
                modeOptions: modes,
                tokens: .dark,
                onSend: {},
                onStop: {}
            )
            .frame(width: 720)
        ).fittingSize.height

        #expect(
            abs(wideExpanded - wideBase) < 1.0,
            "Wide mode composer should keep editorMinHeight tightened to 34 (base=\(wideBase), expanded=\(wideExpanded))"
        )
    }
}
