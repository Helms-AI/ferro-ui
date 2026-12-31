import FerroUIKit
import SwiftUI

/// Animated three-dot thinking and streaming status indicator respecting Reduce Motion.
public struct FerroThinkingIndicator: View {
    public let streamState: FerroStreamState
    public let isEmptyContent: Bool
    public let tokens: FerroThemeTokens

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAnimating = false

    public init(
        streamState: FerroStreamState,
        isEmptyContent: Bool = false,
        tokens: FerroThemeTokens
    ) {
        self.streamState = streamState
        self.isEmptyContent = isEmptyContent
        self.tokens = tokens
    }

    public static func statusLabel(
        for streamState: FerroStreamState,
        isEmptyContent: Bool = false
    ) -> String {
        switch streamState {
        case .thinking:
            "Thinking…"
        case .streaming:
            isEmptyContent ? "Working…" : "Streaming…"
        case .complete, .cancelled, .error:
            isEmptyContent ? "Working…" : ""
        }
    }

    private var label: String {
        Self.statusLabel(for: streamState, isEmptyContent: isEmptyContent)
    }

    public var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(tokens.accentColor)
                        .frame(width: 5, height: 5)
                        .scaleEffect(reduceMotion ? 1.0 : (isAnimating ? 1.0 : 0.65))
                        .opacity(reduceMotion ? 0.85 : (isAnimating ? 1.0 : 0.3))
                        .animation(
                            reduceMotion
                                ? nil
                                : .easeInOut(duration: 0.55)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(index) * 0.16),
                            value: isAnimating
                        )
                }
            }
            .accessibilityHidden(true)

            if !label.isEmpty {
                Text(label)
                    .font(.system(size: isEmptyContent ? 12 : 11))
                    .foregroundStyle(tokens.textMutedColor)
            }
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
        .onAppear {
            if !reduceMotion {
                isAnimating = true
            }
        }
        .onChange(of: reduceMotion) { _, reduced in
            isAnimating = !reduced
        }
    }
}

/// Streaming conversation transcript with state-gated toolbar, reasoning disclosures,
/// tool traces, Markdown bodies, custom per-message attachment slot, trailing feed slot,
/// citations, and action controls.
public struct FerroChatThread<MessageAttachment: View, TrailingFeed: View>: View {
    public static var bottomAnchorID: String { "ferro-chat-bottom-anchor" }

    private struct ScrollTrigger: Equatable {
        let messageCount: Int
        let lastMessageId: String?
        let lastBodyCount: Int
        let lastThinkingCount: Int
        let lastToolCallCount: Int
        let lastStreamState: FerroStreamState?
        let lastIsStreaming: Bool
    }

    public let messages: [FerroChatMessage]
    public let emptyTitle: String
    public let emptySubtitle: String
    public let starterPrompts: [String]
    public let exportTitle: String
    public let tokens: FerroThemeTokens
    public let onSelectStarterPrompt: ((String) -> Void)?
    public let onExportMarkdown: ((String) -> Void)?
    public let onClear: (() -> Void)?
    public let onCopyMessage: ((FerroChatMessage) -> Void)?
    public let onRegenerate: ((FerroChatMessage) -> Void)?
    public let onFeedback: ((FerroChatMessage, FerroMessageFeedback) -> Void)?
    public let onRetry: ((FerroChatMessage) -> Void)?
    public let onOpenCitation: ((FerroCitationItem) -> Void)?
    @ViewBuilder public let messageAttachment: (FerroChatMessage) -> MessageAttachment
    @ViewBuilder public let trailingFeed: () -> TrailingFeed

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var searchQuery = ""
    @State private var expandedReasoning: Set<String> = []
    @State private var collapsedReasoning: Set<String> = []

