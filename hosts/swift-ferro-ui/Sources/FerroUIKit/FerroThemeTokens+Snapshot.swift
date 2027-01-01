import FerroUIThemeKit

extension FerroThemeTokens {
    /// Accepts a resolved snapshot from the shared reader or SwiftUI IR.
    /// Converting by ID would discard custom colors and same-ID patches.
    public init(snapshot: FerroThemeSnapshot) throws {
        let tokens = snapshot.tokens
        guard snapshot.schemaVersion == 1, snapshot.contractID == Self.themeContractID,
              snapshot.mode != .system, (0...24).contains(tokens.radiusSm) else {
            throw FerroThemeError.invalidSnapshot
        }

        func color(_ raw: String) throws -> FerroRgb {
            guard raw.utf8.count == 7, raw.first == "#", raw.dropFirst().allSatisfy(\.isHexDigit),
                  let value = FerroRgb(hex: raw) else {
                throw FerroThemeError.invalidSnapshot
            }
            return value
        }

        try self.init(
            bgCanvas: color(tokens.bgCanvas), bgSurface: color(tokens.bgSurface),
            bgElevated: color(tokens.bgElevated), borderSubtle: color(tokens.borderSubtle),
            borderStrong: color(tokens.borderStrong), textPrimary: color(tokens.textPrimary),
            textSecondary: color(tokens.textSecondary), textMuted: color(tokens.textMuted),
            accent: color(tokens.accent), accentFg: color(tokens.accentFg),
            success: color(tokens.success), warning: color(tokens.warning), danger: color(tokens.danger),
            radiusSm: Double(tokens.radiusSm), isDark: snapshot.mode != .light
        )
    }
}
