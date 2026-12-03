using Core.Storage;
using Ui.Log;
using Ui.Saving;
using static Ui.Tests.Pages.PageFixture;

namespace Ui.Tests.Log;

/// <summary>A Workout finished elsewhere is reported by the writer's "no longer open" message, not skipped silently.</summary>
public sealed class LoggedAfterwardsFlowTests
{
    private static readonly DateOnly Today = DateOnly.FromDateTime(Now.UtcDateTime);

    private static async Task<(LoggedAfterwardsFlow Flow, SaveFailureNotice Notice, AppData Data)> OpenFinishedAsync()
    {
        var data = await OpenSeededAsync(plan: Plan(), workouts: InProgress("w-now"));
        await data.CommitAsync(Change.Put(data.Snapshot.Workouts.Single() with { EndedAt = Now }));
        var notice = new SaveFailureNotice();
        return (new LoggedAfterwardsFlow(data, notice), notice, data);
    }

    [Fact]
    public async Task Saving_the_date_of_a_Workout_finished_elsewhere_says_it_is_no_longer_open()
    {
        var (flow, notice, data) = await OpenFinishedAsync();

        await flow.SaveAsync("w-now", Today, Today);

        Assert.Equal("That Workout is no longer open, so nothing was saved.", notice.Message);
        Assert.False(data.Snapshot.Workouts.Single().LoggedAfterwards);
    }

    [Fact]
    public async Task Undoing_on_a_Workout_finished_elsewhere_says_it_is_no_longer_open()
    {
        var (flow, notice, _) = await OpenFinishedAsync();

        await flow.UndoAsync("w-now", Today);

        Assert.Equal("That Workout is no longer open, so nothing was saved.", notice.Message);
    }
}
