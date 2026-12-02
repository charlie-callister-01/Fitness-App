using Core.Storage;

namespace Ui.Saving;

/// <summary>How a guarded save ended.</summary>
public enum SaveStatus
{
    /// <summary>The change was committed.</summary>
    Saved,

    /// <summary>The commit was attempted and failed; the failure notice says why.</summary>
    Failed,

    /// <summary>Another save was already running, so this one did nothing.</summary>
    Busy,

    /// <summary>This window cannot write, so nothing was attempted.</summary>
    ReadOnly,

    /// <summary>The record to change is no longer there; the failure notice says so.</summary>
    Gone,

    /// <summary>The work's rule refused the change: nothing was committed, and the result carries the message for the caller to show. It is not a failure, so the notice is left alone.</summary>
    Refused,

    /// <summary>Nothing was committed because there was nothing to change.</summary>
    NothingToSave,
}

/// <summary>What a guarded save came to. <see cref="Commit"/> is the commit's result when one was attempted.</summary>
public sealed record SaveResult(SaveStatus Status, CommitResult? Commit = null)
{
    public bool IsSaved => Status == SaveStatus.Saved;
}

/// <summary>
/// What a guarded save that carries a value came to: <see cref="Value"/> is set only when saved, and <see cref="Refusal"/> only when the
/// work refused the change.
/// </summary>
public sealed record SaveResult<T>
{
    private SaveResult(SaveStatus status, CommitResult? commit = null, T? value = default, string? refusal = null)
    {
        Status = status;
        Commit = commit;
        Value = value;
        Refusal = refusal;
    }

    public SaveStatus Status { get; }

    /// <summary>The commit's result when one was attempted (saved or failed).</summary>
    public CommitResult? Commit { get; }

    /// <summary>The value the work handed back; set only when saved.</summary>
    public T? Value { get; }

    /// <summary>The refusal message; set only when refused.</summary>
    public string? Refusal { get; }

    public bool IsSaved => Status == SaveStatus.Saved;

    public static SaveResult<T> Saved(CommitResult commit, T value) => new(SaveStatus.Saved, commit, value);

    public static SaveResult<T> Failed(CommitResult commit) => new(SaveStatus.Failed, commit);

    public static SaveResult<T> Refused(string message) => new(SaveStatus.Refused, refusal: message);

    public static SaveResult<T> Gone() => new(SaveStatus.Gone);

    public static SaveResult<T> NothingToSave() => new(SaveStatus.NothingToSave);

    public static SaveResult<T> Busy() => new(SaveStatus.Busy);

    public static SaveResult<T> ReadOnly() => new(SaveStatus.ReadOnly);
}

/// <summary>What the work run under the guard did, so the guard can report it: a commit, a record that has disappeared, or nothing.</summary>
public abstract record SaveWork
{
    /// <summary>The work committed a change; this is the commit's result.</summary>
    public static SaveWork Committed(CommitResult result) => new CommitWork(result);

    /// <summary>The record to change is gone: <paramref name="message"/> goes to the failure notice and nothing is saved.</summary>
    public static SaveWork Gone(string message) => new GoneWork(message);

    /// <summary>No commit was needed or allowed (a rule refused, or there was nothing to change).</summary>
    public static SaveWork None { get; } = new NoWork();

    internal sealed record CommitWork(CommitResult Result) : SaveWork;

    internal sealed record GoneWork(string Message) : SaveWork;

    internal sealed record NoWork : SaveWork;
}

/// <summary>What the work run under the guard did when it hands back a value: a commit plus the value, a refusal, a record that has disappeared, or nothing.</summary>
public abstract record SaveWork<T>
{
    /// <summary>The work committed a change: the commit's result plus <paramref name="value"/>, which the caller gets when it was saved.</summary>
    public static SaveWork<T> Committed(CommitResult result, T value) => new CommitWork(result, value);

    /// <summary>A rule refused the change: nothing is saved, the notice is left alone and <paramref name="message"/> goes back to the caller to show.</summary>
    public static SaveWork<T> Refused(string message) => new RefusedWork(message);

