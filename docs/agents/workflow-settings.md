# Workflow settings

Every skill in the Workflow toolbox reads this file first. Change a value here, not in the skills.
Delete a line to use the default shown in `CUSTOMISING.md`.

## Who and how

- owner: Charlie
- preset: full
- platform: github
- agents: claude                      # the agents this project expects (claude, codex, ...), comma-separated
- workflow_version: 80c0453
- workflow_repo: C:\Users\calli\source\repos\Workflow

## Repo

- main_branch: main
- private_terms_check: on
- private_terms_file: ../home/private-terms.txt
- branch_prefixes: feature/, fix/, chore/, throwaway/, research/
- commit_format: type(scope): message
- test_command: dotnet test
- code_pattern: ^(src|tests|tools)/|\.(csproj|props|slnx|sln)$|^\.editorconfig$|^\.github/
- align.keep: other:AGENTS.md, other:docs/agents/briefs.md, other:.gitattributes

## State files (presets full and fast-lane)

- log_file: docs/LOG.md
- ideas_file: workspace/ideas.md
- plan_file: docs/PLAN.md
- phase_file: docs/phases/P-NN.md
- spec_folder: workspace/pNN-<slug>/
- refactor_backlog: docs/REFACTOR.md
- explainer_dir: docs/explainers/

## Platform

- pr_command: gh pr create --base main --title "<title>" --body-file <file>
- pr_list_command: gh pr list --state open --json number,title,headRefName --jq '.[] | [.number,.title,.headRefName] | @tsv'

## Optional: Obsidian vault (off)

- vault_folder:
