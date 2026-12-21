# 08: Sheet model and the shared Weigh-in sheet

Spec: `workspace/p03-deepening/spec.md` (section 5, "Sheet model").

**What to build:** A new Ui sheet model holds one sheet's state: open, the message, whether it is saving, whether the window can write and the read-only message (from the page context and the screen's guarded save). Its operations are begin (open and clear the message), close, and submit (run a rule that gives changes or a message; on a message stay open and show it, otherwise save through the guard and close when saved). This is the expand step: the form sheet accepts the model alongside its current parameters, so no existing sheet breaks. The Weigh-in sheet becomes one module (Weigh-in rule plus sheet model) used by both Home and Weight, which removes the duplicated save.

**Blocked by:** 01 (Guarded save carries a result).

**Status:** ready-for-agent

- [ ] Sheet model unit tests on in-memory app data cover begin, close, refused rule, saved then closed, failed stays open, busy and read-only.
- [ ] The form sheet renders from the model when given one, and from its current parameters otherwise.
- [ ] Home and Weight use one Weigh-in sheet; the duplicated Weigh-in save no longer exists.
- [ ] Log weight behaves the same on both screens (existing tests pass without behaviour edits).
- [ ] All existing page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
