---
description: "Atomic Design, WCAG AA theme TCK, pluggable UI seams, and Anti-AI-Slop invariants for ferro-ui and UI apps."
mode: always
priority: 60
locked: false
---

# Ferro UI: Atomic Design, Pluggable Seams & Anti-AI-Slop

- **Atomic Design & extension seams:** Structure UI strictly into Atoms → Molecules → Organisms → Templates, exposing `UiNode.Custom`, `CustomControl`, `NodeDecorator`, `ThemePatch`, and named `ExtensionRegistry` slots so users extend controls without forking.
- **Pluggable contracts everywhere:** Keep themes (`@ferro/theme@1`), renderers (`@ferro/renderer@1`), icons (`@ferro/icons@1`), i18n (`@ferro/i18n@1`), state (`@ferro/state-store@1`), generative UI (`@ferro/genui@1`), and OS controls (`@ferro/sys-controls@1`) decoupled behind zero-vtable traits with executable TCKs.
- **WCAG AA & Anti-AI-Slop gates:** Every theme MUST pass `run_theme_tck` (`>= 4.5:1` AA), and every view/GenUI surface MUST pass `UiAuditVisitor` (`A001`–`A009`: `<= 2` badges/row, `<= 1` primary CTA/surface, persistent labels, `<= 40`-char placeholders, safe-area clearance, preserved technical casing).