    public init(
        messages: [FerroChatMessage],
        emptyTitle: String = "Start a conversation",
        emptySubtitle: String = "Ask a question or pick a starter prompt.",
        starterPrompts: [String] = [],
        exportTitle: String = "Conversation Transcript",
        tokens: FerroThemeTokens,
        onSelectStarterPrompt: ((String) -> Void)? = nil,
        onExportMarkdown: ((String) -> Void)? = nil,
        onClear: (() -> Void)? = nil,
        onCopyMessage: ((FerroChatMessage) -> Void)? = nil,
        onRegenerate: ((FerroChatMessage) -> Void)? = nil,
        onFeedback: ((FerroChatMessage, FerroMessageFeedback) -> Void)? = nil,
        onRetry: ((FerroChatMessage) -> Void)? = nil,
        onOpenCitation: ((FerroCitationItem) -> Void)? = nil,
        @ViewBuilder messageAttachment: @escaping (FerroChatMessage) -> MessageAttachment,
        @ViewBuilder trailingFeed: @escaping () -> TrailingFeed
    ) {
        self.messages = messages
        self.emptyTitle = emptyTitle
        self.emptySubtitle = emptySubtitle
        self.starterPrompts = starterPrompts
        self.exportTitle = exportTitle
        self.tokens = tokens
        self.onSelectStarterPrompt = onSelectStarterPrompt
        self.onExportMarkdown = onExportMarkdown
        self.onClear = onClear
        self.onCopyMessage = onCopyMessage
        self.onRegenerate = onRegenerate
        self.onFeedback = onFeedback
        self.onRetry = onRetry
        self.onOpenCitation = onOpenCitation
        self.messageAttachment = messageAttachment
        self.trailingFeed = trailingFeed
    }

    private var visibleMessages: [FerroChatMessage] {
        FerroChatThreadReducer.filterMessages(messages, query: searchQuery)
    }

    private var scrollTrigger: ScrollTrigger {
        let last = messages.last
        let trackLast = last?.streaming == true
        return ScrollTrigger(
            messageCount: messages.count,
            lastMessageId: last?.id,
            lastBodyCount: trackLast ? (last?.bodyMarkdown.count ?? 0) : 0,
            lastThinkingCount: trackLast ? (last?.thinkingMarkdown.count ?? 0) : 0,
            lastToolCallCount: trackLast ? (last?.toolCalls.count ?? 0) : 0,
            lastStreamState: trackLast ? last?.streamState : nil,
            lastIsStreaming: trackLast
        )
    }

    private func scrollToBottom(using proxy: ScrollViewProxy) {
        if reduceMotion {
            proxy.scrollTo(Self.bottomAnchorID, anchor: .bottom)
        } else {
            withAnimation(.easeOut(duration: 0.2)) {
                proxy.scrollTo(Self.bottomAnchorID, anchor: .bottom)
            }
        }
    }

