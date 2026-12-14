---
name: conventional-commit
description: Format and execute section-by-section Conventional Commits when explicitly requested by the user. Never auto-commit without user approval.
---

# Conventional Commit Per Section

## Critical Guardrails

1. **NEVER commit automatically** after finishing a coding or documentation task. Leave changes in the working tree for user review unless the user explicitly asks to commit.
2. **Never stage or commit secrets or temporary artifacts**: verify `.config/*.json` (except `*.example.json`), `.config/*.env` (except `*.example.env`), and `temp/` are ignored and not staged.

## Format

```text
<type>(<scope>): <imperative lowercase summary>
```

Allowed `<type>` values:
- `feat`: new feature or user-facing capability
- `fix`: bug fix
- `refactor`: structural code improvement without behavior change
- `docs`: documentation, ADRs, skills, roadmap
- `chore`: tooling, dependencies, config, lints, build setup
- `test`: adding or updating unit/widget/integration tests
- `ci`: GitHub Actions, Fastlane, or automation workflows
- `perf`: performance improvement

Common `<scope>` values:
`core`, `theme`, `l10n`, `network`, `di`, `navigation`, `lints`, `deps`, `home`, `example`, `settings`, `auth`, `ci`, `docs`, `skills`, `sync`

## Section-by-Section Grouping Workflow

1. Run `git status` and `git diff --stat` to inspect all modified/untracked files.
2. Group files by logical concern/section—**never** lump unrelated modules into one monolithic commit.
3. Verify `fvm flutter analyze` and `fvm flutter test` pass before committing code changes.
4. Stage and commit one logical group at a time using `git add <paths...>` and `git commit -m "<type>(<scope>): <summary>"`.
5. Never push (`git push`) unless explicitly asked by the user.
