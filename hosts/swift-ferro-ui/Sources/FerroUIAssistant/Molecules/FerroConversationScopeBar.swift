import FerroUIKit
import SwiftUI

/// Dock header bar combining scope/thread controls, filter controls, execution access badge,
/// dock edge selector, pin toggle, and collapse trigger.
public struct FerroConversationScopeBar<
    ScopeContent: View,
    FilterContent: View,
    TrailingContent: View
>: View {
    public let title: String
    public let accessLevel: FerroExecutionAccessLevel
    public let dockEdge: FerroDockEdge
    public let isPinned: Bool
    public let isCompact: Bool
    public let tokens: FerroThemeTokens
    public let onSelectDockEdge: (FerroDockEdge) -> Void
    public let onTogglePin: () -> Void
    public let onCollapse: () -> Void
    public let onAccessSettings: (() -> Void)?
    @ViewBuilder public let scopeSlot: () -> ScopeContent
    @ViewBuilder public let filterSlot: () -> FilterContent
    @ViewBuilder public let trailingSlot: () -> TrailingContent

    public init(
        title: String = "Assistant",
        accessLevel: FerroExecutionAccessLevel,
        dockEdge: FerroDockEdge,
        isPinned: Bool,
        isCompact: Bool = false,
        tokens: FerroThemeTokens,
        onSelectDockEdge: @escaping (FerroDockEdge) -> Void,
        onTogglePin: @escaping () -> Void,
        onCollapse: @escaping () -> Void,
        onAccessSettings: (() -> Void)? = nil,
        @ViewBuilder scopeSlot: @escaping () -> ScopeContent,
        @ViewBuilder filterSlot: @escaping () -> FilterContent,
        @ViewBuilder trailingSlot: @escaping () -> TrailingContent
    ) {
        self.title = title
        self.accessLevel = accessLevel
        self.dockEdge = dockEdge
        self.isPinned = isPinned
        self.isCompact = isCompact
        self.tokens = tokens
        self.onSelectDockEdge = onSelectDockEdge
        self.onTogglePin = onTogglePin
        self.onCollapse = onCollapse
        self.onAccessSettings = onAccessSettings
        self.scopeSlot = scopeSlot
        self.filterSlot = filterSlot
        self.trailingSlot = trailingSlot
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if isCompact {
                HStack(spacing: 6) {
                    Text(title)
                        .font(tokens.titleFont(size: 12))
                        .headingTracking(tokens, size: 12)
                        .foregroundStyle(tokens.textPrimaryColor)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    FerroExecutionAccessBadge(
                        level: accessLevel,
                        tokens: tokens,
                        action: onAccessSettings
                    )
                    dockControls
                }
                HStack(spacing: 6) {
                    scopeSlot()
                    Spacer(minLength: 4)
                    filterSlot()
                    trailingSlot()
                }
            } else {
                HStack(spacing: tokens.space(.sm)) {
                    Text(title)
                        .font(tokens.titleFont(size: 12))
                        .headingTracking(tokens, size: 12)
                        .foregroundStyle(tokens.textPrimaryColor)
                        .fixedSize()
                    scopeSlot()
                    filterSlot()
                    Spacer(minLength: 6)
                    trailingSlot()
                    FerroExecutionAccessBadge(
                        level: accessLevel,
                        tokens: tokens,
                        action: onAccessSettings
                    )
                    dockControls
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(tokens.bgSurfaceColor)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(tokens.borderSubtleColor)
                .frame(height: 1)
        }
    }

    private var dockControls: some View {
        HStack(spacing: tokens.space(.xs)) {
            FerroActionMenu(
                title: isCompact ? "" : dockEdge.label,
                systemImage: dockSymbol(dockEdge),
                accessibilityLabel: "Dock position",
                tokens: tokens,
                isCompact: true
            ) {
                ForEach(FerroDockEdge.allCases) { edge in
                    Button {
                        onSelectDockEdge(edge)
                    } label: {
                        if edge == dockEdge {
                            Label(edge.label, systemImage: "checkmark")
                        } else {
                            Text(edge.label)
                        }
                    }
                }
            }

            Button(action: onTogglePin) {
                Image(systemName: isPinned ? "pin.fill" : "pin")
                    .font(tokens.iconFont(size: 11, weight: .medium))
                    .foregroundStyle(isPinned ? tokens.selectedFgColor : tokens.textSecondaryColor)
                    .frame(width: 22, height: 22)
                    .ferroQuietFill(tokens, rest: isPinned ? tokens.selectedBgColor : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: tokens.buttonCornerRadius))
            }
            .ferroButtonStyle(tokens)
            .help(isPinned ? "Unpin assistant" : "Pin assistant")
            .accessibilityLabel(isPinned ? "Unpin assistant" : "Pin assistant")

            Button(action: onCollapse) {
                Image(systemName: "chevron.down")
                    .font(tokens.iconFont(size: 11, weight: .medium))
                    .foregroundStyle(tokens.textSecondaryColor)
                    .frame(width: 22, height: 22)
                    .rotationEffect(collapseRotation)
            }
            .ferroButtonStyle(tokens)
            .help("Collapse assistant")
            .accessibilityLabel("Collapse assistant")
        }
        .fixedSize()
    }

    private var collapseRotation: Angle {
        switch dockEdge {
        case .bottom: .degrees(0)
        case .left: .degrees(90)
        case .right: .degrees(-90)
        }
    }

    private func dockSymbol(_ edge: FerroDockEdge) -> String {
        switch edge {
        case .bottom: "dock.bottom.rectangle"
        case .left: "sidebar.left"
        case .right: "sidebar.right"
        }
    }
}

