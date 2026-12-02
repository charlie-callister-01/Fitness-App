# Session note: feature/deepening

## Scope and decisions
- Deepening: post-build architecture pass. Spec `docs/specs/deepening.md`; tickets `.scratch/deepening/issues/01`–`09`.
- Source: `/improve-codebase-architecture` run on 2 Dec 2026 (report was a temp HTML file, not kept); owner chose candidates 1–5, Home wording (6) out of scope.
- Test seams approved: Workout log module on seeded in-memory AppData with fakes; pure Core start decision + one launcher test; pure Core Plan draft; extended guarded save tests; sheet model unit tests. Page and browser tests stay green as regression proof.
- Ticket breakdown approved: 9 tickets, one implementer at a time, implementers on Sonnet.

## Status and next
- Spec and tickets written and pushed; no code changed yet.
Next: implement ticket 01 (Guarded save carries a result), then the frontier (02, 03, 04, 06, 08).

## Files and tree
- `docs/specs/deepening.md`, `.scratch/deepening/issues/*`, `docs/build-plan.md` (Deepening row), `docs/STATUS.md`.

## Checks run
Check: `.scratch/deepening/issues/01-guarded-save-carries-a-result.md`

## Open questions
- Hardening tickets 08 (re-measure after InvariantGlobalization, warm start on phone) and 09 (manual phone pass) are still owed by the owner.