    public var body: some View {
        VStack(spacing: 0) {
            if !messages.isEmpty {
                transcriptToolbar
            }

            if messages.isEmpty {
                emptyState
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(visibleMessages) { message in
                                messageRow(message)
                            }
                            trailingFeed()
                            Color.clear
                                .frame(height: 1)
                                .id(Self.bottomAnchorID)
                        }
                        .padding(12)
                    }
                    .onChange(of: scrollTrigger) { oldValue, newValue in
                        guard oldValue != newValue else { return }
                        scrollToBottom(using: proxy)
                    }
                }
            }
        }
        .background(tokens.bgCanvasColor)
    }

    private var transcriptToolbar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
                TextField("Search transcript…", text: $searchQuery)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .foregroundStyle(tokens.textPrimaryColor)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tokens.bgSurfaceColor)
            .overlay(
                RoundedRectangle(cornerRadius: tokens.cornerRadius)
                    .stroke(tokens.borderSubtleColor, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))

            if let onExportMarkdown {
                Button {
                    let markdown = FerroChatThreadReducer.exportMarkdown(
                        title: exportTitle,
                        messages: messages
                    )
                    onExportMarkdown(markdown)
                } label: {
                    Text("Export .md")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(tokens.bgSurfaceColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                                .stroke(tokens.borderSubtleColor, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                }
                .buttonStyle(.plain)
                .fixedSize()
            }

            if let onClear {
                Button(action: onClear) {
                    Text("Clear")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
                .fixedSize()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(tokens.bgSurfaceColor)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(tokens.borderSubtleColor)
                .frame(height: 1)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(emptyTitle)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(tokens.textPrimaryColor)
            if !emptySubtitle.isEmpty {
                Text(emptySubtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(tokens.textSecondaryColor)
            }
            if !starterPrompts.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(starterPrompts, id: \.self) { prompt in
                        Button {
                            onSelectStarterPrompt?(prompt)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 10))
                                    .foregroundStyle(tokens.accentColor)
                                Text(prompt)
                                    .font(.system(size: 12))
                                    .foregroundStyle(tokens.textPrimaryColor)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(tokens.bgSurfaceColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: tokens.cornerRadius)
                                    .stroke(tokens.borderSubtleColor, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 4)
            }
            trailingFeed()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(16)
    }

    private func messageRow(_ message: FerroChatMessage) -> some View {
        let isEmptyStreamingContent = message.bodyMarkdown.isEmpty && message.thinkingMarkdown.isEmpty
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: roleSymbol(message.role))
                    .font(.system(size: 11))
                    .foregroundStyle(message.role == .assistant ? tokens.accentColor : tokens.textSecondaryColor)
                Text(message.author)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tokens.textPrimaryColor)
                if !message.timestamp.isEmpty {
                    Text(message.timestamp)
                        .font(.system(size: 11))
                        .foregroundStyle(tokens.textMutedColor)
                }
                Spacer()
                if message.streaming && !isEmptyStreamingContent {
                    FerroThinkingIndicator(
                        streamState: message.streamState,
                        isEmptyContent: false,
                        tokens: tokens
                    )
                }
            }

            if !message.thinkingMarkdown.isEmpty {
                reasoningDisclosure(message)
            }

            if !message.toolCalls.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(message.toolCalls) { trace in
                        FerroToolCallCard(trace: trace, tokens: tokens)
                    }
                }
            }

            if !message.bodyMarkdown.isEmpty {
                FerroMarkdownView(
                    markdown: message.bodyMarkdown,
                    streaming: message.streaming,
                    tokens: tokens
                )
            }

            if message.streaming && isEmptyStreamingContent {
                FerroThinkingIndicator(
                    streamState: message.streamState,
                    isEmptyContent: true,
                    tokens: tokens
                )
            }

            messageAttachment(message)

            if message.streamState == .error && !message.errorMessage.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 11))
                        .foregroundStyle(tokens.dangerColor)
                    Text(message.errorMessage)
                        .font(.system(size: 12))
                        .foregroundStyle(tokens.dangerColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let onRetry {
                        Button("Retry") {
                            onRetry(message)
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textPrimaryColor)
                        .buttonStyle(.plain)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(tokens.bgSurfaceColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                                .stroke(tokens.borderSubtleColor, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                    }
                }
                .padding(8)
                .background(tokens.dangerColor.opacity(tokens.isDark ? 0.14 : 0.08))
                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
            } else if message.streamState == .cancelled {
                Text("Response stopped.")
                    .font(.system(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
            }

            if !message.citations.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(message.citations) { citation in
                            Button {
                                onOpenCitation?(citation)
                            } label: {
                                Text("[\(citation.index)] \(citation.label)")
                                    .font(.system(size: 11))
                                    .foregroundStyle(tokens.textSecondaryColor)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(tokens.bgElevatedColor)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: tokens.cornerRadius)
                                            .stroke(tokens.borderSubtleColor, lineWidth: 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                            }
                            .buttonStyle(.plain)
                            .fixedSize()
                        }
                    }
                }
            }

            messageActionStrip(message)
        }
        .padding(10)
        .background(message.role == .user ? tokens.bgElevatedColor.opacity(0.45) : tokens.bgSurfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
    }

    private func reasoningDisclosure(_ message: FerroChatMessage) -> some View {
        let isThinking = message.streamState == .thinking
        let isOpen = isThinking ? !collapsedReasoning.contains(message.id) : expandedReasoning.contains(message.id)
        let title: String
        if isThinking {
            title = "Thinking…"
        } else if message.thinkingMs > 0 {
            let secs = Double(message.thinkingMs) / 1000.0
            title = String(format: "Thought for %.1fs", secs)
        } else {
            title = "Reasoning trace"
        }

        return VStack(alignment: .leading, spacing: 6) {
            Button {
                let toggle = {
                    if isOpen {
                        expandedReasoning.remove(message.id)
                        if isThinking {
                            collapsedReasoning.insert(message.id)
                        }
                    } else {
                        collapsedReasoning.remove(message.id)
                        expandedReasoning.insert(message.id)
                    }
                }
                if reduceMotion {
                    toggle()
                } else {
                    withAnimation(.easeInOut(duration: 0.2), toggle)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10))
                        .foregroundStyle(tokens.textMutedColor)
                    Text(title)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(tokens.textMutedColor)
                        .rotationEffect(.degrees(isOpen ? 0 : -90))
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")

            if isOpen {
                FerroMarkdownView(
                    markdown: message.thinkingMarkdown,
                    streaming: isThinking,
                    tokens: tokens
                )
                .padding(8)
                .background(tokens.bgCanvasColor.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: isOpen)
        .onChange(of: message.streamState) { oldState, newState in
            if oldState == .thinking && newState != .thinking {
                collapsedReasoning.remove(message.id)
            }
        }
    }

    private func messageActionStrip(_ message: FerroChatMessage) -> some View {
        HStack(spacing: 10) {
            Button("Copy") {
                if let onCopyMessage {
                    onCopyMessage(message)
                } else {
                    FerroPasteboard.copy(message.bodyMarkdown)
                }
            }
            .buttonStyle(.plain)
            .font(.system(size: 11))
            .foregroundStyle(tokens.textMutedColor)

            if message.role == .assistant && !message.streaming {
                if let onRegenerate {
                    Button("Regenerate") {
                        onRegenerate(message)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
                }

                if let onFeedback {
                    Button("Helpful") {
                        onFeedback(message, .up)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: message.feedback == .up ? .semibold : .regular))
                    .foregroundStyle(message.feedback == .up ? tokens.accentColor : tokens.textMutedColor)

                    Button("Not helpful") {
                        onFeedback(message, .down)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: message.feedback == .down ? .semibold : .regular))
                    .foregroundStyle(message.feedback == .down ? tokens.warningColor : tokens.textMutedColor)
                }
            }

            Spacer()

            let usage = usageSummary(for: message)
            if !usage.isEmpty {
                Text(usage)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(tokens.textMutedColor)
                    .fixedSize()
            }
        }
    }

    private func usageSummary(for message: FerroChatMessage) -> String {
        var parts: [String] = []
        let totalTokens = message.promptTokens + message.completionTokens
        if totalTokens > 0 {
            parts.append("\(totalTokens) tok")
        }
        if message.latencyMs > 0 {
            parts.append("\(message.latencyMs) ms")
        }
        return parts.joined(separator: " · ")
    }

    private func roleSymbol(_ role: FerroChatRole) -> String {
        switch role {
        case .user: "person"
        case .assistant: "sparkles"
        case .system: "shield"
        }
    }
}

