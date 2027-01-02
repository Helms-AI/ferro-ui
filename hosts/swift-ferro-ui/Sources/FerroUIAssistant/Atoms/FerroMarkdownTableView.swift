import FerroUIKit
import SwiftUI

/// A table in a reply. It is as wide as its text when that fits the panel. When it does not,
/// its wide columns narrow and their text wraps. Only a table with more columns than the
/// panel has room for scrolls sideways, and then it shows that it does.
struct FerroMarkdownTableView: View {
    let table: FerroMarkdownTable
    let tokens: FerroThemeTokens
    /// Turns a cell's inline Markdown into styled text of the given weight.
    let cellText: ([FerroMarkdownInline], Font.Weight) -> AttributedString

    /// The room under a table that scrolls sideways, where its scroll bar shows.
    private static let scrollBarLane: CGFloat = 10

    private var columnCount: Int {
        max(table.headers.count, table.rows.map(\.count).max() ?? 0)
    }

    var body: some View {
        // The grid asks for the narrowest width it can take, so it is chosen whenever its
        // text can wrap into the panel.
        ViewThatFits(in: .horizontal) {
            grid
            ScrollView(.horizontal, showsIndicators: true) {
                grid
                    .padding(.bottom, Self.scrollBarLane)
            }
        }
    }

    private var grid: some View {
        FerroTableColumnLayout(columnCount: columnCount) {
            ForEach(0..<columnCount, id: \.self) { column in
                cell(Self.inlines(in: table.headers, at: column), column: column, isHeader: true)
            }
            ForEach(Array(table.rows.enumerated()), id: \.offset) { _, row in
                ForEach(0..<columnCount, id: \.self) { column in
                    cell(Self.inlines(in: row, at: column), column: column, isHeader: false)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: tokens.cardCornerRadius)
                .stroke(tokens.borderSubtleColor, lineWidth: tokens.outlineWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardCornerRadius))
    }

    /// A row may have fewer cells than the table has columns. The missing cells are empty.
    private static func inlines(in row: [[FerroMarkdownInline]], at column: Int) -> [FerroMarkdownInline] {
        column < row.count ? row[column] : []
    }

    private func cell(_ inlines: [FerroMarkdownInline], column: Int, isHeader: Bool) -> some View {
        Text(cellText(inlines, isHeader ? .semibold : .regular))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(isHeader ? tokens.bgElevatedColor : tokens.bgSurfaceColor)
            .overlay(alignment: .trailing) {
                if column < columnCount - 1 {
                    Rectangle().fill(tokens.borderSubtleColor).frame(width: 1)
                }
            }
            .overlay(alignment: .top) {
                if !isHeader {
                    Rectangle().fill(tokens.borderRowColor).frame(height: 1)
                }
            }
    }
}

/// Places a table's cells, given row by row, in columns whose widths `FerroTableColumnFit`
/// shares out. Each row is as tall as its tallest cell.
///
/// Asked how wide it would like to be, the layout answers with the narrowest it can be. A
/// container that takes the first view that fits therefore takes the table whenever its text
/// can wrap into the width on offer.
struct FerroTableColumnLayout: Layout {
    let columnCount: Int

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let widths = columnWidths(for: proposal.width, subviews: subviews)
        let heights = rowHeights(for: widths, subviews: subviews)
        return CGSize(width: widths.reduce(0, +), height: heights.reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let widths = columnWidths(for: bounds.width, subviews: subviews)
        let heights = rowHeights(for: widths, subviews: subviews)
        var y = bounds.minY
        for (row, height) in heights.enumerated() {
            var x = bounds.minX
            for (column, width) in widths.enumerated() {
                let index = row * columnCount + column
                guard index < subviews.count else { break }
                subviews[index].place(
                    at: CGPoint(x: x, y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(width: width, height: height)
                )
                x += width
            }
            y += height
        }
    }

    /// The width each column needs to show its widest cell on one line, in whole points, so
    /// that a table that fits is not narrowed by a fraction of a point and made to wrap.
    private func naturalWidths(_ subviews: Subviews) -> [Double] {
        var widths = Array(repeating: 0.0, count: columnCount)
        for (index, subview) in subviews.enumerated() {
            let column = index % columnCount
            widths[column] = max(widths[column], Double(subview.sizeThatFits(.unspecified).width.rounded(.up)))
        }
        return widths
    }

    private func columnWidths(for width: CGFloat?, subviews: Subviews) -> [CGFloat] {
        guard columnCount > 0 else { return [] }
        let natural = naturalWidths(subviews)
        guard let width else {
            return FerroTableColumnFit.minimumWidths(natural: natural).map { CGFloat($0) }
        }
        return FerroTableColumnFit.widths(natural: natural, available: Double(width)).map { CGFloat($0) }
    }

    private func rowHeights(for widths: [CGFloat], subviews: Subviews) -> [CGFloat] {
        guard columnCount > 0 else { return [] }
        let rowCount = (subviews.count + columnCount - 1) / columnCount
        var heights = Array(repeating: CGFloat.zero, count: rowCount)
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(ProposedViewSize(width: widths[index % columnCount], height: nil))
            heights[index / columnCount] = max(heights[index / columnCount], size.height)
        }
        return heights
    }
}
