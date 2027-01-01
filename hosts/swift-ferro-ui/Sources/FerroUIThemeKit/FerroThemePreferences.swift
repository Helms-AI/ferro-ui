import Foundation

public enum FerroThemeError: Error, Equatable, Sendable {
    case invalidPreferences, invalidTheme, engineUnavailable, invalidSnapshot
}

public struct FerroThemeSystem: Equatable, Sendable {
    public let isDark: Bool
    public let highContrast: Bool
    public let reducedMotion: Bool

    public init(isDark: Bool, highContrast: Bool = false, reducedMotion: Bool = false) {
        self.isDark = isDark
        self.highContrast = highContrast
        self.reducedMotion = reducedMotion
    }
}

public struct FerroThemePreferences: Codable, Equatable, Sendable {
    public enum Mode: String, Codable, Sendable {
        case system, dark, light
        case highContrast = "high-contrast"
    }

    public enum Density: String, Codable, Sendable {
        case compact, comfortable, touch
    }

    public enum Motion: String, Codable, Sendable {
        case system, reduced, full
    }

    public let schemaVersion: Int
    public var theme: String
    public var mode: Mode
    public var density: Density
    public var motion: Motion
    public var revision: UInt64

    public init(
        theme: String = "ferro", mode: Mode = .system, density: Density = .comfortable,
        motion: Motion = .system, revision: UInt64 = 1
    ) {
        self.schemaVersion = 1
        self.theme = theme
        self.mode = mode
        self.density = density
        self.motion = motion
        self.revision = revision
    }

    private enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case theme, mode, density, motion, revision
    }

    // A keyed container with enum keys alone silently drops unknown fields.
    private struct Field: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }
        init(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { return nil }
    }

    public init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: Field.self)
        let values = try decoder.container(keyedBy: CodingKeys.self)
        guard fields.allKeys.count == values.allKeys.count,
              try values.decode(Int.self, forKey: .schemaVersion) == 1 else {
            throw FerroThemeError.invalidPreferences
        }
        self.init(
            theme: try values.decode(String.self, forKey: .theme),
            mode: try values.decode(Mode.self, forKey: .mode),
            density: try values.decode(Density.self, forKey: .density),
            motion: try values.decode(Motion.self, forKey: .motion),
            revision: try values.decode(UInt64.self, forKey: .revision)
        )
        try validateID()
    }

    // Validate both decoded and caller-supplied identifiers before constructing paths.
    func validateID() throws {
        let parts = theme.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count <= 2, parts.allSatisfy({ part in
            (1...64).contains(part.utf8.count) && part.utf8.allSatisfy {
                (97...122).contains($0) || (48...57).contains($0) || $0 == 45
            }
        }) else { throw FerroThemeError.invalidPreferences }
    }
}
