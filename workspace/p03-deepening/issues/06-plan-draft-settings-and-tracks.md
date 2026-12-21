# 06: Plan draft in Core: Plan and Track settings

Spec: `workspace/p03-deepening/spec.md` (section 4, "Plan draft in Core").

**What to build:** A new Core Plan draft module reads the Plan editor's typed form (the Plan-level fields, each Track's settings, the selected Track and the current Plan) and returns either the composed Plan or the problems, grouped by tab and naming the Track that has each, with the selected Track checked first, as today. The building and checking that sit in the Ui edit state and the Plan settings form move into it; any typed-text holder left in Ui has no rules. The Ui edit state keeps only the typed text, the selected Track, the dirty check and the saved Plan. Track rules follow ADR 0007. The owner sees no change.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] The Plan draft module is in Core and has pure Core tests per rule: each Plan field, each Track setting for weekly and daily Cadence, selected-Track-first ordering and problems per tab.
- [ ] The Ui edit state and settings form hold typed text only; no building or validation remains in Ui.
- [ ] The Plan editor bUnit tests are trimmed to tab switching, Save and the dirty check where Core now covers the rule; the ticket lists what moved.
- [ ] All remaining page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
