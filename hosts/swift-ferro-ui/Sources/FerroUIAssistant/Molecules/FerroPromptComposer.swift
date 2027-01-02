import FerroUIKit
import SwiftUI

/// Responsive prompt composer supporting wide bottom docks and compact side rails.
public struct FerroPromptComposer<LeadingControls: View, TrailingControls: View>: View {
    @Binding public var draft: String
    public let placeholder: String
    public let isBusy: Bool
    public let isExpanded: Bool
    public let hasDrawerContent: Bool
    public let isCompact: Bool
    public let slashCommands: [FerroSlashCommand]
    public let attachments: [String]
    public let modelOptions: [FerroComposerOption]
    public let effortOptions: [FerroComposerOption]
    public let modeOptions: [FerroComposerOption]
    public let disabledReason: String?
    public let tokens: FerroThemeTokens
    public let onSend: () -> Void
    public let onStop: () -> Void
    public let onSelectSlashCommand: ((FerroSlashCommand) -> Void)?
    public let onRemoveAttachment: ((String) -> Void)?
    public let onSelectModel: ((FerroComposerOption) -> Void)?
    public let onSelectEffort: ((FerroComposerOption) -> Void)?
    public let onSelectMode: ((FerroComposerOption) -> Void)?
    @ViewBuilder public let leadingSlot: () -> LeadingControls
    @ViewBuilder public let trailingSlot: () -> TrailingControls

    public init(
        draft: Binding<String>,
        placeholder: String = "Ask anything…",
        isBusy: Bool = false,
        isExpanded: Bool = false,
        hasDrawerContent: Bool = false,
        isCompact: Bool = false,
        slashCommands: [FerroSlashCommand] = [],
        attachments: [String] = [],
        modelOptions: [FerroComposerOption] = [],
        effortOptions: [FerroComposerOption] = [],
        modeOptions: [FerroComposerOption] = [],
        disabledReason: String? = nil,
        tokens: FerroThemeTokens,
        onSend: @escaping () -> Void,
        onStop: @escaping () -> Void,
        onSelectSlashCommand: ((FerroSlashCommand) -> Void)? = nil,
        onRemoveAttachment: ((String) -> Void)? = nil,
        onSelectModel: ((FerroComposerOption) -> Void)? = nil,
        onSelectEffort: ((FerroComposerOption) -> Void)? = nil,
        onSelectMode: ((FerroComposerOption) -> Void)? = nil,
        @ViewBuilder leadingSlot: @escaping () -> LeadingControls,
        @ViewBuilder trailingSlot: @escaping () -> TrailingControls
    ) {
        self._draft = draft
        self.placeholder = placeholder
        self.isBusy = isBusy
        self.isExpanded = isExpanded
        self.hasDrawerContent = hasDrawerContent
        self.isCompact = isCompact
        self.slashCommands = slashCommands
        self.attachments = attachments
        self.modelOptions = modelOptions
        self.effortOptions = effortOptions
        self.modeOptions = modeOptions
        self.disabledReason = disabledReason
        self.tokens = tokens
        self.onSend = onSend
        self.onStop = onStop
        self.onSelectSlashCommand = onSelectSlashCommand
        self.onRemoveAttachment = onRemoveAttachment
        self.onSelectModel = onSelectModel
        self.onSelectEffort = onSelectEffort
        self.onSelectMode = onSelectMode
        self.leadingSlot = leadingSlot
        self.trailingSlot = trailingSlot
    }

    @State private var slashListHeight: CGFloat = 0
    @FocusState private var isPromptFocused: Bool

