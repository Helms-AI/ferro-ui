import Foundation

/// The parts of code that a theme style can color.
public enum FerroCodeRole: String, CaseIterable, Equatable, Sendable {
    case keyword, string, comment, type, function, number
}

/// Splits code the way `code_tokens.ferro` does for the web.
public enum FerroCodeTokenizer {
    public struct Part: Equatable, Sendable {
        public let text: String
        /// `nil` for text that keeps the color of the block.
        public let role: FerroCodeRole?
    }

    private static let keywords = Set("""
    abstract actor and as async await break case catch class const continue def default defer del do elif else end \
    enum export extends extension false final finally fn for from func function global guard if impl implements import \
    in init interface internal is lambda let loop match mod module mut namespace new nil None not null or package pass \
    private protocol priv pub public raise return self static struct super switch then this throw throws trait true \
    True False try type typeof undefined union unless until use using val var void where while with yield SELECT FROM \
    WHERE INSERT INTO UPDATE DELETE JOIN ON GROUP BY ORDER CREATE TABLE
    """.split(separator: " ").map(String.init))

    /// The mark that starts a comment. A language without an entry keeps plain text.
    private static let commentMarks: [String: [Character]] = {
        var marks: [String: [Character]] = [:]
        for name in "sh bash zsh shell console python py ruby rb yaml yml toml make makefile dockerfile perl r".split(separator: " ") {
            marks[String(name)] = ["#"]
        }
        for name in "sql lua haskell hs".split(separator: " ") { marks[String(name)] = ["-", "-"] }
        for name in """
        ferro swift rust rs go c h cpp java kotlin kt js jsx ts tsx javascript typescript json jsonc css scss php cs \
        csharp dart scala zig
        """.split(separator: " ") { marks[String(name)] = ["/", "/"] }
        return marks
    }()

    public static func parts(of code: String, language: String) -> [Part] {
        guard let comment = commentMarks[language.lowercased()] else { return [Part(text: code, role: nil)] }
        let text = Array(code)
        var parts: [Part] = []
        var plain = 0
        var index = 0

        func isDigit(_ character: Character) -> Bool { ("0"..."9").contains(character) }
        func isWord(_ character: Character) -> Bool {
            isDigit(character) || ("a"..."z").contains(character) || ("A"..."Z").contains(character) || character == "_"
        }
        func lineEnd(from start: Int) -> Int { text[start...].firstIndex(where: \.isNewline) ?? text.count }

        while index < text.count {
            let character = text[index]
            var end = index
            var role: FerroCodeRole?
            if text[index...].starts(with: comment), index == 0 || text[index - 1].isWhitespace {
                end = lineEnd(from: index)
                role = .comment
            } else if character == "\"" || character == "'" || character == "`" {
                let limit = lineEnd(from: index)
                var next = index + 1
                while next < limit, text[next] != character { next += text[next] == "\\" ? 2 : 1 }
                // A lone quote is an apostrophe or a lifetime, not a string.
                if next < limit { (end, role) = (next + 1, .string) }
            } else if isWord(character) {
                end = index + 1
                while end < text.count, isWord(text[end])
                    || (isDigit(character) && text[end] == "." && end + 1 < text.count && isDigit(text[end + 1])) { end += 1 }
                if isDigit(character) {
                    role = .number
                } else if keywords.contains(String(text[index..<end])) {
                    role = .keyword
                } else if end < text.count, text[end] == "(" {
                    role = .function
                } else if ("A"..."Z").contains(character) {
                    role = .type
                }
            }
            guard let role else {
                index = max(end, index + 1)
                continue
            }
            if index > plain { parts.append(Part(text: String(text[plain..<index]), role: nil)) }
            parts.append(Part(text: String(text[index..<end]), role: role))
            index = end
            plain = end
        }
        if plain < text.count { parts.append(Part(text: String(text[plain...]), role: nil)) }
        return parts
    }
}
