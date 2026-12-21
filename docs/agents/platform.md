# Platform: github

For: personal projects. Light on process; GitHub is the code, PR and CI home.

Copy this file into the project as `docs/agents/platform.md`.

## Settings for `workflow-settings.md`

- pr_command: `gh pr create --base <base> --title "<title>" --body-file <file>` (see `tools/gh-pr.md`; `<base>` = the default branch, `main_branch` when filled by hand)
- pr_list_command: `gh pr list --state open --json number,title,headRefName --jq '.[] | [.number,.title,.headRefName] | @tsv'`
- CI: `.github/workflows/*.yml`; `.github/` is in the default `code_pattern`.
- Merge type: squash for docs-only, merge commit for code. GitHub sets the merge method when the PR is merged, not when it is opened: choose it in the merge button (or `gh pr merge --squash|--merge`).
- Text: GitHub keeps Unicode, so no ASCII rule.

## CI on docs-only changes

How a repo avoids spending Actions minutes on notes (private repos pay for minutes; public repos on standard runners don't). Documentation only: apply it to a repo's workflows when that repo is next worked on, as its own change. Source: [PR practices research](../workspace/research/2026-12-02-pr-practices.md#3-not-wasting-ci-on-docs-only-changes).

- **Required check: always run, skip by job.** Never put `paths` / `paths-ignore` (or `[skip ci]`) on a workflow whose check is required: a skipped workflow leaves the required check **Pending** and the PR can't merge. Instead the workflow always triggers; a cheap first job lists the changed files against the base branch and outputs `code=true|false`; the build and test jobs `needs:` it with `if: needs.changes.outputs.code == 'true'`. A job skipped by `if:` reports Success, so the check passes on a docs-only PR.

  ```yaml
  on: pull_request
  concurrency:
    group: ${{ github.workflow }}-${{ github.ref }}
    cancel-in-progress: true
  jobs:
    changes:
      runs-on: ubuntu-latest
      outputs:
        code: ${{ steps.diff.outputs.code }}
      steps:
        - uses: actions/checkout@v4
          with: { fetch-depth: 0 }
        - id: diff
          run: |
            if git diff --name-only origin/${{ github.base_ref }}...HEAD | grep -Eq '^(src|tests|\.github)/'; then
              echo "code=true" >> "$GITHUB_OUTPUT"; else echo "code=false" >> "$GITHUB_OUTPUT"; fi
    test:
      needs: changes
      if: needs.changes.outputs.code == 'true'
      runs-on: ubuntu-latest
      steps:
        - uses: actions/checkout@v4
        - run: echo "build and test here"
  ```

  Match the `grep` pattern to the repo's `code_pattern`.
- **`concurrency` with `cancel-in-progress`** on every PR workflow: a new push cancels the run for the push before it, which saves minutes when the agent pushes several fix-ups in a row.
- **No required check: `paths-ignore` is enough.** List the docs folders (for example `docs/**`, `notes/**`, `workspace/**`, `**/*.md`); `[skip ci]` in a docs-only commit is fine too.
- Security scans (such as gitleaks) keep running on every PR, docs included.

## Optional extras
- Branch protection on `main`: require the CI check; self-approval is fine solo.
- `gh pr merge --auto --squash` for docs-only PRs once CI passes.
- GitHub Projects as a one-way mirror of phases and specs (only if you want a board).
