# 02: Backup and Import save through the guard

Spec: `workspace/p03-deepening/spec.md` (section 1, last two bullets).

**What to build:** Backup and Import stop keeping their own busy flags and save through the screen's guarded save, so a Backup or an Import is refused while another save is running, and a Backup never captures a half-saved state. The Import applier stops committing on its own: it returns the changes, and the Import screen commits them through the guard. Messages the owner sees for Backup and Import are unchanged.

**Blocked by:** 01 (Guarded save carries a result).

**Status:** ready-for-agent

- [ ] Backup has no busy flag of its own and runs through the guarded save.
- [ ] The Import applier returns changes and never commits; the Import screen commits them through the guarded save.
- [ ] A test shows Backup is refused while a save is running, and one shows Import is refused while a save is running.
- [ ] Backup and Import wording is unchanged (existing tests pass without wording edits).
- [ ] All existing page and browser tests stay green; `dotnet build` has 0 warnings.

## Check

As the spec's Check (`../spec.md#check`).
