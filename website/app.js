(() => {
  "use strict";

  const DATA = window.BLUEPRINT_DATA;
  if (!DATA) return;

  let activeRepoId = DATA.REPO_TREE[0].id;
  let activeCodeTabId = DATA.CODE_TABS[0].id;
  let activeWidgetFilter = "all";
  let activeWidgetQuery = "";
  let showAllWidgets = false;
  let activeLintFilter = "all";
  let activeLintName = DATA.LINT_RULES[0].name;

  const FEATURED_WIDGET_NAMES = new Set([
    "AppButton",
    "AppAdaptiveButtonRow",
    "AppToast",
    "AppErrorView",
    "AppTextFormField",
    "FormErrorScrollHelper",
    "ResponsiveBuilder",
    "AppBottomSheet",
    "AppSelectionBottomSheet",
    "AppPagedListView"
  ]);

  function renderRepoExplorer() {
    const treeEl = document.getElementById("repo-tree");
    const detailEl = document.getElementById("repo-detail");
    if (!treeEl || !detailEl) return;

    treeEl.innerHTML = "";
    DATA.REPO_TREE.forEach((node) => {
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

    const selected = DATA.REPO_TREE.find((n) => n.id === activeRepoId) || DATA.REPO_TREE[0];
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

  function renderCodeTabs() {
    const tabsEl = document.getElementById("code-tabs");
    const pathEl = document.getElementById("code-tab-path");
    const noteEl = document.getElementById("code-tab-note");
    const bodyEl = document.getElementById("code-tab-body");
    const copyBtn = document.getElementById("code-tab-copy");
    if (!tabsEl || !pathEl || !noteEl || !bodyEl) return;

    tabsEl.innerHTML = "";
    DATA.CODE_TABS.forEach((tab) => {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "filter-tab" + (tab.id === activeCodeTabId ? " is-active" : "");
      btn.setAttribute("role", "tab");
      btn.setAttribute("aria-selected", String(tab.id === activeCodeTabId));
      btn.textContent = tab.label;
      btn.addEventListener("click", () => {
        activeCodeTabId = tab.id;
        renderCodeTabs();
      });
      tabsEl.appendChild(btn);
    });

    const selected = DATA.CODE_TABS.find((t) => t.id === activeCodeTabId) || DATA.CODE_TABS[0];
    pathEl.textContent = selected.path;
    noteEl.textContent = selected.note;
    bodyEl.textContent = selected.code;

    if (copyBtn) {
      copyBtn.onclick = () => copyText(selected.code, copyBtn, "Copy snippet");
    }
  }

  function renderFailures() {
    const tbody = document.getElementById("failures-tbody");
    if (!tbody) return;
    tbody.innerHTML = "";
    DATA.APP_FAILURES.forEach((item) => {
      const tr = document.createElement("tr");
      [
        { label: "Failure Type", text: item.type, code: true },
        { label: "Origin", text: item.source },
        { label: "Behavior / Helper", text: item.flags },
        { label: "Default Fallback", text: item.fallback }
      ].forEach((cell) => {
        const td = document.createElement("td");
        td.setAttribute("data-label", cell.label);
        if (cell.code) {
          const code = document.createElement("code");
          code.textContent = cell.text;
          td.appendChild(code);
        } else {
          td.textContent = cell.text;
        }
        tr.appendChild(td);
      });
      tbody.appendChild(tr);
    });
  }

  function renderLogFlags() {
    const tbody = document.getElementById("log-flags-tbody");
    if (!tbody) return;
    tbody.innerHTML = "";
    DATA.FLAVOR_LOG_FLAGS.forEach((row) => {
      const tr = document.createElement("tr");
      [
        { label: "Config Field", text: row.flag, code: true },
        { label: "--dart-define Key", text: row.env, code: true },
        { label: "dev", text: row.dev, code: true },
        { label: "staging", text: row.staging, code: true },
        { label: "prod", text: row.prod, code: true }
      ].forEach((cell) => {
        const td = document.createElement("td");
        td.setAttribute("data-label", cell.label);
        const code = document.createElement("code");
        code.textContent = cell.text;
        td.appendChild(code);
        tr.appendChild(td);
      });
      tbody.appendChild(tr);
    });
  }

  function renderSwatches(mode) {
    const tbody = document.getElementById("swatch-tbody");
    if (!tbody) return;
    const rows = DATA.SWATCH_MODES[mode] || DATA.SWATCH_MODES.light;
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

  function renderWidgetCatalog() {
    const tbody = document.getElementById("widgets-tbody");
    const countPill = document.getElementById("widget-count-pill");
    const footerEl = document.getElementById("widget-catalog-footer");
    const toggleBtn = document.getElementById("widget-toggle-all");
    if (!tbody) return;

    const q = activeWidgetQuery.trim().toLowerCase();
    const matched = DATA.WIDGET_CATALOG.filter((w) => {
      const matchCat = activeWidgetFilter === "all" || w.category === activeWidgetFilter;
      const matchQuery = !q || w.name.toLowerCase().includes(q) || w.desc.toLowerCase().includes(q) || w.file.toLowerCase().includes(q);
      return matchCat && matchQuery;
    });

    const isDefaultCompact = activeWidgetFilter === "all" && !q && !showAllWidgets;
    const visible = isDefaultCompact
      ? matched.filter((w) => FEATURED_WIDGET_NAMES.has(w.name))
      : matched;

    if (countPill) {
      countPill.textContent = isDefaultCompact
        ? `${visible.length} featured · ${DATA.WIDGET_CATALOG.length} total`
        : `${visible.length} of ${DATA.WIDGET_CATALOG.length}`;
    }

    if (footerEl && toggleBtn) {
      const showToggle = activeWidgetFilter === "all" && !q;
      footerEl.hidden = !showToggle;
      toggleBtn.setAttribute("aria-expanded", String(showAllWidgets));
      toggleBtn.textContent = showAllWidgets
        ? "Show featured only"
        : `Show all ${DATA.WIDGET_CATALOG.length} widgets`;
    }

    tbody.innerHTML = "";
    if (visible.length === 0) {
      const tr = document.createElement("tr");
      const td = document.createElement("td");
      td.colSpan = 4;
      td.className = "empty-row";
      td.textContent = "No matching widgets found.";
      tr.appendChild(td);
      tbody.appendChild(tr);
      return;
    }

    visible.forEach((w) => {
      const tr = document.createElement("tr");

      const tdName = document.createElement("td");
      tdName.setAttribute("data-label", "Component");
      const nameCode = document.createElement("code");
      nameCode.textContent = w.name;
      tdName.appendChild(nameCode);

      const tdCat = document.createElement("td");
      tdCat.setAttribute("data-label", "Group");
      const badge = document.createElement("span");
      badge.className = "spec-pill";
      badge.textContent = w.category;
      tdCat.appendChild(badge);

      const tdFile = document.createElement("td");
      tdFile.setAttribute("data-label", "File Path");
      const fileCode = document.createElement("code");
      fileCode.textContent = w.file;
      tdFile.appendChild(fileCode);

      const tdDesc = document.createElement("td");
      tdDesc.setAttribute("data-label", "Responsibility");
      tdDesc.textContent = w.desc;

      tr.appendChild(tdName);
      tr.appendChild(tdCat);
      tr.appendChild(tdFile);
      tr.appendChild(tdDesc);
      tbody.appendChild(tr);
    });
  }

  function appendBreakableIdentifier(el, text) {
    const parts = text.split("_");
    parts.forEach((part, idx) => {
      el.appendChild(document.createTextNode(idx === 0 ? part : `_${part}`));
      if (idx < parts.length - 1) {
        el.appendChild(document.createElement("wbr"));
      }
    });
  }

  function renderLints() {
    const listEl = document.getElementById("lint-list");
    const detailEl = document.getElementById("lint-detail");
    if (!listEl || !detailEl) return;

    const visibleRules = activeLintFilter === "all"
      ? DATA.LINT_RULES
      : DATA.LINT_RULES.filter((r) => r.severity === activeLintFilter);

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
      appendBreakableIdentifier(nameSpan, rule.name);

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
    appendBreakableIdentifier(title, selected.name);
    const sev = document.createElement("span");
    sev.className = "severity-badge " + (selected.severity === "ERROR" ? "severity-error" : "severity-warning");
    sev.textContent = selected.severity;
    head.appendChild(title);
    head.appendChild(sev);

    const summary = document.createElement("p");
    summary.textContent = selected.summary;

    const diff = document.createElement("div");
    diff.className = "lint-diff";

    [
      { label: "Avoid (flagged)", cls: "is-bad", code: selected.bad },
      { label: "Prefer (compliant)", cls: "is-good", code: selected.good }
    ].forEach((panel) => {
      const wrap = document.createElement("div");
      wrap.className = "code-panel";
      const lbl = document.createElement("div");
      lbl.className = `code-panel-label ${panel.cls}`;
      lbl.textContent = panel.label;
      const pre = document.createElement("pre");
      const code = document.createElement("code");
      code.textContent = panel.code;
      pre.appendChild(code);
      wrap.appendChild(lbl);
      wrap.appendChild(pre);
      diff.appendChild(wrap);
    });

    detailEl.appendChild(head);
    detailEl.appendChild(summary);
    detailEl.appendChild(diff);
  }

  function renderAdrsAndDocs() {
    const adrBody = document.getElementById("adrs-tbody");
    if (adrBody) {
      adrBody.innerHTML = "";
      DATA.ADR_INDEX.forEach((adr) => {
        const tr = document.createElement("tr");

        const tdId = document.createElement("td");
        tdId.setAttribute("data-label", "ID");
        const link = document.createElement("a");
        link.href = adr.href;
        link.target = "_blank";
        link.rel = "noopener noreferrer";
        const code = document.createElement("code");
        code.textContent = adr.id;
        link.appendChild(code);
        tdId.appendChild(link);

        const tdTitle = document.createElement("td");
        tdTitle.setAttribute("data-label", "Title");
        tdTitle.textContent = adr.title;

        const tdStatus = document.createElement("td");
        tdStatus.setAttribute("data-label", "Status");
        const pill = document.createElement("span");
        pill.className = "spec-pill";
        pill.textContent = adr.status;
        tdStatus.appendChild(pill);

        tr.appendChild(tdId);
        tr.appendChild(tdTitle);
        tr.appendChild(tdStatus);
        adrBody.appendChild(tr);
      });
    }

    const docsBody = document.getElementById("docs-tbody");
    if (docsBody) {
      docsBody.innerHTML = "";
      DATA.DOCS_INDEX.forEach((doc) => {
        const tr = document.createElement("tr");

        const tdPath = document.createElement("td");
        tdPath.setAttribute("data-label", "Path");
        const link = document.createElement("a");
        link.href = `${DATA.repoUrl}/blob/main/${doc.path}`;
        link.target = "_blank";
        link.rel = "noopener noreferrer";
        const code = document.createElement("code");
        code.textContent = doc.path;
        link.appendChild(code);
        tdPath.appendChild(link);

        const tdGroup = document.createElement("td");
        tdGroup.setAttribute("data-label", "Group");
        tdGroup.textContent = doc.group;

        const tdDesc = document.createElement("td");
        tdDesc.setAttribute("data-label", "Summary");
        tdDesc.textContent = doc.desc;

        tr.appendChild(tdPath);
        tr.appendChild(tdGroup);
        tr.appendChild(tdDesc);
        docsBody.appendChild(tr);
      });
    }

    const changelogEl = document.getElementById("changelog-list");
    if (changelogEl) {
      changelogEl.innerHTML = "";
      DATA.CHANGELOG_ITEMS.forEach((item) => {
        const row = document.createElement("div");
        row.className = "changelog-row";

        const head = document.createElement("div");
        head.className = "changelog-head";
        const ver = document.createElement("code");
        ver.className = "changelog-ver";
        ver.textContent = item.version;
        const date = document.createElement("span");
        date.className = "changelog-date";
        date.textContent = item.date;
        head.appendChild(ver);
        head.appendChild(date);

        const desc = document.createElement("p");
        desc.textContent = item.summary;

        row.appendChild(head);
        row.appendChild(desc);
        changelogEl.appendChild(row);
      });
    }
  }

  function buildSearchIndex() {
    const items = [];
    DATA.WIDGET_CATALOG.forEach((w) => {
      items.push({ label: w.name, kind: "Widget", sub: w.file, href: "#design-system", onPick: () => {
        activeWidgetFilter = "all";
        activeWidgetQuery = w.name;
        const input = document.getElementById("widget-search-input");
        if (input) input.value = w.name;
        document.querySelectorAll("[data-widget-filter]").forEach((b) => {
          const active = b.getAttribute("data-widget-filter") === "all";
          b.classList.toggle("is-active", active);
          b.setAttribute("aria-selected", String(active));
        });
        renderWidgetCatalog();
      }});
    });
    DATA.LINT_RULES.forEach((r) => {
      items.push({ label: r.name, kind: `Lint (${r.severity})`, sub: r.summary, href: "#lints", onPick: () => {
        activeLintFilter = "all";
        activeLintName = r.name;
        document.querySelectorAll("[data-filter]").forEach((b) => {
          const active = b.getAttribute("data-filter") === "all";
          b.classList.toggle("is-active", active);
          b.setAttribute("aria-selected", String(active));
        });
        renderLints();
      }});
    });
    DATA.ADR_INDEX.forEach((a) => {
      items.push({ label: `${a.id} — ${a.title}`, kind: "ADR", sub: a.status, href: "#ai-lifecycle" });
    });
    DATA.DOCS_INDEX.forEach((d) => {
      items.push({ label: d.path, kind: "Doc", sub: d.desc, href: "#ai-lifecycle" });
    });
    return items;
  }

  function initGlobalSearch() {
    const input = document.getElementById("global-search-input");
    const resultsEl = document.getElementById("global-search-results");
    if (!input || !resultsEl) return;

    const index = buildSearchIndex();

    function closeResults() {
      resultsEl.hidden = true;
      resultsEl.innerHTML = "";
    }

    input.addEventListener("input", () => {
      const q = input.value.trim().toLowerCase();
      if (!q) {
        closeResults();
        return;
      }
      const matches = index
        .filter((it) => it.label.toLowerCase().includes(q) || it.sub.toLowerCase().includes(q) || it.kind.toLowerCase().includes(q))
        .slice(0, 8);

      resultsEl.innerHTML = "";
      if (matches.length === 0) {
        const empty = document.createElement("div");
        empty.className = "search-empty";
        empty.textContent = "No matching entries";
        resultsEl.appendChild(empty);
        resultsEl.hidden = false;
        return;
      }

      matches.forEach((m) => {
        const a = document.createElement("a");
        a.className = "search-result-item";
        a.href = m.href;
        const lbl = document.createElement("span");
        lbl.className = "search-result-label";
        lbl.textContent = m.label;
        const kind = document.createElement("span");
        kind.className = "search-result-kind";
        kind.textContent = m.kind;
        a.appendChild(lbl);
        a.appendChild(kind);
        a.addEventListener("click", () => {
          if (m.onPick) m.onPick();
          closeResults();
          input.value = "";
        });
        resultsEl.appendChild(a);
      });
      resultsEl.hidden = false;
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "/" && document.activeElement !== input && !["INPUT", "TEXTAREA"].includes(document.activeElement?.tagName || "")) {
        event.preventDefault();
        input.focus();
      } else if (event.key === "Escape") {
        closeResults();
        input.blur();
      }
    });

    document.addEventListener("click", (event) => {
      if (!resultsEl.contains(event.target) && event.target !== input) {
        closeResults();
      }
    });
  }

  function copyText(text, btn, defaultLabel) {
    if (!navigator.clipboard) return;
    navigator.clipboard.writeText(text).then(() => {
      btn.textContent = "Copied";
      btn.classList.add("is-copied");
      setTimeout(() => {
        btn.textContent = defaultLabel;
        btn.classList.remove("is-copied");
      }, 1800);
    }).catch(() => {});
  }

  function initCopyButtons() {
    document.querySelectorAll("[data-copy-target]").forEach((btn) => {
      const defaultLabel = btn.textContent.trim();
      btn.addEventListener("click", () => {
        const target = document.getElementById(btn.getAttribute("data-copy-target"));
        if (!target) return;
        copyText(target.textContent, btn, defaultLabel);
      });
    });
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
      isDark ? moonIcon.setAttribute("hidden", "") : moonIcon.removeAttribute("hidden");
    }

    if (sunIcon) {
      sunIcon.classList.toggle("is-hidden", !isDark);
      isDark ? sunIcon.removeAttribute("hidden") : sunIcon.setAttribute("hidden", "");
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
        try {
          localStorage.setItem("fbp-theme", next);
        } catch (_) {}
        applyTheme(next);
      });
    }
  }

  function initScrollTracking() {
    const sections = Array.from(document.querySelectorAll("main section[id]"));
    const railLinks = Array.from(document.querySelectorAll(".rail-link"));
    const activeLabel = document.getElementById("masthead-active-section");
    const guideFill = document.getElementById("guide-fill");

    function updateProgressAndSection() {
      const scrollTop = window.scrollY;
      const maxScroll = Math.max(1, document.documentElement.scrollHeight - window.innerHeight);
      if (guideFill) {
        guideFill.style.width = `${Math.min(100, (scrollTop / maxScroll) * 100)}%`;
      }

      const pivot = scrollTop + 140;
      let current = sections[0];
      for (const sec of sections) {
        if (sec.offsetTop <= pivot) current = sec;
      }
      if (!current) return;

      railLinks.forEach((link) => {
        const isActive = link.getAttribute("data-section") === current.id;
        link.classList.toggle("is-active", isActive);
        isActive ? link.setAttribute("aria-current", "location") : link.removeAttribute("aria-current");
      });

      if (activeLabel) {
        activeLabel.textContent = current.getAttribute("data-section-title") || current.id;
      }
    }

    window.addEventListener("scroll", updateProgressAndSection, { passive: true });
    window.addEventListener("resize", updateProgressAndSection, { passive: true });
    updateProgressAndSection();
  }

  function initMobileNav() {
    const btn = document.getElementById("mobile-nav-btn");
    const rail = document.getElementById("shoulder-rail");
    const backdrop = document.getElementById("rail-backdrop");
    if (!btn || !rail) return;

    function setOpen(open) {
      rail.classList.toggle("is-open", open);
      btn.setAttribute("aria-expanded", String(open));
      if (backdrop) {
        backdrop.hidden = !open;
      }
      document.body.style.overflow = open && window.innerWidth <= 1020 ? "hidden" : "";
    }

    btn.addEventListener("click", () => {
      setOpen(!rail.classList.contains("is-open"));
    });

    if (backdrop) {
      backdrop.addEventListener("click", () => setOpen(false));
    }

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && rail.classList.contains("is-open")) {
        setOpen(false);
        btn.focus();
      }
    });

    window.addEventListener("resize", () => {
      if (window.innerWidth > 1020 && rail.classList.contains("is-open")) {
        setOpen(false);
      }
    });

    rail.querySelectorAll(".rail-link").forEach((link) => {
      link.addEventListener("click", () => {
        if (window.innerWidth <= 1020) {
          setOpen(false);
        }
      });
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    renderRepoExplorer();
    renderCodeTabs();
    renderFailures();
    renderLogFlags();
    renderWidgetCatalog();
    renderLints();
    renderAdrsAndDocs();
    initTheme();
    initGlobalSearch();
    initCopyButtons();
    initScrollTracking();
    initMobileNav();

    document.querySelectorAll("[data-specimen-mode]").forEach((btn) => {
      btn.addEventListener("click", () => setSpecimenMode(btn.getAttribute("data-specimen-mode")));
    });

    document.querySelectorAll("[data-widget-filter]").forEach((btn) => {
      btn.addEventListener("click", () => {
        activeWidgetFilter = btn.getAttribute("data-widget-filter");
        document.querySelectorAll("[data-widget-filter]").forEach((b) => {
          const active = b === btn;
          b.classList.toggle("is-active", active);
          b.setAttribute("aria-selected", String(active));
        });
        renderWidgetCatalog();
      });
    });

    const widgetSearch = document.getElementById("widget-search-input");
    if (widgetSearch) {
      widgetSearch.addEventListener("input", () => {
        activeWidgetQuery = widgetSearch.value;
        renderWidgetCatalog();
      });
    }

    const widgetToggle = document.getElementById("widget-toggle-all");
    if (widgetToggle) {
      widgetToggle.addEventListener("click", () => {
        showAllWidgets = !showAllWidgets;
        renderWidgetCatalog();
      });
    }

    document.querySelectorAll("[data-filter]").forEach((btn) => {
      btn.addEventListener("click", () => {
        activeLintFilter = btn.getAttribute("data-filter");
        document.querySelectorAll("[data-filter]").forEach((b) => {
          const active = b === btn;
          b.classList.toggle("is-active", active);
          b.setAttribute("aria-selected", String(active));
        });
        renderLints();
      });
    });
  });
})();
