import Foundation
import Testing
@testable import FerroUIKit

@Suite("FerroUIKit")
struct FerroUIKitTests {
    @Test("FerroRgb parses hex variants and formats lowercase hexString")
    func rgbHexRoundTrip() {
        #expect(FerroRgb(hex: "#4a90e2") == FerroRgb(r: 0x4A, g: 0x90, b: 0xE2))
        #expect(FerroRgb(hex: "4A90E2")?.hexString == "#4a90e2")
        #expect(FerroRgb(hex: "#0f8") == FerroRgb(r: 0x00, g: 0xFF, b: 0x88))
        #expect(FerroRgb(hex: "abc")?.hexString == "#aabbcc")
        #expect(FerroRgb(hex: "#12") == nil)
        #expect(FerroRgb(hex: "#zzzzzz") == nil)
    }

    @Test("FerroThemeTokens encodes and decodes cleanly")
    func themeTokensCodable() throws {
        let dark = FerroThemeTokens.dark
        let data = try JSONEncoder().encode(dark)
        let decoded = try JSONDecoder().decode(FerroThemeTokens.self, from: data)
        #expect(decoded == dark)
        #expect(decoded.isDark)
        #expect(!FerroThemeTokens.light.isDark)
    }

    @Test("FerroDockEdge, scope, and execution access metadata")
    func enumMetadata() {
        #expect(FerroDockEdge.allCases.map(\.id) == ["bottom", "left", "right"])
        #expect(FerroDockEdge.left.label == "Left")
        #expect(FerroExecutionAccessLevel.readOnly.rawValue == "read-only")
        #expect(!FerroExecutionAccessLevel.workspace.shortDescription.isEmpty)
        #expect(FerroConversationScopeKind.allCases == [.project, .global])
    }

    @Test("FerroSplitterMath clamps and honors inversion")
    func splitterMath() {
        let range = 200.0...600.0
        #expect(FerroSplitterMath.clamp(120, to: range) == 200)
        #expect(FerroSplitterMath.clamp(800, to: range) == 600)
        #expect(FerroSplitterMath.applyDragDelta(startValue: 300, delta: 40, inverted: false, range: range) == 340)
        #expect(FerroSplitterMath.applyDragDelta(startValue: 300, delta: 40, inverted: true, range: range) == 260)
        #expect(FerroSplitterMath.applyDragDelta(startValue: 210, delta: 50, inverted: true, range: range) == 200)
    }

    @Test("Slash command filtering matches prefix only")
    func slashCommandFilter() {
        let commands = [
            FerroSlashCommand(id: "1", command: "/plan", description: "Plan next steps"),
            FerroSlashCommand(id: "2", command: "/patch", description: "Draft a patch"),
            FerroSlashCommand(id: "3", command: "/clear", description: "Clear transcript"),
        ]
        #expect(FerroSlashCommand.matching(draft: "hello", in: commands).isEmpty)
        #expect(FerroSlashCommand.matching(draft: "/", in: commands).count == 3)
        #expect(FerroSlashCommand.matching(draft: "/pl", in: commands).map(\.command) == ["/plan"])
        #expect(FerroSlashCommand.matching(draft: "/p", in: commands).map(\.command) == ["/plan", "/patch"])
        #expect(FerroSlashCommand.matching(draft: "/plan now", in: commands).isEmpty)
    }

