using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.FileProviders;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging.Abstractions;
using Zaghlol.Application.Purchases;
using Zaghlol.Infrastructure.Accounts;
using Zaghlol.Infrastructure.AppStore;
using Zaghlol.Infrastructure.Attestation;
using Zaghlol.Infrastructure.Features;
using Zaghlol.Infrastructure.GooglePlay;
using Zaghlol.Infrastructure.Purchases;

namespace Zaghlol.Infrastructure.Tests.Features;

/// <summary>T-369: explicit "off" switches. On unless exactly false; a typo stops the host; off never relaxes a block that is on.</summary>
public sealed class FeatureSwitchesTests
{
    private static IConfiguration Config(params (string Key, string? Value)[] values) =>
        new ConfigurationBuilder().AddInMemoryCollection(values.Select(v => KeyValuePair.Create(v.Key, v.Value))).Build();

    [Theory]
    [InlineData(null, true)]
    [InlineData("", true)]
    [InlineData("true", true)]
    [InlineData("TRUE", true)]
    [InlineData("false", false)]
    [InlineData("False", false)]
    public void AKeyIsOnUnlessItIsExplicitlyFalse(string? value, bool expected)
    {
        var switches = FeatureSwitches.Read(Config((FeatureSwitches.GooglePlayKey, value)));

        Assert.Equal(expected, switches.GooglePlay);
        Assert.True(switches.AppStore && switches.Accounts && switches.Operators);
    }

    [Theory]
    [InlineData("flase")]
    [InlineData("0")]
    [InlineData("no")]
    [InlineData("off")]
    public void AnyOtherValueIsRefusedNamingTheKeyAndNotTheValue(string value)
    {
        var error = Assert.Throws<FeatureSwitchConfigurationException>(() => FeatureSwitches.Read(Config((FeatureSwitches.OperatorsKey, value))));

        Assert.Equal("Operators:Enabled must be true or false.", error.Message);
    }

    [Fact]
    public void NothingConfiguredIsEverythingOn()
    {
        var switches = FeatureSwitches.Read(Config());

        Assert.Equal(FeatureSwitches.AllEnabled, switches);
        Assert.True(switches.AllOn);
        Assert.Empty(switches.Off());
    }

    [Fact]
    public void OffNamesTheKeysThatAreOff()
    {
        var switches = new FeatureSwitches(false, true, false, true);

        Assert.Equal([FeatureSwitches.GooglePlayKey, FeatureSwitches.AccountsKey], switches.Off());
        Assert.True(switches.Purchases);
        Assert.False(new FeatureSwitches(false, false, true, true).Purchases);
    }

    [Fact]
    public void ProductionReadsInertOptionsForASwitchedOffBlockAndStillRefusesAnAbsentOne()
    {
        var production = new Env("Production");

        Assert.False(GooglePlayOptions.Read(Config((FeatureSwitches.GooglePlayKey, "false")), production).Enabled);
        Assert.False(AppStoreOptions.Read(Config((FeatureSwitches.AppStoreKey, "false")), production).Enabled);
        Assert.False(AccountsOptions.Read(Config((FeatureSwitches.AccountsKey, "false")), production).Enabled);

        Assert.Throws<PlayConfigurationException>(() => GooglePlayOptions.Read(Config(), production));
        Assert.Throws<PlayConfigurationException>(() => GooglePlayOptions.Read(Config((FeatureSwitches.GooglePlayKey, "true")), production));
        Assert.Throws<AppStoreConfigurationException>(() => AppStoreOptions.Read(Config(), production));
        Assert.Throws<AccountsConfigurationException>(() => AccountsOptions.Read(Config(), production));
    }

    [Fact]
    public void ASwitchedOffStoreHasNoCredentialNoProductAndNoAttestationSetting()
    {
        var production = new Env("Production");
        var google = GooglePlayOptions.Read(Config((FeatureSwitches.GooglePlayKey, "false"), ("Purchases:Google:Credential", "ignored-credential")), production);
        var apple = AppStoreOptions.Read(Config((FeatureSwitches.AppStoreKey, "false")), production);

        Assert.Equal(PlayCredentialSource.None, google.CredentialSource);
        Assert.Null(google.CredentialJson);
        Assert.Empty(google.Catalog.Products);
        Assert.False(apple.HasCredential);
        Assert.Empty(apple.Catalog.Products);

        // Attestation needs no Team ID or package while its store is off, and still needs them while it is on.
        AttestationOptionsReader.ReadAppAttest(Config((FeatureSwitches.AppStoreKey, "false")), production, string.Empty);
        AttestationOptionsReader.ReadPlayIntegrity(Config((FeatureSwitches.GooglePlayKey, "false")), production, string.Empty);
        Assert.Throws<AttestationConfigurationException>(() => AttestationOptionsReader.ReadAppAttest(Config(), production, string.Empty));
        Assert.Throws<AttestationConfigurationException>(() => AttestationOptionsReader.ReadPlayIntegrity(Config(), production, string.Empty));
    }

    [Fact]
    public async Task ProductionNeedsAVerifierForEveryStoreThatIsOnAndNoneForAStoreThatIsOff()
    {
        var production = new Env("Production");
        var play = new StubVerifier(PurchaseStore.GooglePlay);
        var appStore = new StubVerifier(PurchaseStore.AppStore);
        var grant = new StubGrant();

        Task Run(FeatureSwitches switches, params IStoreVerification[] verifiers) =>
            new PurchasesStartupCheck(grant, verifiers, production, NullLogger<PurchasesStartupCheck>.Instance, switches).StartAsync(CancellationToken.None);

        await Run(FeatureSwitches.AllEnabled, play, appStore);
        await Run(new FeatureSwitches(false, false, true, true));
        await Run(new FeatureSwitches(true, false, true, true), play);
        await Assert.ThrowsAsync<PurchasesConfigurationException>(() => Run(FeatureSwitches.AllEnabled, play));
        await Assert.ThrowsAsync<PurchasesConfigurationException>(() => Run(new FeatureSwitches(false, false, true, true), play));
        await Assert.ThrowsAsync<PurchasesConfigurationException>(() => Run(new FeatureSwitches(true, false, true, true)));
    }

    private sealed class StubVerifier(PurchaseStore store) : IStoreVerification
    {
        public PurchaseStore Store => store;

        public Task<StoreVerificationResult> VerifyAsync(StorePurchaseRef purchase, Zaghlol.Domain.InstallId caller, BindingCheck binding, CancellationToken cancellationToken) =>
            throw new NotSupportedException();
    }

    private sealed class StubGrant : IVerifyGrant
    {
        public Task<VerifyGrantResult> ComposeAsync(StoreVerificationResult verification, VerifyContext context, CancellationToken cancellationToken) =>
            Task.FromResult(VerifyGrantResult.None);
    }

    private sealed class Env(string name) : IHostEnvironment
    {
        public string EnvironmentName { get; set; } = name;

        public string ApplicationName { get; set; } = "test";

        public string ContentRootPath { get; set; } = "/";

        public IFileProvider ContentRootFileProvider { get; set; } = new NullFileProvider();
    }
}
