# Ferro UI — Agent & Engineering Rules

- **100% Pure Ferro Core:** Zero `.c`, `.h`, `.rs`, `.py`, `.sh`, `.js`, or `.ts` files under `src/`, `themes/`, `renderers/`, `examples/`, or `tests/`.
- **GitFlow & SemVer:**
  - `main`: production releases only (protected; merge only from `release/vX.Y.Z` or `hotfix/vX.Y.Z` via PR).
  - `develop`: integration branch (protected; merge feature/fix branches `feat/*`, `fix/*`, `perf/*`, `refactor/*` via PR).
  - Conventional Commits (`feat:` minor, `fix:`/`perf:` patch, `feat!:`/`BREAKING CHANGE:` major).
  - Keep `VERSION`, `src/ui/version.ferro` (`FERRO_UI_VERSION`), and `CHANGELOG.md` in strict lockstep.
- **Design Patterns & TDD:** Follow strict Red → Green → Refactor TDD, GoF (Composite, Builder, Strategy, Abstract Factory, Visitor), EIP (Canonical Data Model, Envelope Wrapper, UiEventBus), Atomic Design, and Anti-AI-Slop UI invariants.
