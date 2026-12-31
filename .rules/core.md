---
description: "Repository scope, Atomic Design layout, SemVer lockstep, and verification gates for Helms-AI/ferro-ui."
mode: always
priority: 70
---

# Repo Scope: `Helms-AI/ferro-ui` (Pluggable, Themeable Cross-Platform UI Framework)

- **Owns:** Strictly 1-component-per-file Atomic Design tree under `src/ui/` (`core/`, `atoms/`, `molecules/`, `organisms/`, `templates/`, `pages/`, `sys_controls/`, `genui/`, `renderers/`), consuming Layer 0 `Helms-AI/ferro-theme` (`@ferro/theme@2`), `@ferro/renderer@1` (`html-css`, `tui-ansi`, `swiftui-ir`), `@ferro/genui@1` (`A2UiProtocol` + `OpenUiProtocol`), `@ferro/icons@1`, `@ferro/state-store@1`, `@ferro/i18n@1` (RTL), `@ferro/keymap@1`, `@ferro/motion@1`, `@ferro/llm-transport@1`, `UiAuditVisitor` (`A001`–`A010`), and `examples/{workbench,showcase,studio}/`.
- **Excludes:** Never embed OS FFI, compiler internals, org-specific branding, or bundled grab-bag directories (`controls/`, `containers/`, `layout_milestone_*`); keep GitFlow `main` + `develop` protected and SemVer (`VERSION` == `src/ui/core/version.ferro` == `CHANGELOG.md`) in lockstep.
- **Verification:** `ferro-architect audit-atomic --json .`, `ferro check --json .`, `CI=true ferro test .`, and `node .rules/sync.mjs --check`.
