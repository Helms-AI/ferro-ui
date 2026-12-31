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
        VStack(alignment: .leading, spacing: 8) {
            if !attachments.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(attachments, id: \.self) { name in
                            HStack(spacing: 5) {
                                Image(systemName: "paperclip")
                                    .font(.system(size: 10))
                                    .foregroundStyle(tokens.textMutedColor)
                                Text(name)
                                    .font(.system(size: 11))
                                    .foregroundStyle(tokens.textPrimaryColor)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                if let onRemoveAttachment {
                                    Button {
                                        onRemoveAttachment(name)
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 9, weight: .semibold))
                                            .foregroundStyle(tokens.textMutedColor)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Remove attachment \(name)")
                                }
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(tokens.bgElevatedColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: tokens.cornerRadius)
                                    .stroke(tokens.borderSubtleColor, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
                        }
                    }
                }
            }

            ZStack(alignment: .topLeading) {
                if draft.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 13))
                        .foregroundStyle(tokens.textMutedColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 6)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $draft)
                    .font(.system(size: 13))
                    .foregroundStyle(tokens.textPrimaryColor)
                    .scrollContentBackground(.hidden)
                    .disabled(isInputDisabled)
                    .frame(minHeight: editorMinHeight, maxHeight: 140)
                    .accessibilityLabel("Prompt input")
            }
            .padding(4)
            .background(tokens.bgCanvasColor)
            .overlay(
                RoundedRectangle(cornerRadius: tokens.cornerRadius)
                    .stroke(tokens.borderStrongColor, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))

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
                    .font(.system(size: 11))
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
        .overlay(alignment: .topLeading) {
            if !matchedSlashCommands.isEmpty {
                slashSuggestions
                    .frame(maxWidth: 480, alignment: .leading)
                    .padding(.horizontal, 10)
                    .alignmentGuide(.top) { dimensions in
                        dimensions[.bottom] + 6
                    }
                    .zIndex(20)
            }
        }
        .zIndex(matchedSlashCommands.isEmpty ? 0 : 20)
        .onChange(of: matchedSlashCommands.count) { _, _ in
            slashListHeight = 0
        }
    }

    private var slashSuggestions: some View {
        let maxPopoverHeight: CGFloat = 160
        let estimatedHeight = min(CGFloat(matchedSlashCommands.count) * 28 + 10, maxPopoverHeight)
        let resolvedHeight = min(slashListHeight > 0 ? slashListHeight : estimatedHeight, maxPopoverHeight)

        return ScrollView {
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
        .frame(height: resolvedHeight)
        .onPreferenceChange(FerroSlashListHeightKey.self) { height in
            if height > 0, abs(slashListHeight - height) > 0.5 {
                slashListHeight = height
            }
        }
        .background(tokens.bgElevatedColor)
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cornerRadius)
                .stroke(tokens.borderStrongColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
        .shadow(color: Color.black.opacity(tokens.isDark ? 0.36 : 0.14), radius: 8, x: 0, y: -2)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Slash command suggestions")
    }

    private var slashCommandList: some View {
        VStack(alignment: .leading, spacing: 2) {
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
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundStyle(tokens.accentColor)
                            .fixedSize()
                        Text(cmd.description)
                            .font(.system(size: 11))
                            .foregroundStyle(tokens.textSecondaryColor)
                            .lineLimit(1)
                        Spacer(minLength: 4)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(cmd.command): \(cmd.description)")
            }
        }
        .padding(4)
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
                ForEach(modelOptions) { option in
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
                        .font(.system(size: 10))
                    Text("Stop")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(tokens.textPrimaryColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(tokens.bgElevatedColor)
                .overlay(
                    RoundedRectangle(cornerRadius: tokens.cornerRadius)
                        .stroke(tokens.borderStrongColor, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
            }
            .buttonStyle(.plain)
            .fixedSize()
        } else {
            Button(action: onSend) {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 10, weight: .bold))
                    Text("Send")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(canSend ? tokens.accentFgColor : tokens.textMutedColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(canSend ? tokens.accentColor : tokens.bgElevatedColor)
                .clipShape(RoundedRectangle(cornerRadius: tokens.cornerRadius))
            }
            .buttonStyle(.plain)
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

private struct FerroSlashListHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
