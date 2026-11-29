using System.Net;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.DependencyInjection;
using Serilog.Core;
using Zaghlol.Api.Auth;
using Zaghlol.Application.Purchases;
using Zaghlol.Infrastructure.Accounts;
using Zaghlol.Infrastructure.AppStore;
using Zaghlol.Infrastructure.Features;
using Zaghlol.Infrastructure.GooglePlay;
using Zaghlol.Testing;

namespace Zaghlol.Api.Tests;

/// <summary>
/// T-369: the real API in Production with only the settings of a first deploy (database, HostSecrets keys with the custody
/// opt-in, forwarded-headers declaration) and the four explicit "off" switches starts, serves health, and refuses every switched-off
/// endpoint with 503 and no grant; a missing block without its switch, or a mistyped switch, still stops the host.
/// </summary>
[Collection(ApiHostGroup.Name)]
public sealed class FeatureSwitchesHostTests : IDisposable
{
    private const string Unreachable = "Host=127.0.0.1;Port=1;Database=none;Username=none";

    private static readonly string[] SwitchKeys =
    [
        FeatureSwitches.GooglePlayKey, FeatureSwitches.AppStoreKey, FeatureSwitches.AccountsKey, FeatureSwitches.OperatorsKey,
    ];

    private readonly HostSecretsKeySet keys = new();
    private readonly CapturingSink logs = new();
    private readonly ECDsa appleKey = ECDsa.Create(ECCurve.NamedCurves.nistP256);
    private readonly FakeOidcIssuer issuer = new();

    public void Dispose()
    {
        appleKey.Dispose();
        issuer.Dispose();
    }

    [Fact]
    public async Task ProductionStartsWithTheMinimalSetAndEveryFeatureSwitchedOffAndAnswers503OnThem()
    {
        using var factory = Minimal(settings => { });
        using var client = factory.CreateClient();

        using var health = await client.GetAsync(new Uri("/v1/health", UriKind.Relative));

        // The database is unreachable on purpose, so readiness is the 503 problem; the host started and serves (CI's Testcontainers
        // suites cover the healthy 200 with a real database).
        Assert.Equal(HttpStatusCode.ServiceUnavailable, health.StatusCode);
        Assert.Contains(logs.Entries, e => e.Contains("Features switched off by configuration", StringComparison.Ordinal));

        // Nothing can verify a purchase: no store verifier exists, so no Gold is ever granted.
        Assert.Empty(factory.Services.GetServices<IStoreVerification>());
        Assert.IsType<RejectAllOperatorTokenValidator>(factory.Services.GetRequiredService<IOperatorTokenValidator>());
        Assert.False(factory.Services.GetRequiredService<GooglePlayOptions>().Enabled);
        Assert.False(factory.Services.GetRequiredService<AppStoreOptions>().Enabled);
        Assert.False(factory.Services.GetRequiredService<AccountsOptions>().Enabled);

        foreach (var (method, path) in new[]
        {
            ("POST", "/v1/purchases/verify"),
            ("POST", "/v1/purchases/restore"),
            ("POST", "/v1/notifications/google"),
            ("POST", "/v1/notifications/apple"),
            ("POST", "/v1/accounts/signin"),
            ("POST", "/v1/accounts/signout"),
            ("DELETE", "/v1/accounts/me"),
            ("POST", "/v1/apple/android-callback"),
            ("GET", "/admin/v1/flags"),
            ("GET", "/admin/v1/catalog/draft"),
        })
        {
            using var request = new HttpRequestMessage(new HttpMethod(method), path);
            using var response = await client.SendAsync(request);
            Assert.Equal(HttpStatusCode.ServiceUnavailable, response.StatusCode);
            Assert.True(response.Headers.RetryAfter is not null, path);
            var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
            Assert.Equal("UPSTREAM_UNAVAILABLE", problem.GetProperty("code").GetString());
        }
    }

    [Fact]
    public void ProductionStartsWithEmbeddedWorkersAndOnlyTheNonStoreJobsRun()
    {
        using var factory = Minimal(settings =>
        {
            settings["Hosting:EmbeddedWorkers"] = "true";
            settings["ConnectionStrings:Worker"] = Unreachable;
        });

        var jobs = factory.Services.GetServices<Microsoft.Extensions.Hosting.IHostedService>().Select(h => h.GetType().Name).ToList();

        Assert.Contains("PriceFetcherService", jobs);
        Assert.Contains("RetentionPurgerService", jobs);
        Assert.DoesNotContain(jobs, j => j.StartsWith("Play", StringComparison.Ordinal) || j.StartsWith("Apple", StringComparison.Ordinal));
    }

