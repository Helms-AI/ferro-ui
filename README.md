# Helms-AI / ferro-ui (`v0.6.0`)

Pluggable, themeable, performance-first cross-platform UI framework written in pure **Ferro**, built on [Helms-AI/ferro](https://github.com/Helms-AI/ferro) (`v0.3.0`), [Helms-AI/ferro-theme](https://github.com/Helms-AI/ferro-theme) (`v0.3.0`, `@ferro/theme@2`), and [Helms-AI/ferro-plugger](https://github.com/Helms-AI/ferro-plugger) (`v0.5.0`).

## Architecture

- **Strict Atomic Design (1 Component Per `.ferro` File):** `core/` → `atoms/` → `molecules/` → `organisms/` → `templates/` → `pages/` in typed pure Ferro (`0` React, `0` Node, `0` vtables, `0` cycles), enforced mechanically by `ferro-architect audit-atomic --json .`.
- **Standalone Brand-Neutral Theme Engine (`@ferro/theme@2`):** Consumes `Helms-AI/ferro-theme` with 7 WCAG 2.1 AA/AAA themes (`ferro`, `ferro-light`, `obsidian`, `paper`, `cobalt`, `cobalt-light`, `high-contrast`) and per-instance `AtomThemeOverride` on `ControlBase`.
- **Pluggable Renderers (`@ferro/renderer@1`):** One `UiNode` tree rendered via `html-css` (strict CSP `script-src 'none'`), `tui-ansi` (24-bit TrueColor terminal), and `swiftui-ir` (native SwiftUI).
- **Anti-AI-Slop Static Enforcement:** `UiAuditVisitor` (`A001`–`A010`) verifies badge budgets, single primary CTA per surface, persistent form labels, concise placeholders (`<= 40` chars), SafeArea clearance, and `AtomThemeOverride` WCAG contrast.
- **GitFlow + SemVer:** Feature branches (`feat/*`, `fix/*`) PR into `develop`; release branches (`release/vX.Y.Z`) PR into `main` and back-merge into `develop`.
