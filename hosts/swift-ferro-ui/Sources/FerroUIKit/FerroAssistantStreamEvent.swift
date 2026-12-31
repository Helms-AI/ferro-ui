import Foundation

/// All 11 event kinds defined by `@ferro/assistant-stream@1`.
public enum FerroAssistantStreamEventKind: String, CaseIterable, Codable, Sendable, Equatable {
    case turnStart = "turn_start"
    case thinkingDelta = "thinking_delta"
    case textDelta = "text_delta"
    case toolStart = "tool_start"
    case toolResult = "tool_result"
    case citationAdded = "citation_added"
    case artifactReady = "artifact_ready"
    case usageUpdate = "usage_update"
    case turnDone = "turn_done"
    case turnCancelled = "turn_cancelled"
    case turnError = "turn_error"

    /// Corresponding SSE event name matching `assistant_event_sse_name`.
    public var sseName: String {
        switch self {
        case .turnStart: "chat.start"
        case .thinkingDelta: "chat.thinking"
        case .textDelta: "chat.delta"
        case .toolStart: "chat.tool_start"
        case .toolResult: "chat.tool_result"
        case .citationAdded: "chat.citation"
        case .artifactReady: "chat.artifact"
        case .usageUpdate: "chat.usage"
        case .turnDone: "chat.done"
        case .turnCancelled: "chat.cancelled"
        case .turnError: "chat.error"
        }
    }
}

/// Wire event conforming to `@ferro/assistant-stream@1` JSON encoding.
public struct FerroAssistantStreamEvent: Equatable, Codable, Sendable {
    public static let contractID = "@ferro/assistant-stream@1"

