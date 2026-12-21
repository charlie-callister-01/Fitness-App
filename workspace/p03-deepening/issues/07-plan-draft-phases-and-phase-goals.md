# 07: Plan draft: Phases and Phase goals

Spec: `workspace/p03-deepening/spec.md` (section 4, "Plan draft in Core").

**What to build:** The Phase and Phase goal edits move from the Phases tab's code-behind into the Core Plan draft module: adding a Phase (four weeks by default), the default Phase goal (the Track's first Load Exercise), and what happens to a Phase override when its Session changes. Week numbers typed on the Phases tab are kept as typed text, like the Sessions tab, with a message when they are not a number, instead of being dropped silently. That message is the only visible change.

**Blocked by:** 06 (Plan draft in Core: Plan and Track settings).

**Status:** ready-for-agent

- [ ] Adding a Phase, the default Phase goal and override behaviour are pure Core rules with Core tests.
- [ ] The Phases tab's code-behind only forwards to the Plan draft module.
- [ ] Typing a week value that isn't a number on the Phases tab keeps the text and shows a message; a page test covers it.
- [ ] All remaining page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
