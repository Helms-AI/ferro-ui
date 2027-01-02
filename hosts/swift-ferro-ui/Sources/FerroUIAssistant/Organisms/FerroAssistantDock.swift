import FerroUIKit
import SwiftUI

/// Docked assistant container supporting `.bottom`, `.left`, and `.right` edges with
/// collapse handle, resize splitter, scope bar, chat thread, optional approval prompt,
/// and prompt composer.
public struct FerroAssistantDock<
    ScopeContent: View,
    FilterContent: View,
    ScopeTrailing: View,
    MessageAttachment: View,
    TrailingFeed: View,
    ComposerLeading: View,
    ComposerTrailing: View
>: View {
    public let title: String
    @Binding public var dockEdge: FerroDockEdge
    @Binding public var pinned: Bool
    @Binding public var collapsed: Bool
    @Binding public var size: Double
    public let sizeRange: ClosedRange<Double>
    public let defaultSize: Double
    public let accessLevel: FerroExecutionAccessLevel
    public let messages: [FerroChatMessage]
    public let pendingApprovals: [FerroToolApprovalItem]
    @Binding public var draft: String
    public let placeholder: String
    public let isBusy: Bool
    public let emptyTitle: String
    public let emptySubtitle: String
    public let starterPrompts: [String]
    public let slashCommands: [FerroSlashCommand]
    public let attachments: [String]
    public let modelOptions: [FerroComposerOption]
    public let effortOptions: [FerroComposerOption]
    public let modeOptions: [FerroComposerOption]
    public let disabledReason: String?
    public let tokens: FerroThemeTokens
    public let onCommitSize: ((Double) -> Void)?
    public let onAccessSettings: (() -> Void)?
    public let onApproveTools: (() -> Void)?
    public let onDeclineTools: (() -> Void)?
    public let onSend: () -> Void
    public let onStop: () -> Void
    public let onSelectStarterPrompt: ((String) -> Void)?
    public let onExportMarkdown: ((String) -> Void)?
    public let onClear: (() -> Void)?
    public let onCopyMessage: ((FerroChatMessage) -> Void)?
    public let onRegenerate: ((FerroChatMessage) -> Void)?
    public let onFeedback: ((FerroChatMessage, FerroMessageFeedback) -> Void)?
    public let onRetry: ((FerroChatMessage) -> Void)?
    public let onOpenCitation: ((FerroCitationItem) -> Void)?
    public let onSelectSlashCommand: ((FerroSlashCommand) -> Void)?
    public let onRemoveAttachment: ((String) -> Void)?
    public let onSelectModel: ((FerroComposerOption) -> Void)?
    public let onSelectEffort: ((FerroComposerOption) -> Void)?
    public let onSelectMode: ((FerroComposerOption) -> Void)?
    @ViewBuilder public let scopeSlot: () -> ScopeContent
    @ViewBuilder public let filterSlot: () -> FilterContent
    @ViewBuilder public let scopeTrailingSlot: () -> ScopeTrailing
    @ViewBuilder public let messageAttachment: (FerroChatMessage) -> MessageAttachment
    @ViewBuilder public let trailingFeed: () -> TrailingFeed
    @ViewBuilder public let composerLeadingSlot: () -> ComposerLeading
    @ViewBuilder public let composerTrailingSlot: () -> ComposerTrailing

    public init(
        title: String = "Assistant",
        dockEdge: Binding<FerroDockEdge>,
        pinned: Binding<Bool>,
        collapsed: Binding<Bool>,
        size: Binding<Double>,
        sizeRange: ClosedRange<Double>,
        defaultSize: Double,
        accessLevel: FerroExecutionAccessLevel,
        messages: [FerroChatMessage],
        pendingApprovals: [FerroToolApprovalItem] = [],
        draft: Binding<String>,
        placeholder: String = "Ask anything…",
        isBusy: Bool = false,
        emptyTitle: String = "Start a conversation",
        emptySubtitle: String = "Ask a question or pick a starter prompt.",
        starterPrompts: [String] = [],
        slashCommands: [FerroSlashCommand] = [],
        attachments: [String] = [],
        modelOptions: [FerroComposerOption] = [],
        effortOptions: [FerroComposerOption] = [],
        modeOptions: [FerroComposerOption] = [],
        disabledReason: String? = nil,
        tokens: FerroThemeTokens,
        onCommitSize: ((Double) -> Void)? = nil,
        onAccessSettings: (() -> Void)? = nil,
        onApproveTools: (() -> Void)? = nil,
        onDeclineTools: (() -> Void)? = nil,
        onSend: @escaping () -> Void,
        onStop: @escaping () -> Void,
        onSelectStarterPrompt: ((String) -> Void)? = nil,
        onExportMarkdown: ((String) -> Void)? = nil,
        onClear: (() -> Void)? = nil,
        onCopyMessage: ((FerroChatMessage) -> Void)? = nil,
        onRegenerate: ((FerroChatMessage) -> Void)? = nil,
        onFeedback: ((FerroChatMessage, FerroMessageFeedback) -> Void)? = nil,
        onRetry: ((FerroChatMessage) -> Void)? = nil,
        onOpenCitation: ((FerroCitationItem) -> Void)? = nil,
        onSelectSlashCommand: ((FerroSlashCommand) -> Void)? = nil,
        onRemoveAttachment: ((String) -> Void)? = nil,
        onSelectModel: ((FerroComposerOption) -> Void)? = nil,
        onSelectEffort: ((FerroComposerOption) -> Void)? = nil,
        onSelectMode: ((FerroComposerOption) -> Void)? = nil,
        @ViewBuilder scopeSlot: @escaping () -> ScopeContent,
        @ViewBuilder filterSlot: @escaping () -> FilterContent,
        @ViewBuilder scopeTrailingSlot: @escaping () -> ScopeTrailing,
        @ViewBuilder messageAttachment: @escaping (FerroChatMessage) -> MessageAttachment,
        @ViewBuilder trailingFeed: @escaping () -> TrailingFeed,
        @ViewBuilder composerLeadingSlot: @escaping () -> ComposerLeading,
        @ViewBuilder composerTrailingSlot: @escaping () -> ComposerTrailing
    ) {
        self.title = title
        self._dockEdge = dockEdge
        self._pinned = pinned
        self._collapsed = collapsed
        self._size = size
        self.sizeRange = sizeRange
        self.defaultSize = defaultSize
        self.accessLevel = accessLevel
        self.messages = messages
        self.pendingApprovals = pendingApprovals
        self._draft = draft
        self.placeholder = placeholder
        self.isBusy = isBusy
        self.emptyTitle = emptyTitle
        self.emptySubtitle = emptySubtitle
        self.starterPrompts = starterPrompts
        self.slashCommands = slashCommands
        self.attachments = attachments
        self.modelOptions = modelOptions
        self.effortOptions = effortOptions
        self.modeOptions = modeOptions
        self.disabledReason = disabledReason
        self.tokens = tokens
        self.onCommitSize = onCommitSize
        self.onAccessSettings = onAccessSettings
        self.onApproveTools = onApproveTools
        self.onDeclineTools = onDeclineTools
        self.onSend = onSend
        self.onStop = onStop
        self.onSelectStarterPrompt = onSelectStarterPrompt
        self.onExportMarkdown = onExportMarkdown
        self.onClear = onClear
        self.onCopyMessage = onCopyMessage
        self.onRegenerate = onRegenerate
        self.onFeedback = onFeedback
        self.onRetry = onRetry
        self.onOpenCitation = onOpenCitation
        self.onSelectSlashCommand = onSelectSlashCommand
        self.onRemoveAttachment = onRemoveAttachment
        self.onSelectModel = onSelectModel
        self.onSelectEffort = onSelectEffort
        self.onSelectMode = onSelectMode
        self.scopeSlot = scopeSlot
        self.filterSlot = filterSlot
        self.scopeTrailingSlot = scopeTrailingSlot
        self.messageAttachment = messageAttachment
        self.trailingFeed = trailingFeed
        self.composerLeadingSlot = composerLeadingSlot
        self.composerTrailingSlot = composerTrailingSlot
    }

    private var isSideRail: Bool {
        dockEdge == .left || dockEdge == .right
    }

    public var body: some View {
        if collapsed {
            FerroEdgeTabHandle(
                title: title,
                count: messages.count,
                vertical: isSideRail,
                tokens: tokens
            ) {
                collapsed = false
            }
        } else {
            switch dockEdge {
            case .bottom:
                VStack(spacing: 0) {
                    FerroSplitter(
                        orientation: .horizontal,
                        inverted: true,
                        value: $size,
                        range: sizeRange,
                        defaultValue: defaultSize,
                        tokens: tokens,
                        accessibilityLabel: "Resize \(title) height",
                        onCommit: onCommitSize
                    )
                    expandedContent
                        .frame(height: CGFloat(FerroSplitterMath.clamp(size, to: sizeRange)))
                }

            case .left:
                HStack(spacing: 0) {
                    expandedContent
                        .frame(width: CGFloat(FerroSplitterMath.clamp(size, to: sizeRange)))
                    FerroSplitter(
                        orientation: .vertical,
                        inverted: false,
                        value: $size,
                        range: sizeRange,
                        defaultValue: defaultSize,
                        tokens: tokens,
                        accessibilityLabel: "Resize \(title) width",
                        onCommit: onCommitSize
                    )
                }

            case .right:
                HStack(spacing: 0) {
                    FerroSplitter(
                        orientation: .vertical,
                        inverted: true,
                        value: $size,
                        range: sizeRange,
                        defaultValue: defaultSize,
                        tokens: tokens,
                        accessibilityLabel: "Resize \(title) width",
                        onCommit: onCommitSize
                    )
                    expandedContent
                        .frame(width: CGFloat(FerroSplitterMath.clamp(size, to: sizeRange)))
                }
            }
        }
    }

    private var expandedContent: some View {
        VStack(spacing: 0) {
            FerroConversationScopeBar(
                title: title,
                accessLevel: accessLevel,
                dockEdge: dockEdge,
                isPinned: pinned,
                isCompact: isSideRail,
                tokens: tokens,
                onSelectDockEdge: { dockEdge = $0 },
                onTogglePin: { pinned.toggle() },
                onCollapse: { collapsed = true },
                onAccessSettings: onAccessSettings,
                scopeSlot: scopeSlot,
                filterSlot: filterSlot,
                trailingSlot: scopeTrailingSlot
            )

            FerroChatThread(
                messages: messages,
                emptyTitle: emptyTitle,
                emptySubtitle: emptySubtitle,
                starterPrompts: starterPrompts,
                exportTitle: title,
                tokens: tokens,
                onSelectStarterPrompt: onSelectStarterPrompt,
                onExportMarkdown: onExportMarkdown,
                onClear: onClear,
                onCopyMessage: onCopyMessage,
                onRegenerate: onRegenerate,
                onFeedback: onFeedback,
                onRetry: onRetry,
                onOpenCitation: onOpenCitation,
                messageAttachment: messageAttachment,
                trailingFeed: trailingFeed
            )

            if !pendingApprovals.isEmpty {
                FerroToolApprovalCard(
                    items: pendingApprovals,
                    tokens: tokens,
                    onApprove: { onApproveTools?() },
                    onDecline: { onDeclineTools?() }
                )
                .padding(.horizontal, 10)
                .padding(.vertical, tokens.space(.sm))
                .background(tokens.bgCanvasColor)
            }

            FerroPromptComposer(
                draft: $draft,
                placeholder: placeholder,
                isBusy: isBusy,
                isExpanded: false,
                hasDrawerContent: !pendingApprovals.isEmpty,
                isCompact: isSideRail,
                slashCommands: slashCommands,
                attachments: attachments,
                modelOptions: modelOptions,
                effortOptions: effortOptions,
                modeOptions: modeOptions,
                disabledReason: disabledReason,
                tokens: tokens,
                onSend: onSend,
                onStop: onStop,
                onSelectSlashCommand: onSelectSlashCommand,
                onRemoveAttachment: onRemoveAttachment,
                onSelectModel: onSelectModel,
                onSelectEffort: onSelectEffort,
                onSelectMode: onSelectMode,
                leadingSlot: composerLeadingSlot,
                trailingSlot: composerTrailingSlot
            )
        }
        .background(tokens.bgCanvasColor)
    }
}

