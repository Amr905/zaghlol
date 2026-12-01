using System.Formats.Asn1;
using System.Security.Cryptography;

namespace Zaghlol.Infrastructure.Kms;

/// <summary>
/// Reads a P-256 private key from PKCS#8 (<c>PRIVATE KEY</c>) or SEC1 (<c>EC PRIVATE KEY</c>) DER and imports it into an
/// <see cref="ECDsa"/> as raw parameters, without the platform's PKCS#8 import. Used when the platform import fails: on a shared IIS host
/// (MonsterASP, 2026-12-01) Windows CNG refused <c>ImportFromPem</c> for the app-pool identity. The private scalar copy is
/// zeroed before returning; no member hands key material out. Anything that isn't exactly a named-curve P-256 key throws <see cref="AsnContentException"/>.
/// </summary>
internal static class EcPrivateKeyDer
{
    private const string EcPublicKeyOid = "1.2.840.10045.2.1";
    private const string P256Oid = "1.2.840.10045.3.1.7";
    private const int FieldBytes = 32;

    private static readonly Asn1Tag ParametersTag = new(TagClass.ContextSpecific, 0, isConstructed: true);
    private static readonly Asn1Tag PublicKeyTag = new(TagClass.ContextSpecific, 1, isConstructed: true);

    public static void ImportInto(ECDsa target, ReadOnlyMemory<byte> der, bool pkcs8)
    {
        var ecPrivateKey = der;
        if (pkcs8)
        {
            var outer = new AsnReader(der, AsnEncodingRules.DER);
            var info = outer.ReadSequence();
            outer.ThrowIfNotEmpty();
            Require(info.TryReadInt32(out var version) && version == 0);
            var algorithm = info.ReadSequence();
            Require(algorithm.ReadObjectIdentifier() == EcPublicKeyOid);
            Require(algorithm.ReadObjectIdentifier() == P256Oid);
            algorithm.ThrowIfNotEmpty();
            Require(info.TryReadPrimitiveOctetString(out ecPrivateKey));

            // Optional [0] attributes and [1] public key (PKCS#8 v2) carry nothing this key needs; nothing else may follow.
            foreach (var tag in new[] { new Asn1Tag(TagClass.ContextSpecific, 0), new Asn1Tag(TagClass.ContextSpecific, 1) })
            {
                if (info.HasData && info.PeekTag().HasSameClassAndValue(tag))
                {
                    info.ReadEncodedValue();
                }
            }

            info.ThrowIfNotEmpty();
        }

        var reader = new AsnReader(ecPrivateKey, AsnEncodingRules.DER);
        var key = reader.ReadSequence();
        reader.ThrowIfNotEmpty();
        Require(key.TryReadInt32(out var ecVersion) && ecVersion == 1);
        Require(key.TryReadPrimitiveOctetString(out var d) && d.Length is > 0 and <= FieldBytes);

        var hasCurve = false;
        if (key.HasData && key.PeekTag().HasSameClassAndValue(ParametersTag))
        {
            var parameters = key.ReadSequence(ParametersTag);
            Require(parameters.ReadObjectIdentifier() == P256Oid);
            parameters.ThrowIfNotEmpty();
            hasCurve = true;
        }

        // SEC1 on its own must name its curve; inside PKCS#8 the algorithm identifier already did.
        Require(pkcs8 || hasCurve);

        ECPoint q = default;
        if (key.HasData && key.PeekTag().HasSameClassAndValue(PublicKeyTag))
        {
            var wrapper = key.ReadSequence(PublicKeyTag);
            var point = wrapper.ReadBitString(out var unusedBits);
            wrapper.ThrowIfNotEmpty();
            Require(unusedBits == 0 && point.Length == 1 + (2 * FieldBytes) && point[0] == 0x04);
            q = new ECPoint { X = point[1..(1 + FieldBytes)], Y = point[(1 + FieldBytes)..] };
        }

        key.ThrowIfNotEmpty();

        var scalar = GC.AllocateArray<byte>(FieldBytes, pinned: true);
        try
        {
            d.Span.CopyTo(scalar.AsSpan(FieldBytes - d.Length));
            target.ImportParameters(new ECParameters { Curve = ECCurve.NamedCurves.nistP256, D = scalar, Q = q });
            ProveScalarMatchesPoint(target, q);
        }
        finally
        {
            CryptographicOperations.ZeroMemory(scalar);
        }
    }

    /// <summary>
    /// Review (hotfix kms-pem-diag): Windows CNG doesn't check that an imported Q belongs to D, and the fingerprint pin and the
    /// known-test-key check hash the public key. A signature by the imported key must verify under the encoded Q, or the key
    /// is refused, so a pinned Q can't carry another scalar. Without an encoded Q the platform derived it from D.
    /// </summary>
    private static void ProveScalarMatchesPoint(ECDsa imported, ECPoint q)
    {
        if (q.X is null)
        {
            return;
        }

        using var publicKey = ECDsa.Create(new ECParameters { Curve = ECCurve.NamedCurves.nistP256, Q = q });
        var probe = "zaghlol-ec-import-check-v1"u8;
        var signature = imported.SignData(probe, HashAlgorithmName.SHA256);
        if (!publicKey.VerifyData(probe, signature, HashAlgorithmName.SHA256))
        {
            throw new CryptographicException("The imported private scalar does not match the encoded public key.");
        }
    }

    private static void Require(bool condition)
    {
        if (!condition)
        {
            throw new AsnContentException();
        }
    }
}
