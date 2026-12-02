using Core.Model;
using Core.Rules.Finishing;
using Core.Storage;

namespace Ui.Saving;

/// <summary>
/// Saves changes to one open Workout. It finds the snapshot's latest copy of the Workout (never a copy held since an earlier render,
/// which other changes may have replaced), applies the edit to it and commits through the <see cref="GuardedSave"/>, whose result the
/// caller reads. A Workout that is missing or already has an end time is "no longer open": the notice says so and nothing is saved.
/// </summary>
public sealed class WorkoutWriter(AppData data, GuardedSave save)
{
    /// <summary>How the save ended; <see cref="SaveResult{T}.Value"/> is the saved Workout, and <see cref="SaveStatus.Gone"/> means it is no longer open.</summary>
    public Task<SaveResult<Workout>> ChangeAsync(string workoutId, Func<Workout, Workout> change) =>
        EditAsync(workoutId, w => EditResult.Changed(change(w)));

    /// <summary>
    /// Applies an edit that may be refused. The rule runs once, against the latest copy: a refusal commits nothing and comes back as
    /// <see cref="SaveStatus.Refused"/> with its message for the caller to show (it is not a save failure, so the notice is left alone).
    /// <paramref name="allowFinished"/> is true only for the Pain check, which answers a Workout that has just been finished.
    /// </summary>
    public Task<SaveResult<Workout>> EditAsync(string workoutId, Func<Workout, EditResult> edit, bool allowFinished = false) =>
        save.RunAsync(async () =>
        {
            if (data.Snapshot.Workouts.FirstOrDefault(w => w.Id == workoutId) is not { } latest || (!allowFinished && latest.EndedAt is not null))
            {
                return SaveWork<Workout>.Gone("That Workout is no longer open, so nothing was saved.");
            }

            var edited = edit(latest);
            if (edited.Workout is not { } changed)
            {
                return SaveWork<Workout>.Refused(edited.Refusal ?? "That change is not allowed.");
            }

            return SaveWork<Workout>.Committed(await data.CommitAsync(Change.Put(changed)), changed);
        });
}