    [Fact]
    public void ProductionStartsWithEmbeddedWorkersAndGooglePurchasesOnAndRegistersThePlayJobs()
    {
        using var factory = Minimal(settings =>
        {
            settings["Hosting:EmbeddedWorkers"] = "true";
            settings["ConnectionStrings:Worker"] = Unreachable;
            settings.Remove(FeatureSwitches.GooglePlayKey);
            AddGoogle(settings);
        });

        var jobs = factory.Services.GetServices<Microsoft.Extensions.Hosting.IHostedService>().Select(h => h.GetType().Name).ToList();

        foreach (var job in new[] { "PlayAckSweeperService", "PlayNotificationProcessorService", "PlayVoidedReconcileService", "PlayExpirySweepService", "PriceFetcherService" })
        {
            Assert.Contains(job, jobs);
        }

        Assert.DoesNotContain(jobs, j => j.StartsWith("Apple", StringComparison.Ordinal));
        var budget = factory.Services.GetRequiredService<PlayCallBudget>();
        Assert.Equal(PlayBudgetPartition.Embedded, budget.Partition);
        Assert.True(budget.TryAcquire(StoreLane.Verify));
        Assert.True(budget.TryAcquire(StoreLane.Notification));
        Assert.Single(factory.Services.GetServices<IStoreVerification>());
    }

    [Fact]
    public void ProductionStartsWithEmbeddedWorkersAndApplePurchasesOnAndRegistersTheAppleJobs()
    {
        using var factory = Minimal(settings =>
        {
            settings["Hosting:EmbeddedWorkers"] = "true";
            settings["ConnectionStrings:Worker"] = Unreachable;
            settings.Remove(FeatureSwitches.AppStoreKey);
            AddApple(settings);
        });

        var jobs = factory.Services.GetServices<Microsoft.Extensions.Hosting.IHostedService>().Select(h => h.GetType().Name).ToList();

        foreach (var job in new[] { "AppleNotificationProcessorService", "AppleNotificationHistoryService", "AppleExpirySweepService", "PriceFetcherService" })
        {
            Assert.Contains(job, jobs);
        }

        Assert.DoesNotContain(jobs, j => j.StartsWith("Play", StringComparison.Ordinal));
        var budget = factory.Services.GetRequiredService<AppleCallBudget>();
        Assert.Equal(AppleBudgetPartition.Embedded, budget.Partition);
        Assert.True(budget.TryAcquire(StoreLane.Verify));
        Assert.True(budget.TryAcquire(StoreLane.Notification));
        Assert.Single(factory.Services.GetServices<IStoreVerification>());
    }

    private static void AddGoogle(Dictionary<string, string?> settings)
    {
        settings["Purchases:Google:PackageName"] = "app.zaghlol";
        settings["Purchases:Google:CredentialSource"] = "ApplicationDefault";
        settings["Purchases:Google:Rtdn:Audience"] = "https://api.zaghlol.app/v1/notifications/google";
        settings["Purchases:Google:Rtdn:PushServiceAccount"] = "push@zaghlol-test.iam.gserviceaccount.com";
        foreach (var (plan, kind) in new[] { ("monthly", "subscription"), ("yearly", "subscription"), ("lifetime", "onetime") })
        {
            settings[$"Purchases:Google:Products:zaghlol_gold_{plan}:Kind"] = kind;
            settings[$"Purchases:Google:Products:zaghlol_gold_{plan}:Plan"] = plan;
        }
    }

