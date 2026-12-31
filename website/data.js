(() => {
  "use strict";

  const GH = "https://github.com/fandiidnaf/flutter-blueprint";

  window.BLUEPRINT_DATA = {
    repoUrl: GH,

    REPO_TREE: [
      {
        id: "lib-core",
        path: "lib/core/",
        tag: "14 modules",
        summary: "Shared foundation layer imported by features and navigation (never imports features/). Each subfolder ships its own README.md.",
        files: [
          { name: "bloc/", desc: "SafeEmitMixin for async Cubits avoiding emit-after-close crashes." },
          { name: "config/", desc: "AppFlavor, EnvConfig, LoggingConfig (--dart-define), and ApiHost (main, auth, assets)." },
          { name: "di/", desc: "GetIt service locator (sl) and registerCoreModule." },
          { name: "error/", desc: "NetworkException (13 types), AppFailure (LogFieldsConvertible), NetworkErrorNotifier, and safeRepositoryCall." },
          { name: "extensions/", desc: "BuildContext shortcuts (context.colorScheme, context.textTheme, context.l10n) and TextStyleExt." },
          { name: "generated/", desc: "Typed asset/font bindings generated exclusively by flutter_gen_runner." },
          { name: "logging/", desc: "AppLogger, ILogBuffer ring buffer, LogRedactor, LogPrinter, AppBlocObserver, AppUserActionTracker." },
          { name: "network/", desc: "ApiClient (Dio), ApiTimeoutProfile, ApiEnvelope (unwrapMap), interceptors/, and logging/ (cURL & stack cleaner)." },
          { name: "pagination/", desc: "Zero-dep PagedQuery (PageQuery/OffsetQuery), PagedResult.fromBatch, and AppPagingState with retry-loop guards." },
          { name: "services/", desc: "Documentation-only boundary for opt-in platform/vendor services (I<Name>Service + Noop/Impl)." },
          { name: "storage/", desc: "session/ (ISessionStore) and prefs/ (SharedPrefsStorage + PrefsKeys allow-list)." },
          { name: "theme/", desc: "AppTheme.light/dark, AppExtendedColors, AppSpacing, AppRadius, AppMotion, AppBreakpoints, ThemeModeCubit, LocaleCubit." },
          { name: "utils/", desc: "JsonParser (strict optional*/requireField), DateFormatter (incl. formatIsoDate), EmailValidator, captureRepaintBoundaryPng, AppLogger barrel." },
          { name: "widgets/", desc: "35 reusable Material 3 widgets across buttons/, feedback/, inputs/, layout/, motion/, overlays/, pagination/ plus @AppPreview." }
        ]
      },
      {
        id: "lib-features",
        path: "lib/features/",
        tag: "3 slices",
        summary: "Isolated vertical slices following Lean 3-Layer Clean Architecture (domain/, data/, presentation/, di/). Zero feature-to-feature imports.",
        files: [
          { name: "home/", desc: "Interactive showcase demonstrating Material 3 components, SegmentedTabSwitch, QuantityStepper, AppOverflowTooltip, and edge-to-edge layout." },
          { name: "example/", desc: "Full Clean Architecture slice: ExampleItem, ExampleItemModel, ExampleRemoteDataSource, ExampleRepositoryImpl, ExampleCubit, ExamplePage." },
          { name: "settings/", desc: "ThemeMode (Light/Dark/System) and Locale (en/id) controls persisted via PrefsStorage." }
        ]
      },
      {
        id: "lib-navigation",
        path: "lib/navigation/",
        tag: "GoRouter",
        summary: "Centralized declarative routing, typed AppRoute descriptors, adaptive 3-tab shell, route logging observer, and Back exit confirmation.",
        files: [
          { name: "app_router.dart", desc: "StatefulShellRoute.indexedStack master router wired to AuthSessionNotifier and AppRouteObserver." },
          { name: "config/", desc: "app_route.dart (AppRoute + NavigationContextExt), app_route_observer.dart, auth_session_notifier.dart, app_page_transitions.dart." },
          { name: "shell/", desc: "main_shell_page.dart (PopScope + exit dialog), main_shell_tab.dart, app_bottom_navigation_bar.dart, app_navigation_rail.dart." },
          { name: "routes/", desc: "Per-feature route modules: home_routes.dart, example_routes.dart, settings_routes.dart." }
        ]
      },
      {
        id: "lib-app",
        path: "lib/app.dart & main_*.dart",
        tag: "Bootstrap",
        summary: "Multi-flavor entrypoints (main_dev, main_staging, main_prod), global error handlers, ToastificationWrapper, and clamped text scaling.",
        files: [
          { name: "main_dev / staging / prod.dart", desc: "Bootstraps EnvConfig per flavor from --dart-define-from-file=.config/<env>.json." },
          { name: "di/injection.dart", desc: "App composition root calling registerCoreModule, initializing IPrefsStorage, and registering feature modules." },
          { name: "app.dart", desc: "Sets SystemUiMode.edgeToEdge, installs AppBlocObserver / FlutterError / PlatformDispatcher hooks, mounts ToastificationWrapper + _NetworkErrorToastListener." },
          { name: "l10n/", desc: "app_en.arb (template), app_id.arb, and gen-l10n output in lib/l10n/gen/." }
        ]
      },
      {
        id: "packages-lints",
        path: "packages/app_lints/",
        tag: "20 rules",
        summary: "Native Dart analysis_server_plugin enforcing architecture, Material 3 tokens, observability, overlay centralization, pagination, ApiEnvelope, form validation, and async safety.",
        files: [
          { name: "lib/main.dart", desc: "Plugin entrypoint registering 15 ERROR rules and 5 WARNING rules." },
          { name: "lib/src/rules/", desc: "20 focused AST visitor rules with path scoping and actionable correction messages." },
          { name: "test/app_lints_test.dart", desc: "31 analyzer_testing unit tests verifying positives, negatives, and exemptions." }
        ]
      },
      {
        id: "test",
        path: "test/ & integration_test/",
        tag: "120 tests",
        summary: "1:1 mirrored unit, widget, accessibility, and DI/router test pyramid plus boot integration test.",
        files: [
          { name: "test/helpers/pump_app.dart", desc: "Shared Material 3 + l10n + ToastificationWrapper harness with expectAccessibilityGuidelines." },
          { name: "test/core/", desc: "Pagination core/widgets, storage persistence, NetworkErrorNotifier, ApiEnvelope, Dio error mapper, LogRedactor, SafeEmitMixin, AppToast, overlays, motion, and inputs." },
          { name: "test/features/ & navigation/", desc: "Example slice tests, AppRouter uniqueness, AppRouteObserver, adaptive transitions, and MainShellPage PopScope tests." },
          { name: "integration_test/", desc: "End-to-end app boot smoke test for Android/iOS emulators." }
        ]
      },
      {
        id: "docs-adr",
        path: "docs/ & ADR/",
        tag: "5 ADRs",
        summary: "Long-lived engineering handbooks, API endpoint registry template, native interop guide, and numbered Architectural Decision Records.",
        files: [
          { name: "AGENTS.md", desc: "Non-negotiable operating contract for human engineers and AI coding agents." },
          { name: "docs/engineering/", desc: "architecture.md, design-system.md, rules.md, pagination.md, logging.md, platforms.md, native-interop.md, rbac.md, and testing.md." },
          { name: "docs/contracts/ & operations/", desc: "api_endpoint_registry.md, new-project-checklist.md, template-sync.md." },
          { name: "ADR/", desc: "0001 Base Stack, 0002 Motion, 0004 Observability, 0005 Platforms/Tooling, 0006 Drift & Offline Sync (opt-in)." }
        ]
      },
      {
        id: "tooling",
        path: "tool/, .config/, .github/",
        tag: "Automation",
        summary: "Flavor launch helpers, strict dependency/lockfile auditing, CI/Pages workflows, and AI skills.",
        files: [
          { name: "tool/*.sh", desc: "setup_env.sh, run.sh, check_deps.sh, sync_widget_preview_overrides.sh." },
          { name: ".config/*.example.json", desc: "Committed templates for dev, staging, and prod API hosts and logging flags." },
          { name: ".github/workflows/", desc: "ci.yml (app_lints + root analyze + test) and pages.yml (deploy website/ to GitHub Pages)." },
          { name: ".agent/skills/", desc: "6 portable AI skills: clean-arch-feature, conventional-commit, figma-slicing, flutter-docs-lookup, pubspec-upgrade, template-sync." }
        ]
      }
    ],

    CODE_TABS: [
      {
        id: "entity",
        label: "Entity",
        path: "lib/features/example/domain/entity/example_item.dart",
        note: "Pure Dart only. Implements LogFieldsConvertible so AppBlocObserver logs structured fields without leaking raw toString().",
        code: `import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';

class ExampleItem extends Equatable implements LogFieldsConvertible {
  const ExampleItem({
    required this.id,
    required this.name,
    required this.price,
    this.subtitle,
  });

  final String id;
  final String name;
  final int price;
  final String? subtitle;

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'id': id,
    'name': name,
    'price': price,
    if (subtitle != null) 'subtitle': subtitle,
  };

  @override
  List<Object?> get props => <Object?>[id, name, price, subtitle];
}`
      },
      {
        id: "model",
        label: "Model / DTO",
        path: "lib/features/example/data/model/example_item_model.dart",
        note: "DTO fields stay nullable to mirror raw JSON. Strict JsonParser.optional* catches type drift (DATA_FORMAT) and requireField enforces invariants in toEntity().",
        code: `import 'package:flutter_blueprint/core/utils/json_parser.dart';
import 'package:flutter_blueprint/features/example/domain/entity/example_item.dart';

class ExampleItemModel {
  const ExampleItemModel({this.id, this.name, this.price, this.subtitle});

  factory ExampleItemModel.fromJson(Map<String, dynamic> json) {
    return ExampleItemModel(
      id: JsonParser.optionalString(json, 'id'),
      name: JsonParser.optionalString(json, 'name'),
      price: JsonParser.optionalInt(json, 'price'),
      subtitle: JsonParser.optionalString(json, 'subtitle'),
    );
  }

  final String? id;
  final String? name;
  final int? price;
  final String? subtitle;

  ExampleItem toEntity() {
    return ExampleItem(
      id: JsonParser.requireField(id, field: 'id'),
      name: JsonParser.requireField(name, field: 'name'),
      price: JsonParser.requireField(price, field: 'price'),
      subtitle: subtitle,
    );
  }
}`
      },
      {
        id: "repo",
        label: "RepositoryImpl",
        path: "lib/features/example/data/repository/example_repository_impl.dart",
        note: "Wraps datasource calls in safeRepositoryCall(..., logger: logger) to log diagnostics and return Either<AppFailure, T> without leaking raw Dio/Dart exceptions.",
        code: `import 'package:dart_either/dart_either.dart';
import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/error/repository_helper.dart';
import 'package:flutter_blueprint/core/logging/app_logger.dart';
import 'package:flutter_blueprint/features/example/data/datasource/example_remote_datasource.dart';
import 'package:flutter_blueprint/features/example/domain/entity/example_item.dart';
import 'package:flutter_blueprint/features/example/domain/repository/example_repository.dart';

class ExampleRepositoryImpl implements ExampleRepository {
  const ExampleRepositoryImpl({required this.remoteDataSource, this.logger});

  final ExampleRemoteDataSource remoteDataSource;
  final AppLogger? logger;

  @override
  Future<Either<AppFailure, List<ExampleItem>>> fetchItems({
    ExampleScenario scenario = ExampleScenario.success,
  }) {
    return safeRepositoryCall(() async {
      final models = await remoteDataSource.fetchItems(scenario: scenario);
      return models.map((model) => model.toEntity()).toList(growable: false);
    }, logger: logger);
  }
}`
      },
      {
        id: "cubit",
        label: "Cubit",
        path: "lib/features/example/presentation/cubit/example_cubit.dart",
        note: "Mixes in SafeEmitMixin<State>, checks isClosed after await, and emits via safeEmit(...) — enforced by avoid_unsafe_emit_after_await.",
        code: `class ExampleCubit extends Cubit<ExampleState> with SafeEmitMixin<ExampleState> {
  ExampleCubit({required this.repository}) : super(const ExampleState());

  final ExampleRepository repository;

  Future<void> loadSample() => _fetch(ExampleScenario.success);

  Future<void> _fetch(ExampleScenario scenario) async {
    emit(
      state.copyWith(
        status: ExampleStatus.loading,
        clearFailure: true,
        clearSnackBarFailure: true,
      ),
    );

    final result = await repository.fetchItems(scenario: scenario);
    if (isClosed) return;
    result.fold(
      ifLeft: (failure) {
        safeEmit(state.copyWith(status: ExampleStatus.failure, failure: failure));
      },
      ifRight: (items) {
        safeEmit(
          state.copyWith(
            status: ExampleStatus.success,
            items: items,
            clearFailure: true,
          ),
        );
      },
    );
  }
}`
      },
      {
        id: "route",
        label: "Route",
        path: "lib/navigation/routes/example_routes.dart",
        note: "Typed AppRoute descriptors + helper methods keep route strings centralized and wire feature Cubits via sl<...>() inside the route builder.",
        code: `abstract final class ExampleRoutes {
  static const AppRoute example = AppRoute(
    name: 'example',
    path: '/example',
  );

  static void goExample(BuildContext context) => context.goRoute(example);

  static Future<void> pushExample(BuildContext context) =>
      context.pushRoute<void>(example);
}

final List<RouteBase> exampleRoutes = <RouteBase>[
  GoRoute(
    name: ExampleRoutes.example.name,
    path: ExampleRoutes.example.path,
    pageBuilder: (context, state) => AppPageTransitions.fadeThrough(
      key: state.pageKey,
      name: state.name,
      child: BlocProvider<ExampleCubit>(
        create: (_) => sl<ExampleCubit>(),
        child: const ExamplePage(),
      ),
    ),
  ),
];`
      }
    ],

    APP_FAILURES: [
      { type: "network", source: "connectionError / SocketException", flags: "isClientNetworkIssue", fallback: "Friendly offline prompt" },
      { type: "connectionTimeout", source: "DioExceptionType.connectionTimeout", flags: "isClientNetworkIssue, isTimeout", fallback: "Could not connect in time" },
      { type: "sendTimeout", source: "DioExceptionType.sendTimeout", flags: "isTimeout", fallback: "Sending took too long" },
      { type: "receiveTimeout", source: "receiveTimeout / transformTimeout", flags: "isTimeout", fallback: "Server reply took too long" },
      { type: "badCertificate", source: "DioExceptionType.badCertificate", flags: "—", fallback: "Secure connection unverified" },
      { type: "cancelled", source: "DioExceptionType.cancel", flags: "Suppressed from global toast", fallback: "Request cancelled" },
      { type: "unauthorized", source: "HTTP 401", flags: "Triggers onUnauthorized()", fallback: "Session expired" },
      { type: "forbidden", source: "HTTP 403", flags: "Server message priority", fallback: "Permission denied" },
      { type: "notFound", source: "HTTP 404", flags: "Server message priority", fallback: "Resource not found" },
      { type: "validation", source: "HTTP 400 / 422 / ApiEnvelope error", flags: "Server message priority", fallback: "Unexpected request error" },
      { type: "server", source: "HTTP 5xx", flags: "Status code retained", fallback: "Server currently busy" },
      { type: "parse", source: "JsonParser / ApiEnvelope mismatch", flags: "code: DATA_FORMAT", fallback: "Server data format error" },
      { type: "unexpected", source: "Fallback unknown exceptions", flags: "Logged via AppLogger", fallback: "Could not complete request" }
    ],

    FLAVOR_LOG_FLAGS: [
      { flag: "output", env: "LOG_OUTPUT", dev: "console", staging: "console", prod: "console" },
      { flag: "useColor", env: "LOG_COLOR", dev: "true", staging: "true", prod: "false" },
      { flag: "netMode", env: "NET_LOG_MODE", dev: "full", staging: "smallBodies", prod: "off" },
      { flag: "redactConsole", env: "NET_LOG_REDACT", dev: "true", staging: "true", prod: "true" },
      { flag: "printCurl", env: "NET_LOG_CURL", dev: "true", staging: "true", prod: "false" },
      { flag: "bodyLimitBytes", env: "NET_LOG_BODY_LIMIT_BYTES", dev: "16384", staging: "8192", prod: "2048" },
      { flag: "slowMs", env: "NET_LOG_SLOW_MS", dev: "800", staging: "800", prod: "1000" }
    ],

    SWATCH_MODES: {
      light: [
        { token: "colorScheme.primary", hex: "#3B5BDB", usage: "Primary brand emphasis, filled CTAs, and active focus indicators." },
        { token: "colorScheme.secondary", hex: "#0F766E", usage: "Secondary accents, tonal icon badges, and supporting UI highlights." },
        { token: "colorScheme.surface", hex: "#FFFFFF", usage: "Default card and canvas surface (paired with #F8FAFC low container)." },
        { token: "colorScheme.error", hex: "#BA1A1A", usage: "Validation messages, destructive confirmations, and error toast borders." },
        { token: "extended.success", hex: "#15803D", usage: "Positive confirmations and success toast tones (#DCFCE7 container)." },
        { token: "extended.warning", hex: "#B45309", usage: "Caution banners, offline/timeout warnings (#FEF3C7 container)." },
        { token: "extended.gradientPrimary", hex: "#4263EB", usage: "Top stop of AppHeaderBackground brand gradient." },
        { token: "extended.gradientQuaternary", hex: "#1E3299", usage: "Deep anchor stop of AppHeaderBackground preserving white text contrast." }
      ],
      dark: [
        { token: "colorScheme.primary", hex: "#B8C7FF", usage: "High-contrast cobalt accent on dark surfaces without visual bloom." },
        { token: "colorScheme.secondary", hex: "#5EEAD4", usage: "Balanced teal accent for dark tonal containers (#115E59)." },
        { token: "colorScheme.surface", hex: "#111318", usage: "Low-glare dark canvas (with #0B0D11 lowest / #171A21 low containers)." },
        { token: "colorScheme.error", hex: "#FFB4AB", usage: "Accessible error foreground inside #93000A errorContainer." },
        { token: "extended.success", hex: "#4ADE80", usage: "Clear semantic pass/saved state on dark surfaces (#14532D container)." },
        { token: "extended.warning", hex: "#FBBF24", usage: "Visible caution and timeout toast accents (#78350F container)." },
        { token: "extended.gradientPrimary", hex: "#4263EB", usage: "Consistent brand header gradient top stop in dark mode." },
        { token: "extended.gradientQuaternary", hex: "#1E3299", usage: "Deep indigo base stop maintaining crisp white foreground contrast." }
      ]
    },

    WIDGET_CATALOG: [
      { name: "AppButton", category: "buttons", file: "buttons/app_button.dart", desc: "Standard M3 button (.filled, .outlined, .tonal, .text) with tones, AppButtonSize, AppAnimatedPress, and layout-preserving isLoading." },
      { name: "AppAdaptiveButtonRow", category: "buttons", file: "buttons/app_adaptive_button_row.dart", desc: "Equal-width button row that automatically stacks vertically when labels or 2.0x text scaling would wrap." },
      { name: "AppAdaptiveText", category: "buttons", file: "buttons/app_adaptive_text.dart", desc: "Intrinsic-safe hybrid single-line scale-down (0.85x) with multi-line fallback before truncation." },
      { name: "AppToast", category: "feedback", file: "feedback/app_toast.dart", desc: "Top-floating M3 toast backed by toastification (maxToastLimit: 1, swipe-to-dismiss, showPersistent, showFailure)." },
      { name: "AppErrorView", category: "feedback", file: "feedback/app_error_view.dart", desc: "Calm .page / .inline M3 error card with displayCode, live-region semantics, retry CTA, and showAppErrorSnackBar delegate." },
      { name: "AppEmptyView", category: "feedback", file: "feedback/app_empty_view.dart", desc: "Centered empty state with Assets.illustrations.empty, LayoutBuilder + flattened ListView for pull-to-refresh." },
      { name: "AppShimmer", category: "feedback", file: "feedback/app_shimmer.dart", desc: "Reduced-motion-aware animated loading sweep plus AppShimmerBox skeleton helper." },
      { name: "AppOverflowTooltip", category: "feedback", file: "feedback/app_overflow_tooltip.dart", desc: "Conditional OverlayPortal floating tooltip showing full text on hover/long-press only when didExceedMaxLines is true." },
      { name: "AppTextFormField", category: "inputs", file: "inputs/app_text_form_field.dart", desc: "Shared M3 TextFormField (.search, .compact) unifying states, showErrorText/hasError, read-only display guard, unfocus-on-tap-outside, clear button, and password toggle." },
      { name: "AppCheckboxTile", category: "inputs", file: "inputs/app_checkbox_tile.dart", desc: "Animated M3 rounded-square checkbox tile with tinted active container, reduced-motion transitions, and >= 48dp interactive target." },
      { name: "FormErrorScrollHelper", category: "inputs", file: "inputs/form_error_scroll_helper.dart", desc: "Post-frame auto-scroll & focus helper revealing off-screen validation errors smoothly without jumping visible fields." },
      { name: "QuantityStepper", category: "inputs", file: "inputs/quantity_stepper.dart", desc: "Compact -, editable numeric field (maxQuantity guard), and + control." },
      { name: "SegmentedTabSwitch", category: "inputs", file: "inputs/segmented_tab_switch.dart", desc: "2+ option pill tab switcher with SemanticsRole.tabBar / tab accessibility and action tracking." },
      { name: "ResponsiveBuilder", category: "layout", file: "layout/responsive_builder.dart", desc: "LayoutBuilder brancher for M3 compact (<600dp), medium (600-839dp), and expanded (>=840dp) window classes." },
      { name: "AppHeaderBackground", category: "layout", file: "layout/app_header_background.dart", desc: "Edge-to-edge top gradient backdrop (mintSky, skyBlue, brand) across compact/medium/tall sizes." },
      { name: "AppStickyActionBottomBar", category: "layout", file: "layout/app_sticky_action_bottom_bar.dart", desc: "Top-rounded sticky confirmation bar hosting a full-width AppButton.filled inside SafeArea(top: false)." },
      { name: "AppVersionFooter", category: "layout", file: "layout/app_version_footer.dart", desc: "Flavor-aware app-version footer (<appTitle> v<version> (<build>) · <flavor> on non-prod builds)." },
      { name: "AppDashedDivider", category: "layout", file: "layout/app_dashed_divider.dart", desc: "Horizontal dashed hairline divider styled via M3 outline tokens." },
      { name: "TabPlaceholderView", category: "layout", file: "layout/tab_placeholder_view.dart", desc: "Adaptive M3 placeholder card used across scaffolded feature screens." },
      { name: "AppAnimatedChevron", category: "motion", file: "motion/app_animated_chevron.dart", desc: "Reduced-motion-aware 180-degree rotating chevron for sheet pickers and accordions." },
      { name: "AppAnimatedCounter", category: "motion", file: "motion/app_animated_counter.dart", desc: "Smooth numeric tween built on AppMotion tokens and reduced-motion fallbacks." },
      { name: "AppAnimatedEntrance", category: "motion", file: "motion/app_animated_entrance.dart", desc: "One-shot fade + slide entrance with stagger capped at maxStaggerIndex (4)." },
      { name: "AppAnimatedPress", category: "motion", file: "motion/app_animated_press.dart", desc: "Tactile 0.97 press-scale wrapper with zero tap delay." },
      { name: "AppAnimatedSwitcher", category: "motion", file: "motion/app_animated_switcher.dart", desc: "Snappy AnimatedSwitcher supporting fade, fadeSlide, and fadeScale styles." },
      { name: "AppGleamBadge", category: "motion", file: "motion/app_gleam_badge.dart", desc: "Animated pill badge with periodic subtle scale pulse and diagonal gleam sweep (reduced-motion static fallback)." },
      { name: "AppStaggeredDotsWave", category: "motion", file: "motion/app_staggered_dots_wave.dart", desc: "Pure-Flutter 5-bar staggered loading wave with reduced-motion static fallback." },
      { name: "AppBottomSheet", category: "overlays", file: "overlays/app_bottom_sheet.dart", desc: "showAppBottomSheet & AppBottomSheet with 16dp top corners, 4dp accent bar, header semantics, and SafeArea(top: false)." },
      { name: "AppSelectionBottomSheet", category: "overlays", file: "overlays/app_selection_bottom_sheet.dart", desc: "Single-select / searchable picker sheet with shimmer loading, pull-to-refresh, and inline retry states." },
      { name: "AppDialog", category: "overlays", file: "overlays/app_dialog.dart", desc: "showAppDialog / Confirm / Info with fade+scale transition, scroll-safe body, and AppAdaptiveButtonRow." },
      { name: "AppExitConfirmationDialog", category: "overlays", file: "overlays/app_exit_confirmation_dialog.dart", desc: "Neutral exit confirmation dialog triggered by MainShellPage PopScope on the Home tab." },
      { name: "AppLoadingDialog", category: "overlays", file: "overlays/app_loading_dialog.dart", desc: "Blocking loader (runWithAppLoadingDialog / AppLoadingDialogListener) removing its exact RawDialogRoute safely on redirects." },
      { name: "AppPagedListView", category: "pagination", file: "pagination/app_paged_list_view.dart", desc: "Controller-free paginated ListView.separated consuming AppPagingState<T> with refresh, threshold load-more, empty/error states, and retry guard." },
      { name: "AppPaginationFooter", category: "pagination", file: "pagination/app_pagination_footer.dart", desc: "Standalone load-more spinner, inline error retry, and optional end-of-list caption." },
      { name: "SliverPagedFooter", category: "pagination", file: "pagination/sliver_paged_footer.dart", desc: "Sliver adapter wrapping AppPaginationFooter for CustomScrollView and SliverGrid layouts." },
      { name: "AppNetworkImage & @AppPreview", category: "root", file: "app_network_image.dart, widget_preview.dart", desc: "Cached network image wrapper (custom placeholder/errorWidget slots) plus themed, localized @AppPreview wrapper." }
    ],

    LINT_RULES: [
      {
        name: "architecture_imports",
        severity: "ERROR",
        summary: "Prevents Clean Architecture boundary violations: Domain cannot import Flutter/Dio/GetIt/Data; Presentation cannot import Data; features cannot cross-import.",
        bad: "// lib/features/orders/presentation/orders_page.dart\nimport 'package:flutter_blueprint/features/orders/data/order_model.dart';",
        good: "// Depend strictly on Domain entities & interfaces\nimport 'package:flutter_blueprint/features/orders/domain/entity/order.dart';"
      },
      {
        name: "restricted_imports",
        severity: "ERROR",
        summary: "Restricts get_it to DI/navigation/main_*.dart, dio to lib/core/network/, and toastification to lib/core/widgets/feedback/ and lib/app.dart.",
        bad: "import 'package:toastification/toastification.dart';",
        good: "import 'package:flutter_blueprint/core/widgets/feedback/app_toast.dart';"
      },
      {
        name: "hardcoded_ui_colors",
        severity: "ERROR",
        summary: "Blocks Color(0x...), Colors.* (except transparent), and CupertinoColors.* in lib/features/** and lib/navigation/**.",
        bad: "Container(color: Color(0xFF3B5BDB))",
        good: "Container(color: context.colorScheme.primary)"
      },
      {
        name: "hardcoded_font_sizes",
        severity: "ERROR",
        summary: "Blocks magic fontSize literals inside TextStyle constructors or .copyWith(fontSize: ...) in feature and navigation UI.",
        bad: "Text('Total', style: TextStyle(fontSize: 18))",
        good: "Text('Total', style: context.textTheme.titleMedium)"
      },
      {
        name: "spacing_tokens",
        severity: "ERROR",
        summary: "Enforces AppSpacing.space* tokens in EdgeInsets and childless spacer SizedBox widgets.",
        bad: "Padding(padding: EdgeInsets.all(14), child: child)",
        good: "Padding(padding: EdgeInsets.all(AppSpacing.space200), child: child)"
      },
      {
        name: "radius_tokens",
        severity: "ERROR",
        summary: "Enforces AppRadius.* tokens in BorderRadius.circular(...) and Radius.circular(...).",
        bad: "BorderRadius.circular(11)",
        good: "BorderRadius.circular(AppRadius.medium)"
      },
      {
        name: "avoid_single_child_scroll_view_column",
        severity: "ERROR",
        summary: "Blocks vertical SingleChildScrollView wrapping Column (directly or via Padding/Center/Align/SafeArea/ConstrainedBox); prefer lazy ListView or CustomScrollView.",
        bad: "SingleChildScrollView(child: Column(children: items))",
        good: "ListView(padding: EdgeInsets.all(AppSpacing.space200), children: items)"
      },
      {
        name: "avoid_nested_scroll_column_or_width_wrapper",
        severity: "ERROR",
        summary: "Blocks ListView(Column), outer Center/Align/width-ConstrainedBox wrapping ListView, and SliverFillRemaining(hasScrollBody: false) Column without MainAxisSize.min.",
        bad: "SliverFillRemaining(\n  hasScrollBody: false,\n  child: Column(children: items),\n)",
        good: "SliverFillRemaining(\n  hasScrollBody: false,\n  child: Center(\n    child: Column(\n      mainAxisSize: MainAxisSize.min,\n      children: items,\n    ),\n  ),\n)"
      },
      {
        name: "avoid_raw_logging_calls",
        severity: "ERROR",
        summary: "Blocks raw print(...), debugPrint*(...), and import 'dart:developer' outside lib/core/logging/ so logs pass through AppLogger redaction.",
        bad: "debugPrint('Login response: $payload');",
        good: "logger.debug('Login succeeded', fields: {'user_id': user.id});"
      },
      {
        name: "avoid_raw_modals_and_snackbars",
        severity: "ERROR",
        summary: "Blocks raw SnackBar, ScaffoldMessenger, .showSnackBar, and .hideCurrentSnackBar everywhere in lib/**, and blocks raw modals outside core/widgets and core/theme.",
        bad: "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));",
        good: "AppToast.show(context, message: context.l10n.saved, tone: AppToastTone.success);"
      },
      {
        name: "log_fields_convertible",
        severity: "ERROR",
        summary: "Requires every Equatable domain entity and BLoC/Cubit state or event to implement LogFieldsConvertible (toLogFields()).",
        bad: "class ExampleItem extends Equatable { ... }",
        good: "class ExampleItem extends Equatable implements LogFieldsConvertible {\n  @override\n  Map<String, Object?> toLogFields() => {'id': id, 'name': name};\n}"
      },
      {
        name: "avoid_unsafe_emit_after_await",
        severity: "ERROR",
        summary: "Disallows unguarded emit(...) after await or inside async callbacks without SafeEmitMixin.safeEmit(...) or isClosed / emit.isDone checks.",
        bad: "final result = await repo.getItems();\nemit(state.copyWith(items: result));",
        good: "final result = await repo.getItems();\nsafeEmit(state.copyWith(items: result));"
      },
      {
        name: "prefer_api_envelope",
        severity: "ERROR",
        summary: "Blocks duplicated _unwrap / _unwrapObject / _unwrapData / _asMap helpers and raw ['data'] indexing in datasources and lib/core/network/ (except api_envelope.dart).",
        bad: "dynamic _unwrap(Map<String, dynamic> body) => body['data'];",
        good: "final payload = ApiEnvelope.unwrapMap(response.data);"
      },
      {
        name: "text_field_input_action",
        severity: "ERROR",
        summary: "Requires editable AppTextFormField and TextFormField widgets (excluding .search, .compact, readOnly, or onTap pickers) to set textInputAction explicitly.",
        bad: "AppTextFormField(controller: emailController, labelText: l10n.email)",
        good: "AppTextFormField(\n  controller: emailController,\n  labelText: l10n.email,\n  textInputAction: TextInputAction.next,\n)"
      },
      {
        name: "numeric_input_validation",
        severity: "ERROR",
        summary: "Requires editable numeric or phone fields (TextInputType.number, .phone, .numberWithOptions) to define non-empty inputFormatters and a validator or errorText.",
        bad: "AppTextFormField(keyboardType: TextInputType.phone, textInputAction: TextInputAction.done)",
        good: "AppTextFormField(\n  keyboardType: TextInputType.phone,\n  textInputAction: TextInputAction.done,\n  inputFormatters: AppTextFormField.phoneInputFormatters,\n  validator: validatePhone,\n)"
      },
      {
        name: "hardcoded_ui_strings",
        severity: "WARNING",
        summary: "Flags untranslated user-facing string literals in Text(...) and InputDecoration(labelText/hintText).",
        bad: "Text('Save changes')",
        good: "Text(context.l10n.commonSave)"
      },
      {
        name: "route_string_literals",
        severity: "WARNING",
        summary: "Discourages raw '/path' literals inside context.go/push calls in favor of typed <Feature>Routes helpers and AppRoute descriptors.",
        bad: "context.go('/settings')",
        good: "SettingsRoutes.goSettings(context)"
      },
      {
        name: "motion_tokens",
        severity: "WARNING",
        summary: "Flags ad-hoc Duration(...) and Curves.* literals so transitions honor AppMotion tokens and reduced motion.",
        bad: "AnimatedOpacity(duration: Duration(milliseconds: 220), ...)",
        good: "AnimatedOpacity(\n  duration: AppMotion.resolveDuration(context, AppMotion.medium),\n  curve: AppMotion.standard,\n  ...\n)"
      },
      {
        name: "overflow_tooltip_text",
        severity: "WARNING",
        summary: "Highlights ellipsized single-line Text widgets so dynamic labels use AppOverflowTooltip for accessibility and hover/long-press clarity.",
        bad: "Text(label, overflow: TextOverflow.ellipsis, maxLines: 1)",
        good: "AppOverflowTooltip(text: label)"
      },
      {
        name: "prefer_app_paged_list_view",
        severity: "WARNING",
        summary: "Flags manual NotificationListener<ScrollNotification> or ListView.builder/separated referencing paging flags (hasMore, isLoadingMore, loadMore, onLoadMore).",
        bad: "NotificationListener<ScrollNotification>(onNotification: (_) => false, child: list)",
        good: "AppPagedListView<Item>(state: state, onLoadMore: cubit.loadMore, itemBuilder: ...)"
      }
    ],

    ADR_INDEX: [
      { id: "ADR-0001", title: "Base Architecture, Core Stack, M3 Design System, and Tooling", status: "Accepted", href: `${GH}/blob/main/ADR/0001-base-architecture-and-stack.md` },
      { id: "ADR-0002", title: "Motion & Animation System (AppMotion & AppPageTransitions.adaptive)", status: "Accepted", href: `${GH}/blob/main/ADR/0002-motion-and-animation-system.md` },
      { id: "ADR-0004", title: "Structured Observability, Redacted Log Buffer & Developer Logging", status: "Accepted", href: `${GH}/blob/main/ADR/0004-observability-and-logging.md` },
      { id: "ADR-0005", title: "Android Modern Gradle (newDsl / builtInKotlin), iOS SPM & Dependency Hygiene", status: "Accepted", href: `${GH}/blob/main/ADR/0005-android-built-in-kotlin-ios-spm-and-tooling.md` },
      { id: "ADR-0006", title: "Opt-In Drift Local SQLite & Modular Offline Sync Pattern", status: "Reference", href: `${GH}/blob/main/ADR/0006-drift-local-database-and-offline-sync.md` }
    ],

    DOCS_INDEX: [
      { path: "AGENTS.md", group: "Contract", desc: "Non-negotiable rules, architecture contract, and verification commands for humans and AI agents." },
      { path: "docs/engineering/architecture.md", group: "Engineering", desc: "Lean 3-Layer Clean Architecture, DataSource/Repository flow, DI, networking, and flavors." },
      { path: "docs/engineering/design-system.md", group: "Engineering", desc: "M3 ColorScheme, AppExtendedColors, spacing/radius/motion, overlays, toasts, a11y, and @AppPreview." },
      { path: "docs/engineering/rules.md", group: "Engineering", desc: "Naming, file modularization, back icon & money rounding policy, 20 app_lints rules, API registry sync, and Git workflow." },
      { path: "docs/engineering/pagination.md", group: "Engineering", desc: "Zero-dependency PageQuery/OffsetQuery, PagedResult, AppPagingState, AppPagedListView, and SliverPagedFooter guide." },
      { path: "docs/engineering/logging.md", group: "Engineering", desc: "AppLogger, LogRedactor, ILogBuffer, observers, and NetworkLoggingInterceptor guide." },
      { path: "docs/engineering/platforms.md", group: "Engineering", desc: "Android AGP 9 security defaults, iOS SPM compatibility, and tool/check_deps.sh hygiene." },
      { path: "docs/engineering/native-interop.md", group: "Engineering", desc: "Opt-in jnigen (Kotlin) & ffigen (Swift) architecture, folder layout, testing, and SPM/UIScene caveats." },
      { path: "docs/engineering/rbac.md", group: "Engineering", desc: "Opt-in declarative capability-based RBAC pattern (AppRole, UserPermission, AccessControl, PermissionGate, RoutePermissionGuard)." },
      { path: "docs/engineering/testing.md", group: "Engineering", desc: "Unit, widget, a11y gates, E2E integration tests, app_lints tests, and native Android/iOS checks." },
      { path: "docs/contracts/api_endpoint_registry.md", group: "Contracts", desc: "Code-verified endpoint registry template mapping UI -> Cubit -> Repository -> DataSource -> ApiHost." },
      { path: "docs/operations/new-project-checklist.md", group: "Operations", desc: "Step-by-step guide to bootstrap a new production app from this template." },
      { path: "docs/operations/template-sync.md", group: "Operations", desc: "Safe read-only workflow for porting generalizable improvements back into flutter-blueprint." }
    ],

    CHANGELOG_ITEMS: [
      {
        version: "v1.4.0",
        date: "2026-12-31",
        summary: "Added zero-dep pagination core & widgets (PagedQuery, PagedResult, AppPagingState, AppPagedListView, AppPaginationFooter, SliverPagedFooter, pagination.md), AppCheckboxTile, AppGleamBadge, ApiEnvelope.unwrapMap, AppTextFormField error/read-only guards, AppNetworkImage custom slots, Duration.zero AnimatedSize guard, prefer_api_envelope + prefer_app_paged_list_view lints (18 -> 20 rules), sort_pub_dependencies, dio ^5.12.0, BackButton/Money Rounding rules, and ADR-0005 upstream resolution note."
      },
      {
        version: "v1.3.0",
        date: "2026-12-25",
        summary: "Added AppStaggeredDotsWave, blocking AppLoadingDialog (redirect-safe removeRoute), flavor-aware AppVersionFooter, DateFormatter.formatIsoDate, conditional Android release signing template (key.properties.example), opt-in docs/engineering/rbac.md guide, and aligned logging.md + ADR-0004 flags."
      },
      {
        version: "v1.2.0",
        date: "2026-12-24",
        summary: "Added PrefsStorage (shared_preferences) + Theme/Locale persistence, split timeout/error types, NetworkErrorNotifier, ApiTimeoutProfile, ApiEnvelope, expanded LogRedactor keys, AppToast (toastification) replacing AppSnackBar, reactive AppSelectionBottomSheet (shimmer/retry/refresh), MainShellPage exit confirmation dialog, tightened app_lints rules, ADR-0006, and native-interop.md."
      },
      {
        version: "v1.1.0",
        date: "2026-12-18",
        summary: "Ported structured observability pipeline (AppLogger, ILogBuffer, LogRedactor, AppBlocObserver, AppRouteObserver, AppUserActionTracker), modular Dio interceptors/logging, SafeEmitMixin, EmailValidator, overlays/shimmer/form error scroll, expanded app_lints from 11 to 18 rules, tool/check_deps.sh, ADR-0004, ADR-0005, and api_endpoint_registry.md."
      },
      {
        version: "v1.0.1",
        date: "2026-12-15",
        summary: "Upgraded Gradle wrapper to 9.9.4-all (GHSA-586q-8676-p43g) and AGP 9.5.3 with android.newDsl=true and android.builtInKotlin=true; refreshed core package lockfiles."
      },
      {
        version: "v1.0.0",
        date: "2026-12-14",
        summary: "Initial baseline extracted from pesantrenqu-mpos-mobile-v2: Lean 3-Layer Clean Architecture, Material 3 Light/Dark palette, gen-l10n (en/id), adaptive GoRouter shell, 3 flavors, 11 custom lints, and 6 portable AI skills."
      }
    ]
  };
})();