    @Test("Markdown parser handles blocks, inlines, safe links, task lists, tables, and unclosed fences")
    func markdownParser() {
        let md = """
        # Title
        ## Subtitle
        ### Section
        #### Detail

        Paragraph with **bold**, *italic*, ~~old~~, `code`, [Docs](https://example.com), and [Bad](javascript:alert(1)).

        > Quote line one
        > Quote line two

        - [x] Verified checks
        - [ ] Ship update

        - Bullet A
        - Bullet B

        1. First
        2. Second

        | Key | Value |
        | --- | --- |
        | Mode | Fast |

        ---

        ```swift
        let x = 1
        ```

        ```ferro
        let streaming = true
        """

        let blocks = FerroMarkdownParser.parseBlocks(md, streaming: true)
        #expect(blocks.contains(.heading(level: 1, inlines: [.text("Title")])))
        #expect(blocks.contains(.heading(level: 2, inlines: [.text("Subtitle")])))
        #expect(blocks.contains(.heading(level: 3, inlines: [.text("Section")])))
        #expect(blocks.contains(.heading(level: 4, inlines: [.text("Detail")])))
        #expect(blocks.contains(.horizontalRule))

        let paragraph = blocks.compactMap { block -> [FerroMarkdownInline]? in
            if case .paragraph(let inlines) = block { return inlines }
            return nil
        }.first
        #expect(paragraph?.contains(.bold("bold")) == true)
        #expect(paragraph?.contains(.italic("italic")) == true)
        #expect(paragraph?.contains(.strikethrough("old")) == true)
        #expect(paragraph?.contains(.code("code")) == true)
        #expect(paragraph?.contains(.link(label: "Docs", url: "https://example.com")) == true)
        #expect(paragraph?.contains(.text("Bad")) == true)

        let quote = blocks.compactMap { block -> [[FerroMarkdownInline]]? in
            if case .blockquote(let lines) = block { return lines }
            return nil
        }.first
        #expect(quote?.count == 2)

        let tasks = blocks.compactMap { block -> [FerroMarkdownTaskItem]? in
            if case .taskList(let items) = block { return items }
            return nil
        }.first
        #expect(tasks?.count == 2)
        #expect(tasks?[0].isDone == true)
        #expect(tasks?[1].isDone == false)

        let unordered = blocks.compactMap { block -> [[FerroMarkdownInline]]? in
            if case .unorderedList(let items) = block { return items }
            return nil
        }.first
        #expect(unordered?.count == 2)

        let ordered = blocks.compactMap { block -> [[FerroMarkdownInline]]? in
            if case .orderedList(let items) = block { return items }
            return nil
        }.first
        #expect(ordered?.count == 2)

        let table = blocks.compactMap { block -> FerroMarkdownTable? in
            if case .table(let table) = block { return table }
            return nil
        }.first
        #expect(table?.headers == [[.text("Key")], [.text("Value")]])
        #expect(table?.rows == [[[.text("Mode")], [.text("Fast")]]])

        let codeBlocks = blocks.compactMap { block -> (String, String, Bool)? in
            if case .codeBlock(let lang, let code, let closed) = block {
                return (lang, code, closed)
            }
            return nil
        }
        #expect(codeBlocks.count == 2)
        #expect(codeBlocks[0].0 == "swift")
        #expect(codeBlocks[0].2 == true)
        #expect(codeBlocks[1].0 == "ferro")
        #expect(codeBlocks[1].2 == false)
        #expect(codeBlocks[1].1 == "let streaming = true")
    }

    @Test("Markdown safe URL gating")
    func markdownSafeURL() {
        #expect(FerroMarkdownParser.isSafeURL("https://example.com/docs"))
        #expect(FerroMarkdownParser.isSafeURL("http://localhost:8080"))
        #expect(FerroMarkdownParser.isSafeURL("mailto:hi@example.com"))
        #expect(FerroMarkdownParser.isSafeURL("/api/catalog"))
        #expect(FerroMarkdownParser.isSafeURL("#section"))
        #expect(!FerroMarkdownParser.isSafeURL("javascript:alert(1)"))
        #expect(!FerroMarkdownParser.isSafeURL("data:text/html,<script>"))
        #expect(!FerroMarkdownParser.isSafeURL("vbscript:msgbox(1)"))
        #expect(!FerroMarkdownParser.isSafeURL("https://bad\nurl"))
    }

    @Test("All 11 assistant stream event kinds round-trip JSON")
    func assistantStreamCodableRoundTrip() throws {
        let events: [FerroAssistantStreamEvent] = [
            .turnStart(turnId: "t1", messageId: "m1", seq: 1, modelLabel: "Model A"),
            .thinkingDelta(turnId: "t1", messageId: "m1", seq: 2, delta: "Plan step", durationMs: 120),
            .textDelta(turnId: "t1", messageId: "m1", seq: 3, delta: "Hello "),
            .toolStart(turnId: "t1", messageId: "m1", seq: 4, toolId: "tc1", toolName: "lookup", inputJSON: "{}"),
            .toolResult(turnId: "t1", messageId: "m1", seq: 5, toolId: "tc1", toolName: "lookup", status: "succeeded", outputJSON: "{\"ok\":true}", durationMs: 25),
            .citationAdded(turnId: "t1", messageId: "m1", seq: 6, index: 1, label: "Spec", source: "docs/spec.md", excerpt: "Key detail", url: "/docs/spec"),
            .artifactReady(turnId: "t1", messageId: "m1", seq: 7, artifactKind: "preview", title: "Surface", summary: "Ready", payload: "<div/>"),
            .usageUpdate(turnId: "t1", messageId: "m1", seq: 8, modelLabel: "Model A", promptTokens: 40, completionTokens: 80, latencyMs: 210),
            .turnDone(turnId: "t1", messageId: "m1", seq: 9, latencyMs: 215),
            .turnCancelled(turnId: "t1", messageId: "m2", seq: 10),
            .turnError(turnId: "t1", messageId: "m3", seq: 11, errorCode: "E_FAIL", errorMessage: "Timeout"),
        ]

        #expect(Set(events.map(\.kind)) == Set(FerroAssistantStreamEventKind.allCases))
        #expect(FerroAssistantStreamEventKind.allCases.count == 11)

        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        for event in events {
            let data = try encoder.encode(event)
            let decoded = try decoder.decode(FerroAssistantStreamEvent.self, from: data)
            #expect(decoded == event)
        }
    }

