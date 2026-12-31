import Foundation

/// Inline node emitted by `FerroMarkdownParser`.
public enum FerroMarkdownInline: Equatable, Sendable {
    case text(String)
    case bold(String)
    case italic(String)
    case strikethrough(String)
    case code(String)
    case link(label: String, url: String)
}

/// Task list entry preserving clean completion state without strikethrough.
public struct FerroMarkdownTaskItem: Equatable, Sendable {
    public let isDone: Bool
    public let inlines: [FerroMarkdownInline]

    public init(isDone: Bool, inlines: [FerroMarkdownInline]) {
        self.isDone = isDone
        self.inlines = inlines
    }
}

/// Parsed pipe table block.
public struct FerroMarkdownTable: Equatable, Sendable {
    public let headers: [[FerroMarkdownInline]]
    public let rows: [[[FerroMarkdownInline]]]

    public init(headers: [[FerroMarkdownInline]], rows: [[[FerroMarkdownInline]]]) {
        self.headers = headers
        self.rows = rows
    }
}

/// Block node emitted by `FerroMarkdownParser`.
public enum FerroMarkdownBlock: Equatable, Sendable {
    case heading(level: Int, inlines: [FerroMarkdownInline])
    case paragraph(inlines: [FerroMarkdownInline])
    case codeBlock(language: String, code: String, isClosed: Bool)
    case unorderedList(items: [[FerroMarkdownInline]])
    case orderedList(items: [[FerroMarkdownInline]])
    case taskList(items: [FerroMarkdownTaskItem])
    case blockquote(lines: [[FerroMarkdownInline]])
    case table(FerroMarkdownTable)
    case horizontalRule
}

/// Streaming-safe Markdown block and inline parser matching `src/ui/core/markdown.ferro`.
public enum FerroMarkdownParser: Sendable {
    /// Rejects control characters and unsafe URL schemes while permitting web, mail, and relative paths.
    public static func isSafeURL(_ url: String) -> Bool {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        for scalar in trimmed.unicodeScalars {
            if scalar.value < 32 { return false }
        }
        let lower = trimmed.lowercased()
        if lower.hasPrefix("javascript:") || lower.hasPrefix("data:") || lower.hasPrefix("vbscript:") {
            return false
        }
        if lower.hasPrefix("https://") || lower.hasPrefix("http://") || lower.hasPrefix("mailto:") {
            return true
        }
        return lower.hasPrefix("/") || lower.hasPrefix("#")
    }

    /// Parses inline formatting (`code`, `[label](url)`, `~~strike~~`, `**bold**`, `*italic*`).
    public static func parseInlines(_ line: String) -> [FerroMarkdownInline] {
        var result: [FerroMarkdownInline] = []
        var buffer = ""
        let chars = Array(line)
        var i = 0

        func flushBuffer() {
            if !buffer.isEmpty {
                result.append(.text(buffer))
                buffer.removeAll(keepingCapacity: true)
            }
        }

        while i < chars.count {
            let ch = chars[i]

            if ch == "`" {
                var j = i + 1
                while j < chars.count && chars[j] != "`" { j += 1 }
                if j < chars.count {
                    flushBuffer()
                    result.append(.code(String(chars[(i + 1)..<j])))
                    i = j + 1
                    continue
                }
            }

            if ch == "[" {
                var rb = i + 1
                while rb < chars.count && chars[rb] != "]" { rb += 1 }
                if rb + 2 < chars.count && chars[rb] == "]" && chars[rb + 1] == "(" {
                    var rp = rb + 2
                    while rp < chars.count && chars[rp] != ")" { rp += 1 }
                    if rp < chars.count {
                        let label = String(chars[(i + 1)..<rb])
                        let url = String(chars[(rb + 2)..<rp]).trimmingCharacters(in: .whitespacesAndNewlines)
                        flushBuffer()
                        if isSafeURL(url) {
                            result.append(.link(label: label, url: url))
                        } else {
                            result.append(.text(label))
                        }
                        i = rp + 1
                        continue
                    }
                }
            }

            if ch == "~", i + 1 < chars.count, chars[i + 1] == "~" {
                var j = i + 2
                while j + 1 < chars.count && !(chars[j] == "~" && chars[j + 1] == "~") { j += 1 }
                if j + 1 < chars.count && j > i + 2 {
                    flushBuffer()
                    result.append(.strikethrough(String(chars[(i + 2)..<j])))
                    i = j + 2
                    continue
                }
            }

            if ch == "*", i + 1 < chars.count, chars[i + 1] == "*" {
                var j = i + 2
                while j + 1 < chars.count && !(chars[j] == "*" && chars[j + 1] == "*") { j += 1 }
                if j + 1 < chars.count && j > i + 2 {
                    flushBuffer()
                    result.append(.bold(String(chars[(i + 2)..<j])))
                    i = j + 2
                    continue
                }
            }

            if ch == "*", !(i + 1 < chars.count && chars[i + 1] == "*") {
                var j = i + 1
                while j < chars.count && chars[j] != "*" { j += 1 }
                if j < chars.count && j > i + 1 {
                    flushBuffer()
                    result.append(.italic(String(chars[(i + 1)..<j])))
                    i = j + 1
                    continue
                }
            }

            buffer.append(ch)
            i += 1
        }

        flushBuffer()
        return result
    }

