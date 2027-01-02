# FerroUIThemeKit

Use the repository root for a Swift 6 package targeting macOS 14 or later. Pin the published commit that contains the desired engine. In the package dependencies, add `.package(url: "https://github.com/Helms-AI/ferro-ui.git", revision: revision)`. In the app target, add `.product(name: "FerroUIThemeKit", package: "ferro-ui")`.

SwiftPM includes the engine in the target's resource bundle. When assembling an app by hand, copy the entire generated `*_FerroUIThemeKit.bundle` into `Contents/Resources` alongside the app's other resources. Verify the packaged app away from the build directory.

The bundled [ferro-theme v0.6.1](https://github.com/Helms-AI/ferro-theme/releases/tag/v0.6.1) engine is the unmodified `theme.wasm` release asset. The test `releasedEngineIsBundledUnchanged` checks the SwiftPM copy against the digest from the release's `SHA256SUMS.txt`. JavaScriptCore compiles it once per process and creates a fresh instance for each resolution.

## Follow the shared appearance

Keep one reader alive on the main actor. Observe its `@Published` snapshot in SwiftUI or Combine. Initialization throws if the engine cannot supply the fallback.

```swift
import FerroUIThemeKit

@MainActor
func makeReader() throws -> FerroThemeReader {
    try FerroThemeReader()
}
```

Set `reader.override = .init(theme: "paper", mode: .light)` for an app-local selection. Set `reader.override = nil` to resume following shared preferences.

The reader uses `home:`, then the `FERRO_THEME_HOME` directory, then `~/.config/ferro/ui/theme`. Use a directory the app can read in its sandbox. It watches `appearance.json`, `themes/<author>.<id>.ferro-theme.json`, macOS appearance and accessibility settings. It never writes either file. An invalid update sets `lastError` and preserves the last valid selection. A first launch without preferences uses the engine's system-aware default. Call `refresh()` to retry immediately.

## Resolve a preview synchronously

```swift
import Foundation
import FerroUIThemeKit

func preview(source: Data) throws -> FerroThemeSnapshot {
    try FerroThemeResolver.shared.resolve(
        preferences: .init(theme: "ada.ink", density: .touch),
        source: source,
        system: .init(isDark: true, reducedMotion: true),
        contentRevision: 27
    )
}
```

Pass unmodified portable JSON bytes for an installed theme. Omit `source` for a preset in `FerroThemeResolver.builtInIDs`. Invalid packages throw. For an explicit default, call `try FerroThemeResolver.shared.fallback(system: .current)` on the main actor.

Use the resolved `mode`, `density`, `reducedMotion` and typed `tokens` directly. Colors such as `tokens.bgCanvas` are hex strings. Use `accentText`, next to `tokens`, for words and links in the accent color, and `tokens.accent` for fills, borders and icons. Metrics such as `tokens.radiusSm` and `tokens.durFastMs` are integers. The reader derives `contentRevision` from the first eight SHA-256 bytes of the source in big-endian order, or zero for a built-in. It can change independently of the preference `revision`.
