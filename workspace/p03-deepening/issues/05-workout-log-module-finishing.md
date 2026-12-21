# 05: Workout log module, part 2: finishing

Spec: `workspace/p03-deepening/spec.md` (section 2, "One Workout log module").

**What to build:** The Workout log module takes over the rest of the log: the Finish phases (Partial prompt, Pain check, summary), Logged afterwards and its Undo, the rest countdown and the screen-lock sync. Its interface adds the sheet and phase state the page renders (Finish phase, Partial counts, Pain check message, Logged-afterwards open and message) and the commands: request finish, keep going, confirm Partial, answer the Pain check, begin, cancel, save and undo Logged afterwards, and dispose. The shared flow base class is deleted. The page keeps only markup, routing, the kept-state hand-off and event forwarding; the logic it holds today (resumed check, primary dispatch, stepping, the reset when the Workout id changes) is in the module. The owner sees no change except that Finish and Logged afterwards wait for any running log save.

**Blocked by:** 04 (Workout log module, part 1: editing).

**Status:** ready-for-agent

- [ ] Finish, Partial, Pain check, summary, Logged afterwards and Undo are reachable and tested through the module's interface without rendering, with the test clock, fake ticker and recording wake lock.
- [ ] A test proves Finish is refused while a Confirm Set save is running.
- [ ] A test proves Logged afterwards and its Undo are refused while any log save is running.
- [ ] The shared flow base class no longer exists, and the page has no logic beyond forwarding and rendering.
- [ ] Workout log page tests now covered at the module are trimmed; bUnit keeps rendering and focus. The ticket lists what moved.
- [ ] All remaining page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
