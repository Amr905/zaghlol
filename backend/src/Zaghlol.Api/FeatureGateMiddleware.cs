using System.Globalization;
using Zaghlol.Api.Problems;
using Zaghlol.Domain;
using Zaghlol.Infrastructure.Features;

namespace Zaghlol.Api;

/// <summary>
/// T-369: a feature that is explicitly switched off (<see cref="FeatureSwitches"/>) answers <c>503 UPSTREAM_UNAVAILABLE</c> with
/// <c>Retry-After</c> before authentication, the body or any store is touched. Only added when at least one switch is off. The
/// purchase endpoints are gated per store inside their handlers (no verifier is registered for a store that is off); this gate
/// covers a whole feature: no store on (verify, restore), RTDN / ASSN of the store that is off, accounts and the operator API.
/// </summary>
internal sealed class FeatureGateMiddleware(RequestDelegate next, FeatureSwitches switches)
{
    /// <summary>Seconds the app is told to wait: a switch changes with a deploy, so retrying soon is pointless.</summary>
    public const int RetryAfterSeconds = 3600;

    public async Task InvokeAsync(HttpContext context)
    {
        ArgumentNullException.ThrowIfNull(context);

        if (IsOff(context.Request.Path, switches))
        {
            context.Response.Headers.CacheControl = "no-store";
            context.Response.Headers.RetryAfter = RetryAfterSeconds.ToString(CultureInfo.InvariantCulture);
            await ApiProblems.WriteAsync(context, StatusCodes.Status503ServiceUnavailable, ErrorCodes.UpstreamUnavailable, RetryAfterSeconds);
            return;
        }

        await next(context);
    }

    internal static bool IsOff(PathString path, FeatureSwitches switches)
    {
        if (!switches.Purchases && (Is(path, "/v1/purchases/verify") || Is(path, "/v1/purchases/restore")))
        {
            return true;
        }

        if (!switches.GooglePlay && Is(path, "/v1/notifications/google"))
        {
            return true;
        }

        if (!switches.AppStore && Is(path, "/v1/notifications/apple"))
        {
            return true;
        }

        if (!switches.Accounts && (path.StartsWithSegments("/v1/accounts", StringComparison.OrdinalIgnoreCase) || Is(path, "/v1/apple/android-callback")))
        {
            return true;
        }

        return !switches.Operators && path.StartsWithSegments("/admin/v1", StringComparison.OrdinalIgnoreCase);
    }

    private static bool Is(PathString path, string route) => path.Equals(route, StringComparison.OrdinalIgnoreCase);
}

/// <summary>The start-up warning that names the switches that are off (names only).</summary>
internal static partial class FeatureSwitchesLog
{
    public static void Report(ILogger logger, FeatureSwitches switches)
    {
        ArgumentNullException.ThrowIfNull(logger);

        if (!switches.AllOn)
        {
            SwitchedOff(logger, string.Join(", ", switches.Off()));
        }
    }

    [LoggerMessage(Level = LogLevel.Warning, Message = "Features switched off by configuration (their endpoints answer 503 and nothing is granted): {Switches}")]
    private static partial void SwitchedOff(ILogger logger, string switches);
}
