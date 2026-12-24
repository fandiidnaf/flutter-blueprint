(() => {
  "use strict";

  const REPO_TREE = [
    {
      id: "lib-core",
      path: "lib/core/",
      tag: "Foundation",
      summary: "Framework-level primitives shared across every feature: flavor config, Dio network client, error mapping, storage, M3 tokens, reusable widgets, and motion wrappers.",
      files: [
        { name: "bloc/ & config/", desc: "SafeEmitMixin for async Cubits, AppFlavor, EnvConfig, LoggingConfig, and typed ApiHost (main, auth, assets)." },
        { name: "di/ & error/", desc: "get_it service locator, AppFailure (split timeouts/badCertificate), NetworkErrorNotifier, and safeRepositoryCall." },
        { name: "logging/", desc: "AppLogger, ILogBuffer ring buffer, LogRedactor, AppBlocObserver, and AppUserActionTracker." },
        { name: "network/", desc: "ApiClient (Dio), ApiTimeoutProfile, ApiEnvelope, modular interceptors/, and logging/ (cURL & stack cleaner)." },
        { name: "storage/", desc: "session/ (ISessionStore) and prefs/ (SharedPrefsStorage + PrefsKeys allow-list) backing ThemeMode & Locale." },
        { name: "theme/", desc: "AppTheme.light/dark (reduced-motion PageTransitionsTheme), AppExtendedColors, AppSpacing, AppRadius, AppMotion." },
        { name: "widgets/", desc: "AppButton, AppToast (toastification), AppBottomSheet, AppSelectionBottomSheet (shimmer/retry), AppExitConfirmationDialog." },
        { name: "utils/", desc: "JsonParser, EmailValidator, captureRepaintBoundaryPng, CurrencyFormatter, DateFormatter, and AppLogger barrel." }
      ]
    },
    {
      id: "lib-features",
      path: "lib/features/",
      tag: "3-Layer Modules",
      summary: "Vertical product capabilities isolated inside home/, example/, and settings/. Each feature owns data/, domain/, and presentation/ with zero cross-feature imports.",
      files: [
        { name: "home/", desc: "Main landing screen displaying active flavor banner, theme controls, and blueprint entrypoints." },
        { name: "example/", desc: "Complete Lean 3-Layer reference feature (DTO, JsonParser, IExampleRepository, Cubit, Page, and tests)." },
        { name: "settings/", desc: "ThemeMode (Light / Dark / System) and Locale (en / id) switches backed by Cubits." }
      ]
    },
    {
      id: "lib-navigation",
      path: "lib/navigation/",
      tag: "GoRouter",
      summary: "Centralized declarative routing, typed AppRoute constants, AuthSessionNotifier refresh stream, page transitions, and adaptive MainShellPage.",
      files: [
        { name: "app_router.dart", desc: "StatefulShellRoute navigation tree, AppRouteObserver, and route guards wired to AuthSessionNotifier." },
        { name: "config/", desc: "AppRoute contracts, AppRouteObserver, AuthSessionNotifier, and AppPageTransitions (adaptive, fadeThrough, slideFade)." },
        { name: "shell/main_shell_page.dart", desc: "Responsive scaffold switching between AppBottomNavigationBar (<600dp) and collapsed/extended AppNavigationRail (>=600dp)." }
      ]
    },
    {
      id: "packages-lints",
      path: "packages/app_lints/",
      tag: "18 Rules",
      summary: "Standalone Dart analyzer plugin enforcing Clean Architecture boundaries, M3 design tokens, observability, overlay centralization, and form/async safety.",
      files: [
        { name: "lib/main.dart", desc: "Plugin entrypoint registering 14 ERROR rules and 4 WARNING rules." },
        { name: "lib/src/rules/", desc: "18 visitor rules covering architecture, tokens, logging, modals, form fields, async emit safety, and scroll invariants." },
        { name: "test/", desc: "27 automated unit tests verifying true positives and zero false negatives." }
      ]
    },
    {
      id: "test",
      path: "test/",
      tag: "100 Tests",
      summary: "Multi-layer verification pyramid covering storage persistence, logging/network/error unit tests, AppToast/overlay widgets, accessibility checks, and DI/router tests.",
      files: [
        { name: "core/", desc: "PrefsStorage, Theme/Locale persistence, NetworkErrorNotifier, ApiEnvelope, LogRedactor, SafeEmitMixin, AppToast, and overlays." },
        { name: "features/", desc: "HomePage, ExampleCubit/ExamplePage, and Settings interaction tests." },
        { name: "navigation/", desc: "AppRouter unique routes, AppRouteObserver, AppPageTransitions, and MainShellPage PopScope exit confirmation." },
        { name: "integration_test/ / helpers/", desc: "Pump helpers with ToastificationWrapper + Localization/Theme harness and full dependency graph boot checks." }
      ]
    },
    {
      id: "docs-adr",
      path: "docs/ & ADR/",
      tag: "Engineering Specs",
      summary: "Long-lived engineering handbooks, API endpoint registry, native interop guide, and Architecture Decision Records explaining why tradeoffs were chosen.",
      files: [
        { name: "AGENTS.md", desc: "Single source of truth for human developers and AI agents working inside the repo." },
        { name: "docs/engineering/", desc: "architecture.md, design-system.md, rules.md, logging.md, platforms.md, native-interop.md, and testing.md." },
        { name: "docs/contracts/ & operations/", desc: "api_endpoint_registry.md template, new-project-checklist.md, and template-sync.md." },
        { name: "ADR/", desc: "Numbered ADRs covering Clean Architecture (0001), Motion (0002), Observability (0004), Android/iOS/Tooling (0005), and Drift/Sync (0006)." }
      ]
    },
    {
      id: "agent-skills",
      path: ".agent/skills/ & .config/",
      tag: "Automation",
      summary: "Environment flavor definitions, GitHub Actions CI/Pages workflows, dependency audit scripts, and general AI skills for clean feature delivery.",
      files: [
        { name: ".agent/skills/", desc: "clean-arch-feature, conventional-commit, figma-slicing, flutter-docs-lookup, pubspec-upgrade, template-sync." },
        { name: ".config/", desc: "dev.json, staging.json, and prod.json API host & environment templates." },
        { name: ".github/workflows/", desc: "ci.yml (analyze + lint tests + flutter test) and pages.yml (automated documentation deployment)." },
        { name: "tool/*.sh", desc: "run.sh flavor launcher, check_deps.sh lockfile/override auditor, and sync_widget_preview_overrides.sh." }
      ]
    }
  ];

  const LINT_RULES = [
    {
      name: "architecture_imports",
      severity: "ERROR",
      summary: "Prevents Clean Architecture boundary violations: Domain cannot depend on Flutter or Data; Presentation cannot import Data directly; features cannot cross-import another feature.",
      bad: "// lib/features/orders/presentation/orders_page.dart\nimport 'package:app/features/orders/data/order_dto.dart';",
      good: "// Depend strictly on Domain entities & interfaces\nimport 'package:app/features/orders/domain/order.dart';"
    },
    {
      name: "restricted_imports",
      severity: "ERROR",
      summary: "Restricts get_it to DI/navigation/main_*.dart, dio to core/network/, and toastification to core/widgets/feedback/ and app.dart (use AppToast instead).",
      bad: "import 'package:toastification/toastification.dart';",
      good: "import 'package:flutter_blueprint/core/widgets/feedback/app_toast.dart';"
    },
    {
      name: "hardcoded_ui_colors",
      severity: "ERROR",
      summary: "Disallows raw Color(0x...) or Colors.* literals in lib/ (outside theme files) so Light and Dark modes stay consistent and WCAG AA checked.",
      bad: "Container(color: Color(0xFF2B44B3))",
      good: "Container(color: context.colorScheme.primary)"
    },
    {
      name: "hardcoded_font_sizes",
      severity: "ERROR",
      summary: "Bans magic numeric fontSize literals inside TextStyle constructors so typography scales cohesively with ThemeData.textTheme.",
      bad: "Text('Total', style: TextStyle(fontSize: 18))",
      good: "Text('Total', style: context.textTheme.titleMedium)"
    },
    {
      name: "spacing_tokens",
      severity: "ERROR",
      summary: "Requires standardized AppSpacing constants in EdgeInsets and SizedBox gaps instead of arbitrary numbers like 13.0 or 17.0.",
      bad: "Padding(padding: EdgeInsets.all(14), child: child)",
      good: "Padding(padding: EdgeInsets.all(AppSpacing.space200), child: child)"
    },
    {
      name: "radius_tokens",
      severity: "ERROR",
      summary: "Enforces AppRadius tokens in BorderRadius.circular(...) so cards, inputs, sheets, and buttons share uniform corner geometry.",
      bad: "BorderRadius.circular(11)",
      good: "BorderRadius.circular(AppRadius.medium)"
    },
    {
      name: "avoid_single_child_scroll_view_column",
      severity: "ERROR",
      summary: "Blocks vertical SingleChildScrollView wrapping Column (directly or via Padding/Center/Align/SafeArea/ConstrainedBox); requires lazy ListView or CustomScrollView.",
      bad: "SingleChildScrollView(child: Column(children: items))",
      good: "ListView(padding: EdgeInsets.all(AppSpacing.space200), children: items)"
    },
    {
      name: "avoid_nested_scroll_column_or_width_wrapper",
      severity: "ERROR",
      summary: "Blocks ListView(Column), outer Center/Align/width-ConstrainedBox wrapping ListView, and SliverFillRemaining(hasScrollBody: false) Column without MainAxisSize.min.",
      bad: "SliverFillRemaining(hasScrollBody: false, child: Column(children: items))",
      good: "SliverFillRemaining(\n  hasScrollBody: false,\n  child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: items)),\n)"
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
      summary: "Requires every Equatable domain entity and BLoC/Cubit state or event to implement LogFieldsConvertible (toLogFields()) for structured redacted telemetry.",
      bad: "class ExampleItem extends Equatable { ... }",
      good: "class ExampleItem extends Equatable implements LogFieldsConvertible {\n  @override\n  Map<String, Object?> toLogFields() => {'id': id, 'title': title};\n}"
    },
    {
      name: "avoid_unsafe_emit_after_await",
      severity: "ERROR",
      summary: "Disallows unguarded emit(...) after await or inside async callbacks without SafeEmitMixin.safeEmit(...) or isClosed / emit.isDone checks.",
      bad: "final result = await repo.getItems();\nemit(state.copyWith(items: result));",
      good: "final result = await repo.getItems();\nsafeEmit(state.copyWith(items: result));"
    },
    {
      name: "text_field_input_action",
      severity: "ERROR",
      summary: "Requires editable AppTextFormField and TextFormField widgets (excluding .search, .compact, readOnly, or onTap pickers) to set an explicit textInputAction.",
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
      summary: "Catches untranslated user-facing string literals in Text widgets so screens stay wired to context.l10n.",
      bad: "Text('Save changes')",
      good: "Text(context.l10n.saveChanges)"
    },
    {
      name: "route_string_literals",
      severity: "WARNING",
      summary: "Discourages raw '/path' literals inside context.go/push calls in favor of typed <Feature>Routes helpers and AppRoute descriptors.",
      bad: "context.go('/settings')",
      good: "SettingsRoutes.goRoot(context)"
    },
    {
      name: "motion_tokens",
      severity: "WARNING",
      summary: "Flags ad-hoc Duration(milliseconds: ...) and Curves.* in animated widgets so transitions honor AppMotion tokens and reduced motion.",
      bad: "AnimatedOpacity(duration: Duration(milliseconds: 220), ...)",
      good: "AnimatedOpacity(\n  duration: AppMotion.resolveDuration(context, AppMotion.medium),\n  curve: AppMotion.standard,\n  ...\n)"
    },
    {
      name: "overflow_tooltip_text",
      severity: "WARNING",
      summary: "Highlights ellipsized single-line Text widgets so dynamic labels use AppOverflowTooltip for accessibility and hover/long-press clarity.",
      bad: "Text(label, overflow: TextOverflow.ellipsis, maxLines: 1)",
      good: "AppOverflowTooltip(text: label)"
    }
  ];

  const SWATCH_MODES = {
    light: [
      { token: "colorScheme.primary", hex: "#4263EB", usage: "Primary brand emphasis, filled CTA buttons, active focus indicators." },
      { token: "colorScheme.surface", hex: "#FAF9F6", usage: "Default page ground with low visual glare for sustained reading." },
      { token: "extended.gradientPrimary", hex: "#4263EB", usage: "Top stop of AppHeaderBackground, paired with 100% crisp white text (>= 4.5:1 AA)." },
      { token: "extended.gradientQuaternary", hex: "#1E3299", usage: "Deep indigo gradient base anchor ensuring AA legibility across header text." },
      { token: "extended.success", hex: "#067647", usage: "Positive transaction confirmations, verified CI states, and non-error banners." },
      { token: "colorScheme.error", hex: "#B42318", usage: "Validation messages, destructive confirmations, and network failure views." }
    ],
    dark: [
      { token: "colorScheme.primary", hex: "#93AEFF", usage: "High-contrast cobalt accent on dark ink grounds without bloom." },
      { token: "colorScheme.surface", hex: "#0E1117", usage: "Low-glare dark ground supporting long engineering workflows." },
      { token: "extended.gradientPrimary", hex: "#4263EB", usage: "Retains brand header identity while staying calibrated for white foreground text." },
      { token: "extended.gradientQuaternary", hex: "#1E3299", usage: "Deep anchor stop preserving consistent contrast across dark viewports." },
      { token: "extended.success", hex: "#47CD89", usage: "Clear semantic pass/healthy state readable on dark surfaces." },
      { token: "colorScheme.error", hex: "#F97066", usage: "Accessible error callouts and inline validation feedback in dark mode." }
    ]
  };

  let activeRepoId = REPO_TREE[0].id;
  let activeLintFilter = "all";
  let activeLintName = LINT_RULES[0].name;

  function renderRepoExplorer() {
    const treeEl = document.getElementById("repo-tree");
    const detailEl = document.getElementById("repo-detail");
    if (!treeEl || !detailEl) return;

    treeEl.innerHTML = "";
    REPO_TREE.forEach((node) => {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "tree-node" + (node.id === activeRepoId ? " is-selected" : "");
      btn.setAttribute("role", "option");
      btn.setAttribute("aria-selected", String(node.id === activeRepoId));

      const nameSpan = document.createElement("span");
      nameSpan.className = "tree-node-name";
      nameSpan.textContent = node.path;

      const tagSpan = document.createElement("span");
      tagSpan.className = "tree-node-tag";
      tagSpan.textContent = node.tag;

      btn.appendChild(nameSpan);
      btn.appendChild(tagSpan);
      btn.addEventListener("click", () => {
        activeRepoId = node.id;
        renderRepoExplorer();
      });
      treeEl.appendChild(btn);
    });

    const selected = REPO_TREE.find((n) => n.id === activeRepoId) || REPO_TREE[0];
    detailEl.innerHTML = "";

    const pathEl = document.createElement("h3");
    pathEl.className = "detail-path";
    pathEl.textContent = selected.path;

    const sumEl = document.createElement("p");
    sumEl.className = "detail-summary";
    sumEl.textContent = selected.summary;

    const listEl = document.createElement("ul");
    listEl.className = "detail-files";

    selected.files.forEach((f) => {
      const li = document.createElement("li");
      const fileName = document.createElement("span");
      fileName.className = "detail-file-path";
      fileName.textContent = f.name;

      const fileDesc = document.createElement("span");
      fileDesc.className = "detail-file-desc";
      fileDesc.textContent = f.desc;

      li.appendChild(fileName);
      li.appendChild(fileDesc);
      listEl.appendChild(li);
    });

    detailEl.appendChild(pathEl);
    detailEl.appendChild(sumEl);
    detailEl.appendChild(listEl);
  }

  function renderSwatches(mode) {
    const tbody = document.getElementById("swatch-tbody");
    if (!tbody) return;
    const rows = SWATCH_MODES[mode] || SWATCH_MODES.light;
    tbody.innerHTML = "";

    rows.forEach((item) => {
      const tr = document.createElement("tr");

      const tdToken = document.createElement("td");
      tdToken.setAttribute("data-label", "Token");
      const codeEl = document.createElement("code");
      codeEl.textContent = item.token;
      tdToken.appendChild(codeEl);

      const tdPreview = document.createElement("td");
      tdPreview.setAttribute("data-label", "Preview & Hex");
      const chip = document.createElement("span");
      chip.className = "swatch-chip";
      chip.style.backgroundColor = item.hex;
      chip.setAttribute("aria-hidden", "true");
      const hexCode = document.createElement("code");
      hexCode.textContent = item.hex;
      tdPreview.appendChild(chip);
      tdPreview.appendChild(hexCode);

      const tdUsage = document.createElement("td");
      tdUsage.setAttribute("data-label", "Usage Contract");
      tdUsage.textContent = item.usage;

      tr.appendChild(tdToken);
      tr.appendChild(tdPreview);
      tr.appendChild(tdUsage);
      tbody.appendChild(tr);
    });
  }

  function renderLints() {
    const listEl = document.getElementById("lint-list");
    const detailEl = document.getElementById("lint-detail");
    if (!listEl || !detailEl) return;

    const visibleRules = activeLintFilter === "all"
      ? LINT_RULES
      : LINT_RULES.filter((r) => r.severity === activeLintFilter);

    if (!visibleRules.some((r) => r.name === activeLintName) && visibleRules.length > 0) {
      activeLintName = visibleRules[0].name;
    }

    listEl.innerHTML = "";
    visibleRules.forEach((rule) => {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "lint-item" + (rule.name === activeLintName ? " is-selected" : "");
      btn.setAttribute("role", "option");
      btn.setAttribute("aria-selected", String(rule.name === activeLintName));

      const nameSpan = document.createElement("span");
      nameSpan.textContent = rule.name;

      const badge = document.createElement("span");
      badge.className = "severity-badge " + (rule.severity === "ERROR" ? "severity-error" : "severity-warning");
      badge.textContent = rule.severity;

      btn.appendChild(nameSpan);
      btn.appendChild(badge);
      btn.addEventListener("click", () => {
        activeLintName = rule.name;
        renderLints();
      });
      listEl.appendChild(btn);
    });

    const selected = visibleRules.find((r) => r.name === activeLintName) || visibleRules[0];
    if (!selected) return;

    detailEl.innerHTML = "";

    const head = document.createElement("div");
    head.className = "lint-detail-head";

    const title = document.createElement("h3");
    title.className = "lint-detail-name";
    title.textContent = selected.name;

    const sev = document.createElement("span");
    sev.className = "severity-badge " + (selected.severity === "ERROR" ? "severity-error" : "severity-warning");
    sev.textContent = selected.severity;

    head.appendChild(title);
    head.appendChild(sev);

    const summary = document.createElement("p");
    summary.textContent = selected.summary;

    const diff = document.createElement("div");
    diff.className = "lint-diff";

    const badPanel = document.createElement("div");
    badPanel.className = "code-panel";
    const badLabel = document.createElement("div");
    badLabel.className = "code-panel-label is-bad";
    badLabel.textContent = "Avoid (flagged)";
    const badPre = document.createElement("pre");
    const badCode = document.createElement("code");
    badCode.textContent = selected.bad;
    badPre.appendChild(badCode);
    badPanel.appendChild(badLabel);
    badPanel.appendChild(badPre);

    const goodPanel = document.createElement("div");
    goodPanel.className = "code-panel";
    const goodLabel = document.createElement("div");
    goodLabel.className = "code-panel-label is-good";
    goodLabel.textContent = "Prefer (compliant)";
    const goodPre = document.createElement("pre");
    const goodCode = document.createElement("code");
    goodCode.textContent = selected.good;
    goodPre.appendChild(goodCode);
    goodPanel.appendChild(goodLabel);
    goodPanel.appendChild(goodPre);

    diff.appendChild(badPanel);
    diff.appendChild(goodPanel);

    detailEl.appendChild(head);
    detailEl.appendChild(summary);
    detailEl.appendChild(diff);
  }

  function setSpecimenMode(mode) {
    document.querySelectorAll("[data-specimen-mode]").forEach((btn) => {
      btn.classList.toggle("is-active", btn.getAttribute("data-specimen-mode") === mode);
    });
    renderSwatches(mode);
  }

  function applyTheme(theme) {
    const isDark = theme === "dark";
    document.documentElement.setAttribute("data-theme", theme);

    const toggleBtn = document.getElementById("theme-toggle");
    const moonIcon = document.getElementById("theme-icon-moon");
    const sunIcon = document.getElementById("theme-icon-sun");
    const themeMeta = document.querySelector('meta[name="theme-color"]');

    if (toggleBtn) {
      const label = isDark ? "Switch to light mode" : "Switch to dark mode";
      toggleBtn.setAttribute("aria-pressed", String(isDark));
      toggleBtn.setAttribute("aria-label", label);
      toggleBtn.setAttribute("title", label);
    }

    if (moonIcon) {
      moonIcon.classList.toggle("is-hidden", isDark);
      if (isDark) {
        moonIcon.setAttribute("hidden", "");
      } else {
        moonIcon.removeAttribute("hidden");
      }
    }

    if (sunIcon) {
      sunIcon.classList.toggle("is-hidden", !isDark);
      if (isDark) {
        sunIcon.removeAttribute("hidden");
      } else {
        sunIcon.setAttribute("hidden", "");
      }
    }

    if (themeMeta) {
      themeMeta.setAttribute("content", isDark ? "#0E1117" : "#2B44B3");
    }

    setSpecimenMode(isDark ? "dark" : "light");
  }

  function initTheme() {
    let saved = null;
    try {
      saved = localStorage.getItem("fbp-theme");
    } catch (_) {
      saved = null;
    }
    const prefersDark = window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches;
    applyTheme(saved || (prefersDark ? "dark" : "light"));

    const toggleBtn = document.getElementById("theme-toggle");
    if (toggleBtn) {
      toggleBtn.addEventListener("click", () => {
        const next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
        applyTheme(next);
        try {
          localStorage.setItem("fbp-theme", next);
        } catch (_) {
          // Ignore storage errors in restricted contexts.
        }
      });
    }

    document.querySelectorAll("[data-specimen-mode]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const mode = btn.getAttribute("data-specimen-mode") || "light";
        setSpecimenMode(mode);
      });
    });
  }

  function initCopyButtons() {
    document.querySelectorAll(".copy-btn").forEach((btn) => {
      btn.addEventListener("click", async () => {
        const targetId = btn.getAttribute("data-copy-target");
        const codeEl = targetId ? document.getElementById(targetId) : null;
        if (!codeEl) return;

        try {
          await navigator.clipboard.writeText(codeEl.textContent || "");
          const orig = btn.textContent;
          btn.textContent = "Copied";
          btn.classList.add("is-copied");
          setTimeout(() => {
            btn.textContent = orig;
            btn.classList.remove("is-copied");
          }, 1600);
        } catch (_) {
          btn.textContent = "Select & Ctrl+C";
        }
      });
    });
  }

  function initMobileNav() {
    const btn = document.getElementById("mobile-nav-btn");
    const rail = document.getElementById("shoulder-rail");
    if (!btn || !rail) return;

    btn.addEventListener("click", () => {
      const open = rail.classList.toggle("is-open");
      btn.setAttribute("aria-expanded", String(open));
    });

    rail.querySelectorAll("a").forEach((link) => {
      link.addEventListener("click", () => {
        if (window.innerWidth <= 1020) {
          rail.classList.remove("is-open");
          btn.setAttribute("aria-expanded", "false");
        }
      });
    });
  }

  function initScrollTracking() {
    const sections = Array.from(document.querySelectorAll("section[data-section-title]"));
    const railLinks = Array.from(document.querySelectorAll(".rail-link"));
    const mastheadLabel = document.getElementById("masthead-active-section");
    const guideFill = document.getElementById("guide-fill");

    function updateProgressAndActiveSection() {
      const scrollTop = window.scrollY || document.documentElement.scrollTop;
      const docHeight = document.documentElement.scrollHeight - window.innerHeight;
      const pct = docHeight > 0 ? Math.min(100, Math.max(0, (scrollTop / docHeight) * 100)) : 0;
      if (guideFill) guideFill.style.width = pct.toFixed(1) + "%";

      let current = sections[0];
      const offset = 140;
      for (const sec of sections) {
        if (sec.getBoundingClientRect().top <= offset) {
          current = sec;
        }
      }
      if (current) {
        const id = current.id;
        const title = current.getAttribute("data-section-title") || "";
        if (mastheadLabel && mastheadLabel.textContent !== title) {
          mastheadLabel.textContent = title;
        }
        railLinks.forEach((link) => {
          link.classList.toggle("is-active", link.getAttribute("data-section") === id);
        });
      }
    }

    let ticking = false;
    window.addEventListener("scroll", () => {
      if (!ticking) {
        window.requestAnimationFrame(() => {
          updateProgressAndActiveSection();
          ticking = false;
        });
        ticking = true;
      }
    }, { passive: true });

    updateProgressAndActiveSection();
  }

  function initLintTabs() {
    const container = document.getElementById("lint-filter-tabs");
    if (!container) return;

    container.querySelectorAll("[data-filter]").forEach((tab) => {
      tab.addEventListener("click", () => {
        activeLintFilter = tab.getAttribute("data-filter") || "all";
        container.querySelectorAll("[data-filter]").forEach((t) => {
          const isActive = t === tab;
          t.classList.toggle("is-active", isActive);
          t.setAttribute("aria-selected", String(isActive));
        });
        renderLints();
      });
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    renderRepoExplorer();
    renderLints();
    initLintTabs();
    initTheme();
    initCopyButtons();
    initMobileNav();
    initScrollTracking();
  });
})();
