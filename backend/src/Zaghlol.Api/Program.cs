using Serilog;
using Serilog.Core;
using Zaghlol.Api;
using Zaghlol.Api.Auth;
using Zaghlol.Api.Dev;
using Zaghlol.Api.Endpoints;
using Zaghlol.Api.Endpoints.Admin;
using Zaghlol.Api.Endpoints.V1;
using Zaghlol.Api.Observability;
using Zaghlol.Api.RateLimiting;
using Zaghlol.Application;
using Zaghlol.Application.Llm.Ask;
using Zaghlol.Infrastructure;
using Zaghlol.Infrastructure.Accounts;
using Zaghlol.Infrastructure.AppStore;
using Zaghlol.Infrastructure.Attestation;
using Zaghlol.Infrastructure.Catalog;
using Zaghlol.Infrastructure.Config;
using Zaghlol.Infrastructure.Contributions;
using Zaghlol.Infrastructure.Entitlements;
using Zaghlol.Infrastructure.Features;
using Zaghlol.Infrastructure.Flags;
using Zaghlol.Infrastructure.GooglePlay;
using Zaghlol.Infrastructure.Kms;
using Zaghlol.Infrastructure.Llm;
using Zaghlol.Infrastructure.Llm.Categorise;
using Zaghlol.Infrastructure.Llm.Quota;
using Zaghlol.Infrastructure.Llm.Spend;
using Zaghlol.Infrastructure.Logging;
using Zaghlol.Infrastructure.Observability;
using Zaghlol.Infrastructure.Persistence;
using Zaghlol.Infrastructure.Prices;
using Zaghlol.Infrastructure.Purchases;
using Zaghlol.Infrastructure.Reports;
using Zaghlol.Infrastructure.Seats;
using Zaghlol.Infrastructure.Support;

// `dotnet Zaghlol.Api.dll --healthcheck` is used by container health checks (the runtime image has no shell or curl).
if (args.Contains("--healthcheck", StringComparer.Ordinal))
{
    return await HealthProbe.RunAsync();
}

var builder = WebApplication.CreateBuilder(args);

// DEV ONLY: key ring from a file in the phone-test compose stack (Development only).
DevKeyEnvFile.AddIfConfigured(builder.Configuration, builder.Environment);

EmbeddedWorkers.ApplyDefaults(builder.Configuration, builder.Environment.ContentRootPath);

builder.WebHost.ConfigureKestrel(options => options.AddServerHeader = false);

builder.Host.UseSerilog((_, services, logger) =>
{
    logger.ConfigureZaghlol("api");
    foreach (var sink in services.GetServices<ILogEventSink>())
    {
        logger.WriteTo.Sink(sink);
    }
});

// T-369: explicit "off" switches for stores, accounts and operators (absent = on, fully validated; a typo stops the host).
var switches = FeatureSwitches.Read(builder.Configuration);
builder.Services.AddSingleton(switches);

builder.Services.AddApplication();
builder.Services.AddInfrastructure();

// Signing, keyed hashes and envelopes through the KMS (T-123); refuses to start on a misconfigured key ring.
builder.Services.AddZaghlolKms();
// Seat-key proofs and K_seat keyed hashes (T-182); the K_seat startup check refuses a wrong or rotated key outside Development/Testing.
builder.Services.AddZaghlolSeatKeys();
// The seat service (T-184): every channel's seat decision runs through it, in the caller's transaction.
builder.Services.AddZaghlolSeats();

// Two logins: app_rw for /v1/*, ops_rw for /admin/v1/* (T-122), so an injection in /v1 can't write catalog or audit rows.
builder.Services.AddZaghlolDatabase(EmbeddedWorkers.DatabaseRoles(builder.Configuration));
builder.Services.AddDatabaseReadiness();
builder.Services.AddZaghlolHttp();

// OpenTelemetry (redacted spans, the Zaghlol meter) and the monthly log key for installHash (T-138).
builder.Services.AddZaghlolApiTelemetry(builder.Configuration, builder.Environment);
builder.Services.AddZaghlolLogPseudonymizer();

// Install registration, install-token auth and the idempotency store (T-124); after the pseudonymizer for its startup check.
builder.Services.AddZaghlolInstalls();

