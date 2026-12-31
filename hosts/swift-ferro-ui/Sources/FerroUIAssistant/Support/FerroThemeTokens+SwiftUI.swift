import AppKit
import FerroUIKit
import SwiftUI

public extension Color {
    /// Creates an sRGB SwiftUI color from a `FerroRgb` token.
    init(ferro rgb: FerroRgb, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double(rgb.r) / 255.0,
            green: Double(rgb.g) / 255.0,
            blue: Double(rgb.b) / 255.0,
            opacity: opacity
        )
    }
}

public extension FerroThemeTokens {
    var bgCanvasColor: Color { Color(ferro: bgCanvas) }
    var bgSurfaceColor: Color { Color(ferro: bgSurface) }
    var bgElevatedColor: Color { Color(ferro: bgElevated) }
    var borderSubtleColor: Color { Color(ferro: borderSubtle) }
    var borderStrongColor: Color { Color(ferro: borderStrong) }
    var textPrimaryColor: Color { Color(ferro: textPrimary) }
    var textSecondaryColor: Color { Color(ferro: textSecondary) }
    var textMutedColor: Color { Color(ferro: textMuted) }
    var accentColor: Color { Color(ferro: accent) }
    var accentFgColor: Color { Color(ferro: accentFg) }
    var successColor: Color { Color(ferro: success) }
    var warningColor: Color { Color(ferro: warning) }
    var dangerColor: Color { Color(ferro: danger) }
    var cornerRadius: CGFloat { CGFloat(radiusSm) }
}

@MainActor
enum FerroPasteboard {
    static func copy(_ text: String) {
        let board = NSPasteboard.general
        board.clearContents()
        board.setString(text, forType: .string)
    }
}