    /// <summary>The record to change is gone: <paramref name="message"/> goes to the failure notice and nothing is saved.</summary>
    public static SaveWork<T> Gone(string message) => new GoneWork(message);

    /// <summary>No commit was needed or allowed.</summary>
    public static SaveWork<T> None { get; } = new NoWork();

    internal sealed record CommitWork(CommitResult Result, T Value) : SaveWork<T>;

    internal sealed record RefusedWork(string Message) : SaveWork<T>;

    internal sealed record GoneWork(string Message) : SaveWork<T>;

    internal sealed record NoWork : SaveWork<T>;
}

/// <summary>
/// The one way a screen saves. A second request while one is saving does nothing (<see cref="SaveStatus.Busy"/>); a window that cannot
/// write refuses (<see cref="SaveStatus.ReadOnly"/>); the work commits; a record that has disappeared is reported as "no longer there";
/// and the outcome of the commit goes to the <see cref="SaveFailureNotice"/>. Callers read the <see cref="SaveResult"/> and keep only
/// their own screen state.
/// </summary>
public sealed class GuardedSave(AppData data, SaveFailureNotice notice)
{
    /// <summary>A save is running.</summary>
    public bool IsBusy { get; private set; }

    /// <summary>This window can write (it is not read-only or failed).</summary>
    public bool CanWrite => data.Health.CanWrite;

    /// <summary>Whether a tap should save: nothing is saving and this window can write.</summary>
    public bool CanAct => !IsBusy && CanWrite;

    /// <summary>Raised when a save starts (after <see cref="IsBusy"/> is set, before the work runs), so a screen can show it as saving.</summary>
    public event Action? Started;

    /// <summary>Commits <paramref name="changes"/> under the guard.</summary>
    public Task<SaveResult> CommitAsync(IReadOnlyList<Change> changes, bool requireWrite = true) =>
        RunAsync(async () => SaveWork.Committed(await data.CommitAsync(changes)), requireWrite);

    /// <summary>Commits one change under the guard.</summary>
    public Task<SaveResult> CommitAsync(Change change, bool requireWrite = true) => CommitAsync([change], requireWrite);

    /// <summary>
    /// Runs <paramref name="work"/> under the guard. <paramref name="requireWrite"/> is false only for a live control that has no
    /// disabled state (the Theme choice): the commit's own failure is then what the notice reports.
    /// </summary>
    public async Task<SaveResult> RunAsync(Func<Task<SaveWork>> work, bool requireWrite = true)
    {
        var result = await RunAsync(
            async () => await work() switch
            {
                SaveWork.CommitWork commit => SaveWork<Unit>.Committed(commit.Result, default),
                SaveWork.GoneWork gone => SaveWork<Unit>.Gone(gone.Message),
                _ => SaveWork<Unit>.None,
            },
            requireWrite);
        return new SaveResult(result.Status, result.Commit);
    }

    /// <summary>
    /// Runs <paramref name="work"/> under the guard and hands back its value or refusal in the result. Busy and read-only win before the
    /// work runs; the commit's outcome goes to the failure notice, but a refusal does not.
    /// </summary>
    public async Task<SaveResult<T>> RunAsync<T>(Func<Task<SaveWork<T>>> work, bool requireWrite = true)
    {
        if (IsBusy)
        {
            return SaveResult<T>.Busy();
        }

        if (requireWrite && !CanWrite)
        {
            return SaveResult<T>.ReadOnly();
        }

        IsBusy = true;
        Started?.Invoke();
        try
        {
            switch (await work())
            {
                case SaveWork<T>.CommitWork commit:
                    notice.Report(commit.Result);
                    return commit.Result is CommitResult.Committed
                        ? SaveResult<T>.Saved(commit.Result, commit.Value)
                        : SaveResult<T>.Failed(commit.Result);
                case SaveWork<T>.RefusedWork refused:
                    return SaveResult<T>.Refused(refused.Message);
                case SaveWork<T>.GoneWork gone:
                    notice.ReportMessage(gone.Message);
                    return SaveResult<T>.Gone();
                default:
                    return SaveResult<T>.NothingToSave();
            }
        }
        finally
        {
            IsBusy = false;
        }
    }
}
