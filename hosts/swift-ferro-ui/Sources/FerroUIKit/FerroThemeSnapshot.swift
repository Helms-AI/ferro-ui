import Foundation

/// The effective appearance emitted by `emit_theme_snapshot_json` and the
/// `theme_snapshot` member of SwiftUI IR. Only the host's token subset is read.
public struct FerroThemeSnapshot: Decodable, Equatable, Sendable {
    public enum Mode: String, Decodable, Sendable {
        case dark, light
        case highContrast = "high-contrast"
    }

    public enum Density: String, Decodable, Sendable {
        case compact, comfortable, touch
    }

    public let id: String
    public let name: String
    public let mode: Mode
    public let density: Density
    public let reducedMotion: Bool
    public let revision: UInt64
    public let contentRevision: UInt64
    public let tokens: FerroThemeTokens

    private enum Field: String, CodingKey {
        case schemaVersion = "schema_version"
        case contractID = "contract_id"
        case reducedMotion = "reduced_motion"
        case contentRevision = "content_revision"
        case id, name, mode, density, revision, tokens
    }

    private enum Role: String, CodingKey {
        case bgCanvas = "bg_canvas"
        case bgSurface = "bg_surface"
        case bgElevated = "bg_elevated"
        case borderSubtle = "border_subtle"
        case borderStrong = "border_strong"
        case textPrimary = "text_primary"
        case textSecondary = "text_secondary"
        case textMuted = "text_muted"
        case accentFg = "accent_fg"
        case radiusSm = "radius_sm"
        case accent, success, warning, danger
    }

    public init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: Field.self)
        guard try fields.decode(Int.self, forKey: .schemaVersion) == 1 else {
            throw DecodingError.dataCorruptedError(forKey: .schemaVersion, in: fields, debugDescription: "Unsupported snapshot schema")
        }
        guard try fields.decode(String.self, forKey: .contractID) == FerroThemeTokens.themeContractID else {
            throw DecodingError.dataCorruptedError(forKey: .contractID, in: fields, debugDescription: "Unsupported theme contract")
        }
        id = try fields.decode(String.self, forKey: .id)
        name = try fields.decode(String.self, forKey: .name)
        mode = try fields.decode(Mode.self, forKey: .mode)
        density = try fields.decode(Density.self, forKey: .density)
        reducedMotion = try fields.decode(Bool.self, forKey: .reducedMotion)
        revision = try fields.decode(UInt64.self, forKey: .revision)
        contentRevision = try fields.decode(UInt64.self, forKey: .contentRevision)

        let roles = try fields.nestedContainer(keyedBy: Role.self, forKey: .tokens)
        func color(_ role: Role) throws -> FerroRgb {
            let raw = try roles.decode(String.self, forKey: role)
            guard raw.utf8.count == 7, raw.first == "#", raw.dropFirst().allSatisfy(\.isHexDigit),
                  let value = FerroRgb(hex: raw) else {
                throw DecodingError.dataCorruptedError(forKey: role, in: roles, debugDescription: "Expected #rrggbb")
            }
            return value
        }
        let radius = try roles.decode(Int.self, forKey: .radiusSm)
        guard (0...24).contains(radius) else {
            throw DecodingError.dataCorruptedError(forKey: .radiusSm, in: roles, debugDescription: "Radius outside 0...24")
        }
        tokens = try FerroThemeTokens(
            bgCanvas: color(.bgCanvas), bgSurface: color(.bgSurface), bgElevated: color(.bgElevated),
            borderSubtle: color(.borderSubtle), borderStrong: color(.borderStrong),
            textPrimary: color(.textPrimary), textSecondary: color(.textSecondary), textMuted: color(.textMuted),
            accent: color(.accent), accentFg: color(.accentFg),
            success: color(.success), warning: color(.warning), danger: color(.danger),
            radiusSm: Double(radius), isDark: mode != .light
        )
    }
}
