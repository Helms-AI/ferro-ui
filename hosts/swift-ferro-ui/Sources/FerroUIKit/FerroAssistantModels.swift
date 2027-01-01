import Foundation

/// Edge where the assistant dock attaches within a host workspace.
public enum FerroDockEdge: String, CaseIterable, Identifiable, Codable, Sendable {
    case bottom
    case left
    case right

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .bottom: "Bottom"
        case .left: "Left"
        case .right: "Right"
        }
    }
}

/// Execution access boundary displayed in the assistant scope bar.
public enum FerroExecutionAccessLevel: String, CaseIterable, Identifiable, Codable, Sendable {
    case unrestricted
    case workspace
    case readOnly = "read-only"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .unrestricted: "Unrestricted"
        case .workspace: "Workspace"
        case .readOnly: "Read-Only"
        }
    }

    public var shortDescription: String {
        switch self {
        case .unrestricted: "Full access across system tools and files."
        case .workspace: "Edits limited to the active workspace."
        case .readOnly: "Inspect only; no edits or commands."
        }
    }
}

/// Conversation scope grouping matching `ConversationScope` in `ferro-ui`.
public enum FerroConversationScopeKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case project
    case global

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .project: "Project"
        case .global: "Global"
        }
    }
}

/// Role of a chat thread message.
public enum FerroChatRole: String, Codable, Sendable, Equatable {
    case user
    case assistant
    case system

    public var label: String {
        switch self {
        case .user: "User"
        case .assistant: "Assistant"
        case .system: "System"
        }
    }
}

/// Streaming lifecycle state matching `MessageStreamState` in `chat_thread.ferro`.
public enum FerroStreamState: String, Codable, Sendable, Equatable {
    case complete
    case thinking
    case streaming
    case cancelled
    case error
}

/// User feedback state for an assistant message.
public enum FerroMessageFeedback: String, Codable, Sendable, Equatable {
    case none
    case up
    case down
}

/// Lifecycle state for a single tool invocation trace.
public enum FerroToolStatus: String, Codable, Sendable, Equatable {
    case running
    case succeeded
    case failed
    case denied

    public var label: String {
        switch self {
        case .running: "Running"
        case .succeeded: "Succeeded"
        case .failed: "Failed"
        case .denied: "Denied"
        }
    }

    public static func parse(_ raw: String) -> FerroToolStatus {
        switch raw {
        case "running": .running
        case "denied": .denied
        case "failed": .failed
        default: .succeeded
        }
    }
}

/// Tool call trace rendered inside an assistant message.
public struct FerroChatToolTrace: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public var toolName: String
    public var status: FerroToolStatus
    public var durationMs: UInt32
    public var inputJSON: String
    public var outputJSON: String
    public var open: Bool
    public var requiresApproval: Bool

    public init(
        id: String,
        toolName: String,
        status: FerroToolStatus,
        durationMs: UInt32 = 0,
        inputJSON: String = "",
        outputJSON: String = "",
        open: Bool = false,
        requiresApproval: Bool = false
    ) {
        self.id = id
        self.toolName = toolName
        self.status = status
        self.durationMs = durationMs
        self.inputJSON = inputJSON
        self.outputJSON = outputJSON
        self.open = open
        self.requiresApproval = requiresApproval
    }
}

/// Named key-value argument for a pending tool approval item.
public struct FerroToolApprovalArg: Equatable, Hashable, Codable, Sendable {
    public let key: String
    public let value: String

    public init(key: String, value: String) {
        self.key = key
        self.value = value
    }
}

/// Pending tool execution awaiting explicit user approval.
public struct FerroToolApprovalItem: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let toolName: String
    public let arguments: [FerroToolApprovalArg]

    public init(
        id: String,
        title: String,
        toolName: String,
        arguments: [FerroToolApprovalArg] = []
    ) {
        self.id = id
        self.title = title
        self.toolName = toolName
        self.arguments = arguments
    }
}

/// Source citation attached to a chat message.
public struct FerroCitationItem: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public var index: UInt32
    public var label: String
    public var sourcePath: String
    public var excerpt: String
    public var url: String

    public init(
        id: String,
        index: UInt32,
        label: String,
        sourcePath: String = "",
        excerpt: String = "",
        url: String = ""
    ) {
        self.id = id
        self.index = index
        self.label = label
        self.sourcePath = sourcePath
        self.excerpt = excerpt
        self.url = url
    }
}

/// Artifact card metadata emitted alongside an assistant response.
public struct FerroChatArtifactCard: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public var kind: String
    public var title: String
    public var summary: String
    public var payload: String

    public init(
        id: String,
        kind: String,
        title: String,
        summary: String = "",
        payload: String = ""
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.summary = summary
        self.payload = payload
    }
}

