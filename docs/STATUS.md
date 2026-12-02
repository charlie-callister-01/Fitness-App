# Status

Rewritten by `/end-session` from git and platform facts. Keep under ~40 lines. History: `docs/LOG.md`.

**Last updated:** 2026-12-02 (Deepening specced)

## Where we are
- **Merged:** Track A0–A4, A4.5 PR 1 (PR #27) & PR 2 (PR #31), A5 (PR #32); Track B0–B3, Editors B4+B5 (PR #25), Insight B6–B8 (PR #28), Data and settings B9+B10 (PR #33), Hardening B11 tickets 01–07 (PR #34), Hardening post-merge (PR #35).
- **In flight:** **Deepening**: architecture review run 2 Dec 2026; spec `docs/specs/deepening.md` written (candidates 1–5); nine tickets in `.scratch/deepening/issues/`, all `ready-for-agent`. Hardening tickets 08 (performance re-measure after `InvariantGlobalization`) and 09 (manual phone pass) are still `ready-for-human`.
- Tests (at `bfde41d` on `main`): **Core 1,691, Ui 914, Web 40, LegacyConverter 46, Web.BrowserTests 318 green** (0 warnings).

## Branches and PRs (2026-12-02)
- `origin/main` = `9aa4551`.
- Active branch here: `feature/deepening` (from `9aa4551`).
- Open GitHub PRs: none.

## Next action
1. Implement the Deepening tickets, one implementer at a time: 01 first (06 and 07 are unblocked too); 09 last.
2. Owner, in parallel: Hardening tickets 08 and 09; then archive `.scratch/hardening-b11/` and do the end-of-build branch sweep.

## Caveats
- Manual phone checks in `docs/pwa-manual-checks.md` (A0, A3, B0–B3, Editors, A4.5 PR 2, Data and settings) are still owed; ticket 09 clears them.
- Local leftovers: merged worktrees under `.claude/worktrees/` (some locked by the agent harness) and merged `ticket/hardening-*`, `fix/hardening-review`, `refactor/hardening-thermo` branches; safe to delete.
- Keep `.scratch/a5-starter-data/legacy/` git-excluded via `.git/info/exclude` (never commit private vault data); `.scratch/a5-starter-data/out/` is in `.gitignore`.
- Three A2 assumption differences against `view.js` are recorded as open items in `docs/build-plan.md`.
