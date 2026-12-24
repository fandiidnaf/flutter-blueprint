# Architectural Decision Records (ADR)

Records of significant architectural decisions made for `flutter-blueprint`.
Create a new ADR whenever a decision changes layer boundaries, core packages, state management, native interop, or build/release strategy.

## Index

| ID | Title | Status |
| --- | --- | --- |
| [0001](0001-base-architecture-and-stack.md) | Base Architecture, Core Stack, M3 Design System, and Tooling | Accepted |
| [0002](0002-motion-and-animation-system.md) | Motion & Animation System | Accepted |
| [0004](0004-observability-and-logging.md) | Structured Observability, Redacted Log Buffer & Developer Logging | Accepted |
| [0005](0005-android-built-in-kotlin-ios-spm-and-tooling.md) | Android Modern Gradle (`newDsl` / `builtInKotlin`), iOS SPM & Dependency Hygiene | Accepted |
| [0006](0006-drift-local-database-and-offline-sync.md) | Opt-In Drift Local SQLite & Modular Offline Sync Pattern | Accepted (Reference Pattern) |

*(Note: ADR-0003 is reserved for downstream app session/domain context decisions not applicable to the generic blueprint.)*