    /// Parses block-level Markdown structures safely even while streaming unclosed fences.
    public static func parseBlocks(_ markdown: String, streaming: Bool = false) -> [FerroMarkdownBlock] {
        _ = streaming
        let rawLines = markdown.split(separator: "\n", omittingEmptySubsequences: false).map { line -> String in
            if line.hasSuffix("\r") {
                return String(line.dropLast())
            }
            return String(line)
        }

        var blocks: [FerroMarkdownBlock] = []
        var i = 0

        var inCode = false
        var codeLang = ""
        var codeLines: [String] = []

        var paragraphLines: [String] = []
        var ulItems: [[FerroMarkdownInline]] = []
        var olItems: [[FerroMarkdownInline]] = []
        var taskItems: [FerroMarkdownTaskItem] = []
        var quoteLines: [[FerroMarkdownInline]] = []

        func flushOpenTextBlocks() {
            if !paragraphLines.isEmpty {
                let joined = paragraphLines.joined(separator: "\n")
                blocks.append(.paragraph(inlines: parseInlines(joined)))
                paragraphLines.removeAll(keepingCapacity: true)
            }
            if !ulItems.isEmpty {
                blocks.append(.unorderedList(items: ulItems))
                ulItems.removeAll(keepingCapacity: true)
            }
            if !olItems.isEmpty {
                blocks.append(.orderedList(items: olItems))
                olItems.removeAll(keepingCapacity: true)
            }
            if !taskItems.isEmpty {
                blocks.append(.taskList(items: taskItems))
                taskItems.removeAll(keepingCapacity: true)
            }
            if !quoteLines.isEmpty {
                blocks.append(.blockquote(lines: quoteLines))
                quoteLines.removeAll(keepingCapacity: true)
            }
        }

        while i < rawLines.count {
            let line = rawLines[i]

            if line.hasPrefix("```") {
                flushOpenTextBlocks()
                if !inCode {
                    let lang = line.dropFirst(3).trimmingCharacters(in: .whitespaces)
                    codeLang = lang.isEmpty ? "text" : lang
                    codeLines.removeAll(keepingCapacity: true)
                    inCode = true
                } else {
                    blocks.append(.codeBlock(language: codeLang, code: codeLines.joined(separator: "\n"), isClosed: true))
                    inCode = false
                    codeLang = ""
                    codeLines.removeAll(keepingCapacity: true)
                }
                i += 1
                continue
            }

            if inCode {
                codeLines.append(line)
                i += 1
                continue
            }

            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty {
                flushOpenTextBlocks()
                i += 1
                continue
            }

            if line.contains("|"), i + 1 < rawLines.count, isTableDelimiterLine(rawLines[i + 1]) {
                flushOpenTextBlocks()
                let headers = splitTableCells(line).map(parseInlines)
                var rows: [[[FerroMarkdownInline]]] = []
                i += 2
                while i < rawLines.count {
                    let rowLine = rawLines[i]
                    if rowLine.trimmingCharacters(in: .whitespaces).isEmpty || !rowLine.contains("|") {
                        break
                    }
                    rows.append(splitTableCells(rowLine).map(parseInlines))
                    i += 1
                }
                blocks.append(.table(FerroMarkdownTable(headers: headers, rows: rows)))
                continue
            }

            if isHorizontalRule(trimmed) {
                flushOpenTextBlocks()
                blocks.append(.horizontalRule)
                i += 1
                continue
            }

            if let (level, text) = parseHeading(line) {
                flushOpenTextBlocks()
                blocks.append(.heading(level: level, inlines: parseInlines(text)))
                i += 1
                continue
            }

            if line.hasPrefix(">") {
                if !paragraphLines.isEmpty || !ulItems.isEmpty || !olItems.isEmpty || !taskItems.isEmpty {
                    flushOpenTextBlocks()
                }
                let content: String
                if line.hasPrefix("> ") {
                    content = String(line.dropFirst(2))
                } else {
                    content = String(line.dropFirst(1))
                }
                quoteLines.append(parseInlines(content))
                i += 1
                continue
            }

            if let (isDone, text) = parseTaskItem(line) {
                if !paragraphLines.isEmpty || !ulItems.isEmpty || !olItems.isEmpty || !quoteLines.isEmpty {
                    flushOpenTextBlocks()
                }
                taskItems.append(FerroMarkdownTaskItem(isDone: isDone, inlines: parseInlines(text)))
                i += 1
                continue
            }

            if line.hasPrefix("- ") || line.hasPrefix("* ") {
                if !paragraphLines.isEmpty || !olItems.isEmpty || !taskItems.isEmpty || !quoteLines.isEmpty {
                    flushOpenTextBlocks()
                }
                ulItems.append(parseInlines(String(line.dropFirst(2))))
                i += 1
                continue
            }

            if let text = parseOrderedItem(line) {
                if !paragraphLines.isEmpty || !ulItems.isEmpty || !taskItems.isEmpty || !quoteLines.isEmpty {
                    flushOpenTextBlocks()
                }
                olItems.append(parseInlines(text))
                i += 1
                continue
            }

            if !ulItems.isEmpty || !olItems.isEmpty || !taskItems.isEmpty || !quoteLines.isEmpty {
                flushOpenTextBlocks()
            }
            paragraphLines.append(line)
            i += 1
        }

        flushOpenTextBlocks()
        if inCode {
            blocks.append(.codeBlock(language: codeLang, code: codeLines.joined(separator: "\n"), isClosed: false))
        }
        return blocks
    }

