# Changelog

All notable changes to **Ferro UI** (`Helms-AI/ferro-ui`) are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] — 2026-12-28

First public release of **Ferro UI** — a pluggable, themeable, zero-React, zero-Node, performance-first cross-platform UI framework written in 100% pure Ferro on top of `Helms-AI/ferro` (`v0.2.0`) and `Helms-AI/ferro-plugger`.

### Added

- **Pluggable Theme Engine (`@ferro/theme@1` — `src/ui/theme.ferro`, `src/ui/themes.ferro`, `src/ui/theme_tck.ferro`):**
  - `@derive(Copy) Rgb`, `rgb_to_hex`, exact WCAG 2.1 relative luminance & contrast ratio math (`wcag_contrast_x100`, zero `libm`), 24-bit TrueColor ANSI helpers, CSS custom-property emitter (`emit_theme_css_vars`), zero-vtable `ThemeProvider` trait, and executable `run_theme_tck<T: ThemeProvider>`.
  - **6 Built-In WCAG-Verified Themes:**
    - `FerroTheme` (`"ferro"`, default — Forged Iron `#0B0D12`/`#131720` + Glowing Ferrous Heme Crimson `#DC2626`, `4.83:1` AA)
    - `FerroLightTheme` (`"ferro-light"`, Brushed Steel Light + Deep Oxblood Heme `#B91C1C`, `6.52:1` AA)
    - `ObsidianTheme` (`"obsidian"`, dark workbench)
    - `PaperTheme` (`"paper"`, crisp light)
    - `HelmsTheme` (`"helms"`, Helms AI brand dark)
    - `HighContrastTheme` (`"high-contrast"`, WCAG 2.1 AAA `>= 7.0:1`)
  - Runtime Strategy switcher `resolve_theme_by_id`.
- **Ferro Brand Icon Bundle (`assets/icons/`):**
  - Forged brushed-iron + ferrous heme-crimson master app icon (`Ferro.icns`, `ferro-icon-1024.png`, `ferro-icon-512.png`, `ferro-icon-192.png`, `ferro-favicon-32.png`) and modular grid brand mark (`ferro-ui-mark-512.png`).
- **Atomic Design Composite Tree & Builder (`src/ui/nodes.ferro`, `src/ui/builder.ferro`):**
  - Typed zero-vtable Atoms (`UiText`, `UiButton`, `UiBadge`, `UiInput`, `UiToggle`, `UiDivider`), Molecules (`FormField`, `MetricCard`, `ListRow`, `Toolbar`, `StatusBanner`), Organisms (`SplitPane`, `SidebarNav`, `DataTable`, `InspectorPanel`, `ModalDialog`), and `AppShellTemplate` + fluent `AppShellBuilder`.
- **Automated Anti-AI-Slop Static Auditor (`src/ui/audit.ferro`):**
  - Single-pass GoF `UiAuditVisitor` (`179–265 ns` median) enforcing `A001` (`<= 2` badges/row), `A002` (`<= 1` primary CTA/surface), `A003` (persistent labels & `<= 40`-char placeholders), `A004` (`<= 2` stacked toolbars), `A005` (`SplitPane.min_center_width >= 480`), and `A006` (no dead pagination when `total_pages <= 1`).
- **MVU + EIP Event Spine (`src/ui/mvu.ferro`):**
  - Canonical `UiAction`, `UiEnvelope` (with correlation ID & timestamp), and Pub-Sub `UiEventBus`.
- **Full User & Plugin Extensibility Seams (`src/ui/extensions.ferro`):**
  - `UiNode.Custom` open node variant, zero-vtable `CustomControl` (`@ferro/ui-control@1`), GoF `NodeDecorator` (extend built-in controls without forking), WCAG-verified `ThemePatch` (`apply_theme_patch`), and priority-ordered `ExtensionRegistry` supporting named contribution slots (`sidebar.footer`, `toolbar.leading`, `toolbar.trailing`, `inspector.extra`, `status.bar`).
- **3 Pluggable `@ferro/renderer@1` Providers (`src/ui/renderers.ferro`):**
  - `HtmlCssRenderer` (`"html-css"` — **`2.5–3.8 µs`** full Workbench render, XSS-safe, embeds all 6 `[data-ferro-theme]` token sheets + live client-side theme switcher).
  - `TuiAnsiRenderer` (`"tui-ansi"` — 24-bit TrueColor ANSI terminal layout rendering the exact same `AppShellTemplate` + `CustomControl` text fallbacks).
  - `SwiftUiIrRenderer` (`"swiftui-ir"` — strict RFC 8259 JSON UI IR `schema_version: 1` for native SwiftUI / WinUI 3 / mobile hosts).
- **Interactive Ferro UI Workbench (`examples/workbench/main.ferro`):**
  - **`67.2 KB`** native ARM64 binary built in **`269–380 ms`**, showcasing all 6 themes, Atomic components, `SparklineControl` (`CustomControl` in `toolbar.trailing`), `ActionLabelDecorator` (`NodeDecorator`), and `--renderer html|tui|swiftui-ir` / `--theme` / `--audit` / `--out`.
- **GitFlow & SemVer CI (`.github/workflows/ci.yml`):**
  - Protected `main` and `develop` branches, automated SemVer lockstep verification (`VERSION` == `src/ui/version.ferro` == `CHANGELOG.md`), and `11/11` TDD tests passing on `macos-15` CI with Ferro `v0.2.0`.
