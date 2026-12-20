using System.Collections.Concurrent;

namespace ShopPos.Api.Services;

/// <summary>
/// Tracks failed login attempts per username over a 15-minute window.
/// </summary>
public class LoginRateLimiter
{
    private const int MaxFailures = 10;
    private static readonly TimeSpan Window = TimeSpan.FromMinutes(15);
    private readonly ConcurrentDictionary<string, List<DateTime>> _failures = new();

    public bool IsRateLimited(string username, DateTime? now = null)
    {
        string key = Normalize(username);
        if (!_failures.TryGetValue(key, out List<DateTime>? timestamps))
        {
            return false;
        }

        DateTime cutoff = (now ?? DateTime.UtcNow) - Window;
        lock (timestamps)
        {
            timestamps.RemoveAll(t => t <= cutoff);
            return timestamps.Count >= MaxFailures;
        }
    }

    public void RecordFailure(string username, DateTime? now = null)
    {
        string key = Normalize(username);
        DateTime current = now ?? DateTime.UtcNow;
        DateTime cutoff = current - Window;

        List<DateTime> timestamps = _failures.GetOrAdd(key, _ => []);
        lock (timestamps)
        {
            timestamps.RemoveAll(t => t <= cutoff);
            timestamps.Add(current);
        }
    }

    public void Reset(string username)
    {
        _failures.TryRemove(Normalize(username), out _);
    }

    private static string Normalize(string username) => username.Trim().ToLowerInvariant();
}
