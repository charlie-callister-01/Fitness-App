# Settings defaults

The toolbox's defaults for the settings module (see `skills/settings/README.md` in the toolbox). The last source in the order: a `## Checks` line or a line in `docs/agents/workflow-settings.md` wins over these. Form: `- key: value  # [kind] reason`; the settings module checks a value against its kind on read (`[a|b|c]` one of a list, `[n]` or `[n 1..60]` a whole number, optionally bounded, `[paths]` space-separated relative paths, `[text]` anything). A value that is empty or a `<...>` placeholder counts as unset (`pr.track` below).

## Checks

The `everyday` values from decision ticket 31 (Verification).

- verify.check_line: required  # [required|off] every change is defined with a Check line
- verify.evidence: required  # [required|off] a code PR carries the command that was run and its real output
- review: code-review  # [text] code PRs get a review pass
- review.small-change: self  # [text] a small change is reviewed by the author only
- autonomy: normal  # [text] the agent asks at the usual decision points

## PR tracks

Read by `/open-pr` and `repo-facts track` to pick the PR track.

- pr.track: <unset>  # [fast|notes|code-fast|detail] unset: the track is chosen from the diff; fast, notes, code-fast or detail forces one
- pr.track.notes_paths: docs/adr/ workspace/specs/ workspace/research/  # [paths] docs here make a docs-only PR the notes track (space-separated path prefixes)
- pr.fast_code_max_lines: 300  # [n] a code diff under this many added plus removed lines is code-fast (provisional)
- pr.explainer: ask  # [ask|always|off] ask: /open-pr offers /pr-explainer on a detail PR when repo-facts says yes; always runs it; off never offers it
- pr.test_paths: test.sh *-test.sh *_test.* *.test.* tests/  # [text] changed paths that count as tests only (space-separated: a name glob, or a directory ending in /); `repo-facts track` uses them for its explainer line

## Session files

Read by `session-facts` for the LOG file it reads and writes, and by the `idea` batch for the ideas file.

- log_file: docs/LOG.md  # [text] the session LOG, one line per session
- ideas_file: workspace/ideas.md  # [text] the project's ideas file: the `idea` batch files backlog ideas and its Log and Dropped sections here

## Skills

Read by `distribute --target home` (not by the settings script's other callers).

- skills.agent_callable: <unset>  # [text] unset: no skill is unlocked; else a comma-separated list of installed skill names (toolbox or Pocock) whose home copy loses `disable-model-invocation: true` and gains the owner's-ask line; `distribute --target global` ignores it

## Git hooks

Read by the hooks in `templates/.githooks/` (seeded into `.githooks/`), not by the settings script.

- main_paths_file: <unset>  # [text] unset: no exceptions on the guarded branch; else a file of allowed paths, one per line: a folder (inbox/), an exact file (docs/LOG.md), or "<path> append" for append-only (only added lines may reach the branch)
- private_terms_check: off  # [on|off] on: pre-push refuses commits that mention a term in the private deny-list

## Shipping

Read by `ci-watch` and `/open-pr` (the CI loop after a PR is opened).

- ship.ci_watch: auto  # [auto|on|off] auto: watch only when checks appear within ship.ci_grace; on: wait for checks until ship.ci_timeout; off: never watch
- ship.ci_tries: 3  # [n 1..10] CI runs (one ci-watch each) /open-pr watches before it gives up: green first time is 1 try; after this many red runs it stops and reports
- ship.ci_timeout: 20  # [n] minutes to wait for pending checks
- ship.ci_grace: 90  # [n] seconds auto waits for checks to appear
- ship.mode: auto  # [auto|show|ask] auto: show for the fast and notes tracks, ask for code-fast and detail; show or ask forces one for every PR
- ship.automerge.docs: off  # [on|off] on: a Show PR auto-merges (squash) after its CI: line reads pass
- ship.helper: standard  # [light|standard] the model tier of the subagent that runs /open-pr's PR mechanics (the tier-to-model mapping is per agent)