public extension FerroChatThread
where MessageAttachment == EmptyView, TrailingFeed == EmptyView {
    init(
        messages: [FerroChatMessage],
        emptyTitle: String = "Start a conversation",
        emptySubtitle: String = "Ask a question or pick a starter prompt.",
        starterPrompts: [String] = [],
        exportTitle: String = "Conversation Transcript",
        tokens: FerroThemeTokens,
        onSelectStarterPrompt: ((String) -> Void)? = nil,
        onExportMarkdown: ((String) -> Void)? = nil,
        onClear: (() -> Void)? = nil,
        onCopyMessage: ((FerroChatMessage) -> Void)? = nil,
        onRegenerate: ((FerroChatMessage) -> Void)? = nil,
        onFeedback: ((FerroChatMessage, FerroMessageFeedback) -> Void)? = nil,
        onRetry: ((FerroChatMessage) -> Void)? = nil,
        onOpenCitation: ((FerroCitationItem) -> Void)? = nil
    ) {
        self.init(
            messages: messages,
            emptyTitle: emptyTitle,
            emptySubtitle: emptySubtitle,
            starterPrompts: starterPrompts,
            exportTitle: exportTitle,
            tokens: tokens,
            onSelectStarterPrompt: onSelectStarterPrompt,
            onExportMarkdown: onExportMarkdown,
            onClear: onClear,
            onCopyMessage: onCopyMessage,
            onRegenerate: onRegenerate,
            onFeedback: onFeedback,
            onRetry: onRetry,
            onOpenCitation: onOpenCitation,
            messageAttachment: { _ in EmptyView() },
            trailingFeed: { EmptyView() }
        )
    }
}
