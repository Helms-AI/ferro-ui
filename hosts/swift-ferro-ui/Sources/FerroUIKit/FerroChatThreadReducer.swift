import Foundation

/// Pure state reducer, search filter, and Markdown exporter matching `chat_thread.ferro`.
public enum FerroChatThreadReducer: Sendable {
    /// Applies one `@ferro/assistant-stream@1` event to `messages`.
    /// Returns `false` when `event.messageId` is empty.
    @discardableResult
    public static func apply(
        _ event: FerroAssistantStreamEvent,
        to messages: inout [FerroChatMessage]
    ) -> Bool {
        guard !event.messageId.isEmpty else {
            return false
        }
        let idx = ensureMessageIndex(in: &messages, messageId: event.messageId, modelLabel: event.modelLabel)
        var message = messages[idx]

        switch event.kind {
        case .turnStart:
            if !event.modelLabel.isEmpty {
                message.author = event.modelLabel
                message.modelLabel = event.modelLabel
            }
            message.streaming = true
            message.streamState = .streaming

        case .thinkingDelta:
            message.thinkingMarkdown.append(event.delta)
            if event.durationMs > 0 {
                message.thinkingMs &+= event.durationMs
            }
            if message.bodyMarkdown.isEmpty {
                message.streamState = .thinking
            }
            message.streaming = true

        case .textDelta:
            message.bodyMarkdown.append(event.delta)
            message.streaming = true
            message.streamState = .streaming

        case .toolStart:
            let traceId = event.toolId.isEmpty ? "\(event.messageId)_tc_\(message.toolCalls.count)" : event.toolId
            message.toolCalls.append(
                FerroChatToolTrace(
                    id: traceId,
                    toolName: event.toolName,
                    status: .running,
                    durationMs: 0,
                    inputJSON: event.toolInputJSON,
                    outputJSON: "",
                    open: false,
                    requiresApproval: false
                )
            )

        case .toolResult:
            let status = FerroToolStatus.parse(event.toolStatus)
            if !event.toolId.isEmpty,
               let toolIdx = message.toolCalls.firstIndex(where: { $0.id == event.toolId })
            {
                message.toolCalls[toolIdx].status = status
                message.toolCalls[toolIdx].outputJSON = event.toolOutputJSON
                message.toolCalls[toolIdx].durationMs = event.durationMs
            } else {
                let traceId = event.toolId.isEmpty ? "\(event.messageId)_tc_\(message.toolCalls.count)" : event.toolId
                message.toolCalls.append(
                    FerroChatToolTrace(
                        id: traceId,
                        toolName: event.toolName,
                        status: status,
                        durationMs: event.durationMs,
                        inputJSON: event.toolInputJSON,
                        outputJSON: event.toolOutputJSON,
                        open: false,
                        requiresApproval: false
                    )
                )
            }

        case .citationAdded:
            if let citeIdx = message.citations.firstIndex(where: { $0.index == event.citationIndex }) {
                message.citations[citeIdx].label = event.citationLabel
                message.citations[citeIdx].sourcePath = event.citationSource
                message.citations[citeIdx].excerpt = event.citationExcerpt
                message.citations[citeIdx].url = event.citationURL
            } else {
                message.citations.append(
                    FerroCitationItem(
                        id: "\(event.messageId)_cite_\(event.citationIndex)",
                        index: event.citationIndex,
                        label: event.citationLabel,
                        sourcePath: event.citationSource,
                        excerpt: event.citationExcerpt,
                        url: event.citationURL
                    )
                )
            }

        case .artifactReady:
            message.artifacts.append(
                FerroChatArtifactCard(
                    id: "\(event.messageId)_art_\(message.artifacts.count)",
                    kind: event.artifactKind,
                    title: event.artifactTitle,
                    summary: event.artifactSummary,
                    payload: event.artifactPayload
                )
            )

        case .usageUpdate:
            if !event.modelLabel.isEmpty { message.modelLabel = event.modelLabel }
            if event.promptTokens > 0 { message.promptTokens = event.promptTokens }
            if event.completionTokens > 0 { message.completionTokens = event.completionTokens }
            if event.latencyMs > 0 { message.latencyMs = event.latencyMs }

        case .turnDone:
            message.streaming = false
            message.streamState = .complete
            if event.latencyMs > 0 { message.latencyMs = event.latencyMs }

        case .turnCancelled:
            message.streaming = false
            message.streamState = .cancelled

        case .turnError:
            message.streaming = false
            message.streamState = .error
            message.errorMessage = event.errorMessage
        }

        messages[idx] = message
        return true
    }

    /// Filters messages case-insensitively across author, body, reasoning, tool names, and citations.
    public static func filterMessages(_ messages: [FerroChatMessage], query: String) -> [FerroChatMessage] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else { return messages }
        return messages.filter { message in
            if message.author.lowercased().contains(needle) { return true }
            if message.bodyMarkdown.lowercased().contains(needle) { return true }
            if message.thinkingMarkdown.lowercased().contains(needle) { return true }
            if message.errorMessage.lowercased().contains(needle) { return true }
            if message.toolCalls.contains(where: {
                $0.toolName.lowercased().contains(needle)
                    || $0.inputJSON.lowercased().contains(needle)
                    || $0.outputJSON.lowercased().contains(needle)
            }) {
                return true
            }
            if message.citations.contains(where: {
                $0.label.lowercased().contains(needle)
                    || $0.sourcePath.lowercased().contains(needle)
                    || $0.excerpt.lowercased().contains(needle)
            }) {
                return true
            }
            if message.artifacts.contains(where: {
                $0.title.lowercased().contains(needle) || $0.summary.lowercased().contains(needle)
            }) {
                return true
            }
            return false
        }
    }

    /// Exports a transcript matching `export_chat_thread_markdown` in `src/ui/organisms/genui/chat_thread.ferro`.
    public static func exportMarkdown(title: String, messages: [FerroChatMessage]) -> String {
        let heading = title.isEmpty ? "Conversation Transcript" : title
        var out = "# \(heading)\n\n"
        for message in messages {
            out += "## \(message.author)"
            if !message.timestamp.isEmpty {
                out += " · \(message.timestamp)"
            }
            out += "\n\n"
            if !message.thinkingMarkdown.isEmpty {
                out += "> **Reasoning:** \(message.thinkingMarkdown)\n\n"
            }
            if !message.toolCalls.isEmpty {
                for tool in message.toolCalls {
                    out += "- Tool `\(tool.toolName)` (\(tool.durationMs) ms)\n"
                }
                out += "\n"
            }
            if !message.bodyMarkdown.isEmpty {
                out += "\(message.bodyMarkdown)\n\n"
            }
            if !message.citations.isEmpty {
                out += "**Sources:**\n"
                for citation in message.citations {
                    out += "- [\(citation.index)] \(citation.label)"
                    if !citation.sourcePath.isEmpty {
                        out += " (`\(citation.sourcePath)`)"
                    }
                    out += "\n"
                }
                out += "\n"
            }
        }
        return out
    }

    private static func ensureMessageIndex(
        in messages: inout [FerroChatMessage],
        messageId: String,
        modelLabel: String
    ) -> Int {
        if let existing = messages.firstIndex(where: { $0.id == messageId }) {
            return existing
        }
        let author = modelLabel.isEmpty ? "Assistant" : modelLabel
        let created = FerroChatMessage(
            id: messageId,
            role: .assistant,
            author: author,
            timestamp: "live",
            bodyMarkdown: "",
            modelLabel: modelLabel,
            streamState: .streaming,
            streaming: true
        )
        messages.append(created)
        return messages.count - 1
    }
}