    public var schemaVersion: UInt32
    public var contract: String
    public var kind: FerroAssistantStreamEventKind
    public var turnId: String
    public var messageId: String
    public var seq: UInt64
    public var delta: String
    public var toolId: String
    public var toolName: String
    public var toolStatus: String
    public var toolInputJSON: String
    public var toolOutputJSON: String
    public var durationMs: UInt32
    public var citationIndex: UInt32
    public var citationLabel: String
    public var citationSource: String
    public var citationExcerpt: String
    public var citationURL: String
    public var artifactKind: String
    public var artifactTitle: String
    public var artifactSummary: String
    public var artifactPayload: String
    public var modelLabel: String
    public var promptTokens: UInt32
    public var completionTokens: UInt32
    public var latencyMs: UInt32
    public var errorCode: String
    public var errorMessage: String

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case contract
        case kind
        case turnId = "turn_id"
        case messageId = "message_id"
        case seq
        case delta
        case toolId = "tool_id"
        case toolName = "tool_name"
        case toolStatus = "tool_status"
        case toolInputJSON = "tool_input_json"
        case toolOutputJSON = "tool_output_json"
        case durationMs = "duration_ms"
        case citationIndex = "citation_index"
        case citationLabel = "citation_label"
        case citationSource = "citation_source"
        case citationExcerpt = "citation_excerpt"
        case citationURL = "citation_url"
        case artifactKind = "artifact_kind"
        case artifactTitle = "artifact_title"
        case artifactSummary = "artifact_summary"
        case artifactPayload = "artifact_payload"
        case modelLabel = "model_label"
        case promptTokens = "prompt_tokens"
        case completionTokens = "completion_tokens"
        case latencyMs = "latency_ms"
        case errorCode = "error_code"
        case errorMessage = "error_message"
    }

    public init(
        schemaVersion: UInt32 = 1,
        contract: String = FerroAssistantStreamEvent.contractID,
        kind: FerroAssistantStreamEventKind,
        turnId: String,
        messageId: String,
        seq: UInt64,
        delta: String = "",
        toolId: String = "",
        toolName: String = "",
        toolStatus: String = "",
        toolInputJSON: String = "",
        toolOutputJSON: String = "",
        durationMs: UInt32 = 0,
        citationIndex: UInt32 = 0,
        citationLabel: String = "",
        citationSource: String = "",
        citationExcerpt: String = "",
        citationURL: String = "",
        artifactKind: String = "",
        artifactTitle: String = "",
        artifactSummary: String = "",
        artifactPayload: String = "",
        modelLabel: String = "",
        promptTokens: UInt32 = 0,
        completionTokens: UInt32 = 0,
        latencyMs: UInt32 = 0,
        errorCode: String = "",
        errorMessage: String = ""
    ) {
        self.schemaVersion = schemaVersion
        self.contract = contract
        self.kind = kind
        self.turnId = turnId
        self.messageId = messageId
        self.seq = seq
        self.delta = delta
        self.toolId = toolId
        self.toolName = toolName
        self.toolStatus = toolStatus
        self.toolInputJSON = toolInputJSON
        self.toolOutputJSON = toolOutputJSON
        self.durationMs = durationMs
        self.citationIndex = citationIndex
        self.citationLabel = citationLabel
        self.citationSource = citationSource
        self.citationExcerpt = citationExcerpt
        self.citationURL = citationURL
        self.artifactKind = artifactKind
        self.artifactTitle = artifactTitle
        self.artifactSummary = artifactSummary
        self.artifactPayload = artifactPayload
        self.modelLabel = modelLabel
        self.promptTokens = promptTokens
        self.completionTokens = completionTokens
        self.latencyMs = latencyMs
        self.errorCode = errorCode
        self.errorMessage = errorMessage
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.schemaVersion = try container.decodeIfPresent(UInt32.self, forKey: .schemaVersion) ?? 1
        self.contract = try container.decodeIfPresent(String.self, forKey: .contract) ?? Self.contractID
        self.kind = try container.decode(FerroAssistantStreamEventKind.self, forKey: .kind)
        self.turnId = try container.decodeIfPresent(String.self, forKey: .turnId) ?? ""
        self.messageId = try container.decodeIfPresent(String.self, forKey: .messageId) ?? ""
        self.seq = try container.decodeIfPresent(UInt64.self, forKey: .seq) ?? 0
        self.delta = try container.decodeIfPresent(String.self, forKey: .delta) ?? ""
        self.toolId = try container.decodeIfPresent(String.self, forKey: .toolId) ?? ""
        self.toolName = try container.decodeIfPresent(String.self, forKey: .toolName) ?? ""
        self.toolStatus = try container.decodeIfPresent(String.self, forKey: .toolStatus) ?? ""
        self.toolInputJSON = try container.decodeIfPresent(String.self, forKey: .toolInputJSON) ?? ""
        self.toolOutputJSON = try container.decodeIfPresent(String.self, forKey: .toolOutputJSON) ?? ""
        self.durationMs = try container.decodeIfPresent(UInt32.self, forKey: .durationMs) ?? 0
        self.citationIndex = try container.decodeIfPresent(UInt32.self, forKey: .citationIndex) ?? 0
        self.citationLabel = try container.decodeIfPresent(String.self, forKey: .citationLabel) ?? ""
        self.citationSource = try container.decodeIfPresent(String.self, forKey: .citationSource) ?? ""
        self.citationExcerpt = try container.decodeIfPresent(String.self, forKey: .citationExcerpt) ?? ""
        self.citationURL = try container.decodeIfPresent(String.self, forKey: .citationURL) ?? ""
        self.artifactKind = try container.decodeIfPresent(String.self, forKey: .artifactKind) ?? ""
        self.artifactTitle = try container.decodeIfPresent(String.self, forKey: .artifactTitle) ?? ""
        self.artifactSummary = try container.decodeIfPresent(String.self, forKey: .artifactSummary) ?? ""
        self.artifactPayload = try container.decodeIfPresent(String.self, forKey: .artifactPayload) ?? ""
        self.modelLabel = try container.decodeIfPresent(String.self, forKey: .modelLabel) ?? ""
        self.promptTokens = try container.decodeIfPresent(UInt32.self, forKey: .promptTokens) ?? 0
        self.completionTokens = try container.decodeIfPresent(UInt32.self, forKey: .completionTokens) ?? 0
        self.latencyMs = try container.decodeIfPresent(UInt32.self, forKey: .latencyMs) ?? 0
        self.errorCode = try container.decodeIfPresent(String.self, forKey: .errorCode) ?? ""
        self.errorMessage = try container.decodeIfPresent(String.self, forKey: .errorMessage) ?? ""
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(schemaVersion, forKey: .schemaVersion)
        try container.encode(contract, forKey: .contract)
        try container.encode(kind, forKey: .kind)
        try container.encode(turnId, forKey: .turnId)
        try container.encode(messageId, forKey: .messageId)
        try container.encode(seq, forKey: .seq)
        if !delta.isEmpty { try container.encode(delta, forKey: .delta) }
        if !toolId.isEmpty { try container.encode(toolId, forKey: .toolId) }
        if !toolName.isEmpty { try container.encode(toolName, forKey: .toolName) }
        if !toolStatus.isEmpty { try container.encode(toolStatus, forKey: .toolStatus) }
        if !toolInputJSON.isEmpty { try container.encode(toolInputJSON, forKey: .toolInputJSON) }
        if !toolOutputJSON.isEmpty { try container.encode(toolOutputJSON, forKey: .toolOutputJSON) }
        if durationMs > 0 { try container.encode(durationMs, forKey: .durationMs) }
        if citationIndex > 0 { try container.encode(citationIndex, forKey: .citationIndex) }
        if !citationLabel.isEmpty { try container.encode(citationLabel, forKey: .citationLabel) }
        if !citationSource.isEmpty { try container.encode(citationSource, forKey: .citationSource) }
        if !citationExcerpt.isEmpty { try container.encode(citationExcerpt, forKey: .citationExcerpt) }
        if !citationURL.isEmpty { try container.encode(citationURL, forKey: .citationURL) }
        if !artifactKind.isEmpty { try container.encode(artifactKind, forKey: .artifactKind) }
        if !artifactTitle.isEmpty { try container.encode(artifactTitle, forKey: .artifactTitle) }
        if !artifactSummary.isEmpty { try container.encode(artifactSummary, forKey: .artifactSummary) }
        if !artifactPayload.isEmpty { try container.encode(artifactPayload, forKey: .artifactPayload) }
        if !modelLabel.isEmpty { try container.encode(modelLabel, forKey: .modelLabel) }
        if promptTokens > 0 { try container.encode(promptTokens, forKey: .promptTokens) }
        if completionTokens > 0 { try container.encode(completionTokens, forKey: .completionTokens) }
        if latencyMs > 0 { try container.encode(latencyMs, forKey: .latencyMs) }
        if !errorCode.isEmpty { try container.encode(errorCode, forKey: .errorCode) }
        if !errorMessage.isEmpty { try container.encode(errorMessage, forKey: .errorMessage) }
    }

    public static func turnStart(turnId: String, messageId: String, seq: UInt64, modelLabel: String) -> Self {
        Self(kind: .turnStart, turnId: turnId, messageId: messageId, seq: seq, modelLabel: modelLabel)
    }

    public static func thinkingDelta(turnId: String, messageId: String, seq: UInt64, delta: String, durationMs: UInt32 = 0) -> Self {
        Self(kind: .thinkingDelta, turnId: turnId, messageId: messageId, seq: seq, delta: delta, durationMs: durationMs)
    }

    public static func textDelta(turnId: String, messageId: String, seq: UInt64, delta: String) -> Self {
        Self(kind: .textDelta, turnId: turnId, messageId: messageId, seq: seq, delta: delta)
    }

    public static func toolStart(turnId: String, messageId: String, seq: UInt64, toolId: String, toolName: String, inputJSON: String) -> Self {
        Self(kind: .toolStart, turnId: turnId, messageId: messageId, seq: seq, toolId: toolId, toolName: toolName, toolStatus: "running", toolInputJSON: inputJSON)
    }

    public static func toolResult(turnId: String, messageId: String, seq: UInt64, toolId: String, toolName: String, status: String, outputJSON: String, durationMs: UInt32) -> Self {
        Self(kind: .toolResult, turnId: turnId, messageId: messageId, seq: seq, toolId: toolId, toolName: toolName, toolStatus: status, toolOutputJSON: outputJSON, durationMs: durationMs)
    }

    public static func citationAdded(turnId: String, messageId: String, seq: UInt64, index: UInt32, label: String, source: String, excerpt: String, url: String = "") -> Self {
        Self(kind: .citationAdded, turnId: turnId, messageId: messageId, seq: seq, citationIndex: index, citationLabel: label, citationSource: source, citationExcerpt: excerpt, citationURL: url)
    }

    public static func artifactReady(turnId: String, messageId: String, seq: UInt64, artifactKind: String, title: String, summary: String, payload: String) -> Self {
        Self(kind: .artifactReady, turnId: turnId, messageId: messageId, seq: seq, artifactKind: artifactKind, artifactTitle: title, artifactSummary: summary, artifactPayload: payload)
    }

    public static func usageUpdate(turnId: String, messageId: String, seq: UInt64, modelLabel: String, promptTokens: UInt32, completionTokens: UInt32, latencyMs: UInt32) -> Self {
        Self(kind: .usageUpdate, turnId: turnId, messageId: messageId, seq: seq, modelLabel: modelLabel, promptTokens: promptTokens, completionTokens: completionTokens, latencyMs: latencyMs)
    }

    public static func turnDone(turnId: String, messageId: String, seq: UInt64, latencyMs: UInt32 = 0) -> Self {
        Self(kind: .turnDone, turnId: turnId, messageId: messageId, seq: seq, latencyMs: latencyMs)
    }

    public static func turnCancelled(turnId: String, messageId: String, seq: UInt64) -> Self {
        Self(kind: .turnCancelled, turnId: turnId, messageId: messageId, seq: seq)
    }

    public static func turnError(turnId: String, messageId: String, seq: UInt64, errorCode: String, errorMessage: String) -> Self {
        Self(kind: .turnError, turnId: turnId, messageId: messageId, seq: seq, errorCode: errorCode, errorMessage: errorMessage)
    }
}