/// Single conversation message in a `FerroChatThread`.
public struct FerroChatMessage: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public var role: FerroChatRole
    public var author: String
    public var timestamp: String
    public var bodyMarkdown: String
    public var modelLabel: String
    public var streamState: FerroStreamState
    public var streaming: Bool
    public var thinkingMarkdown: String
    public var thinkingMs: UInt32
    public var toolCalls: [FerroChatToolTrace]
    public var citations: [FerroCitationItem]
    public var artifacts: [FerroChatArtifactCard]
    public var promptTokens: UInt32
    public var completionTokens: UInt32
    public var latencyMs: UInt32
    public var errorMessage: String
    public var feedback: FerroMessageFeedback

    public init(
        id: String,
        role: FerroChatRole,
        author: String,
        timestamp: String = "",
        bodyMarkdown: String = "",
        modelLabel: String = "",
        streamState: FerroStreamState = .complete,
        streaming: Bool = false,
        thinkingMarkdown: String = "",
        thinkingMs: UInt32 = 0,
        toolCalls: [FerroChatToolTrace] = [],
        citations: [FerroCitationItem] = [],
        artifacts: [FerroChatArtifactCard] = [],
        promptTokens: UInt32 = 0,
        completionTokens: UInt32 = 0,
        latencyMs: UInt32 = 0,
        errorMessage: String = "",
        feedback: FerroMessageFeedback = .none
    ) {
        self.id = id
        self.role = role
        self.author = author
        self.timestamp = timestamp
        self.bodyMarkdown = bodyMarkdown
        self.modelLabel = modelLabel
        self.streamState = streamState
        self.streaming = streaming
        self.thinkingMarkdown = thinkingMarkdown
        self.thinkingMs = thinkingMs
        self.toolCalls = toolCalls
        self.citations = citations
        self.artifacts = artifacts
        self.promptTokens = promptTokens
        self.completionTokens = completionTokens
        self.latencyMs = latencyMs
        self.errorMessage = errorMessage
        self.feedback = feedback
    }
}

/// Selectable option used by composer model, effort, or mode pickers.
public struct FerroComposerOption: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let label: String
    public let detail: String
    public let tag: String
    public let group: String
    public let isActive: Bool

    public init(
        id: String,
        label: String,
        detail: String = "",
        tag: String = "",
        group: String = "",
        isActive: Bool = false
    ) {
        self.id = id
        self.label = label
        self.detail = detail
        self.tag = tag
        self.group = group
        self.isActive = isActive
    }
}

/// The options of one group in a picker's menu, listed under the group's name.
package struct FerroComposerOptionSection: Identifiable, Equatable, Sendable {
    /// The heading of the section. Empty when the section needs no heading.
    package let title: String
    package let options: [FerroComposerOption]

    package var id: String { title }

    package init(title: String, options: [FerroComposerOption]) {
        self.title = title
        self.options = options
    }

    /// Sorts options into sections by their `group`. The sections come in the order their
    /// groups first appear, and each keeps its options in the order given. Options that all
    /// have the same group form one section without a heading: there is nothing to tell apart.
    package static func sections(of options: [FerroComposerOption]) -> [FerroComposerOptionSection] {
        var order: [String] = []
        var grouped: [String: [FerroComposerOption]] = [:]
        for option in options {
            if grouped[option.group] == nil {
                order.append(option.group)
            }
            grouped[option.group, default: []].append(option)
        }
        guard order.count > 1 else {
            return options.isEmpty ? [] : [FerroComposerOptionSection(title: "", options: options)]
        }
        return order.map { FerroComposerOptionSection(title: $0, options: grouped[$0] ?? []) }
    }
}

/// Slash command hint displayed when composer input begins with `/`.
public struct FerroSlashCommand: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let command: String
    public let description: String

    public init(id: String, command: String, description: String) {
        self.id = id
        self.command = command
        self.description = description
    }

    /// Returns commands matching a `/`-prefixed draft token, or empty when not in slash mode.
    public static func matching(draft: String, in commands: [FerroSlashCommand]) -> [FerroSlashCommand] {
        guard draft.hasPrefix("/") else { return [] }
        let token = draft.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? draft
        if draft.contains(where: \.isWhitespace) { return [] }
        let query = token.lowercased()
        if query == "/" {
            return commands
        }
        return commands.filter { $0.command.lowercased().hasPrefix(query) }
    }
}

/// Pure range-clamping and drag math for `FerroSplitter`.
public enum FerroSplitterMath: Sendable {
    public static func clamp(_ value: Double, to range: ClosedRange<Double>) -> Double {
        min(max(value, range.lowerBound), range.upperBound)
    }

    public static func applyDragDelta(
        startValue: Double,
        delta: Double,
        inverted: Bool,
        range: ClosedRange<Double>
    ) -> Double {
        let signedDelta = inverted ? -delta : delta
        return clamp(startValue + signedDelta, to: range)
    }
}
