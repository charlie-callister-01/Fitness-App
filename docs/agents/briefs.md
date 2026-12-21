# Subagent briefs

One template for every subagent the main chat spawns. Copy the brief, fill each `<...>`, delete what doesn't apply, and send it as the spawn prompt. The subagent sees only the brief, so name files by path; don't paste whole files. Paste the "Rules for every brief" block below into every brief where it says `<paste "Rules for every brief" here>`.

## Rules for every brief

- **Size:** more than about two separate pieces (new scripts, new fixture tests, a doc set) means one agent per piece, or say why not. Run two or three at most at once.
- **Model:** implementers, mergers and fix-ups run on the implementation tier (Sonnet in Claude Code) or lighter, never the main session's model; set the model on every spawn. Reviewers and architecture agents keep their default.
- **Shell (on Windows with Git Bash):** one foreground run per command; no sleep-polling of your own background runs; run only the affected test while iterating and the full suite once; no cosmetic fixes after green; no `python` (or any tool) unless the project's `AGENTS.md` or the machine's notes say it is installed.
- **File content:** write it with the Write or Edit tool. Shell calls hold commands only, never a heredoc of file text.
- **Git:** push the branch, open no PR (the main chat runs `/open-pr`), never `--no-verify`, never push `main`, never force-push.
- **Shared plan files are not yours:** don't edit the roadmap or plan file, phase bundle records, the ideas file (`ideas_file`) or wayfinder map files (in this repo: `workspace/roadmap.md`, `notes/trials/*`, `notes/ideas.md`, map files). Put the status and the bundle-record line you would have written in your report; the main chat applies them at PR time. A bundle-record line is a phase's one-line-per-slice record.

## Implementer

```
Goal: <one sentence>. Spec/ticket: <path>.
Only this: <the pieces, at most two>. Not doing: <neighbouring work>.

Ticket check: if the ticket has no `Check:` line, stop and ask. Do not build.

Work in: worktree <path>, branch <name>. Other lanes own <files>; don't touch them.
Read first: <AGENTS.md, the spec/ticket, <=3 files>.

Done means: <the Check: line>, plus <tests to run>. Paste the output of each.
Bookkeeping: CHANGELOG.md line (and the log file if asked); commit in the project's
`commit_format`.

<paste "Rules for every brief" here>

Report back (short): files changed (one line each); each check's output; the plan status
and bundle-record line for row <id>; commit hash; anything left undone or decided
yourself.
```

## Reviewer

```
Goal: review <branch/diff/spec> for <correctness | spec match | standards>. Read-only.
Only this: <the Done-when rows or the files>. Not doing: fixes, rewrites, style nits.
(Done-when rows are the spec's checklist.)
Time bound: report once every Done-when row is checked, or after <20> minutes, whichever
comes first; say what is still unchecked.

Work in: worktree <path> (read only). Don't edit, commit or push.
Read first: <spec path>, <diff command>, <standards file>.

Done means: one finding list, most serious first; each finding has file:line, why it is
wrong, and the check that shows it. Run any check you cite and paste its output.

<paste "Rules for every brief" here>

Report back (short): findings list; Done-when rows checked and not checked; verdict.
```

## Ticket writer

```
Goal: run `to-tickets` on <spec path>, from the spec alone. Model: the implementation
tier (Sonnet in Claude Code).
Only this: slice the spec into tickets. Not doing: building, editing the spec, or
asking the main chat for context (list gaps as questions in the report instead).

Work in: <scratch folder the main chat names>; write the ticket files only there, with
the Write tool. Not in the project's real ticket folder.
Read first: the spec and its Done-when rows (the spec's checklist).

Done means: every ticket has a `Check:` line and every spec decision is covered.
Return exactly:
1. A table `# · title · depends on · Check:`, one row per ticket.
2. A coverage list: each spec decision, then its ticket numbers.
Bookkeeping: no commit, no push.

<paste "Rules for every brief" here>

Main chat: check only the returned table and coverage list. Refuse the table if any
ticket has no `Check:` or any decision has no ticket, and send it back. Only a complete
table goes to the owner for approval. After approval, move the files from the scratch
folder into place and commit them unchanged.
Needs `to-tickets` to be agent-callable (the `skills.agent_callable` setting).
```
