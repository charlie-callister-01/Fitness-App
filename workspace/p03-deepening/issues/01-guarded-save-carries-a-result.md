# 01: Guarded save carries a result

Spec: `workspace/p03-deepening/spec.md` (section 1, "Guarded save carries a result").

**What to build:** A save run under the guarded save can hand back a value or a refusal, so a caller reads one result instead of capturing outer variables inside the work. The work returns committed (the commit's result plus a value), refused (a message), gone (a message) or nothing. A refusal is a new status, separate from "nothing to save", and it does not go to the failure notice: the caller shows it where it belongs. The existing non-generic commit helpers stay, so callers that don't need a value keep working. The Workout writer shrinks to finding the Workout and calling the guard; its separate write outcome goes away. Its lookup also checks the Workout is still open (no end time), so editing a finished Workout reports "no longer there". The callers that capture results today (the Workout writer's callers and the New Exercise sheet) move onto the new result. Home, Week and the Custom workout draft keep their current start code until ticket 03.

**Blocked by:** None (can start immediately).

**Status:** resolved

**Notes:** The last box's page tests and build pass; only the browser tests remain unrun (Playwright Chromium is not installed on the dev machine).

- [x] The guarded save runs work that returns a value or a refusal, and its result exposes the status, the commit result, the value (when saved) and the refusal message (when refused).
- [x] A refusal neither reaches the failure notice nor counts as saved; busy and read-only still win before the work runs.
- [x] The Workout writer has no result type of its own; editing a finished or deleted Workout reports "no longer there".
- [x] The Workout writer's callers and the New Exercise sheet read the result instead of capturing outer variables.
- [x] The guarded save tests cover value, refusal, gone, busy and read-only; the Workout writer tests cover the finished-Workout case.
- [ ] All existing page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

From the repo root: `dotnet build` (0 warnings) and `dotnet test` (all projects green). Browser tests (`-p:RunBrowserTests=true`) need the Playwright Chromium installed.
