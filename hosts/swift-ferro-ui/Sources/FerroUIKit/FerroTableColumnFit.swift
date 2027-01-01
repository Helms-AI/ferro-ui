/// Shares a panel's width among the columns of a table.
///
/// A table that fits keeps each column as wide as its widest cell. A table that is too wide
/// keeps its narrow columns and narrows its wide ones, whose text then wraps. A column that
/// wraps is never narrower than `minimumColumnWidth`, so a table of many columns can still
/// be wider than the panel: the view that shows it scrolls sideways.
package enum FerroTableColumnFit {
    /// The narrowest a column whose text wraps may be: room for a word or two.
    package static let minimumColumnWidth: Double = 88

    /// The narrowest each column may be: its own width, or the minimum if that is less.
    ///
    /// - Parameter natural: The width each column needs to show its widest cell on one line.
    package static func minimumWidths(natural: [Double]) -> [Double] {
        natural.map { min($0, minimumColumnWidth) }
    }

    /// The width of each column when the table has `available` points of width.
    ///
    /// - Parameters:
    ///   - natural: The width each column needs to show its widest cell on one line.
    ///   - available: The width on offer. The widths add up to more than this only when every
    ///     column is already as narrow as it may be.
    package static func widths(natural: [Double], available: Double) -> [Double] {
        guard natural.reduce(0, +) > available else { return natural }

        var widths = minimumWidths(natural: natural)
        var remaining = available - widths.reduce(0, +)
        guard remaining > 0 else { return widths }

        // The columns that want more than their minimum, the smallest need first.
        var wanting = natural.indices
            .filter { natural[$0] > widths[$0] }
            .sorted { natural[$0] < natural[$1] }

        // A column that needs no more than an equal share gets all it needs, so a short
        // label stays on one line.
        while let column = wanting.first {
            let need = natural[column] - widths[column]
            guard need <= remaining / Double(wanting.count) else { break }
            widths[column] = natural[column]
            remaining -= need
            wanting.removeFirst()
        }

        // The columns left all wrap. They share the rest in proportion to their text, which
        // keeps the rows short.
        let needs = wanting.map { natural[$0] - widths[$0] }
        let totalNeed = needs.reduce(0, +)
        for (column, need) in zip(wanting, needs) {
            widths[column] += remaining * need / totalNeed
        }
        return widths
    }
}
