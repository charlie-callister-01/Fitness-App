# Session note: chore/workflow-refit-save-2026-12-21

## Scope and decisions
- Workflow refit to toolbox 80c0453 (PR #38, merged): migrations 0001-0007, owned files, phase layout (`docs/PLAN.md`, `docs/phases/P-01..03.md`, specs in `workspace/(archive/)pNN-<slug>/`).
- Owner chose the toolbox layout everywhere; AGENTS.md follows the template (implement-spec by default but ask first; thermo-nuclear at end of phase; `/open-pr` replaces `/ship`).
- NU1903 fix (PR #39, merged): ASP.NET Core packages 10.0.12 -> 10.0.16 (GHSA-rqwp-67g9-2w53), which had made CI red on every PR.
- Refit-skill feedback went to another session; retro 2026-12-21 findings routed by /idea (Workflow #195, home #40, this repo's workspace/ideas.md: scheduled CI + Dependabot).

## Status and next
- Both PRs merged; P-03 Deepening is the `next` spec, ticket 01 resolved.
Next: Deepening ticket 02 (`workspace/p03-deepening/issues/02-backup-and-import-through-the-guard.md`) on a new `feature/` branch off `main`; ask the owner before using implement-spec.

## Files and tree
- This branch carries the note, the LOG line and workspace/ideas.md.

## Checks run
Check: workspace/p03-deepening/spec.md (## Check)

## Open questions
- none