    private void AddApple(Dictionary<string, string?> settings)
    {
        settings["Purchases:Apple:BundleId"] = "app.zaghlol";
        settings["Purchases:Apple:AllowSandbox"] = "true";
        settings["Purchases:Apple:IssuerId"] = "57246542-96fe-1a63-e053-0824d011072a";
        settings["Purchases:Apple:KeyId"] = "ABCDE12345";
        settings["Purchases:Apple:PrivateKey"] = appleKey.ExportPkcs8PrivateKeyPem();
        settings["Attestation:AppAttest:TeamId"] = "ABCDE12345";
        foreach (var (plan, type) in new[] { ("monthly", "auto_renewable"), ("yearly", "auto_renewable"), ("lifetime", "non_consumable") })
        {
            settings[$"Purchases:Apple:Products:zaghlol_gold_{plan}:Type"] = type;
            settings[$"Purchases:Apple:Products:zaghlol_gold_{plan}:Plan"] = plan;
        }
    }

    [Fact]
    public void TheGateLeavesInstallSyncCatalogEntitlementPricesAndHealthAlone()
    {
        var allOff = new FeatureSwitches(false, false, false, false);

        foreach (var path in new[] { "/v1/health", "/v1/installs", "/v1/installs/me", "/v1/sync", "/v1/entitlement", "/v1/catalog/1/full", "/v1/catalog/delta", "/v1/contributions" })
        {
            Assert.False(FeatureGateMiddleware.IsOff(path, allOff), path);
        }
    }

    [Fact]
    public void OneStoreOffKeepsTheOtherStoresRoutes()
    {
        var googleOnly = new FeatureSwitches(true, false, true, true);

        Assert.False(FeatureGateMiddleware.IsOff("/v1/purchases/verify", googleOnly));
        Assert.False(FeatureGateMiddleware.IsOff("/v1/notifications/google", googleOnly));
        Assert.True(FeatureGateMiddleware.IsOff("/v1/notifications/apple", googleOnly));
        Assert.False(FeatureGateMiddleware.IsOff("/v1/accounts/signin", googleOnly));
        Assert.False(FeatureGateMiddleware.IsOff("/admin/v1/flags", googleOnly));
    }

    [Theory]
    [InlineData(FeatureSwitches.GooglePlayKey, typeof(PlayConfigurationException))]
    [InlineData(FeatureSwitches.AppStoreKey, typeof(AppStoreConfigurationException))]
    [InlineData(FeatureSwitches.AccountsKey, typeof(AccountsConfigurationException))]
    [InlineData(FeatureSwitches.OperatorsKey, typeof(OperatorAuthConfigurationException))]
    public void AnAbsentBlockWithoutItsExplicitSwitchStillStopsProduction(string switchKey, Type refusal)
    {
        var error = ApiStartRefusal.Expect(() => Minimal(settings => settings.Remove(switchKey)));

        Assert.Contains(HostStartupTests.Chain(error), e => e.GetType() == refusal);
    }

    [Theory]
    [InlineData("flase")]
    [InlineData("0")]
    [InlineData("off")]
    public void AMistypedSwitchStopsTheHostInsteadOfTurningAnythingOff(string value)
    {
        var error = ApiStartRefusal.Expect(() => Minimal(settings => settings[FeatureSwitches.GooglePlayKey] = value));

        Assert.Contains(HostStartupTests.Chain(error), e => e is FeatureSwitchConfigurationException && e.Message.StartsWith(FeatureSwitches.GooglePlayKey, StringComparison.Ordinal));
    }

    [Fact]
    public void ASwitchThatIsOnStillValidatesItsBlockInFull()
    {
        // Enabled=true is the same as absent: the missing Google settings still stop Production.
        var error = ApiStartRefusal.Expect(() => Minimal(settings => settings[FeatureSwitches.GooglePlayKey] = "true"));

        Assert.Contains(HostStartupTests.Chain(error), e => e is PlayConfigurationException);
    }

    private WebApplicationFactory<Program> Minimal(Action<Dictionary<string, string?>> change)
    {
        var settings = keys.Settings();
        settings["ConnectionStrings:App"] = Unreachable;
        settings["ConnectionStrings:Admin"] = Unreachable;
        settings["Database:AllowInsecureTransport"] = "true";
        settings["ForwardedHeaders:NoProxy"] = "true";
        foreach (var key in SwitchKeys)
        {
            settings[key] = "false";
        }

        change(settings);
        var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Production");
            foreach (var (key, value) in settings)
            {
                builder.UseSetting(key, value);
            }

            builder.ConfigureServices(services => services.AddSingleton<ILogEventSink>(logs));
        });
        return factory;
    }
}
