using System.Formats.Asn1;
using System.Security.Cryptography;
using Zaghlol.Infrastructure.Kms;

namespace Zaghlol.Infrastructure.Tests.Kms;

public class EcPrivateKeyDerTests
{
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ReadsAP256KeyThatImportsAndSignsLikeTheOriginal(bool pkcs8)
    {
        using var original = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        var der = pkcs8 ? original.ExportPkcs8PrivateKey() : original.ExportECPrivateKey();

        using var imported = ECDsa.Create();
        EcPrivateKeyDer.ImportInto(imported, der, pkcs8);

        var data = "zaghlol"u8.ToArray();
        Assert.True(original.VerifyData(data, imported.SignData(data, HashAlgorithmName.SHA256), HashAlgorithmName.SHA256));
        Assert.Equal(original.ExportParameters(false).Q.X, imported.ExportParameters(false).Q.X);
    }

    [Fact]
    public void RefusesOtherCurves()
    {
        using var p384 = ECDsa.Create(ECCurve.NamedCurves.nistP384);
        Assert.Throws<AsnContentException>(() => EcPrivateKeyDer.ImportInto(ECDsa.Create(), p384.ExportPkcs8PrivateKey(), pkcs8: true));
        Assert.Throws<AsnContentException>(() => EcPrivateKeyDer.ImportInto(ECDsa.Create(), p384.ExportECPrivateKey(), pkcs8: false));
    }

    [Fact]
    public void RefusesTrailingBytesAndNonEcKeys()
    {
        using var key = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        byte[] padded = [.. key.ExportPkcs8PrivateKey(), 0x00];
        Assert.Throws<AsnContentException>(() => EcPrivateKeyDer.ImportInto(ECDsa.Create(), padded, pkcs8: true));
        using var rsa = RSA.Create(2048);
        Assert.Throws<AsnContentException>(() => EcPrivateKeyDer.ImportInto(ECDsa.Create(), rsa.ExportPkcs8PrivateKey(), pkcs8: true));
    }

    [Fact]
    public void TheFallbackImportLoadsTheSameKeyAsThePlatformImport()
    {
        using var original = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        var chars = original.ExportPkcs8PrivateKeyPem().ToCharArray();
        Assert.True(PemEncoding.TryFind(chars, out var fields));

        using var key = ECDsa.Create();
        FileKms.ImportFromDer(key, chars, fields, new CryptographicException("synthetic"), HostSecretsKms.Messages);

        Assert.Equal(original.ExportParameters(false).Q.Y, key.ExportParameters(false).Q.Y);
    }

    [Fact]
    public void RefusesAPublicPointThatBelongsToAnotherScalar()
    {
        using var a = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        using var b = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        var der = a.ExportECPrivateKey();
        var pointA = Point(a);
        var at = der.AsSpan().IndexOf(pointA);
        Assert.True(at > 0);
        Point(b).CopyTo(der.AsSpan(at));

        Assert.ThrowsAny<CryptographicException>(() => EcPrivateKeyDer.ImportInto(ECDsa.Create(), der, pkcs8: false));
    }

    [Fact]
    public void RefusesSec1WithoutItsCurve()
    {
        using var key = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        var writer = new AsnWriter(AsnEncodingRules.DER);
        using (writer.PushSequence())
        {
            writer.WriteInteger(1);
            writer.WriteOctetString(key.ExportParameters(true).D);
        }

        Assert.Throws<AsnContentException>(() => EcPrivateKeyDer.ImportInto(ECDsa.Create(), writer.Encode(), pkcs8: false));
    }

    [Fact]
    public void WhenBothImportsFailTheMessageCarriesOnlyTheTwoCodes()
    {
        using var a = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        using var b = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        var der = a.ExportECPrivateKey();
        var at = der.AsSpan().IndexOf(Point(a));
        Point(b).CopyTo(der.AsSpan(at));
        var chars = PemEncoding.Write("EC PRIVATE KEY", der);
        Assert.True(PemEncoding.TryFind(chars, out var fields));

        var ex = Assert.Throws<KmsConfigurationException>(() =>
            FileKms.ImportFromDer(ECDsa.Create(), chars, fields, new CryptographicException("synthetic"), HostSecretsKms.Messages));
        Assert.Matches(@"^A ZAGHLOL_KEYS signing key is not a single PEM EC private key on P-256\. \(platform import failed: 0x[0-9a-f]{8}, 0x[0-9a-f]{8}\)$", ex.Message);
    }

    private static byte[] Point(ECDsa key)
    {
        var q = key.ExportParameters(false).Q;
        return [0x04, .. q.X!, .. q.Y!];
    }
}
