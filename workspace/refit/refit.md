# Refit record

- from: 80c0453
- to: a1f7297
- date: 2026-12-22
- align fully?: yes

| # | area | difference | project (path) | toolbox (path) | recommend | decision | setting | commit |
|---|---|---|---|---|---|---|---|---|
| 1 | state | P-03 Specs list says planned for p03-hardening-b11, spec and tickets disagree | docs/phases/P-03.md | templates/docs/phases/P-NN.md | align | align | - | 01a9bb9 |
| 2 | state | stale session note chore-workflow-update.md on main, PRs merged | workspace/sessions/chore-workflow-update.md | skills/end-session/SKILL.md | align | align | - | 01a9bb9 |
| 3 | tickets | 9 tickets in p03-hardening-b11 have no Check (7 resolved, 08-09 owner device checks) | workspace/p03-hardening-b11/issues/ | skills/open-pr/SKILL.md | align | keep | - | - |
| 4 | agents-md | no H1 | AGENTS.md | templates/AGENTS.md | align | align | - | 01a9bb9 |
| 5 | toolbox-paths | owned platform.md names tools/gh-pr.md and has a dead link into ../workspace/research/ (toolbox template bug, fixed in the toolbox; arrives with the next refit) | docs/agents/platform.md | platforms/github.md | align | align | - | - (next refit) |
| 6 | other | owned .githooks/defaults.md behind the toolbox (notes_paths, layout, retired sections) | .githooks/defaults.md | templates/.githooks/defaults.md | align | align | - | - (next refit) |
| 7 | other | workflow_repo holds one machine's path | docs/agents/workflow-settings.md | templates/docs/agents/workflow-settings.md | align | keep | - | - (toolbox idea: untracked local file) |
| 8 | other | domain.md un-namespaced grill-with-docs | docs/agents/domain.md | templates/docs/agents/domain.md | merge | merge | - | 01a9bb9 |
| 9 | other | AGENTS.md makes implement-spec the default (project override) | AGENTS.md | presets/full.md | keep | keep | align.keep: other:AGENTS.md | - |
| 10 | other | settings: no format_command, commit_format without (phase N), vault off | docs/agents/workflow-settings.md | templates/docs/agents/workflow-settings.md | keep | keep | - | - |
| 11 | other | briefs.md adapted to the phase layout (no CHANGELOG line, Specs-list wording, own plan paths) | docs/agents/briefs.md | templates/docs/agents/briefs.md | keep | keep | align.keep: other:docs/agents/briefs.md | - |
| 12 | other | .gitattributes: *.sh eol=lf, no CHANGELOG union line | .gitattributes | templates/.gitattributes | keep | keep | align.keep: other:.gitattributes | - |
| 13 | settings | code_pattern misses `^\.editorconfig$`: warnings are errors here, so an .editorconfig edit can break the build but does not count as code | docs/agents/workflow-settings.md | templates/docs/agents/workflow-settings.md | merge | merge | - | f05569c |
| 14 | settings | private_terms_check on, with a private_terms_file (toolbox default: off); deliberate, the repo is public | docs/agents/workflow-settings.md | templates/.githooks/defaults.md | keep | keep | private_terms_check: on | - |

Backfill run of /align-audit (P4-c ticket 05, Workflow). Kept rows with `-` setting return at the next audit on purpose.