    private var isInputDisabled: Bool {
        guard let disabledReason else { return false }
        return !disabledReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var canSend: Bool {
        !isInputDisabled && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var matchedSlashCommands: [FerroSlashCommand] {
        FerroSlashCommand.matching(draft: draft, in: slashCommands)
    }

    private var editorMinHeight: CGFloat {
        if !isCompact {
            return 34
        }
        if isExpanded || hasDrawerContent {
            return 64
        }
        return 46
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: tokens.space(.sm)) {
            if !attachments.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(attachments, id: \.self) { name in
                            HStack(spacing: 5) {
                                Image(systemName: "paperclip")
                                    .font(tokens.iconFont(size: 10))
                                    .foregroundStyle(tokens.textMutedColor)
                                Text(name)
                                    .font(tokens.captionFont(size: 11))
                                    .foregroundStyle(tokens.textPrimaryColor)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                if let onRemoveAttachment {
                                    Button {
                                        onRemoveAttachment(name)
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(tokens.iconFont(size: 9, weight: .semibold))
                                            .foregroundStyle(tokens.textMutedColor)
                                    }
                                    .ferroButtonStyle(tokens)
                                    .accessibilityLabel("Remove attachment \(name)")
                                }
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(tokens.bgElevatedColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: tokens.badgeCornerRadius)
                                    .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: tokens.badgeCornerRadius))
                        }
                    }
                }
            }

            promptBox

            if isCompact {
                HStack(spacing: 6) {
                    leadingSlot()
                    pickerMenus
                    Spacer(minLength: 4)
                }
                HStack(spacing: 6) {
                    trailingSlot()
                    Spacer(minLength: 4)
                    primaryActionButton
                }
            } else {
                HStack(spacing: 6) {
                    leadingSlot()
                    pickerMenus
                    Spacer(minLength: 6)
                    trailingSlot()
                    primaryActionButton
                }
            }

            if let disabledReason, isInputDisabled {
                Text(disabledReason)
                    .font(tokens.captionFont(size: 11))
                    .foregroundStyle(tokens.textMutedColor)
                    .accessibilityLabel(disabledReason)
            }
        }
        .padding(10)
        .background(tokens.bgSurfaceColor)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(tokens.borderSubtleColor)
                .frame(height: 1)
        }
        .overlay(alignment: .top) {
            if !matchedSlashCommands.isEmpty {
                // A strip of no height along the composer's top edge. The list hangs from the
                // strip's bottom edge, so it grows upward over the conversation and leaves
                // the prompt box in view.
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 0)
                    .overlay(alignment: .bottomLeading) {
                        slashSuggestions
                            .frame(maxWidth: 480, alignment: .leading)
                            .padding(.horizontal, 10)
                            .padding(.bottom, 6)
                    }
                    .zIndex(20)
            }
        }
        .zIndex(matchedSlashCommands.isEmpty ? 0 : 20)
        .onChange(of: matchedSlashCommands.count) { _, _ in
            slashListHeight = 0
        }
    }

    /// The prompt box is as tall as its text: one line when it is empty and a line more for
    /// each line typed, up to `FerroPromptBoxMetrics.maxHeight`. After that the text scrolls
    /// inside the box. A text editor takes all the height it is offered, so a hidden copy of
    /// the draft sets the height and the editor fills it.
    private var promptBox: some View {
        // The space keeps the last line's height when the draft ends with a line break.
        promptText(draft + " ")
            .hidden()
            .accessibilityHidden(true)
            .frame(minHeight: editorMinHeight, maxHeight: FerroPromptBoxMetrics.maxHeight, alignment: .topLeading)
            .fixedSize(horizontal: false, vertical: true)
            .overlay(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    if draft.isEmpty {
                        promptText(placeholder)
                            .lineLimit(1)
                            .foregroundStyle(tokens.textMutedColor)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft)
                        .font(tokens.textFont(size: tokens.bodySize))
                        .foregroundStyle(tokens.textPrimaryColor)
                        .scrollContentBackground(.hidden)
                        .disabled(isInputDisabled)
                        .padding(.vertical, FerroPromptBoxMetrics.textInset)
                        .focused($isPromptFocused)
                        .accessibilityLabel("Prompt input")
                }
            }
            .padding(tokens.space(.xs))
            .background(tokens.bgCanvasColor)
            .overlay(
                RoundedRectangle(cornerRadius: tokens.inputCornerRadius)
                    // The clip below hides the outer half of the line.
                    .stroke(
                        isPromptFocused ? tokens.fieldFocusColor : tokens.borderStrongColor,
                        lineWidth: isPromptFocused ? 2 : 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: tokens.inputCornerRadius))
    }

    /// Text set the way the editor sets it, so the placeholder sits where typed text appears
    /// and the hidden copy of the draft is as tall as the editor's text.
    private func promptText(_ text: String) -> some View {
        Text(text)
            .font(tokens.textFont(size: tokens.bodySize))
            .padding(.horizontal, FerroPromptBoxMetrics.lineInset)
            .padding(.vertical, FerroPromptBoxMetrics.textInset)
            .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    /// The height of the list of slash commands: every command when there are few, and
    /// `FerroSlashListMetrics.maximumRows` whole rows when there are more, so no row is cut.
    /// Until the list has been measured, a row counts as its estimated height.
    private var slashListVisibleHeight: CGFloat {
        let count = CGFloat(matchedSlashCommands.count)
        let padding = 2 * FerroSlashListMetrics.padding
        let spacing = FerroSlashListMetrics.rowSpacing
        let rowHeight = slashListHeight > 0
            ? (slashListHeight - padding - (count - 1) * spacing) / max(count, 1)
            : FerroSlashListMetrics.estimatedRowHeight
        let rowsShown = min(count, FerroSlashListMetrics.maximumRows)
        return padding + rowsShown * rowHeight + (rowsShown - 1) * spacing
    }

    private var slashSuggestions: some View {
        ScrollView {
            slashCommandList
                .background(
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: FerroSlashListHeightKey.self,
                            value: proxy.size.height
                        )
                    }
                )
        }
        .frame(height: slashListVisibleHeight)
        .onPreferenceChange(FerroSlashListHeightKey.self) { height in
            if height > 0, abs(slashListHeight - height) > 0.5 {
                slashListHeight = height
            }
        }
        .background(tokens.overlayBgColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                .stroke(tokens.overlayBorderColor, lineWidth: tokens.outlineWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
        .shadow(color: tokens.overlayShadowColor, radius: 8, x: 0, y: -2)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Slash command suggestions")
    }

    private var slashCommandList: some View {
        VStack(alignment: .leading, spacing: FerroSlashListMetrics.rowSpacing) {
            ForEach(matchedSlashCommands) { cmd in
                Button {
                    if let onSelectSlashCommand {
                        onSelectSlashCommand(cmd)
                    } else {
                        draft = "\(cmd.command) "
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text(cmd.command)
                            .font(tokens.monoFont(size: 12, weight: .medium))
                            .foregroundStyle(tokens.overlayAccentTextColor)
                            .fixedSize()
                        Text(cmd.description)
                            .font(tokens.captionFont(size: 11))
                            .foregroundStyle(tokens.textSecondaryColor)
                            .lineLimit(1)
                        Spacer(minLength: 4)
                    }
                    .padding(.horizontal, tokens.space(.sm))
                    .padding(.vertical, 5)
                    .ferroQuietFill(tokens, rest: .clear)
                    .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
                    .contentShape(Rectangle())
                }
                .ferroButtonStyle(tokens)
                .accessibilityLabel("\(cmd.command): \(cmd.description)")
            }
        }
        .padding(FerroSlashListMetrics.padding)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var pickerMenus: some View {
        if !modelOptions.isEmpty {
            let active = modelOptions.first(where: \.isActive) ?? modelOptions[0]
            FerroActionMenu(
                title: active.label,
                systemImage: "cpu",
                accessibilityLabel: "Select model",
                tokens: tokens,
                isCompact: true,
                isDisabled: isInputDisabled
            ) {
                // Models of several providers are listed under a heading for each provider.
                ForEach(FerroComposerOptionSection.sections(of: modelOptions)) { section in
                    if section.title.isEmpty {
                        modelButtons(section.options)
                    } else {
                        Section(section.title) {
                            modelButtons(section.options)
                        }
                    }
                }
            }
        }

        if !effortOptions.isEmpty {
            let active = effortOptions.first(where: \.isActive) ?? effortOptions[0]
            FerroActionMenu(
                title: active.label,
                systemImage: "slider.horizontal.3",
                accessibilityLabel: "Select reasoning effort",
                tokens: tokens,
                isCompact: true,
                isDisabled: isInputDisabled
            ) {
                ForEach(effortOptions) { option in
                    Button {
                        onSelectEffort?(option)
                    } label: {
                        if option.isActive {
                            Label(optionLabel(option), systemImage: "checkmark")
                        } else {
                            Text(optionLabel(option))
                        }
                    }
                }
            }
        }

        if !modeOptions.isEmpty {
            let active = modeOptions.first(where: \.isActive) ?? modeOptions[0]
            FerroActionMenu(
                title: active.label,
                systemImage: "wand.and.stars",
                accessibilityLabel: "Select mode",
                tokens: tokens,
                isCompact: true,
                isDisabled: isInputDisabled
            ) {
                ForEach(modeOptions) { option in
                    Button {
                        onSelectMode?(option)
                    } label: {
                        if option.isActive {
                            Label(optionLabel(option), systemImage: "checkmark")
                        } else {
                            Text(optionLabel(option))
                        }
                    }
                }
            }
        }
    }

    private func modelButtons(_ options: [FerroComposerOption]) -> some View {
        ForEach(options) { option in
            Button {
                onSelectModel?(option)
            } label: {
                if option.isActive {
                    Label(optionLabel(option), systemImage: "checkmark")
                } else {
                    Text(optionLabel(option))
                }
            }
        }
    }

    private func optionLabel(_ option: FerroComposerOption) -> String {
        if option.detail.isEmpty {
            return option.label
        }
        return "\(option.label) — \(option.detail)"
    }

    @ViewBuilder
    private var primaryActionButton: some View {
        if isBusy {
            Button(action: onStop) {
                HStack(spacing: 5) {
                    Image(systemName: "stop.fill")
                        .font(tokens.iconFont(size: 10))
                    Text("Stop")
                        .font(tokens.labelFont(size: 12, weight: .semibold))
                }
                .foregroundStyle(tokens.textPrimaryColor)
                .padding(.horizontal, tokens.space(.md))
                .padding(.vertical, 5)
                .ferroQuietFill(tokens, rest: tokens.bgElevatedColor)
                .overlay(
                    RoundedRectangle(cornerRadius: tokens.buttonCornerRadius)
                        .stroke(tokens.borderStrongColor, lineWidth: tokens.outlineWidth)
                )
                .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
            }
            .ferroButtonStyle(tokens)
            .fixedSize()
        } else {
            Button(action: onSend) {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.up")
                        .font(tokens.iconFont(size: 10, weight: .bold))
                    Text("Send")
                        .font(tokens.labelFont(size: 12, weight: .semibold))
                }
                .foregroundStyle(canSend ? tokens.accentFgColor : tokens.textMutedColor)
                .padding(.horizontal, tokens.space(.md))
                .padding(.vertical, 5)
                .background(canSend ? tokens.accentColor : tokens.bgElevatedColor)
                .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
            }
            .ferroButtonStyle(tokens)
            .disabled(!canSend)
            .fixedSize()
        }
    }
}

