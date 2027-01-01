import Testing
@testable import FerroUIKit

@Suite("Composer options grouped under headings")
struct FerroComposerOptionSectionTests {
    private func option(_ id: String, group: String = "") -> FerroComposerOption {
        FerroComposerOption(id: id, label: id.uppercased(), group: group)
    }

    @Test("Options are listed under their group, in the order the groups first appear")
    func groupsKeepTheirFirstOrder() {
        let sections = FerroComposerOptionSection.sections(of: [
            option("a", group: "Claude Code"),
            option("b", group: "Claude Code"),
            option("c", group: "Codex"),
            option("d", group: "Claude Code"),
            option("e", group: "Ollama"),
        ])
        #expect(sections.map(\.title) == ["Claude Code", "Codex", "Ollama"])
        #expect(sections.map { $0.options.map(\.id) } == [["a", "b", "d"], ["c"], ["e"]])
    }

    @Test("Options of one group need no heading")
    func oneGroupHasNoHeading() {
        let sections = FerroComposerOptionSection.sections(of: [
            option("a", group: "Codex"),
            option("b", group: "Codex"),
        ])
        #expect(sections.map(\.title) == [""])
        #expect(sections.first?.options.map(\.id) == ["a", "b"])
    }

    @Test("Options without a group stay one list without a heading")
    func ungroupedOptionsStayOneList() {
        let sections = FerroComposerOptionSection.sections(of: [option("a"), option("b"), option("c")])
        #expect(sections.map(\.title) == [""])
        #expect(sections.first?.options.map(\.id) == ["a", "b", "c"])
    }

    @Test("Options without a group keep their own section beside grouped ones")
    func ungroupedBesideGrouped() {
        let sections = FerroComposerOptionSection.sections(of: [
            option("a"),
            option("b", group: "Codex"),
            option("c"),
        ])
        #expect(sections.map(\.title) == ["", "Codex"])
        #expect(sections.map { $0.options.map(\.id) } == [["a", "c"], ["b"]])
    }

    @Test("No options make no sections")
    func noOptions() {
        #expect(FerroComposerOptionSection.sections(of: []).isEmpty)
    }
}
