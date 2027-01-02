# Helms-AI / ferro-ui (`v0.10.1`)

Pluggable, themeable, performance-first cross-platform UI framework written in pure **Ferro**, built on [Helms-AI/ferro](https://github.com/Helms-AI/ferro) (`v0.5.2`), [Helms-AI/ferro-theme](https://github.com/Helms-AI/ferro-theme) (`v0.7.1`, `@ferro/theme@2`), and [Helms-AI/ferro-plugger](https://github.com/Helms-AI/ferro-plugger) (`v0.5.0`).

## Architecture

- **Strict Atomic Design (1 Component Per `.ferro` File):** `core/` → `atoms/` → `molecules/` → `organisms/` → `templates/` → `pages/` in typed pure Ferro (`0` React, `0` Node, `0` vtables, `0` cycles), enforced mechanically by `ferro-ctl architecture check`.
- **Standalone Brand-Neutral Theme Engine (`@ferro/theme@2`):** Consumes `Helms-AI/ferro-theme` with 7 WCAG 2.1 AA/AAA themes (`ferro`, `ferro-light`, `obsidian`, `paper`, `cobalt`, `cobalt-light`, `high-contrast`) and per-instance `AtomThemeOverride` on `ControlBase`.
- **Pluggable Renderers (`@ferro/renderer@1`):** One `UiNode` tree rendered via `html-css`, `tui-ansi` (24-bit TrueColor terminal), and `swiftui-ir` (native SwiftUI).
- **Anti-AI-Slop Static Enforcement:** `UiAuditVisitor` (`A001`–`A010`) verifies badge budgets, single primary CTA per surface, persistent form labels, concise placeholders (`<= 40` chars), SafeArea clearance, and `AtomThemeOverride` WCAG contrast.
- **GitFlow + SemVer:** Feature branches (`feat/*`, `fix/*`) PR into `develop`; release branches (`release/vX.Y.Z`) PR into `main` and back-merge into `develop`.

## Switching themes

Use `UiThemeSelection.for_preferences(prefs, env)` for built-ins or `UiThemeSelection.from_snapshot(snapshot)` for an already resolved appearance. For an installed theme, parse the preferences with `parse_theme_preferences_json`, validate the file with `validate_theme_package_json`, and pass the trusted author separately. The host owns storage and OS notifications.

The following example uses the [Midnight package](examples/themes/midnight.ferro-theme.json) from [ferro-theme v0.4.0](https://github.com/Helms-AI/ferro-theme/releases/tag/v0.4.0). Here `prefs.theme` is `ada.midnight` and `package` is the validated file.

```ferro
let selection: UiThemeSelection = UiThemeSelection.for_package(prefs, env, "ada", package, content_revision)
let snapshot: ThemeSnapshot = selection.snapshot()
let shell: AppShellTemplate = match SettingsTemplate.new("Appearance").build_snapshot_shell(snapshot.clone()) {
    .Ok(s) => s,
    .Err(reason) => return Result<str, str>.Err(reason),
}
let html: str = HtmlCssRenderer.new().render_snapshot(shell, snapshot)
```

Forward `UiAction.OsThemeChanged`, `UiAction.SwitchTheme` and the Settings picker's `SelectOption` to `selection.apply`. The browser bridge delivers a `switch_theme` change event to the selection's `UiEventHandler`. System mode tracks light and dark variants until an explicit selection. Unknown picker IDs leave the selection unchanged. Refresh the selection when the package, preferences or accessibility settings change. Increment `content_revision` when replacing a package under the same ID.

Use `snapshot.tokens.id` for the effective theme. A missing variant can fall back to a built-in while `snapshot.preferences.theme` retains the request. All three renderers accept `render_snapshot`. HTML keeps the supplied colors and geometry when the picker returns to the active theme. Live preview requires JavaScript. The original `render_shell(shell, tokens)` entry point remains available.

### Add an optional style file

A theme can come with a style file, `<author>.<id>.ferro-style.json`. It sets looks the theme file cannot: overlay and link colors, corners, line widths, text sizes, icon weight, code and diff colors, and the rest of the terminal colors. See [the Sunset example](examples/themes/sunset.ferro-style.json).

```ferro
let selection: UiThemeSelection = UiThemeSelection.for_styled_package(prefs, env, "ada", package, style_source, content_revision)
let html: str = HtmlCssRenderer.new().render_styled(shell, selection.snapshot(), selection.style())
```

Pass the text of the file as `style_source`, or an empty string when there is none. Without a style file, `render_styled` draws the same page as `render_snapshot`. A file with a mistake is ignored and never affects the theme. `selection.style().snapshot` then gives the status and the reason. After a theme switch, render again with the new snapshot and style, or send the browser a page that has a block for each theme: only the theme the file belongs to uses it. Reduced motion always wins over the style.

SwiftUI IR retains its flat `theme` and includes the engine's [resolved snapshot](examples/themes/midnight.snapshot.json) in `theme_snapshot`. In the Swift host, decode that member as [`FerroUIThemeKit.FerroThemeSnapshot`](hosts/swift-ferro-ui/FerroUIThemeKit.md) or use the shared reader's snapshot directly. Pass `try FerroThemeTokens(snapshot: snapshot)` to FerroUIKit controls. This conversion preserves custom colors and radii without running the resolver again.
