Status: ready-for-agent
Notes: ticket 01 resolved (PR #36).


# Deepening

Parent docs: [`docs/phases/P-03.md`](../../docs/phases/P-03.md), [`GLOSSARY.md`](../../GLOSSARY.md), [`docs/adr/`](../../docs/adr/). Source: the `/improve-codebase-architecture` run of 2 Dec 2026 on `main` at `9aa4551` (all groups merged), scoped to the hot spots since 18 Nov: the Workout log, Home, the Plan editor and the saving modules. The owner chose candidates 1 to 5 of that review; candidate 6 (Home wording into the Home view) is out of scope. Architecture words (module, interface, implementation, depth, deep, shallow, seam, adapter, leverage, locality) are used as in the `codebase-design` skill.

## Problem Statement

The app is built and every group is merged, but the code that changes most often is the hardest to change safely. A single tap on the Workout log passes through about six modules that the page must build in a fixed order. They use three separate save guards, so the promise "two taps save once" holds within each module but not across them, and nothing stops Finish from starting while a Confirm Set save is still running. Starting a Workout saves from inside Core, and the three screens that start one each repeat the same wrapping code; one of them (the Custom workout draft) has already lost the busy check the other two have. Building and checking a multi-Track Plan is done in Ui code that only page-rendering tests can reach. The guarded save from the 22 Nov review landed, but its interface cannot hand back a value or a refusal, so callers smuggle results out through captured variables, and Backup and Import still keep their own busy flags. The form sheet landed on the view side only: every page still hand-writes its open flag, message and "check, save, close" step, and the Weigh-in save is copied word for word between Home and Weight.

For the owner this shows up as risk: each new feature or fix on these screens has to be threaded through several places, and the tests that guard them are slow, render-level and far from the logic they protect.

## Solution

Deepen five clusters so each concept has one module with a small interface that tests can drive directly, without rendering:

1. **Guarded save carries a result.** The work run under the guard can return a value or a refusal, so callers read one result instead of capturing variables. Backup and Import save through the same guard.
2. **One Workout log module.** One module per open Workout owns the edit state, the view, the Finish and Logged-afterwards phases and a single guard. The Workout log page renders its view and forwards commands.
3. **Starting a Workout.** Core decides without saving (continue, create, or refused with a message); one Ui launcher saves through the guard and opens the Workout. Home, Week and the Custom workout draft all use it.
4. **Plan draft in Core.** Building and checking a Plan from the editor's typed form, including Phase and Phase goal edits, moves to a Core module that returns the Plan or the problems per tab.
5. **Sheet model.** One module holds a sheet's open state, message and submit step on top of the guarded save and the page context. The form sheet takes it as one parameter, and the Weigh-in sheet is shared by Home and Weight.

What the owner sees does not change, with two deliberate exceptions that close gaps: on the Workout log no save can start while another is running (Finish waits on a Confirm Set save), and the Custom workout draft refuses a start while a save is running, like Home and Week.

## User Stories

### Owner, at the gym

1. As the owner, I want a second tap on any Workout log button while a save is running to do nothing, so that I never get two Sets or a double finish.
2. As the owner, I want Finish to be unavailable while a Set is still saving, so that the finished Workout always includes the Set I just confirmed.
3. As the owner, I want Logged afterwards and its Undo to be unavailable while another log save is running, so that the date and the Sets never disagree.
4. As the owner, I want every Workout log action to behave exactly as it does today otherwise (confirm, step, skip, swap, add, RPE, Max set, Partial, Pain check, summary), so that the refactor costs me nothing.
5. As the owner, I want a Workout log reopened from Home to resume where I left it, as today, so that leaving the screen mid-Workout is safe.
6. As the owner, I want the screen to stay awake and the rest timer to run as today, so that nothing about the gym experience regresses.
7. As the owner, I want a "no longer there" message when the Workout I am editing has been finished or deleted in another window, so that I never edit a closed Workout by mistake.

### Owner, starting a Workout

8. As the owner, I want starting today's Session from Home to open the log exactly as today, so that the main path is unchanged.
9. As the owner, I want a Workout already in progress to be continued rather than a second one created, from Home, Week and the Custom workout draft alike, so that there is never more than one open Workout.
10. As the owner, I want a refused start (a future date, or a Custom workout with no Exercises) to show the same clear message wherever I started it, so that the wording does not depend on the screen.
11. As the owner, I want the Custom workout draft to ignore a second Start tap while saving, like Home and Week, so that I can't create two Custom workouts.
12. As the owner, I want a failed start to show the usual save-failure notice and leave me on the screen I was on, so that I know nothing was created.
13. As the owner, I want a start in a read-only window to be refused with the read-only message, from every screen, so that the behaviour is consistent.

### Owner, editing a Plan

14. As the owner, I want the Plan editor to accept and reject exactly the same input as today, so that my Plans are unaffected.
15. As the owner, I want a problem on a Track's settings to send me to the tab and Track that has it, as today, so that I can fix it quickly.
16. As the owner, I want a number I typed in a Phase week field that isn't a number to stay visible with a message, as it does on the Sessions tab, instead of disappearing, so that I can see and fix my typo.
17. As the owner, I want a new Phase to default to four weeks and a new Phase goal to default to the Track's first Load Exercise, as today, so that the defaults don't change.
18. As the owner, I want changing the Session of a Phase override to behave as today, so that my overrides are kept or cleared the same way.

### Owner, sheets

19. As the owner, I want the Log weight sheet to behave the same on Home and on Weight (validation message, save, close on save), so that a Weigh-in is the same everywhere.
20. As the owner, I want every sheet (Log weight, Log a past Workout, Do a different Session, Pain check, Logged afterwards, Today card) to keep its current open, close, message and read-only behaviour, so that nothing changes for me.
21. As the owner, I want a sheet to stay open with its message when a rule refuses my input, and close only when the save succeeds, so that I never lose what I typed.

### Owner, Backup and Import

22. As the owner, I want a Backup or an Import to be refused while another save is running, so that a Backup never captures a half-saved state and an Import never races an edit.
23. As the owner, I want Backup and Import to show the same messages as today, so that their wording is unchanged.

### Maintainer (the owner or an agent changing the code)

24. As a maintainer, I want one place that decides whether a save may run, so that a busy or read-only bug is fixed once.
25. As a maintainer, I want a save to hand back its value or refusal directly, so that I don't capture outer variables inside a lambda to get a result out.
26. As a maintainer, I want the Workout log page to need only one module, created in one line, so that I don't have to know a wiring order.
27. As a maintainer, I want to test any Workout log command without rendering the page, so that log tests are fast and point at the logic.
28. As a maintainer, I want the start decision tested as pure Core rules, so that refusals and continuing are covered without storage.
29. As a maintainer, I want a single launcher test to cover save, refuse, busy and read-only for every start, so that the three screens don't each need their own.
30. As a maintainer, I want the Plan editor's building and checking covered by pure Core tests, so that a Track rule change shows up in a Core test, not only in a page test.
31. As a maintainer, I want the Plan editor page tests to cover only tab and Save behaviour, so that they stop duplicating rule tests.
32. As a maintainer, I want a sheet's open, message and submit behaviour tested once on the sheet model, so that each sheet needs only a render test.
33. As a maintainer, I want the form sheet to take one parameter instead of a dozen, so that adding a sheet doesn't mean threading Saving, CanWrite and the read-only message by hand.
34. As a maintainer, I want the existing page and browser tests to stay green through every ticket, so that I know behaviour has not drifted.
35. As a maintainer, I want modules that exist only to share plumbing deleted once their callers move, so that there is less to read.

## Implementation Decisions

### Order

Guarded save (1) lands first, because the Workout log module, the launcher and the sheet model build on it. Then the Workout log module (2), the start decision and launcher (3), the Plan draft (4) and the sheet model (5). 3, 4 and 5 are independent of each other once 1 is in; 2 and 3 both touch the Workout log only at its edge (opening a Workout), so they can run in either order. One implementer at a time, as P-02's notes require.

### 1. Guarded save carries a result

- The guard's run operation becomes generic over a value. The work returns one of: committed (the commit's result plus a value), refused (a message), gone (a message), or nothing. The result exposes the status, the commit result, the value (when saved) and the refusal message (when refused).
- A refusal is a new status, distinct from "nothing to save". It does not go to the failure notice; the caller shows it where it belongs (a sheet message, an inline message).
- The non-generic commit helpers stay as they are, so existing callers keep working until they move.
- The Workout writer shrinks to finding the record and calling the guard; its separate "write outcome" with a refusal goes away in favour of the guard's result. Its "is it still open" check (the Workout's end time is unset) moves into the writer's lookup, so editing a finished Workout reports "no longer there".
- Backup and Import drop their own busy flags and save through the guard. The Import applier stops committing on its own: it returns the changes, and the Import screen commits them through the guard.
- One guard per screen. Where a screen today builds several guards, it builds one and passes it to the modules that need it.

