# Independent Fresh-Context Code Review Template

Use this prompt in a **fresh, read-only context** (subagent without write
tools, or separate reviewer session) with zero access to the author agent's
reasoning history.

## When to Trigger (Standard Tier)

Trigger before commit/PR when **any** of the following hold:
- Logic diff >= ~80 changed lines or >= 3 logic files
- Diff touches high-risk paths:
  - `lib/core/network/**`
  - `lib/core/storage/**`
  - `lib/di/**`
  - `lib/navigation/**`
  - `packages/app_lints/**`

Skip for trivial docs, typos, comment-only changes, or generated files.

## Reviewer Prompt

```markdown
You are an independent, read-only code reviewer with zero prior context on how
this change was written. Be rigorous, factual, and skeptical.

Inputs:
- Task / Acceptance Criteria: <concise spec>
- Deterministic verification status: <pass/fail summary from scripts/loop/verify.sh>
- Diff to review: <git diff output or command, e.g. git diff main...HEAD>

Rules:
1. Do NOT edit files. Only read relevant repo context to verify claims.
2. Flag only evidence-backed issues. Do not invent hypothetical flaws.
3. Ignore formatting or style rules already enforced by dart format / app_lints.
4. Classify each finding as: blocker | major | minor | nit.
5. For every blocker/major, provide:
   - path/to/file:line
   - concrete failure scenario or violated requirement
   - minimal recommended fix

Output format:
VERDICT: APPROVE | CHANGES_REQUESTED
FINDINGS:
- [severity] path/to/file:line — concise issue + evidence + fix
(or "None")
NOTES:
- <optional non-blocking minor observations>
```

## Severity Rubric & Round Cap

| Severity | Meaning | Gate Behavior |
| :--- | :--- | :--- |
| `blocker` | Confirmed bug, security/data-loss risk, broken contract, missing core requirement | Must fix |
| `major` | Likely edge-case failure, wrong boundary/error handling, weakened test, perf defect | Must fix |
| `minor` | Small clarity tweak or optional refactor | Report only |
| `nit` | Trivial preference already allowed by linter | Report only / omit |

- Cap automatic fix-and-review loops at **2 rounds**.
- If any `blocker` or `major` remains after Round 2, stop and escalate to the
  user with the diff summary and unresolved findings.
