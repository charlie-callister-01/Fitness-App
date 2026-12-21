# Session: chore/workflow-update

Carried from docs/STATUS.md by migration 0004 (2026-12-21).

## Next action
1. Owner: run the browser tests for PR #36 (`dotnet test -p:RunBrowserTests=true`, needs Playwright Chromium), then merge it with a merge commit.
2. After merge: next Deepening tickets from a fresh branch off `main`, one implementer at a time: frontier 02, 03, 04, 06, 08 (07 also unblocked); 09 last.
3. Owner, in parallel: Hardening tickets 08 and 09; then archive `workspace/p03-hardening-b11/` and do the end-of-build branch sweep.