### 2. One Workout log module

- A new deep module per open Workout, created once by the page with the page's dependencies (data, clock, ids, failure notice, second ticker, wake lock, rest setting, announcer). It owns: the edit state, the view building, the Finish phases (Partial prompt, Pain check, summary), the Logged-afterwards phases, the rest countdown, the screen-lock sync and a single guarded save.
- Its interface is: the current view; the sheet and phase state the page renders (Finish phase, Partial counts, Pain check message, Logged-afterwards open and message); whether an action can run; one change event; and commands: open (by Workout id, including resuming kept state), primary, confirm a Set, step, apply an Exercise action (skip, swap, add, Max set, RPE), request finish, keep going, confirm Partial, answer the Pain check, begin, cancel, save and undo Logged afterwards, and dispose.
- "The open Workout" is worked out in one place inside the module.
- The module's existing internals (edit state, rest countdown, the view builder) may stay as internal modules behind it; they are not part of its interface. The shared base class for the two flows is deleted.
- The page keeps markup, routing, the kept-state hand-off and event forwarding only. The logic the page holds today (whether the Workout was resumed, which command the primary button runs, stepping, the reset when the Workout id changes) moves into the module.
- Moving the pure view rows into Core (as Home's view builder is) is allowed but not required in this stage; the Workout log module's interface must not expose Razor component types, so that move stays open.

### 3. Starting a Workout

- Core's start rules become a pure decision with no saving: given the snapshot's Workouts, the Plan, the Session or rows, the date and today, return continue (the open Workout), create (the new Workout), or refused (a message in the glossary's words). It covers the three starts that exist today: today's Session, logged afterwards (a past date, Session or Custom workout), and a Custom workout from picked rows.
- The refusal wording moves into Core with the decision ("That day hasn't happened yet." and the empty Custom workout case), so every screen shows the same words.
- A Ui launcher takes a start request, runs the decision, saves a new Workout through the screen's guard, and navigates to the Workout log on continue or save. It returns opened, refused (with the message), or not saved (busy, read-only, failed). Home, Week and the Custom workout draft call it and show the refusal where they show messages today.
- The Core starter that commits is removed once its three callers move.

### 4. Plan draft in Core

- A new Core module reads the editor's typed form for a Plan: the Plan-level fields, each Track's settings, the Phases, the selected Track, and the current Plan. It returns either the composed Plan or the problems, grouped by tab and naming the Track that has each problem, with the selected Track checked first (today's behaviour).
- It also owns the Phase and Phase goal edits that today sit in the Phases tab's code-behind: adding a Phase (four weeks by default), the default Phase goal (the Track's first Load Exercise), and what happens to a Phase override when its Session changes.
- Typed numbers on the Phases tab are kept as typed text, like the Sessions tab, with a message when they are not a number. This is the one visible change on the Plan editor and is a fix, not a redesign.
- The Ui edit state keeps only what a page needs: the typed text, the selected Track, the dirty check and the saved Plan. The Plan settings form's building and checking moves into the Core module; any typed-text holder left in Ui has no rules in it.
- Track rules follow ADR 0007 (explicit Tracks, the main Track is the first, Cadence never changes, Tracks are never removed).

### 5. Sheet model

- A new Ui module holds one sheet's state: open, the message, whether it is saving, whether the window can write and the read-only message (from the page context and the screen's guard). Its operations: begin (open and clear the message), close, and submit (run a rule that gives either changes or a message; show the message and stay open, or save through the guard and close when saved).
- The form sheet takes the sheet model as its one state parameter, plus the content and actions fragments, the opener for focus return and the labels it has today. The read-only well and the disabled rule read from the model.
- The Weigh-in sheet becomes one module (rule plus sheet model) used by Home and Weight; the duplicated save goes away.
- The six existing sheets move onto the model: Log weight, Log a past Workout, Do a different Session, Pain check, Logged afterwards and the Today card. Sheets inside the Workout log take their model from the Workout log module.

### Decisions already made (do not re-ask)

- Scope is candidates 1 to 5; Home wording (candidate 6) is out.
- Test seams are as listed under Testing Decisions.
- Behaviour is unchanged apart from the gaps named in Solution and the Phases tab typed-number fix.

## Testing Decisions

- **What makes a good test here:** it drives a module through its interface and checks what the owner would see or what is saved (the snapshot after the command, the result, the message). It never reaches inside a module to assert which internal module was called. Tests for a deepened module replace the tests of the shallow modules it absorbs, rather than sitting on top of them.
- **Regression proof:** the existing bUnit page tests and the whole-app browser tests must stay green through every ticket. They are trimmed only in the same ticket that adds tests covering the same behaviour at the new seam, and the ticket says which were moved.
- **Guarded save:** extend the existing guarded save tests for the value and refusal cases, busy and read-only with a value, and gone. Backup and Import get one test each that a save running elsewhere makes them refuse.
- **Workout log module:** in-process tests on the seeded in-memory app data with the test clock, the fake ticker and the recording wake lock, as the current log actions tests do; that test rig becomes the module's constructor. Required new tests: Finish is refused while a Confirm Set save is running; Logged afterwards is refused while any log save is running; editing a finished Workout reports "no longer there"; resume of kept state. bUnit stays for rendering and focus only.
- **Start decision:** pure Core tests for continue, create and each refusal, for all three kinds of start.
- **Launcher:** one test class on in-memory app data covering opened, refused, busy, read-only and failed, with a recording navigator. The Home, Week and Custom workout draft page tests drop their start-flow cases once the launcher covers them, keeping one smoke test each that the button starts a Workout.
- **Plan draft:** pure Core tests per rule: each Track setting, Phases and Phase goals, selected-Track-first ordering, problems per tab, the four-week default, the default Phase goal, override behaviour, typed text that isn't a number. The Plan editor bUnit suite shrinks to tab switching, Save and the dirty check.
- **Sheet model:** unit tests on in-memory app data for begin, close, refused rule, saved-then-closed, failed-stays-open, busy and read-only. One render test per sheet.
- **Prior art:** the log actions tests and the guarded save tests (in-process Ui tests on seeded app data), Home's view builder tests and the week edit rules tests (pure Core), the page fixture and its fakes.
- All tests green and `dotnet build` at 0 warnings at the end of every ticket.

## Out of Scope

- Moving Home's remaining wording into the Home view (candidate 6 of the review).
- Moving the Workout log's pure view rows into Core (allowed, not required).
- Any visible change beyond the save gaps named in Solution and the Phases tab typed-number fix.
- New features, new screens, data-model or exchange-format changes.
- The open owner items in [P-02](../../docs/phases/P-02.md) and [P-01](../../docs/phases/P-01.md) (A2 assumption differences, B1 and B2 open items).
- The Plan editor list-and-detail layout at 900 px and wider (deferred by Hardening).
- Performance work (Hardening ticket 08) and the manual phone pass (ticket 09).

## Further Notes

- The overlap between Finish and a Confirm Set save was found by reading the code (three separate guards), not by triggering it; the Workout log module's tests must prove the gap is closed.
- After this stage merges, run `/improve-codebase-architecture` again, as [P-02's notes](../../docs/phases/P-02.md) ask after each group, and check that none of the modules listed as already deep in the 2 Dec review became shallow.
- Use the glossary's words in code and tests: Workout (not Session) for what was done, Session for the plan template, Weigh-in, Pain check, Custom workout, Track, main Track.

## Check

`dotnet build` with 0 warnings, and `dotnet test` passes. Browser tests (`dotnet test -p:RunBrowserTests=true`) run where Playwright Chromium is installed, else the PR says they were skipped.
