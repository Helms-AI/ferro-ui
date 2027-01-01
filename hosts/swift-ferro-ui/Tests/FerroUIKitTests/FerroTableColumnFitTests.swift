import Testing
@testable import FerroUIKit

@Suite("Table columns share a panel's width")
struct FerroTableColumnFitTests {
    private static let minimum = FerroTableColumnFit.minimumColumnWidth

    @Test("A table that fits keeps each column as wide as its text")
    func fittingTableKeepsNaturalWidths() {
        #expect(FerroTableColumnFit.widths(natural: [80, 120, 60], available: 400) == [80, 120, 60])
        #expect(FerroTableColumnFit.widths(natural: [80, 120, 60], available: 260) == [80, 120, 60])
    }

    @Test("A table that is too wide keeps its narrow columns, narrows its wide ones and fills the panel")
    func wideColumnsShareWhatIsLeft() {
        let widths = FerroTableColumnFit.widths(natural: [60, 888, 488], available: 386)
        #expect(widths == [60, 188, 138])
        #expect(widths.reduce(0, +) == 386)
    }

    @Test("Columns that wrap share the width in proportion to their text")
    func wrappingColumnsShareInProportion() {
        // Each column starts at the minimum. Of the 150 points left, the column with twice
        // the text gets twice as much.
        #expect(FerroTableColumnFit.widths(natural: [888, 488], available: 326) == [188, 138])
    }

    @Test("A column that needs little more than the minimum gets its full width before wider columns share the rest")
    func smallNeedIsMetFirst() {
        #expect(FerroTableColumnFit.widths(natural: [100, 800, 800], available: 400) == [100, 150, 150])
        // The order of the columns does not matter.
        #expect(FerroTableColumnFit.widths(natural: [800, 100, 800], available: 400) == [150, 100, 150])
    }

    @Test("A column that wraps is never narrower than the minimum, so a table of many columns is wider than the panel")
    func manyColumnsKeepTheMinimum() {
        let natural = Array(repeating: 300.0, count: 8)
        #expect(FerroTableColumnFit.widths(natural: natural, available: 320) == Array(repeating: Self.minimum, count: 8))
        #expect(FerroTableColumnFit.minimumWidths(natural: natural).reduce(0, +) == 8 * Self.minimum)
    }

    @Test("A column narrower than the minimum keeps its own width")
    func narrowColumnKeepsItsWidth() {
        #expect(FerroTableColumnFit.widths(natural: [30, 300, 300], available: 100) == [30, Self.minimum, Self.minimum])
        #expect(FerroTableColumnFit.minimumWidths(natural: [30, 300, 300]) == [30, Self.minimum, Self.minimum])
    }

    @Test("A table without columns has no widths")
    func tableWithoutColumns() {
        #expect(FerroTableColumnFit.widths(natural: [], available: 300).isEmpty)
        #expect(FerroTableColumnFit.minimumWidths(natural: []).isEmpty)
    }
}
