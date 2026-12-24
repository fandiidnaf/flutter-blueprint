# Engineering Rules, Custom Lints & Git Workflow

Standards enforced across human engineers and AI agents in `flutter-blueprint`.

---

## 1. Coding Conventions

- **SDK**: Always run commands through `fvm` (`fvm flutter ...`, `fvm dart ...`).
- **English Code Identifiers**: All feature folders, file names (`snake_case.dart`), classes/enums/extensions (`PascalCase`), methods/variables (`camelCase`), and route identifiers (`AppRoute.name`, `AppRoute.path`) MUST be in **English**. Localized copy lives exclusively in `lib/l10n/*.arb`.
- **Anti-Redundancy / Core Reuse**: Check `lib/core/{utils,widgets,extensions}/` before creating helpers or UI widgets; extract shared logic/UI intended for `>= 2` features into `lib/core/`.
- **Analyzer Hygiene**: `always_use_package_imports: true`, `directives_ordering: true`, `cancel_subscriptions: true`, `close_sinks: true`, `prefer_single_quotes: true`.
- **Centralized Observability & Logging**: Route all logs through `AppLogger` (`lib/core/logging/app_logger.dart`), `AppRouteObserver`, `AppBlocObserver`, `AppUserActionTracker`, and `NetworkLoggingInterceptor`. Never use raw `print(...)`, `debugPrint(...)`, or `dart:developer` outside `lib/core/logging/`. Implement `LogFieldsConvertible` (`toLogFields()`) on every `Equatable` domain entity and BLoC/Cubit state/event (see [Observability Guide](logging.md)).
- **Per-Folder `README.md`**: Every `lib/core/*` folder, `lib/navigation/`, and `lib/features/<feature>/` root must contain a concise `README.md`.

### File Modularization & Subfolder Grouping
- **One Primary Responsibility / Public Widget Per File**: Keep `pages/*_page.dart` focused on screen composition and extract UI sections/cards/bars into `presentation/widgets/`.
- **Standalone Files by Default**: Prefer separate `.dart` files with `package:flutter_blueprint/...` imports. Only use `part`/`part of` selectively for tightly coupled private page parts (never across layers or features).
- **`~200`-Line Review Signal**: Treat `~200` lines as a signal to inspect whether a file should be split without breaking cohesive token/model classes.
- **Subfolder Grouping Rule (`>= 4` files + `>= 2` topics)**: When a folder across `lib/core/*`, `domain/{entity,repository,usecase}`, `data/{datasource,model,repository}`, `presentation/{bloc,cubit,widgets}`, or `lib/navigation/*` reaches `>= 4` Dart files spanning `>= 2` distinct topics, group into `<topic>/` subfolders (`>= 2` files per subfolder) and mirror 1:1 in `test/`. For `>= 2` Blocs/Cubits in a feature, group into `presentation/bloc/<flow>/` or `cubit/<flow>/`.

---

## 2. Custom Lints (`packages/app_lints`)

Built using Dart's native **`analysis_server_plugin`** (18 rules: 14 `ERROR`, 4 `WARNING`) and wired into root `analysis_options.yaml`.

