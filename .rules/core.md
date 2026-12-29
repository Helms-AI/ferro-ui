---
description: "Repository scope, SemVer lockstep, and verification gates for Helms-AI/ferro-ui."
mode: always
priority: 70
---

# Repo Scope: `Helms-AI/ferro-ui` (Pluggable, Themeable Cross-Platform UI Framework)

- **Owns:** Atomic Design component tree (`src/ui/nodes.ferro`, `builder.ferro`), `@ferro/theme@1` (6 WCAG AA/AAA themes incl. `FerroTheme` + Nano Banana `assets/icons/`), `@ferro/renderer@1` (`html-css`, `tui-ansi`, `swiftui-ir`), `@ferro/genui@1` (`A2UiProtocol` + `OpenUiProtocol`), `@ferro/icons@1`, `@ferro/state-store@1`, `@ferro/i18n@1` (RTL), `@ferro/keymap@1`, `@ferro/motion@1`, `@ferro/llm-transport@1`, `UiAuditVisitor` (`A001`–`A009`), and `examples/workbench/`.
- **Excludes:** Never embed OS FFI or compiler internals; keep GitFlow `main` + `develop` protected and SemVer (`VERSION` == `src/ui/version.ferro` == `CHANGELOG.md`) in lockstep.
- **Verification:** `ferro check --json .`, `ferro test .`, and `node .rules/sync.mjs --check`.