    @Test("FerroChatThreadReducer folds stream events, filters, and exports Markdown")
    func reducerLifecycle() {
        var messages: [FerroChatMessage] = []

        #expect(!FerroChatThreadReducer.apply(.textDelta(turnId: "t", messageId: "", seq: 1, delta: "skip"), to: &messages))
        #expect(messages.isEmpty)

        FerroChatThreadReducer.apply(.turnStart(turnId: "t1", messageId: "m1", seq: 1, modelLabel: "Assistant Pro"), to: &messages)
        FerroChatThreadReducer.apply(.thinkingDelta(turnId: "t1", messageId: "m1", seq: 2, delta: "Checking rules", durationMs: 140), to: &messages)
        #expect(messages[0].streamState == .thinking)

        FerroChatThreadReducer.apply(.toolStart(turnId: "t1", messageId: "m1", seq: 3, toolId: "tc1", toolName: "catalog_lookup", inputJSON: "{\"q\":\"dock\"}"), to: &messages)
        FerroChatThreadReducer.apply(.toolResult(turnId: "t1", messageId: "m1", seq: 4, toolId: "tc1", toolName: "catalog_lookup", status: "succeeded", outputJSON: "{\"hits\":2}", durationMs: 19), to: &messages)
        FerroChatThreadReducer.apply(.textDelta(turnId: "t1", messageId: "m1", seq: 5, delta: "Done."), to: &messages)
        FerroChatThreadReducer.apply(.citationAdded(turnId: "t1", messageId: "m1", seq: 6, index: 1, label: "AssistantDock", source: "src/dock.ferro", excerpt: "Old"), to: &messages)
        FerroChatThreadReducer.apply(.citationAdded(turnId: "t1", messageId: "m1", seq: 7, index: 1, label: "AssistantDock", source: "src/dock.ferro", excerpt: "Updated"), to: &messages)
        FerroChatThreadReducer.apply(.artifactReady(turnId: "t1", messageId: "m1", seq: 8, artifactKind: "card", title: "Preview", summary: "Ready", payload: "{}"), to: &messages)
        FerroChatThreadReducer.apply(.usageUpdate(turnId: "t1", messageId: "m1", seq: 9, modelLabel: "Assistant Pro", promptTokens: 50, completionTokens: 100, latencyMs: 180), to: &messages)
        FerroChatThreadReducer.apply(.turnDone(turnId: "t1", messageId: "m1", seq: 10, latencyMs: 195), to: &messages)

        FerroChatThreadReducer.apply(.turnCancelled(turnId: "t2", messageId: "m2", seq: 1), to: &messages)
        FerroChatThreadReducer.apply(.turnError(turnId: "t3", messageId: "m3", seq: 1, errorCode: "E_NET", errorMessage: "Network lost"), to: &messages)

        #expect(messages.count == 3)
        let first = messages[0]
        #expect(first.author == "Assistant Pro")
        #expect(first.thinkingMarkdown == "Checking rules")
        #expect(first.thinkingMs == 140)
        #expect(first.toolCalls.count == 1)
        #expect(first.toolCalls[0].status == .succeeded)
        #expect(first.toolCalls[0].durationMs == 19)
        #expect(first.citations.count == 1)
        #expect(first.citations[0].excerpt == "Updated")
        #expect(first.artifacts.count == 1)
        #expect(first.promptTokens == 50)
        #expect(first.completionTokens == 100)
        #expect(first.latencyMs == 195)
        #expect(!first.streaming)
        #expect(first.streamState == .complete)

        #expect(messages[1].streamState == .cancelled)
        #expect(messages[2].streamState == .error)
        #expect(messages[2].errorMessage == "Network lost")

        #expect(FerroChatThreadReducer.filterMessages(messages, query: "catalog_lookup").count == 1)
        #expect(FerroChatThreadReducer.filterMessages(messages, query: "network lost").count == 1)
        #expect(FerroChatThreadReducer.filterMessages(messages, query: "   ").count == 3)

        let exported = FerroChatThreadReducer.exportMarkdown(title: "Session Notes", messages: [first])
        #expect(exported.contains("# Session Notes\n\n"))
        #expect(exported.contains("## Assistant Pro · live\n\n"))
        #expect(exported.contains("> **Reasoning:** Checking rules\n\n"))
        #expect(exported.contains("- Tool `catalog_lookup` (19 ms)\n"))
        #expect(exported.contains("Done.\n\n"))
        #expect(exported.contains("**Sources:**\n- [1] AssistantDock (`src/dock.ferro`)\n"))
    }

    @Test("FerroAssistantStreamEvent decodes sparse wire payloads from ferro-ui")
    func decodeSparseWirePayload() throws {
        let json = #"{"schema_version":1,"contract":"@ferro/assistant-stream@1","kind":"text_delta","turn_id":"t9","message_id":"m9","seq":4,"delta":"chunk"}"#
        let decoded = try JSONDecoder().decode(FerroAssistantStreamEvent.self, from: Data(json.utf8))
        #expect(decoded.kind == .textDelta)
        #expect(decoded.kind.sseName == "chat.delta")
        #expect(decoded.turnId == "t9")
        #expect(decoded.messageId == "m9")
        #expect(decoded.seq == 4)
        #expect(decoded.delta == "chunk")
        #expect(decoded.toolName.isEmpty)
        #expect(decoded.durationMs == 0)
    }
}
