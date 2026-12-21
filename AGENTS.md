# Fitness-App

Phone-first fitness tracking app (Blazor WebAssembly PWA, .NET 10); this file is the entry point for agents.

## Project context

A standalone fitness tracking app replacing the owner's Obsidian/Dataview system (goal: HYROX London Doubles, 24 Apr 2027). Not a learning project: the owner wants it built quickly and well. The owner works in C# professionally. Phone-first, single user for now, possibly released later.

## Start here
1. `/start-session`: one `session-facts` call (branch, open PRs, the session note's next step). Do not re-derive state from git. `/save-session` before a `/clear`.
2. Need the plan? `docs/PLAN.md`. Terms? `GLOSSARY.md` (use terms exactly: Session vs Workout, Track, etc.). A phase? Only `docs/phases/P-NN.md`. Full doc index: `docs/README.md`.
3. Workflow settings: `docs/agents/workflow-settings.md` (preset `full`, platform `github`).

## Solution map
- `src/Core`, `src/Ui`, `src/Web`: Blazor WebAssembly PWA (.NET 10, `TreatWarningsAsErrors` enabled). Core holds pure domain/rules (no clock, no storage); Ui holds shared Razor components/pages.
- `src/Core.Tests`, `src/Ui.Tests`, `src/Web.Tests`, `src/Web.BrowserTests`: unit, bUnit, and Playwright contract tests.

## Commands (run from repo root)
- Build/test: `dotnet build` (must stay at 0 warnings) and `dotnet test`.
- CI: `.github/workflows/ci.yml` on PRs; `.github/workflows/browser-tests.yml`; `.github/workflows/deploy.yml` deploys `main` to GitHub Pages.
- Open PRs only with `/open-pr`.

## Workflow (preset: full)
- Branch `feature/<name>`, `chore/` or `fix/` (`throwaway/`, `research/`); never commit to `main`. Commits: `type(scope): message`.
- A spec or ticket isn't finished until it has a `Check:` line, when `verify.check_line` is `required`. Subagent briefs: `docs/agents/briefs.md`.
- **Normal change:** `/mattpocock-skills:grill-with-docs` -> `/mattpocock-skills:to-spec` + `/mattpocock-skills:to-tickets` (`workspace/pNN-<slug>/`, spec line in the phase file, ~150-200k tokens per ticket; split anything bigger) -> `/mattpocock-skills:implement-spec` by default, but ask the owner first (usage may be low; else `/mattpocock-skills:implement` ticket by ticket, one implementer at a time; project override of the preset) -> `/mattpocock-skills:code-review` (always this exact skill, not the built-in `/code-review`) -> size check & fixes -> `/open-pr` -> `/end-session`.
- **Size check after review:** estimate fix work (lines to read or change x ~12 tokens + ~20k). Over 160k: suggest a fix spec; over 200k: make one.
- **Fast lane:** docs, config or fixes under ~30 lines skip grilling, spec and tickets: branch, change, `/open-pr`.
- **Phases are sliced as you go:** a short Specs list in `docs/phases/P-NN.md` (`next` / `planned` / `done` / `dropped`, plus `fix:` lines); only the `next` spec is detailed.
- **End of phase:** `/thermo-nuclear-code-quality-review` over the phase diff -> `docs/REFACTOR.md`, applied to C#; archive `workspace/pNN-*`; branch sweep (`/end-session`).
- **Grilling** (when new features need it; initial product grill is complete): run `/mattpocock-skills:grill-with-docs` in three rounds in order (**1. Usage and experience** -> **2. Practical** -> **3. Technical**), keeping questions extensive and one at a time; record terms in `GLOSSARY.md` and decisions in `docs/adr/`.

## Context discipline
- Don't read whole large files or build output. Grep first, read ranges.
- Delegate wide searches/reviews to subagents; keep only conclusions in the main thread.
- Keep this file under ~120 lines; put detail in `docs/`.

## Agent skills
- Issue tracker (Local Markdown): `docs/agents/issue-tracker.md`. Triage labels: `docs/agents/triage-labels.md`. Domain docs: `docs/agents/domain.md`. Platform: `docs/agents/platform.md`.