public extension FerroPromptComposer
where LeadingControls == EmptyView, TrailingControls == EmptyView {
    init(
        draft: Binding<String>,
        placeholder: String = "Ask anything…",
        isBusy: Bool = false,
        isExpanded: Bool = false,
        hasDrawerContent: Bool = false,
        isCompact: Bool = false,
        slashCommands: [FerroSlashCommand] = [],
        attachments: [String] = [],
        modelOptions: [FerroComposerOption] = [],
        effortOptions: [FerroComposerOption] = [],
        modeOptions: [FerroComposerOption] = [],
        disabledReason: String? = nil,
        tokens: FerroThemeTokens,
        onSend: @escaping () -> Void,
        onStop: @escaping () -> Void,
        onSelectSlashCommand: ((FerroSlashCommand) -> Void)? = nil,
        onRemoveAttachment: ((String) -> Void)? = nil,
        onSelectModel: ((FerroComposerOption) -> Void)? = nil,
        onSelectEffort: ((FerroComposerOption) -> Void)? = nil,
        onSelectMode: ((FerroComposerOption) -> Void)? = nil
    ) {
        self.init(
            draft: draft,
            placeholder: placeholder,
            isBusy: isBusy,
            isExpanded: isExpanded,
            hasDrawerContent: hasDrawerContent,
            isCompact: isCompact,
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
            leadingSlot: { EmptyView() },
            trailingSlot: { EmptyView() }
        )
    }
}

/// The measures of the prompt box that its text, its placeholder and its editor share.
private enum FerroPromptBoxMetrics {
    /// The tallest the prompt box gets before its text scrolls inside it.
    static let maxHeight: CGFloat = 140
    /// The space above and below the text. It centres one line in the shortest prompt box.
    static let textInset: CGFloat = 9
    /// The space a text editor leaves before and after each line.
    static let lineInset: CGFloat = 5
}

/// The measures of the list of slash commands.
private enum FerroSlashListMetrics {
    /// The most commands the list shows before it scrolls.
    static let maximumRows: CGFloat = 6
    /// The space around the rows.
    static let padding: CGFloat = 4
    /// The space between two rows.
    static let rowSpacing: CGFloat = 2
    /// The height of a row before the list has been measured.
    static let estimatedRowHeight: CGFloat = 25
}

private struct FerroSlashListHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
