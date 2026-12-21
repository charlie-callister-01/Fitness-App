# 03: Starting a Workout: Core decision and one launcher

Spec: `workspace/p03-deepening/spec.md` (section 3, "Starting a Workout").

**What to build:** Starting a Workout works the same from Home, Week and the Custom workout draft, through one path. Core decides without saving: given the Workouts, the Plan, the Session or picked rows, the date and today, it returns continue (the open Workout), create (the new Workout) or refused (a message in the glossary's words). It covers today's Session, logged afterwards (a past date, Session or Custom workout) and a Custom workout from picked rows. The refusal wording ("That day hasn't happened yet." and the empty Custom workout case) moves into Core. A Ui launcher runs the decision, saves a new Workout through the screen's guarded save, and opens the Workout log on continue or save; it returns opened, refused (with the message) or not saved (busy, read-only, failed). Home, Week and the Custom workout draft call it, so the draft gains the busy check it is missing. The Core starter that commits is deleted.

**Blocked by:** 01 (Guarded save carries a result).

**Status:** ready-for-agent

- [ ] Core's start decision does no I/O and is covered by pure Core tests for continue, create and each refusal, for all three kinds of start.
- [ ] One launcher test class on in-memory app data covers opened, refused, busy, read-only and failed, with a recording navigator.
- [ ] Home, Week and the Custom workout draft start Workouts only through the launcher; none maps start results or captures outcomes itself.
- [ ] The Custom workout draft ignores a second Start tap while saving.
- [ ] The Core starter that commits no longer exists.
- [ ] The three pages' start-flow tests are trimmed to one smoke test each that the button starts a Workout; the ticket lists what moved.
- [ ] All remaining page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