public extension FerroAssistantDock
where ScopeContent == EmptyView,
      FilterContent == EmptyView,
      ScopeTrailing == EmptyView,
      MessageAttachment == EmptyView,
      TrailingFeed == EmptyView,
      ComposerLeading == EmptyView,
      ComposerTrailing == EmptyView
{
    init(
        title: String = "Assistant",
        dockEdge: Binding<FerroDockEdge>,
        pinned: Binding<Bool>,
        collapsed: Binding<Bool>,
        size: Binding<Double>,
        sizeRange: ClosedRange<Double>,
        defaultSize: Double,
        accessLevel: FerroExecutionAccessLevel,
        messages: [FerroChatMessage],
        pendingApprovals: [FerroToolApprovalItem] = [],
        draft: Binding<String>,
        placeholder: String = "Ask anything…",
        isBusy: Bool = false,
        emptyTitle: String = "Start a conversation",
        emptySubtitle: String = "Ask a question or pick a starter prompt.",
        starterPrompts: [String] = [],
        slashCommands: [FerroSlashCommand] = [],
        attachments: [String] = [],
        modelOptions: [FerroComposerOption] = [],
        effortOptions: [FerroComposerOption] = [],
        modeOptions: [FerroComposerOption] = [],
        disabledReason: String? = nil,
        tokens: FerroThemeTokens,
        onCommitSize: ((Double) -> Void)? = nil,
        onAccessSettings: (() -> Void)? = nil,
        onApproveTools: (() -> Void)? = nil,
        onDeclineTools: (() -> Void)? = nil,
        onSend: @escaping () -> Void,
        onStop: @escaping () -> Void,
        onSelectStarterPrompt: ((String) -> Void)? = nil,
        onExportMarkdown: ((String) -> Void)? = nil,
        onClear: (() -> Void)? = nil,
        onCopyMessage: ((FerroChatMessage) -> Void)? = nil,
        onRegenerate: ((FerroChatMessage) -> Void)? = nil,
        onFeedback: ((FerroChatMessage, FerroMessageFeedback) -> Void)? = nil,
        onRetry: ((FerroChatMessage) -> Void)? = nil,
        onOpenCitation: ((FerroCitationItem) -> Void)? = nil,
        onSelectSlashCommand: ((FerroSlashCommand) -> Void)? = nil,
        onRemoveAttachment: ((String) -> Void)? = nil,
        onSelectModel: ((FerroComposerOption) -> Void)? = nil,
        onSelectEffort: ((FerroComposerOption) -> Void)? = nil,
        onSelectMode: ((FerroComposerOption) -> Void)? = nil
    ) {
        self.init(
            title: title,
            dockEdge: dockEdge,
            pinned: pinned,
            collapsed: collapsed,
            size: size,
            sizeRange: sizeRange,
            defaultSize: defaultSize,
            accessLevel: accessLevel,
            messages: messages,
            pendingApprovals: pendingApprovals,
            draft: draft,
            placeholder: placeholder,
            isBusy: isBusy,
            emptyTitle: emptyTitle,
            emptySubtitle: emptySubtitle,
            starterPrompts: starterPrompts,
            slashCommands: slashCommands,
            attachments: attachments,
            modelOptions: modelOptions,
            effortOptions: effortOptions,
            modeOptions: modeOptions,
            disabledReason: disabledReason,
            tokens: tokens,
            onCommitSize: onCommitSize,
            onAccessSettings: onAccessSettings,
            onApproveTools: onApproveTools,
            onDeclineTools: onDeclineTools,
            onSend: onSend,
            onStop: onStop,
            onSelectStarterPrompt: onSelectStarterPrompt,
            onExportMarkdown: onExportMarkdown,
            onClear: onClear,
            onCopyMessage: onCopyMessage,
            onRegenerate: onRegenerate,
            onFeedback: onFeedback,
            onRetry: onRetry,
            onOpenCitation: onOpenCitation,
            onSelectSlashCommand: onSelectSlashCommand,
            onRemoveAttachment: onRemoveAttachment,
            onSelectModel: onSelectModel,
            onSelectEffort: onSelectEffort,
            onSelectMode: onSelectMode,
            scopeSlot: { EmptyView() },
            filterSlot: { EmptyView() },
            scopeTrailingSlot: { EmptyView() },
            messageAttachment: { _ in EmptyView() },
            trailingFeed: { EmptyView() },
            composerLeadingSlot: { EmptyView() },
            composerTrailingSlot: { EmptyView() }
        )
    }
}