| Rule ID | Severity | Scope | What It Enforces |
| --- | --- | --- | --- |
| `architecture_imports` | `ERROR` | `lib/**` | Domain purity, no `core -> features`, no `feature -> feature` |
| `restricted_imports` | `ERROR` | `lib/**` | `get_it` restricted to DI/navigation/`main_*.dart`; `dio` to `core/network/`; `toastification` to `core/widgets/feedback/` & `app.dart` |
| `hardcoded_ui_colors` | `ERROR` | `lib/features/**`, `lib/navigation/**` | Blocks `Color(...)`, `Colors.*` (except `Colors.transparent`), `CupertinoColors.*` |
| `hardcoded_font_sizes` | `ERROR` | `lib/features/**`, `lib/navigation/**` | Blocks `TextStyle(fontSize: ...)` and `.copyWith(fontSize: ...)` |
| `spacing_tokens` | `ERROR` | `lib/features/**`, `lib/navigation/**` | Enforces `AppSpacing.space*` in `EdgeInsets.*` and spacer `SizedBox` |
| `radius_tokens` | `ERROR` | `lib/features/**`, `lib/navigation/**` | Enforces `AppRadius.*` in `BorderRadius.circular` / `Radius.circular` |
| `avoid_single_child_scroll_view_column` | `ERROR` | `lib/**` | Blocks vertical `SingleChildScrollView` wrapping `Column`; use `ListView` or `CustomScrollView` |
| `avoid_nested_scroll_column_or_width_wrapper` | `ERROR` | `lib/**` | Blocks `ListView(Column)`, outer `Center`/`Align`/width-`ConstrainedBox` around `ListView`, and `SliverFillRemaining(Column)` without `MainAxisSize.min` |
| `avoid_raw_logging_calls` | `ERROR` | `lib/**` (except `core/logging/`) | Blocks raw `print`, `debugPrint*`, and `import 'dart:developer'` outside `lib/core/logging/` |
| `avoid_raw_modals_and_snackbars` | `ERROR` | `lib/**` (modals allowed in `core/widgets/`, `core/theme/`) | Blocks raw `SnackBar`, `ScaffoldMessenger`, `.showSnackBar`, `.hideCurrentSnackBar` everywhere in `lib/**`, and raw modals outside `core/widgets/`/`core/theme/`; use `AppBottomSheet`/`AppDialog`/`AppToast` |
| `text_field_input_action` | `ERROR` | `lib/features/**`, `lib/navigation/**` | Requires editable `AppTextFormField` / `TextFormField` (except `.search`, `.compact`, `readOnly`, or `onTap` pickers) to set `textInputAction:` |
| `numeric_input_validation` | `ERROR` | `lib/features/**`, `lib/navigation/**` | Requires editable numeric/phone fields to configure both `inputFormatters:` and `validator:`/`errorText:` |
| `log_fields_convertible` | `ERROR` | entities, states & events | Requires every `Equatable` domain entity and BLoC/Cubit state/event to implement `LogFieldsConvertible` (`toLogFields()`) |
| `avoid_unsafe_emit_after_await` | `ERROR` | `lib/**` (`Bloc` & `Cubit`) | Disallows unguarded `emit(...)` after `await` without `safeEmit(...)` or `isClosed`/`emit.isDone` checks |
| `hardcoded_ui_strings` | `WARNING` | `lib/features/**`, `lib/navigation/**` | Flags inline string literals in `Text(...)` and `InputDecoration(labelText/hintText)` |
| `route_string_literals` | `WARNING` | `lib/features/**`, `lib/navigation/**` | Encourages `<Feature>Routes.*` / `AppRoute` over inline `context.go('/...')` strings |
| `motion_tokens` | `WARNING` | `lib/features/**`, `lib/navigation/**` | Encourages `AppMotion.*` tokens over hardcoded `Duration(...)`, `Curves.*`, and `Cubic(...)` |
| `overflow_tooltip_text` | `WARNING` | `lib/features/**`, `lib/navigation/**` | Encourages wrapping `Text(...)` with `maxLines` or truncating `overflow` in `AppOverflowTooltip` |

---

## 3. API Endpoint Registry & Dependency Hygiene

- **API Endpoint Registry Sync Rule**: Any change adding, altering, or connecting a `DataSource` to `ApiClient` MUST update [`docs/contracts/api_endpoint_registry.md`](../contracts/api_endpoint_registry.md) and the owning feature's `README.md`.
- **Latest Dependencies & Verification (`tool/check_deps.sh`)**: Follow the Strict Latest Policy on `pub.dev` (see [Platforms & Dependency Tooling](platforms.md)), keep `^X.Y.Z` bounds synced with `pubspec.lock`, and run `sh tool/check_deps.sh` after any change to `pubspec.yaml` or `packages/app_lints/pubspec.yaml`.

---

## 4. Git & Commit Rules

- **No Automatic Commits**: Never commit changes unless explicitly asked by the user.
- **Conventional Commits with Scope**: `<type>(<scope>): <short imperative summary>` (`feat`, `fix`, `refactor`, `docs`, `chore`, `test`, `ci`, `build`, `perf`).
- **Commit Per Section**: Group commits cleanly per logical feature, layer, or module.
