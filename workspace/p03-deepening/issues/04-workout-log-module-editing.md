# 04: Workout log module, part 1: editing

Spec: `workspace/p03-deepening/spec.md` (section 2, "One Workout log module").

**What to build:** A new Workout log module, created once by the Workout log page per open Workout, takes over editing. It owns the edit state, the view, the primary button, Confirm Set, Step, the Exercise actions (skip, swap, add, Max set, RPE), resuming kept state when a Workout is reopened, and the single guarded save for the log. "The open Workout" is worked out in one place inside it. Its interface exposes the view, whether an action can run, one change event and the editing commands; it never exposes Razor component types. The Finish and Logged-afterwards flows still exist after this ticket but must use the module's guard, so from here on no log save can start while another runs. The page forwards editing commands to the module. The current log actions tests become the module's tests, built with the same seeded in-memory app data and fakes.

**Blocked by:** 01 (Guarded save carries a result).

**Status:** ready-for-agent

- [ ] The page builds one module for editing instead of wiring the view builder, actions and session in order.
- [ ] Primary, Confirm Set, Step, Exercise actions and resume are reachable and tested through the module's interface without rendering.
- [ ] The log uses exactly one guarded save; the Finish and Logged-afterwards flows share it.
- [ ] The module's interface has no Razor component types.
- [ ] The log actions tests are moved onto the module (not duplicated).
- [ ] All existing Workout log page tests and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
