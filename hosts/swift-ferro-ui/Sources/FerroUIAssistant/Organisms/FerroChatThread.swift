import FerroUIKit
import SwiftUI

/// Animated three-dot thinking and streaming status indicator respecting Reduce Motion.
public struct FerroThinkingIndicator: View {
    public let streamState: FerroStreamState
    public let isEmptyContent: Bool
    public let tokens: FerroThemeTokens

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAnimating = false

    private var isMoving: Bool { tokens.animatesLoops(reduceMotion: reduceMotion) }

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
                        .scaleEffect(isMoving ? (isAnimating ? 1.0 : 0.65) : 1.0)
                        .opacity(isMoving ? (isAnimating ? 1.0 : 0.3) : 0.85)
                        .animation(
                            isMoving
                                ? .easeInOut(duration: 0.55)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(index) * 0.16)
                                : nil,
                            value: isAnimating
                        )
                }
            }
            .accessibilityHidden(true)

            if !label.isEmpty {
                Text(label)
                    .font(tokens.textFont(size: isEmptyContent ? 12 : 11))
                    .foregroundStyle(tokens.textMutedColor)
            }
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
        .onAppear {
            isAnimating = isMoving
        }
        .onChange(of: isMoving) { _, moving in
            isAnimating = moving
        }
    }
}

/// Holds a transcript's follow state outside SwiftUI's view state, so that scrolling does not
/// redraw the transcript. Only what the Latest control shows is published as view state.
private final class FerroTranscriptFollowSession {
    var follow = FerroTranscriptFollow()
    /// Whether a scroll view exists that the follow state has not opened yet. A transcript
    /// opens once for each scroll view it creates, not each time it comes back on screen, so
    /// a host that keeps it alive behind another tab finds it where the person left it.
    var awaitsOpening = true
}

/// What makes a transcript's list of rows a different list: its conversation, known by its
/// first message, and the search query that filters it.
private struct FerroTranscriptListIdentity: Hashable {
    let firstMessageID: String?
    let searchQuery: String
}

/// Starts a transcript at its end before the first frame where the system supports it.
/// Earlier systems reach the end on the first measurement instead.
private struct FerroTranscriptInitialAnchor: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 15.0, *) {
            content.defaultScrollAnchor(.bottom, for: .initialOffset)
        } else {
            content
        }
    }
}

/// Streaming conversation transcript with state-gated toolbar, reasoning disclosures,
/// tool traces, Markdown bodies, custom per-message attachment slot, trailing feed slot,
/// citations, and action controls.
///
/// The transcript opens at its latest message and follows it while the end is in view. Once
/// the person scrolls up nothing moves the view, and a docked Latest bar returns to the end.
/// Sending a prompt also returns to the end.
///
/// A long conversation lays out its latest page of messages, about six screens of a side
/// dock. A Show earlier row at the top lays out the page before it. Sending a prompt and
/// opening another list start over at the latest page. Search and export cover every
/// message, laid out or not.
///
/// While the person is scrolled up, the message at the top of the view stays where it is:
/// when earlier messages are laid out, when messages above it change height and when the
/// transcript gets another width.
///
/// Another conversation and another search are another list of messages, and every list
/// opens at its end. A transcript shows another conversation when its first message changes;
/// hosts whose message identifiers repeat across conversations give the view the
/// conversation's identity. While a search query is set the transcript lists matching
/// messages only, without the trailing feed, so changing the query shows the latest match and
/// clearing it shows the latest message.
///
/// A disclosure the person opens stays where it is, even while the transcript follows. Views
/// a host puts inside the transcript report that through
/// `EnvironmentValues.ferroTranscriptDisclosure`. A host that removes the transcript from its
/// view tree gets a new one at the latest message; a host that keeps it alive, for example
/// behind a tab, finds it where the person left it.
public struct FerroChatThread<MessageAttachment: View, TrailingFeed: View>: View {
    public static var bottomAnchorID: String { "ferro-chat-bottom-anchor" }

