using System.Diagnostics;
using Core.Model;
using Core.Rules.Finishing;
using Core.Storage;

namespace Ui.Saving;

/// <summary>
/// Saves changes to one open Workout. It finds the snapshot's latest copy of the Workout (never a copy held since an earlier render,
/// which other changes may have replaced), applies the edit to it and commits through the <see cref="GuardedSave"/>, whose result the
/// caller reads. A Workout that is missing or already has an end time is "no longer open": the notice says so and nothing is saved.
/// The Pain check has its own path (<see cref="AnswerPainCheckAsync"/>), because it answers a Workout that has just been finished.
/// </summary>
public sealed class WorkoutWriter(AppData data, GuardedSave save)
{
    private const string NoLongerOpen = "That Workout is no longer open, so nothing was saved.";

    /// <summary>How the save ended; <see cref="SaveResult{T}.Value"/> is the saved Workout, and <see cref="SaveStatus.Gone"/> means it is no longer open.</summary>
    public Task<SaveResult<Workout>> ChangeAsync(string workoutId, Func<Workout, Workout> change) =>
        EditAsync(workoutId, w => EditResult.Changed(change(w)));

    /// <summary>
    /// Applies an edit that may be refused to an open Workout. The rule runs once, against the latest copy: a refusal commits nothing and
    /// comes back as <see cref="SaveStatus.Refused"/> with its message for the caller to show (it is not a save failure, so the notice is
    /// left alone).
    /// </summary>
    public Task<SaveResult<Workout>> EditAsync(string workoutId, Func<Workout, EditResult> edit) =>
        RunEditAsync(workoutId, edit, w => w.EndedAt is null);

    /// <summary>
    /// Applies the Pain check's answer. The Pain check is asked after Finish has set the end time, so unlike <see cref="EditAsync"/> this
    /// finds a finished Workout; a Workout that does not exist is still "no longer open".
    /// </summary>
    public Task<SaveResult<Workout>> AnswerPainCheckAsync(string workoutId, Func<Workout, EditResult> edit) =>
        RunEditAsync(workoutId, edit, _ => true);

    private Task<SaveResult<Workout>> RunEditAsync(string workoutId, Func<Workout, EditResult> edit, Func<Workout, bool> canEdit) =>
        save.RunAsync(async () =>
        {
            if (data.Snapshot.Workouts.FirstOrDefault(w => w.Id == workoutId) is not { } latest || !canEdit(latest))
            {
                return SaveWork<Workout>.Gone(NoLongerOpen);
            }

            var edited = edit(latest);
            if (edited.Refusal is { } refusal)
            {
                return SaveWork<Workout>.Refused(refusal);
            }

            var changed = edited.Workout ?? throw new UnreachableException("An EditResult is either a changed Workout or a refusal.");
            return SaveWork<Workout>.Committed(await data.CommitAsync(Change.Put(changed)), changed);
        });
}
