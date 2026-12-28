# Helms-AI / ferro-ui (`v0.1.0`)

Pluggable, themeable, performance-first cross-platform UI framework written in pure **Ferro**, built on [Helms-AI/ferro](https://github.com/Helms-AI/ferro) (`v0.2.0`) and [Helms-AI/ferro-plugger](https://github.com/Helms-AI/ferro-plugger).

## Architecture

- **Atomic Design:** Atoms → Molecules → Organisms → Templates → Pages in typed pure Ferro (`0` React, `0` Node, `0` vtables).
- **Pluggable Themes (`@ferro/theme@1`):** Swappable dark/light/brand/high-contrast token providers with built-in WCAG 2.1 AA contrast TCK.
- **Pluggable Renderers (`@ferro/renderer@1`):** One `UiNode` tree rendered via `renderer-html-css` (macOS `WKWebView`, Linux `WebKitGTK`/`GTK4`, Windows `WebView2`, `wasm32`), `renderer-tui-ansi` (24-bit terminal), and `renderer-swiftui-ir` (native SwiftUI).
- **Anti-AI-Slop Static Enforcement:** `UiAuditVisitor` verifies badge budgets, single primary CTA per surface, persistent form labels, concise placeholders (`<= 40` chars), and technical identifier casing.
- **GitFlow + SemVer:** Feature branches (`feat/*`, `fix/*`) PR into `develop`; release branches (`release/vX.Y.Z`) PR into `main` and back-merge into `develop`.
