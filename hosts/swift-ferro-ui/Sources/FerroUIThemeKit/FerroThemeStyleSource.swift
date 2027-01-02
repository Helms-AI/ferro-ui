import Foundation

/// The style file of an installed theme as it was found on disk.
enum FerroThemeStyleSource: Equatable, Sendable {
    case missing
    case file(Data)
    /// The file exists, but it must not be read. The reason is for people.
    case refused(String)

    init(_ bytes: Data) {
        if bytes.isEmpty {
            self = .refused("The style file is empty")
        } else if bytes.count > FerroThemeResolver.byteLimit {
            self = .refused("The style file is larger than \(FerroThemeResolver.byteLimit) bytes")
        } else {
            self = .file(bytes)
        }
    }
}

/// The keys that a style file sets, one list for each variant. The engine checks everything else.
struct FerroThemeStyleFile: Decodable {
    private struct Variant: Decodable {
        let mode: FerroThemePreferences.Mode
        let keys: Set<FerroThemeStyleTokens.Key>

        private enum CodingKeys: String, CodingKey { case mode, tokens }

        init(from decoder: any Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            mode = try values.decode(FerroThemePreferences.Mode.self, forKey: .mode)
            keys = Set(try values.nestedContainer(keyedBy: FerroThemeStyleTokens.Key.self, forKey: .tokens).allKeys)
        }
    }

    private let variants: [Variant]

    /// The keys for `mode`, with the half of each text and background pair that the engine fits.
    func keys(for mode: FerroThemePreferences.Mode) -> Set<FerroThemeStyleTokens.Key> {
        var keys = variants.first { $0.mode == mode }?.keys ?? []
        for pair: Set<FerroThemeStyleTokens.Key> in [
            [.selectedFg, .selectedBg], [.diffAdded, .diffAddedBg], [.diffRemoved, .diffRemovedBg],
        ] where !keys.isDisjoint(with: pair) {
            keys.formUnion(pair)
        }
        return keys
    }
}
