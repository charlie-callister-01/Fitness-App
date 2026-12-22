# Log

One line per session, newest first, written by `/end-session`.

## 2026-12-22: Ran /align-audit against toolbox a1f7297: two new differences, both settled (.editorconfig counts as code in code_pattern; private terms check stays on), align.keep added for three deliberate differences (PR #42, merged); rows 5 and 6 wait for the next refit. Next: Deepening ticket 02.

## 2026-12-21: Refitted the workflow to toolbox 80c0453 (PR #38: seven migrations, owned files, toolbox phase layout with docs/PLAN.md and P-01..P-03, all specs moved to workspace/pNN-<slug>/, Opus audit then grilled fixes, /open-pr replaces /ship); fixed the NU1903 build break by bumping ASP.NET Core packages to 10.0.16 (PR #39); retro findings routed to ideas (Workflow #195, home #40); session docs in PR #40. Next: Deepening ticket 02.

## 2026-12-02: Implemented Deepening ticket 01 (guarded save carries a result: SaveResult<T>/SaveWork<T> with a Refused status; Workout writer reads only open Workouts, Pain check gets AnswerPainCheckAsync); code-reviewed on both axes and applied the fixes; explainer added; PR #36 open. Browser tests not run (no Playwright Chromium here).

## 2026-11-23: Grilled, specced and ticketed Hardening (B11, 9 tickets); built tickets 01–07 in parallel (whole-app browser host + fixture, token contrast test, axe on every screen, rem text scaling + 360 px overflow, left rail + Home two columns, h1/sheet focus, shared live region), applied code-review and thermo-nuclear fixes (REFACTOR 15–21), and opened PR #34. PRs #34.

## 2026-11-23: Reviewed Data and settings (B9+B10) (`code-review` + `thermo-nuclear-code-quality-review`), applied all 5 review fixes (`BackupFlow`, `Task.WhenAll` refreshes, `SettingsPage` handler helper, `ImportPreview` Keep/Replace unification, split `ExportImportTests`), and opened PR #33. PRs #33.
## 2026-11-22: Ticketed and built A5 (tickets 01–07: `tools/LegacyConverter`, format-2 example dataset & report CLI, Restore & Core rules proof tests, opt-in real-folder check, A2 assumption check against `view.js`) plus code-review fixes. PRs #32.
## 2026-11-22: Implemented A4.5 PR 2 (tickets 11–15: Plan editor Track selector & split Settings, per-Track Phases & Sessions, Week view Every day row, Plans list & Home Track cards/lines, Guide & Library Track context, manual checks) plus review fixes. PRs #31.
## 2026-11-22: Specced (`docs/specs/insight-b6-b8.md`, `insight-fixes.md`), ticketed and built Insight B6-B8 (Progress charts, Benchmarks, Calendar, Weight, Trophies with Badge editor and Bests, UnlockToast, Weekly review; main Track only) with parallel implementers, then a code-review fix pass, a cleanup pass, and a merge of A4.5 PR 1 Track changes. Skipped the thermo review (owner's call). Shelved: Badge art field (after A4.5), pain Nudge action. PRs #28, #29. ADRs none.

## 2026-11-22: Implemented A4.5 PR 1 (tickets 01–10: explicit Track model, formatVersion 2 reader/writer/validator, v1 upgrader, stored-data v1->v2 migration, per-Track weekly/daily/Phase/Badge/Nudge/Home/PlanEditing rules, exchange and whole-loop tests) and shipped with the workflow refit. PRs #27.
## 2026-11-22 [antigravity]: refitted Workflow toolbox (beta track: AGENTS.md + @AGENTS.md, skills, STATUS/HANDOFF/LOG/REFACTOR, Local Markdown tracker, archived completed .scratch stages) on chore/workflow-refit.
