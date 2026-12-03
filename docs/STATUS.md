# Status

Rewritten by `/end-session` from git and platform facts. Keep under ~40 lines. History: `docs/LOG.md`.

**Last updated:** 2026-12-02 (Deepening ticket 01 in PR #36)

## Where we are
- **Merged:** Track A0–A4, A4.5 PR 1 (PR #27) & PR 2 (PR #31), A5 (PR #32); Track B0–B3, Editors B4+B5 (PR #25), Insight B6–B8 (PR #28), Data and settings B9+B10 (PR #33), Hardening B11 tickets 01–07 (PR #34), Hardening post-merge (PR #35).
- **In flight:** **Deepening** (`docs/specs/deepening.md`, tickets `.scratch/deepening/issues/`). Ticket 01 (guarded save carries a result) is done and in **PR #36**, open, awaiting owner merge (merge commit). Code-reviewed (standards + spec) and fixes applied; explainer `docs/explainers/feature-deepening.html`. Tickets 02–09 `ready-for-agent`.
- Hardening tickets 08 (performance re-measure after `InvariantGlobalization`) and 09 (manual phone pass) are still `ready-for-human`.
- Tests (at `be146a5` on `feature/deepening`): **Core 1,691, Ui 926, Web 40, LegacyConverter 46 green** (0 warnings). Web.BrowserTests (318) not run on this branch: Playwright Chromium is missing on this machine.

## Branches and PRs (2026-12-02)
- `origin/main` = `9aa4551`.
- Active branch: `feature/deepening` (from `9aa4551`), pushed; PR #36 open.
- Open GitHub PRs: #36.

## Next action
1. Owner: run the browser tests for PR #36 (`dotnet test -p:RunBrowserTests=true`, needs Playwright Chromium), then merge it with a merge commit.
2. After merge: next Deepening tickets from a fresh branch off `main`, one implementer at a time: frontier 02, 03, 04, 06, 08 (07 also unblocked); 09 last.
3. Owner, in parallel: Hardening tickets 08 and 09; then archive `.scratch/hardening-b11/` and do the end-of-build branch sweep.

## Caveats
- Ticket 01's last acceptance box (browser tests green) stays unticked until the browser run.
- The `/thermo-nuclear-code-quality-review` step was not run for ticket 01; run it over the Deepening diff at stage end.
- Message wording kept as "That Workout is no longer open, so nothing was saved." (spec says "no longer there"); owner can change.
- Review follow-ups: `docs/REFACTOR.md` items 22–23 (retire the non-generic save types and pass-through `RunAsync`).
- `explainer_dir` is unset in `workflow-settings.md`; `docs/explainers/` was used.
- Manual phone checks in `docs/pwa-manual-checks.md` are still owed; Hardening ticket 09 clears them.
- Local leftovers: merged worktrees under `.claude/worktrees/` and merged `ticket/hardening-*`, `fix/hardening-review`, `refactor/hardening-thermo` branches; safe to delete.
- Keep `.scratch/a5-starter-data/legacy/` git-excluded via `.git/info/exclude` (never commit private vault data).
- Three A2 assumption differences against `view.js` are recorded as open items in `docs/build-plan.md`.
