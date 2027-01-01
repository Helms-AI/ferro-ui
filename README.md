# Helms-AI / ferro-ui (`v0.8.0`)

Pluggable, themeable, performance-first cross-platform UI framework written in pure **Ferro**, built on [Helms-AI/ferro](https://github.com/Helms-AI/ferro) (`v0.4.2`), [Helms-AI/ferro-theme](https://github.com/Helms-AI/ferro-theme) (`v0.3.1`, `@ferro/theme@2`), and [Helms-AI/ferro-plugger](https://github.com/Helms-AI/ferro-plugger) (`v0.5.0`).

## Architecture

- **Strict Atomic Design (1 Component Per `.ferro` File):** `core/` → `atoms/` → `molecules/` → `organisms/` → `templates/` → `pages/` in typed pure Ferro (`0` React, `0` Node, `0` vtables, `0` cycles), enforced mechanically by `ferro-architect audit-atomic --json .`.
- **Standalone Brand-Neutral Theme Engine (`@ferro/theme@2`):** Consumes `Helms-AI/ferro-theme` with 7 WCAG 2.1 AA/AAA themes (`ferro`, `ferro-light`, `obsidian`, `paper`, `cobalt`, `cobalt-light`, `high-contrast`) and per-instance `AtomThemeOverride` on `ControlBase`.
- **Pluggable Renderers (`@ferro/renderer@1`):** One `UiNode` tree rendered via `html-css`, `tui-ansi` (24-bit TrueColor terminal), and `swiftui-ir` (native SwiftUI).
- **Anti-AI-Slop Static Enforcement:** `UiAuditVisitor` (`A001`–`A010`) verifies badge budgets, single primary CTA per surface, persistent form labels, concise placeholders (`<= 40` chars), SafeArea clearance, and `AtomThemeOverride` WCAG contrast.
- **GitFlow + SemVer:** Feature branches (`feat/*`, `fix/*`) PR into `develop`; release branches (`release/vX.Y.Z`) PR into `main` and back-merge into `develop`.

## Switching themes

Pass a resolved `ThemeTokens` snapshot to a renderer. HTML uses it for the initial view and restores it when the user returns to that choice. The selector offers the official theme registry plus the supplied theme if it has a custom ID. It works locally even without a bridge endpoint. Its live preview requires JavaScript.

For a host that re-renders on actions, keep a `UiThemeSelection` as the theme provider. Forward `UiAction.SwitchTheme` or the Settings picker's `SelectOption` to `apply`. With the browser bridge, route the `switch_theme` change event to the selection's `UiEventHandler`. Unknown IDs leave the selection unchanged.

```ferro
let selection: UiThemeSelection = UiThemeSelection.new(CobaltTheme.new().tokens())
let _ = selection.follow_system(CobaltLightTheme.new().tokens())
let _ = selection.apply(UiAction.OsThemeChanged { is_dark: false })
let html: str = HtmlCssRenderer.new().render_shell(shell, selection.tokens())
```

The host supplies both validated variants for system mode. The two can have the same ID. An explicit picker choice stops system switching until the host enables it again. Rebuild the shell with the selected tokens when its nodes embed rendered content. Package validation, installation, appearance storage and OS notifications belong to the host.