    private var reasoningDisclosureDuration: TimeInterval {
        tokens.reasoningDuration(reduceMotion: reduceMotion)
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
    @FocusState private var isSearchFocused: Bool
    @State private var expandedReasoning: Set<String> = []
    @State private var collapsedReasoning: Set<String> = []
    @State private var session = FerroTranscriptFollowSession()
    @State private var window = FerroTranscriptWindow()
    @State private var showsLatestControl = false
    @State private var hasNewContentBelow = false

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

    private var normalizedSearchQuery: String {
        searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    public var body: some View {
        VStack(spacing: 0) {
            if !messages.isEmpty {
                transcriptToolbar
            }

            if messages.isEmpty {
                emptyState
            } else {
                transcript
            }
        }
        .background(tokens.bgCanvasColor)
    }

    private var transcript: some View {
        let visible = visibleMessages
        let tail = FerroTranscriptTail(messages: visible)
        let isSearching = !normalizedSearchQuery.isEmpty
        return ScrollViewReader { proxy in
            let disclosure = FerroTranscriptDisclosure { duration in
                personOpenedDisclosure(settlingAfter: duration, using: proxy)
            }
            VStack(spacing: 0) {
                ScrollView {
                    // Every row is laid out, so the length of the content is measured. A
                    // stack that loads rows as they scroll into view only guesses its length,
                    // and when it guesses too long the end of the content shows no row.
                    VStack(alignment: .leading, spacing: tokens.space(.md)) {
                        let hiddenCount = window.hiddenCount(in: visible)
                        if hiddenCount > 0 {
                            FerroTranscriptEarlierBar(hiddenCount: hiddenCount, tokens: tokens) {
                                window.showEarlier(in: visible)
                            }
                        }
                        ForEach(window.shown(of: visible)) { message in
                            messageRow(message, disclosure: disclosure)
                        }
                        if !isSearching {
                            trailingFeed()
                        } else if visible.isEmpty {
                            Text("No messages match your search.")
                                .font(tokens.textFont(size: 12))
                                .foregroundStyle(tokens.textMutedColor)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        Color.clear
                            .frame(height: 1)
                            .id(Self.bottomAnchorID)
                    }
                    .padding(.horizontal, tokens.space(.md))
                    .padding(.top, tokens.space(.md))
                    .background(
                        FerroScrollViewportReader(
                            // Once the person scrolls up, the message they read stays where
                            // it is when earlier messages are laid out or the width changes.
                            holdsPlace: { !session.follow.isFollowing },
                            onCreate: { session.awaitsOpening = true },
                            onChange: { viewport, cause in
                                openIfAwaited(using: proxy)
                                send(.viewportChanged(viewport, by: cause), using: proxy)
                            }
                        )
                    )
                }
                .modifier(FerroTranscriptInitialAnchor())
                // Another conversation or another search is another list: a new scroll view
                // starts at its end and does not inherit sizes estimated for the previous list.
                .id(FerroTranscriptListIdentity(firstMessageID: visible.first?.id, searchQuery: normalizedSearchQuery))
                .environment(\.ferroTranscriptDisclosure, disclosure)

                if showsLatestControl {
                    FerroTranscriptLatestBar(hasNewContent: hasNewContentBelow, tokens: tokens) {
                        send(.latestRequested, using: proxy)
                    }
                }
            }
            .onAppear {
                openIfAwaited(using: proxy)
            }
            .onChange(of: tail) { previous, current in
                if let event = current.followEvent(after: previous) {
                    send(event, using: proxy)
                }
            }
        }
    }

    /// Opens the follow state for a scroll view that was created since it last opened. Asked
    /// when the transcript appears, which is before its first frame, and again before each
    /// measurement, so it happens once for each scroll view whichever comes first.
    private func openIfAwaited(using proxy: ScrollViewProxy) {
        guard session.awaitsOpening else { return }
        session.awaitsOpening = false
        send(.opened, using: proxy)
    }

    /// Applies one event to the follow state, publishes what the Latest bar shows and makes
    /// the scroll the state asks for. Scrolling is never animated.
    private func send(_ event: FerroTranscriptFollowEvent, using proxy: ScrollViewProxy) {
        // A list that opens, and a prompt the person sends, start over at the latest page.
        if event == .opened || event == .promptSent {
            var latestPage = window
            latestPage.open(visibleMessages)
            if latestPage != window {
                window = latestPage
            }
        }
        let command = session.follow.handle(event)
        let follow = session.follow
        if showsLatestControl != follow.showsLatestControl {
            showsLatestControl = follow.showsLatestControl
        }
        if hasNewContentBelow != follow.hasNewContentBelow {
            hasNewContentBelow = follow.hasNewContentBelow
        }
        switch command {
        case .scrollToLatest:
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                proxy.scrollTo(Self.bottomAnchorID, anchor: .bottom)
            }
        case nil:
            break
        }
    }

    /// Keeps a disclosure the person opened in place while it grows, then lets the follow
    /// state decide from where the transcript came to rest.
    private func personOpenedDisclosure(settlingAfter duration: TimeInterval, using proxy: ScrollViewProxy) {
        send(.disclosureOpened, using: proxy)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(duration + FerroTranscriptDisclosure.settleMargin))
            send(.disclosureSettled, using: proxy)
        }
    }

