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

        let base = try Self(
            bgCanvas: color(tokens.bgCanvas), bgSurface: color(tokens.bgSurface),
            bgElevated: color(tokens.bgElevated), borderSubtle: color(tokens.borderSubtle),
            borderStrong: color(tokens.borderStrong), textPrimary: color(tokens.textPrimary),
            textSecondary: color(tokens.textSecondary), textMuted: color(tokens.textMuted),
            accent: color(tokens.accent), accentFg: color(tokens.accentFg),
            success: color(tokens.success), warning: color(tokens.warning), danger: color(tokens.danger),
            radiusSm: Double(tokens.radiusSm), isDark: snapshot.mode != .light,
            accentText: snapshot.engineAccentText.map(color)
        )
        var details = base.details
        details.bgRail = try color(tokens.bgRail)
        details.borderRow = try color(tokens.borderRow)
        details.accentSoft = try color(tokens.accentSoft)
        details.successSoft = try color(tokens.successSoft)
        details.warningSoft = try color(tokens.warningSoft)
        details.dangerSoft = try color(tokens.dangerSoft)
        details.reason = try color(tokens.reason)
        details.focusRing = try color(tokens.focusRing)
        details.terminalBg = try color(tokens.terminalBg)
        details.terminalFg = try color(tokens.terminalFg)
        details.terminalCursor = try color(tokens.terminalCursor)
        details.terminalMuted = try color(tokens.terminalAnsiMuted)
        details.buttonRadius = Double(max(0, tokens.atomButtonRadiusPx))
        details.inputRadius = Double(max(0, tokens.atomInputRadiusPx))
        details.badgeRadius = Double(max(0, tokens.atomBadgeRadiusPx))
        details.spaceXs = Double(tokens.spaceXs)
        details.spaceSm = Double(tokens.spaceSm)
        details.spaceMd = Double(tokens.spaceMd)
        details.spaceLg = Double(tokens.spaceLg)
        // The person's choice to reduce motion wins over the theme's durations.
        details.fastDuration = snapshot.reducedMotion ? 0 : Double(max(0, tokens.durFastMs)) / 1000
        details.mediumDuration = snapshot.reducedMotion ? 0 : Double(max(0, tokens.durMedMs)) / 1000
        details.slowDuration = snapshot.reducedMotion ? 0 : Double(max(0, tokens.durSlowMs)) / 1000
        details.fontSans = tokens.fontSans
        details.fontDisplay = tokens.fontDisplay
        details.fontMono = tokens.fontMono
        details.style = FerroThemeStyleValues(snapshot.style)
        self = base.withDetails { $0 = details }
    }
}
