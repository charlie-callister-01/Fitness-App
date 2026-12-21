# 09: Remaining sheets onto the sheet model

Spec: `workspace/p03-deepening/spec.md` (section 5, "Sheet model").

**What to build:** The contract step. Log a past Workout, Do a different Session, the Today card, the Pain check and Logged afterwards move onto the sheet model; the sheets inside the Workout log take their model from the Workout log module. The form sheet's separate Saving, CanWrite, read-only message, message and open parameters are removed, so it takes the model as its one state parameter plus content, actions, the opener for focus return and its labels. Every sheet keeps its current open, close, message and read-only behaviour.

**Blocked by:** 03 (Starting a Workout), 05 (Workout log module, part 2), 08 (Sheet model and the shared Weigh-in sheet).

**Status:** ready-for-agent

- [ ] No page holds its own open flag or message for a sheet; every sheet uses a sheet model.
- [ ] The form sheet no longer takes Saving, CanWrite, read-only message, message or open as separate parameters.
- [ ] One render test per sheet; behaviour tests that the sheet model covers are trimmed, and the ticket lists what moved.
- [ ] All remaining page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