    private var transcriptToolbar: some View {
        HStack(spacing: tokens.space(.sm)) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(tokens.iconFont(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
                TextField("Search transcript…", text: $searchQuery)
                    .textFieldStyle(.plain)
                    .font(tokens.textFont(size: 12))
                    .foregroundStyle(tokens.textPrimaryColor)
                    .focused($isSearchFocused)
            }
            .padding(.horizontal, tokens.space(.sm))
            .padding(.vertical, tokens.space(.xs))
            .background(tokens.bgSurfaceColor)
            .overlay(
                RoundedRectangle(cornerRadius: tokens.inputCornerRadius)
                    // The clip below hides the outer half of the line.
                    .stroke(
                        isSearchFocused ? tokens.fieldFocusColor : tokens.borderSubtleColor,
                        lineWidth: isSearchFocused ? 2 : 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: tokens.inputCornerRadius))

            if let onExportMarkdown {
                Button {
                    let markdown = FerroChatThreadReducer.exportMarkdown(
                        title: exportTitle,
                        messages: messages
                    )
                    onExportMarkdown(markdown)
                } label: {
                    Text("Export .md")
                        .font(tokens.labelFont(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                        .padding(.horizontal, tokens.space(.sm))
                        .padding(.vertical, tokens.space(.xs))
                        .ferroQuietFill(tokens, rest: tokens.bgSurfaceColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                }
                .ferroButtonStyle(tokens)
                .fixedSize()
            }

            if let onClear {
                Button(action: onClear) {
                    Text("Clear")
                        .font(tokens.labelFont(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                        .padding(.horizontal, tokens.space(.sm))
                        .padding(.vertical, tokens.space(.xs))
                }
                .ferroButtonStyle(tokens)
                .fixedSize()
            }
        }
        .padding(.horizontal, tokens.space(.md))
        .padding(.vertical, 7)
        .background(tokens.bgSurfaceColor)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(tokens.borderSubtleColor)
                .frame(height: 1)
        }
    }

    /// What a conversation without messages shows. It scrolls, so starter prompts and a feed
    /// that are taller than the dock never push the composer out of the dock.
    private var emptyState: some View {
        ScrollView {
            emptyStateContent
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(tokens.space(.lg))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var emptyStateContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(emptyTitle)
                .font(tokens.titleFont(size: 14))
                .headingTracking(tokens, size: 14)
                .foregroundStyle(tokens.textPrimaryColor)
            if !emptySubtitle.isEmpty {
                Text(emptySubtitle)
                    .font(tokens.textFont(size: 12))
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
                                    .font(tokens.iconFont(size: 10))
                                    .foregroundStyle(tokens.accentColor)
                                Text(prompt)
                                    .font(tokens.textFont(size: 12))
                                    .foregroundStyle(tokens.textPrimaryColor)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .ferroQuietFill(tokens, rest: tokens.bgSurfaceColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                                    .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                        }
                        .ferroButtonStyle(tokens)
                    }
                }
                .padding(.top, tokens.space(.xs))
            }
            trailingFeed()
        }
    }

    private func messageRow(_ message: FerroChatMessage, disclosure: FerroTranscriptDisclosure) -> some View {
        let isEmptyStreamingContent = message.bodyMarkdown.isEmpty && message.thinkingMarkdown.isEmpty
        return VStack(alignment: .leading, spacing: tokens.space(.sm)) {
            HStack(spacing: tokens.space(.sm)) {
                Image(systemName: roleSymbol(message.role))
                    .font(tokens.iconFont(size: 11))
                    .foregroundStyle(message.role == .assistant ? tokens.accentColor : tokens.textSecondaryColor)
                Text(message.author)
                    .font(tokens.labelFont(size: 12, weight: .semibold))
                    .foregroundStyle(tokens.textPrimaryColor)
                if !message.timestamp.isEmpty {
                    Text(message.timestamp)
                        .font(tokens.captionFont(size: 11))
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
                reasoningDisclosure(message, disclosure: disclosure)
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
                HStack(spacing: tokens.space(.sm)) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(tokens.iconFont(size: 11))
                        .foregroundStyle(tokens.dangerColor)
                    Text(message.errorMessage)
                        .font(tokens.textFont(size: 12))
                        .foregroundStyle(tokens.dangerColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let onRetry {
                        Button("Retry") {
                            onRetry(message)
                        }
                        .font(tokens.labelFont(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textPrimaryColor)
                        .ferroButtonStyle(tokens)
                        .padding(.horizontal, tokens.space(.sm))
                        .padding(.vertical, tokens.space(.xs))
                        .ferroQuietFill(tokens, rest: tokens.bgSurfaceColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                    }
                }
                .padding(tokens.space(.sm))
                .background(tokens.dangerSoftColor)
                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
            } else if message.streamState == .cancelled {
                Text("Response stopped.")
                    .font(tokens.captionFont(size: 11))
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
                                    .font(tokens.captionFont(size: 11))
                                    .foregroundStyle(tokens.textSecondaryColor)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .ferroQuietFill(tokens, rest: tokens.bgElevatedColor)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: tokens.badgeCornerRadius)
                                            .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: tokens.badgeCornerRadius))
                            }
                            .ferroButtonStyle(tokens)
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
            RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
        .background(FerroTranscriptRowAnchor().accessibilityHidden(true))
    }

    private func reasoningDisclosure(
        _ message: FerroChatMessage,
        disclosure: FerroTranscriptDisclosure
    ) -> some View {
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
                if !isOpen {
                    disclosure.personOpened(settlingAfter: reasoningDisclosureDuration)
                }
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
                if reasoningDisclosureDuration == 0 {
                    toggle()
                } else {
                    withAnimation(tokens.animation(duration: reasoningDisclosureDuration), toggle)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(tokens.iconFont(size: 10))
                        .foregroundStyle(tokens.reasonColor)
                    Text(title)
                        .font(tokens.labelFont(size: 11, weight: .medium))
                        .foregroundStyle(tokens.textSecondaryColor)
                    Image(systemName: "chevron.down")
                        .font(tokens.iconFont(size: 9, weight: .semibold))
                        .foregroundStyle(tokens.textMutedColor)
                        .rotationEffect(.degrees(isOpen ? 0 : -90))
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .ferroButtonStyle(tokens)
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")

            if isOpen {
                FerroMarkdownView(
                    markdown: message.thinkingMarkdown,
                    streaming: isThinking,
                    tokens: tokens
                )
                .padding(tokens.space(.sm))
                .background(tokens.bgCanvasColor.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                .transition(.opacity)
            }
        }
        .animation(
            reasoningDisclosureDuration == 0 ? nil : tokens.animation(duration: reasoningDisclosureDuration),
            value: isOpen
        )
        .onChange(of: message.streamState) { oldState, newState in
            if oldState == .thinking && newState != .thinking {
                collapsedReasoning.remove(message.id)
            }
        }
    }

    /// The actions and the usage share a row. In a narrow dock the usage moves below, so no word wraps.
    private func messageActionStrip(_ message: FerroChatMessage) -> some View {
        let usage = usageSummary(for: message)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                messageActions(message)
                Spacer()
                usageLabel(usage)
            }
            VStack(alignment: .leading, spacing: tokens.space(.xs)) {
                HStack(spacing: 10) { messageActions(message) }
                usageLabel(usage)
            }
        }
    }

    @ViewBuilder
    private func usageLabel(_ usage: String) -> some View {
        if !usage.isEmpty {
            Text(usage)
                .font(tokens.monoFont(size: 11))
                .foregroundStyle(tokens.textMutedColor)
                .fixedSize()
        }
    }

    private func messageActions(_ message: FerroChatMessage) -> some View {
        Group {
            Button("Copy") {
                if let onCopyMessage {
                    onCopyMessage(message)
                } else {
                    FerroPasteboard.copy(message.bodyMarkdown)
                }
            }
            .ferroButtonStyle(tokens)
            .font(tokens.textFont(size: 11))
            .foregroundStyle(tokens.textMutedColor)

            if message.role == .assistant && !message.streaming {
                if let onRegenerate {
                    Button("Regenerate") {
                        onRegenerate(message)
                    }
                    .ferroButtonStyle(tokens)
                    .font(tokens.textFont(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
                }

                if let onFeedback {
                    Button("Helpful") {
                        onFeedback(message, .up)
                    }
                    .ferroButtonStyle(tokens)
                    .font(tokens.textFont(size: 11, weight: message.feedback == .up ? .semibold : .regular))
                    .foregroundStyle(message.feedback == .up ? tokens.accentTextColor : tokens.textMutedColor)

                    Button("Not helpful") {
                        onFeedback(message, .down)
                    }
                    .ferroButtonStyle(tokens)
                    .font(tokens.textFont(size: 11, weight: message.feedback == .down ? .semibold : .regular))
                    .foregroundStyle(message.feedback == .down ? tokens.warningColor : tokens.textMutedColor)
                }
            }
        }
        .fixedSize()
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
