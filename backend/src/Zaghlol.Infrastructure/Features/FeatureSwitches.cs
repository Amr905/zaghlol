using Microsoft.Extensions.Configuration;
using Zaghlol.Domain;

namespace Zaghlol.Infrastructure.Features;

/// <summary>A feature switch holds something other than <c>true</c> or <c>false</c>. Names the key, never the value.</summary>
public sealed class FeatureSwitchConfigurationException : SafeException
{
    public FeatureSwitchConfigurationException(string message)
        : base(message)
    {
    }
}

/// <summary>
/// T-369: explicit "this feature is off" switches for a first Production deploy that has no store accounts, no Sign in with Apple /
/// Google and no operator IdP yet. A switch is <b>on unless it is explicitly <c>false</c></b>: an absent key keeps today's full
/// validation (a missing block still refuses to start in Production), so a typo or a forgotten block can never silently turn
/// verification off. Any value other than <c>true</c> / <c>false</c> (a typo such as <c>flase</c>) stops the host.
/// <list type="bullet">
/// <item><c>Purchases:Google:Enabled</c>: Play verify, RTDN, the Play jobs and Play Integrity (restore on Android).</item>
/// <item><c>Purchases:Apple:Enabled</c>: App Store verify, ASSN V2, the App Store jobs and App Attest (restore on iOS).</item>
/// <item><c>Accounts:Enabled</c>: Sign in with Apple / Google (sign-in, sign-out, delete account, the Android callback, the revocation retry).</item>
/// <item><c>Operators:Enabled</c>: operator OIDC and every <c>/admin/v1</c> endpoint.</item>
/// </list>
/// Off means fail closed: the endpoints answer <c>503 UPSTREAM_UNAVAILABLE</c>, the verifier of the store is not registered (so nothing
/// grants Gold), and the block's other settings are ignored. Nothing here ever enables a fake provider.
/// </summary>
public sealed record FeatureSwitches(bool GooglePlay, bool AppStore, bool Accounts, bool Operators)
{
    public const string GooglePlayKey = "Purchases:Google:Enabled";

    public const string AppStoreKey = "Purchases:Apple:Enabled";

    public const string AccountsKey = "Accounts:Enabled";

    public const string OperatorsKey = "Operators:Enabled";

    /// <summary>Everything on: the behaviour before T-369, and the default of every host that does not read the configuration.</summary>
    public static FeatureSwitches AllEnabled { get; } = new(true, true, true, true);

    /// <summary>Any purchase path (verify, restore) exists while at least one store is on.</summary>
    public bool Purchases => GooglePlay || AppStore;

    public bool AllOn => GooglePlay && AppStore && Accounts && Operators;

    /// <summary>The configuration keys that are switched off, for the start-up warning (names only).</summary>
    public IReadOnlyList<string> Off()
    {
        var off = new List<string>();
        if (!GooglePlay)
        {
            off.Add(GooglePlayKey);
        }

        if (!AppStore)
        {
            off.Add(AppStoreKey);
        }

        if (!Accounts)
        {
            off.Add(AccountsKey);
        }

        if (!Operators)
        {
            off.Add(OperatorsKey);
        }

        return off;
    }

    public static FeatureSwitches Read(IConfiguration configuration)
    {
        ArgumentNullException.ThrowIfNull(configuration);

        return new FeatureSwitches(
            Flag(configuration, GooglePlayKey),
            Flag(configuration, AppStoreKey),
            Flag(configuration, AccountsKey),
            Flag(configuration, OperatorsKey));
    }

    private static bool Flag(IConfiguration configuration, string key)
    {
        var value = configuration[key]?.Trim();
        if (string.IsNullOrEmpty(value) || value.Equals("true", StringComparison.OrdinalIgnoreCase))
        {
            return true;
        }

        return value.Equals("false", StringComparison.OrdinalIgnoreCase)
            ? false
            : throw new FeatureSwitchConfigurationException($"{key} must be true or false.");
    }
}
