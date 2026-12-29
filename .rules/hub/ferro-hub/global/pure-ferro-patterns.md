---
description: "Enforces 100% pure Ferro core code, zero-vtable traits, GoF/EIP design patterns, and machine-first JSON outputs."
mode: always
priority: 30
locked: true
rationale: "Keeps every Ferro repository minimal-LOC, statically sound, fast, and AI-native."
---

# Pure-Ferro, Zero-Vtable & Design Pattern Discipline

- **100% pure Ferro core:** Write compiler passes, contracts, core libraries, CLIs, and tests in `.ferro` — zero `.c`, `.h`, `.rs`, `.py`, `.sh`, `.js`, or `.ts` source files outside explicitly isolated OS host wrappers under `templates/`.
- **Strict typing & zero vtables:** Use explicit named structs, enums, zero-vtable `trait`/`impl`, and monomorphized generic functions (`fn f<T: Trait>(...)`). Never use untyped maps/bags as public contracts.
- **GoF & EIP by default:** Apply Gang of Four patterns (Abstract Factory, Builder, Bridge, Composite, Decorator, Strategy, Command+Memento, Visitor) and Enterprise Integration Patterns (Canonical Data Model, Envelope + Correlation ID, Pipes & Filters, Content-Based Router, Pub-Sub, Dead Letter Channel, Wire Tap) over ad-hoc branching.
- **AI-native machine interfaces:** Emit deterministic `schema_version: 1` `--json` output with `file:line:col` diagnostics on CLI verbs.