    private static func isHorizontalRule(_ trimmed: String) -> Bool {
        guard trimmed.count >= 3, let marker = trimmed.first else { return false }
        guard marker == "-" || marker == "*" || marker == "_" else { return false }
        return trimmed.allSatisfy { $0 == marker || $0 == " " }
    }

    private static func parseHeading(_ line: String) -> (Int, String)? {
        for level in stride(from: 4, through: 1, by: -1) {
            let prefix = String(repeating: "#", count: level) + " "
            if line.hasPrefix(prefix) {
                return (level, String(line.dropFirst(prefix.count)))
            }
        }
        return nil
    }

    private static func parseTaskItem(_ line: String) -> (Bool, String)? {
        let prefixes: [(String, Bool)] = [
            ("- [x] ", true),
            ("- [X] ", true),
            ("- [ ] ", false),
            ("* [x] ", true),
            ("* [X] ", true),
            ("* [ ] ", false),
        ]
        for (prefix, isDone) in prefixes where line.hasPrefix(prefix) {
            return (isDone, String(line.dropFirst(prefix.count)))
        }
        return nil
    }

    private static func parseOrderedItem(_ line: String) -> String? {
        let chars = Array(line)
        var i = 0
        while i < chars.count, chars[i].isNumber, chars[i].isASCII {
            i += 1
        }
        guard i > 0, i + 1 < chars.count, chars[i] == ".", chars[i + 1] == " " else {
            return nil
        }
        return String(chars[(i + 2)...])
    }

    private static func isTableDelimiterLine(_ line: String) -> Bool {
        guard line.contains("|") else { return false }
        var dashes = 0
        for ch in line {
            if ch == "-" {
                dashes += 1
            } else if ch != "|" && ch != ":" && ch != " " && ch != "\t" && ch != "\r" {
                return false
            }
        }
        return dashes >= 3
    }

    private static func splitTableCells(_ line: String) -> [String] {
        var trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("|") { trimmed.removeFirst() }
        if trimmed.hasSuffix("|") { trimmed.removeLast() }
        return trimmed.split(separator: "|", omittingEmptySubsequences: false).map {
            $0.trimmingCharacters(in: .whitespaces)
        }
    }
}
