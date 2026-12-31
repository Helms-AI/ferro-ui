import AppKit
import FerroUIKit
import SwiftUI

/// Orientation of a `FerroSplitter` sash.
/// - `.vertical`: vertical divider bar between left/right panes (drags horizontally).
/// - `.horizontal`: horizontal divider bar between top/bottom panes (drags vertically).
public enum FerroSplitterOrientation: String, Sendable, Equatable {
    case horizontal
    case vertical
}

/// Interactive resize sash driven by `FerroThemeTokens` with cursor, reset, and accessibility support.
public struct FerroSplitter: View {
    public let orientation: FerroSplitterOrientation
    public let inverted: Bool
    @Binding public var value: Double
    public let range: ClosedRange<Double>
    public let defaultValue: Double
    public let tokens: FerroThemeTokens
    public let accessibilityLabelText: String
    public let onCommit: ((Double) -> Void)?

    @State private var dragStartValue: Double?
    @State private var isHovering = false
    @State private var cursorPushed = false

    public init(
        orientation: FerroSplitterOrientation,
        inverted: Bool = false,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        defaultValue: Double,
        tokens: FerroThemeTokens,
        accessibilityLabel: String = "Resize pane",
        onCommit: ((Double) -> Void)? = nil
    ) {
        self.orientation = orientation
        self.inverted = inverted
        self._value = value
        self.range = range
        self.defaultValue = defaultValue
        self.tokens = tokens
        self.accessibilityLabelText = accessibilityLabel
        self.onCommit = onCommit
    }

    private var resizeCursor: NSCursor {
        orientation == .vertical ? .resizeLeftRight : .resizeUpDown
    }

    private var isActive: Bool {
        dragStartValue != nil || isHovering
    }

    private var lineColor: Color {
        if dragStartValue != nil {
            return tokens.accentColor
        }
        if isHovering {
            return tokens.borderStrongColor
        }
        return tokens.borderSubtleColor
    }

    public var body: some View {
        ZStack {
            Color.clear
            Rectangle()
                .fill(lineColor)
                .frame(
                    width: orientation == .vertical ? (isActive ? 2 : 1) : nil,
                    height: orientation == .horizontal ? (isActive ? 2 : 1) : nil
                )
        }
        .frame(
            width: orientation == .vertical ? 8 : nil,
            height: orientation == .horizontal ? 8 : nil
        )
        .contentShape(Rectangle())
        .onHover { hovering in
            isHovering = hovering
            updateCursor(shouldPush: hovering || dragStartValue != nil)
        }
        .gesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { gesture in
                    let start = dragStartValue ?? value
                    if dragStartValue == nil {
                        dragStartValue = start
                        updateCursor(shouldPush: true)
                    }
                    let delta = orientation == .vertical
                        ? Double(gesture.translation.width)
                        : Double(gesture.translation.height)
                    value = FerroSplitterMath.applyDragDelta(
                        startValue: start,
                        delta: delta,
                        inverted: inverted,
                        range: range
                    )
                }
                .onEnded { _ in
                    dragStartValue = nil
                    updateCursor(shouldPush: isHovering)
                    onCommit?(value)
                }
        )
        .onTapGesture(count: 2) {
            let reset = FerroSplitterMath.clamp(defaultValue, to: range)
            value = reset
            onCommit?(reset)
        }
        .onDisappear {
            updateCursor(shouldPush: false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabelText)
        .accessibilityValue("\(Int(value.rounded())) points")
        .accessibilityAdjustableAction { direction in
            let step = 16.0
            switch direction {
            case .increment:
                value = FerroSplitterMath.clamp(value + step, to: range)
                onCommit?(value)
            case .decrement:
                value = FerroSplitterMath.clamp(value - step, to: range)
                onCommit?(value)
            @unknown default:
                break
            }
        }
    }

    private func updateCursor(shouldPush: Bool) {
        if shouldPush && !cursorPushed {
            resizeCursor.push()
            cursorPushed = true
        } else if !shouldPush && cursorPushed {
            NSCursor.pop()
            cursorPushed = false
        }
    }
}