public extension FerroConversationScopeBar where TrailingContent == EmptyView {
    init(
        title: String = "Assistant",
        accessLevel: FerroExecutionAccessLevel,
        dockEdge: FerroDockEdge,
        isPinned: Bool,
        isCompact: Bool = false,
        tokens: FerroThemeTokens,
        onSelectDockEdge: @escaping (FerroDockEdge) -> Void,
        onTogglePin: @escaping () -> Void,
        onCollapse: @escaping () -> Void,
        onAccessSettings: (() -> Void)? = nil,
        @ViewBuilder scopeSlot: @escaping () -> ScopeContent,
        @ViewBuilder filterSlot: @escaping () -> FilterContent
    ) {
        self.init(
            title: title,
            accessLevel: accessLevel,
            dockEdge: dockEdge,
            isPinned: isPinned,
            isCompact: isCompact,
            tokens: tokens,
            onSelectDockEdge: onSelectDockEdge,
            onTogglePin: onTogglePin,
            onCollapse: onCollapse,
            onAccessSettings: onAccessSettings,
            scopeSlot: scopeSlot,
            filterSlot: filterSlot,
            trailingSlot: { EmptyView() }
        )
    }
}

public extension FerroConversationScopeBar
where ScopeContent == EmptyView, FilterContent == EmptyView, TrailingContent == EmptyView {
    init(
        title: String = "Assistant",
        accessLevel: FerroExecutionAccessLevel,
        dockEdge: FerroDockEdge,
        isPinned: Bool,
        isCompact: Bool = false,
        tokens: FerroThemeTokens,
        onSelectDockEdge: @escaping (FerroDockEdge) -> Void,
        onTogglePin: @escaping () -> Void,
        onCollapse: @escaping () -> Void,
        onAccessSettings: (() -> Void)? = nil
    ) {
        self.init(
            title: title,
            accessLevel: accessLevel,
            dockEdge: dockEdge,
            isPinned: isPinned,
            isCompact: isCompact,
            tokens: tokens,
            onSelectDockEdge: onSelectDockEdge,
            onTogglePin: onTogglePin,
            onCollapse: onCollapse,
            onAccessSettings: onAccessSettings,
            scopeSlot: { EmptyView() },
            filterSlot: { EmptyView() },
            trailingSlot: { EmptyView() }
        )
    }
}