// Catalog versions, deltas, signed snapshots and the operator draft/publish API (T-125); operator auth comes from AddOperatorAuthentication and AddZaghlolOperatorAuth (T-136).
builder.Services.AddZaghlolCatalog();
// Contribution review queue (T-129): promote edits the draft under the catalog lock, so it follows the catalog registration.
builder.Services.AddZaghlolContributionAdmin();
// AI-category review (T-354): the same draft-catalog promote path, on the Admin login.
builder.Services.AddZaghlolLlmCatReview();
builder.Services.AddZaghlolOpsReports();
// Feature flags (T-126): the admin store on the Admin login, the reader on the App login, the ops-channel notifier.
builder.Services.AddZaghlolFlagAdmin();
builder.Services.AddZaghlolFlagReader();
// Remote config (T-334): admin store and per-request reader; the sync `config` block, `llm.provider` and the LLM feature gate read it.
builder.Services.AddZaghlolRemoteConfig();
// Price cache reader (App login) and operator override (Admin login) (T-127).
builder.Services.AddZaghlolPrices();
// Entitlement tokens, the seat at verify and the sync's entitlement block (T-132). Before the sync and purchase registrations,
// whose NullSyncEntitlementBlock / NullVerifyGrant placeholders are TryAdd.
builder.Services.AddZaghlolEntitlements();
// Daily sync (T-128): throttle, composition, intake; after the catalog, flag and price readers it composes from.
builder.Services.AddZaghlolSync();
// Purchase verify (T-130, T-131): the Google Play and App Store clients, verifiers and support order lookups on the App login
// (AddZaghlolPurchaseVerification adds the App Store services). Production refuses to start while the NullVerifyGrant
// placeholder (T-132) is registered.
// With Hosting:EmbeddedWorkers=true one process runs the API and the worker jobs, so each store registers the combined budget
// partition first (T-371); otherwise the API partition, and the separate worker registers its own.
builder.Services.AddZaghlolGooglePlay(EmbeddedWorkers.PlayPartition(builder.Configuration));
builder.Services.AddZaghlolAppStore(EmbeddedWorkers.ApplePartition(builder.Configuration));
builder.Services.AddZaghlolPurchaseVerification(switches);
// DEV ONLY (Dev:FakeStores=true, Development only): a fake Play API and POST /dev/v1/grant-gold for testing Gold without Google Play.
builder.Services.AddZaghlolDevFakeStores(builder.Configuration, builder.Environment);
// Restore (T-185): Play Integrity and App Attest verifiers (T-181, FU-120) and the restore flow; Production refuses to start unless the
// real verifiers are registered, and the pinned Apple root and Attestation:* settings are validated at startup.
builder.Services.AddZaghlolAttestation();
builder.Services.AddZaghlolRestore();
// LLM attestation (T-336): Llm:Attestation:Mode read once at startup; Fake only in Development/Testing, ReportOnly only in Staging,
// Production always enforces with the real verifiers (startup check).
builder.Services.AddZaghlolLlmAttestation();
// LLM gateway (T-349): the provider adapters, registry and keys (T-333), the quota store (T-335), the spend ledger and cap guard (T-339; the ops alert
// sink comes from AddZaghlolFlagAdmin, the remote config from AddZaghlolRemoteConfig) and the Ask plan pipeline with its buckets.
builder.Services.AddZaghlolLlm(builder.Configuration);
builder.Services.AddZaghlolLlmQuota();
builder.Services.AddZaghlolLlmSpend();
builder.Services.AddSingleton<ILlmRateLimiter, LlmRateLimiter>();
builder.Services.AddZaghlolAskPlan();
// Automatic categories for unknown merchants (T-352): POST /v1/categorise over the same gate chain, the published catalog and the answer cache.
builder.Services.AddZaghlolCategorise();
// App Store Server Notifications V2 ingest (T-134): verify and store only, on the App login; the worker processes.
builder.Services.AddZaghlolAppleNotificationIngest();
// Google RTDN push (T-133): Pub/Sub OIDC before the body, store only, on the App login; the worker processes. Production refuses to
// start without Purchases:Google:Rtdn:Audience and PushServiceAccount.
builder.Services.AddZaghlolGoogleNotifications();

// Accounts (T-135): Google / Apple ID-token sign-in, link, sign-out, delete. The verifier's JWKS caches come from the Api; Accounts:* is
// validated at startup (Production refuses to start without the client IDs, the Services ID and the Sign in with Apple key).
builder.Services.AddZaghlolIdTokenVerification();
builder.Services.AddZaghlolAccounts();

// Operator OIDC + MFA, the operator directory and the startup check (T-136); the audited support lookup on the Admin login.
builder.Services.AddZaghlolOperatorAuth();
builder.Services.AddZaghlolSupport();

// Hosting:EmbeddedWorkers=true (T-206, one IIS site): the worker jobs run in this process on the Worker login. Off by default.
builder.Services.AddEmbeddedWorkersIfEnabled(builder.Configuration);

var app = builder.Build();

// Resolved before RunAsync, which disposes the host and its service provider (BUG-002): reading it afterwards threw
// ObjectDisposedException on every graceful shutdown and the process exited 134.
var exitCode = app.Services.GetRequiredService<HostExitCode>();

FeatureSwitchesLog.Report(app.Logger, switches);
app.UseZaghlolPipeline();
app.MapHealth();
app.MapInstalls();
app.MapSync();
app.MapAsk();
app.MapCategorise();
app.MapPurchases();
app.MapEntitlement();
app.MapAccounts();
app.MapAppleNotifications();
app.MapGoogleNotifications();
app.MapCatalog();
app.MapCatalogAdmin();
app.MapContributionAdmin();
app.MapLlmCatReviewAdmin();
app.MapOpsReports();
app.MapFlagAdmin();
app.MapConfigAdmin();
app.MapSupportAdmin();
app.MapPriceAdmin();
app.MapDevFakeStores();

await app.RunAsync();

// Non-zero when a guard stopped the host (FU-023), e.g. a rejected database login.
return exitCode.Value;

public partial class Program;
