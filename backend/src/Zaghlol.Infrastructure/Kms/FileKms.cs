using System.Buffers;
using System.Buffers.Text;
using System.Formats.Asn1;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.Extensions.Hosting;

namespace Zaghlol.Infrastructure.Kms;

/// <summary>
/// The hardened key-file KMS (<c>Kms:Provider = File</c>, D-76 option B, T-200 design note). Allowed in every environment on
/// Linux. Every configured key is read once at start from <c>Kms:File:KeyDirectory</c>, after the guards G2–G13 of the design
/// note; any failure refuses the start with a constant message that names no path, key or value. <c>file:&lt;name&gt;</c> is
/// <c>&lt;name&gt;.pem</c> (a P-256 private key) or <c>&lt;name&gt;.key</c> (32 random bytes, base64), the formats
/// <c>dev-keys.sh</c> and the production key tool write.
/// </summary>
internal sealed partial class FileKms : IKmsBackend, IDisposable
{
    public const string ProviderName = "File";
    public const string Prefix = "file:";

    public const string NotLinuxMessage = "Kms:Provider = File needs Linux (POSIX owner and mode checks); use Local for development elsewhere.";
    public const string DirectoryUnsetMessage = "Kms:File:KeyDirectory must be set.";
    public const string DirectoryNotCanonicalMessage = "Kms:File:KeyDirectory must be an absolute, canonical path to a directory with no symbolic link in it.";
    public const string DirectoryUnreadableMessage = "Kms:File:KeyDirectory or one of its parents can't be inspected.";
    public const string DirectoryPermissionsMessage = "Kms:File:KeyDirectory must be owned by the process user or root and have no group or other permission (0700 or 0500).";
    public const string AncestorPermissionsMessage = "A parent of Kms:File:KeyDirectory is writable by another user (each parent must be owned by root or the process user and not group/other-writable, unless sticky).";
    public const string SourceTreeMessage = "Kms:File:KeyDirectory is inside a source tree, the content root or the application directory; keep production keys outside them.";
    public const string DevKeysMessage = "Kms:File:KeyDirectory holds kms.env, which backend/tools/dev-keys.sh writes; development keys are refused.";
    public const string EntryMessage = "Kms:File:KeyDirectory holds an entry that is a symbolic link, not a regular file, group/other accessible or owned by another user (key files must be 0400 or 0600, owned by the process user or root).";
    public const string TooManyEntriesMessage = "Kms:File:KeyDirectory holds too many entries.";
    public const string KeyRefMessage = "A File KMS key reference must look like file:<name> (a-z, 0-9, '-'), and a key can't be both a signing key and a symmetric key.";
    public const string MissingKeyMessage = "A File KMS key file is missing or unreadable.";
    public const string ChangedKeyMessage = "A File KMS key file changed while it was read.";
    public const string TooLargeMessage = "A File KMS key file is larger than 8 KiB.";
    public const string NotEcPemMessage = "A File KMS signing key file is not a single PEM EC private key on P-256.";
    public const string NotSecretMessage = "A File KMS symmetric key file must be the base64 of exactly 32 bytes.";
    public const string KnownTestKeyMessage = "A File KMS key is a key committed to the repository (test vector, fixture or development seed key) or is degenerate.";
    public const string FingerprintMessage = "A File KMS key does not match its Kms:File:Fingerprints:<name> pin (missing, malformed or a different key).";
    public const string OtherEnvironmentMessage = "A File KMS key is listed in Kms:File:OtherEnvironmentFingerprints: keys of another environment are refused.";
    public const string OtherEnvironmentKeyMessage = "A File KMS key file matches a fingerprint in Kms:File:OtherEnvironmentFingerprints: keys of another environment are refused.";
    public const string OtherEnvironmentUnsetMessage = "Outside Development and Testing, Kms:File:OtherEnvironmentFingerprints must list the other environment's fingerprints, or Kms:File:NoOtherEnvironment must be true.";
    public const string OtherEnvironmentMalformedMessage = "Kms:File:OtherEnvironmentFingerprints entries must be 64 lower-case hex characters.";
    public const string NotDumpableMessage = "Outside Development and Testing, the File KMS could not mark the process non-dumpable (prctl PR_SET_DUMPABLE); keys would be exposed to core dumps.";
    public const string SharedKeyMessage = "A File KMS key serves two roles: each HMAC key and each envelope key needs its own key reference and its own key bytes.";
    public const string DevKidMessage = "Outside Development and Testing, the File KMS refuses the development and test kids (year 0000).";

    internal const int MaxFileBytes = 8 * 1024;
    internal const int MaxEntries = 256;
    internal const string DevKeysMarker = "kms.env";

    private const string P256Oid = "1.2.840.10045.3.1.7";

    private static readonly SearchValues<byte> Base64Alphabet =
        SearchValues.Create("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/="u8);
    internal const int WrappedSize = EnvelopeCipher.NonceSize + DataKey.Size + EnvelopeCipher.TagSize;

    /// <summary>The File provider's messages for the checks it shares with <see cref="HostSecretsKms"/> (T-205).</summary>
    internal static readonly FileFormatMessages Messages = new(
        KeyRefMessage,
        SharedKeyMessage,
        KnownTestKeyMessage,
        FingerprintMessage,
        OtherEnvironmentMessage,
        OtherEnvironmentKeyMessage,
        OtherEnvironmentUnsetMessage,
        OtherEnvironmentMalformedMessage,
        DevKidMessage,
        NotEcPemMessage,
        NotSecretMessage);

    private readonly Dictionary<string, SigningEntry> signing;
    private readonly Dictionary<string, byte[]> secrets;
    private int disposed;

    private FileKms(Dictionary<string, SigningEntry> signing, Dictionary<string, byte[]> secrets)
    {
        this.signing = signing;
        this.secrets = secrets;
    }

    /// <summary>Runs every guard and loads every configured key, or throws <see cref="KmsConfigurationException"/>.</summary>
    public static FileKms Load(KmsSettings settings, IHostEnvironment environment)
    {
        ArgumentNullException.ThrowIfNull(settings);
        ArgumentNullException.ThrowIfNull(environment);

        if (!OperatingSystem.IsLinux())
        {
            throw new KmsConfigurationException(NotLinuxMessage);
        }

        var euid = PosixFiles.EffectiveUid() ?? throw new KmsConfigurationException(DirectoryUnreadableMessage);
        var strict = !environment.IsDevelopment() && !environment.IsEnvironment("Testing");

        CheckDevKids(settings, strict, Messages);
        CheckOtherEnvironmentSettings(settings, strict, Messages);

        var directory = CheckDirectory(settings.FileKeyDirectory, euid);
        CheckNotInSourceTree(directory, environment);
        CheckEntries(directory, euid);

        var (ecRefs, secretRefs) = KeyRefs(settings, Messages);

        // Review S2: keys live in process memory from here on; keep them out of core files and same-uid ptrace/proc reads.
        // Set before the first key byte is read, so the load itself is covered too.
        if (strict && !PosixFiles.SetNotDumpable())
        {
            throw new KmsConfigurationException(NotDumpableMessage);
        }

        var signingKeys = new Dictionary<string, SigningEntry>(StringComparer.Ordinal);
        var secretKeys = new Dictionary<string, byte[]>(StringComparer.Ordinal);
        var seen = new HashSet<string>(StringComparer.Ordinal);
        try
        {
            foreach (var keyRef in ecRefs)
            {
                var key = LoadEc(directory, keyRef, euid);
                signingKeys[keyRef] = new SigningEntry(key);
                CheckFingerprint(settings, keyRef, KeyFingerprints.OfSigningKey(key), KnownTestKeys.SigningKeys, seen, Messages);
            }

            foreach (var keyRef in secretRefs)
            {
                var secret = LoadSecret(directory, keyRef, euid);
                secretKeys[keyRef] = secret;
                CheckSecret(settings, keyRef, secret, seen, Messages);
            }
        }
        catch
        {
            new FileKms(signingKeys, secretKeys).Dispose();
            throw;
        }

        return new FileKms(signingKeys, secretKeys);
    }

    /// <summary>
    /// T-205: a File-format key set loaded by another source (<see cref="HostSecretsKms"/>). Takes ownership of the keys: the
    /// signing keys are disposed and the secrets zeroed by <see cref="Dispose"/>.
    /// </summary>
    internal static FileKms FromLoadedKeys(IReadOnlyDictionary<string, ECDsa> signingKeys, IReadOnlyDictionary<string, byte[]> secretKeys) =>
        new(
            signingKeys.ToDictionary(p => p.Key, p => new SigningEntry(p.Value), StringComparer.Ordinal),
            secretKeys.ToDictionary(p => p.Key, p => p.Value, StringComparer.Ordinal));

    public ValueTask<byte[]> SignDigestAsync(string keyRef, ReadOnlyMemory<byte> sha256, CancellationToken cancellationToken)
    {
        var entry = Signing(keyRef);
        lock (entry.Gate)
        {
            return ValueTask.FromResult(entry.Key.SignHash(sha256.Span, DSASignatureFormat.IeeeP1363FixedFieldConcatenation));
        }
    }

    public ValueTask<byte[]> GetPublicKeyAsync(string keyRef, CancellationToken cancellationToken)
    {
        var entry = Signing(keyRef);
        lock (entry.Gate)
        {
            var q = entry.Key.ExportParameters(includePrivateParameters: false).Q;
            return ValueTask.FromResult<byte[]>([0x04, .. q.X!, .. q.Y!]);
        }
    }

    public ValueTask<byte[]> HmacSha256Async(string keyRef, ReadOnlyMemory<byte> data, CancellationToken cancellationToken) =>
        ValueTask.FromResult(HMACSHA256.HashData(Secret(keyRef), data.Span));

    public ValueTask<DataKey> GenerateDataKeyAsync(string keyRef, CancellationToken cancellationToken)
    {
        var kek = Secret(keyRef);
        var plaintext = RandomNumberGenerator.GetBytes(DataKey.Size);
        return ValueTask.FromResult(new DataKey(plaintext, Wrap(kek, keyRef, plaintext)));
    }

    public ValueTask<DataKey> DecryptDataKeyAsync(string keyRef, ReadOnlyMemory<byte> wrapped, CancellationToken cancellationToken)
    {
        if (wrapped.Length != WrappedSize)
        {
            throw new CryptographicException();
        }

        var kek = Secret(keyRef);
        var span = wrapped.Span;
        var plaintext = new byte[DataKey.Size];
        using var aes = new AesGcm(kek, EnvelopeCipher.TagSize);
        aes.Decrypt(
            span[..EnvelopeCipher.NonceSize],
            span.Slice(EnvelopeCipher.NonceSize, DataKey.Size),
            span[(EnvelopeCipher.NonceSize + DataKey.Size)..],
            plaintext,
            WrapAad(keyRef));
        return ValueTask.FromResult(new DataKey(plaintext, wrapped.ToArray()));
    }

    public void Dispose()
    {
        if (Interlocked.Exchange(ref disposed, 1) == 1)
        {
            return;
        }

        foreach (var entry in signing.Values)
        {
            lock (entry.Gate)
            {
                entry.Key.Dispose();
            }
        }

        foreach (var secret in secrets.Values)
        {
            CryptographicOperations.ZeroMemory(secret);
        }

        signing.Clear();
        secrets.Clear();
    }

    [GeneratedRegex("^[a-z0-9][a-z0-9-]{0,62}\\z", RegexOptions.CultureInvariant)]
    internal static partial Regex NamePattern();

    /// <summary>True when <paramref name="path"/> or one of its parents holds <c>.git</c> or <c>Zaghlol.sln</c>.</summary>
    internal static bool IsInSourceTree(string path)
    {
        for (var current = new DirectoryInfo(Path.GetFullPath(path)); current is not null; current = current.Parent)
        {
            var git = Path.Combine(current.FullName, ".git");
            if (Directory.Exists(git) || File.Exists(git) || File.Exists(Path.Combine(current.FullName, "Zaghlol.sln")))
            {
                return true;
            }
        }

        return false;
    }

    /// <summary>True when one path is the other or contains it.</summary>
    internal static bool Overlaps(string a, string b)
    {
        var x = Trim(Path.GetFullPath(a));
        var y = Trim(Path.GetFullPath(b));
        return string.Equals(x, y, StringComparison.Ordinal)
            || x.StartsWith(y + "/", StringComparison.Ordinal)
            || y.StartsWith(x + "/", StringComparison.Ordinal)
            || x.Length == 0
            || y.Length == 0;

        static string Trim(string p) => p.TrimEnd('/');
    }

    /// <summary>
    /// The File wrap of a data key: <c>nonce(12) ‖ AES-256-GCM(kek, dataKey) ‖ tag(16)</c>, associated data
    /// <see cref="WrapAad"/>. Transit's AES-GCM ciphertext has the same layout, so an imported KEK opens it (T-201 note §5).
    /// </summary>
    internal static byte[] Wrap(ReadOnlySpan<byte> kek, string keyRef, ReadOnlySpan<byte> dataKey)
    {
        var wrapped = new byte[WrappedSize];
        var nonce = wrapped.AsSpan(0, EnvelopeCipher.NonceSize);
        RandomNumberGenerator.Fill(nonce);
        using var aes = new AesGcm(kek, EnvelopeCipher.TagSize);
        aes.Encrypt(
            nonce,
            dataKey,
            wrapped.AsSpan(EnvelopeCipher.NonceSize, DataKey.Size),
            wrapped.AsSpan(EnvelopeCipher.NonceSize + DataKey.Size),
            WrapAad(keyRef));
        return wrapped;
    }

    internal static byte[] WrapAad(string keyRef) => [.. "zaghlol-file-wrap-v1"u8, 0x00, .. Encoding.ASCII.GetBytes(keyRef)];

    /// <summary>G13: the development and test kids (year 0000) outside Development and Testing.</summary>
    internal static void CheckDevKids(KmsSettings settings, bool strict, FileFormatMessages messages)
    {
        if (strict && settings.SigningKeys.Any(k => k.Kid.Length > 5 && k.Kid.AsSpan(1, 4).SequenceEqual("0000")))
        {
            throw new KmsConfigurationException(messages.DevKid);
        }
    }

    /// <summary>G12, settings level: the other environment's list is well formed, required outside Dev/Testing, and no pin is on it.</summary>
    internal static void CheckOtherEnvironmentSettings(KmsSettings settings, bool strict, FileFormatMessages messages)
    {
        if (settings.FileOtherEnvironmentFingerprints.Any(f => !KeyFingerprints.IsWellFormed(f)))
        {
            throw new KmsConfigurationException(messages.OtherEnvironmentMalformed);
        }

        if (strict && settings.FileOtherEnvironmentFingerprints.Count == 0 && !settings.FileNoOtherEnvironment)
        {
            throw new KmsConfigurationException(messages.OtherEnvironmentUnset);
        }

        if (settings.FileFingerprints.Values.Any(settings.FileOtherEnvironmentFingerprints.Contains))
        {
            throw new KmsConfigurationException(messages.OtherEnvironment);
        }
    }

    internal static string CheckDirectory(string? configured, uint euid)
    {
        if (string.IsNullOrWhiteSpace(configured))
        {
            throw new KmsConfigurationException(DirectoryUnsetMessage);
        }

        if (!Path.IsPathFullyQualified(configured)
            || configured.Length < 2
            || configured.EndsWith('/')
            || !string.Equals(Path.GetFullPath(configured), configured, StringComparison.Ordinal))
        {
            throw new KmsConfigurationException(DirectoryNotCanonicalMessage);
        }

        // Every component from the root down: no symbolic link, each parent safe from other users.
        var parts = configured.Split('/', StringSplitOptions.RemoveEmptyEntries);
        var current = "/";
        CheckAncestor(PosixFiles.LStat(current), euid);
        for (var i = 0; i < parts.Length; i++)
        {
            current = current.Length == 1 ? "/" + parts[i] : current + "/" + parts[i];
            var stat = PosixFiles.LStat(current) ?? throw new KmsConfigurationException(DirectoryUnreadableMessage);
            if (stat.IsSymlink || !stat.IsDirectory)
            {
                throw new KmsConfigurationException(DirectoryNotCanonicalMessage);
            }

            if (i < parts.Length - 1)
            {
                CheckAncestor(stat, euid);
            }
            else if (stat.HasGroupOrOtherBits || (stat.Uid != euid && stat.Uid != 0))
            {
                throw new KmsConfigurationException(DirectoryPermissionsMessage);
            }
        }

        return configured;
    }

    private static void CheckAncestor(PosixStat? stat, uint euid)
    {
        if (stat is not { } s)
        {
            throw new KmsConfigurationException(DirectoryUnreadableMessage);
        }

        if ((s.Uid != 0 && s.Uid != euid) || (s.GroupOrOtherWritable && !s.IsSticky))
        {
            throw new KmsConfigurationException(AncestorPermissionsMessage);
        }
    }

    internal static void CheckNotInSourceTree(string directory, IHostEnvironment environment)
    {
        if (IsInSourceTree(directory)
            || (!string.IsNullOrEmpty(environment.ContentRootPath) && Overlaps(directory, environment.ContentRootPath))
            || Overlaps(directory, AppContext.BaseDirectory))
        {
            throw new KmsConfigurationException(SourceTreeMessage);
        }
    }

    internal static void CheckEntries(string directory, uint euid)
    {
        var options = new EnumerationOptions
        {
            AttributesToSkip = 0,
            IgnoreInaccessible = false,
            RecurseSubdirectories = false,
            ReturnSpecialDirectories = false,
        };

        var count = 0;
        IEnumerable<string> entries;
        try
        {
            entries = Directory.EnumerateFileSystemEntries(directory, "*", options).ToList();
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
        {
            throw new KmsConfigurationException(DirectoryUnreadableMessage);
        }

        foreach (var entry in entries)
        {
            if (++count > MaxEntries)
            {
                throw new KmsConfigurationException(TooManyEntriesMessage);
            }

            if (string.Equals(Path.GetFileName(entry), DevKeysMarker, StringComparison.Ordinal))
            {
                throw new KmsConfigurationException(DevKeysMessage);
            }

            CheckEntry(PosixFiles.LStat(entry), euid);
        }
    }

    private static void CheckEntry(PosixStat? stat, uint euid)
    {
        if (stat is not { } s || !s.IsRegular || s.HasGroupOrOtherBits || (s.Uid != euid && s.Uid != 0) || (s.Mode & 0xE00) != 0)
        {
            throw new KmsConfigurationException(EntryMessage);
        }
    }

    /// <summary>G7/G15: every configured key reference is <c>file:&lt;name&gt;</c>, and each symmetric key has one role.</summary>
    internal static (List<string> Ec, List<string> Secrets) KeyRefs(KmsSettings settings, FileFormatMessages messages)
    {
        var ec = settings.SigningKeys.Select(k => k.KeyRef).Distinct(StringComparer.Ordinal).ToList();
        var symmetric = settings.HmacKeyRefs.Values.Concat(settings.EnvelopeDecryptKeyRefs).Distinct(StringComparer.Ordinal).ToList();
        foreach (var keyRef in ec.Concat(symmetric))
        {
            if (!keyRef.StartsWith(Prefix, StringComparison.Ordinal) || !NamePattern().IsMatch(keyRef[Prefix.Length..]))
            {
                throw new KmsConfigurationException(messages.KeyRef);
            }
        }

        if (ec.Intersect(symmetric, StringComparer.Ordinal).Any())
        {
            throw new KmsConfigurationException(messages.KeyRef);
        }

        // Review S3: one 32-byte key must not be both an HMAC key and a key-encryption key (or two HMAC keys).
        var roles = settings.HmacKeyRefs.Values.Concat(settings.EnvelopeDecryptKeyRefs).ToList();
        if (roles.Distinct(StringComparer.Ordinal).Count() != roles.Count)
        {
            throw new KmsConfigurationException(messages.SharedKey);
        }

        return (ec, symmetric);
    }

    /// <summary>G10 (degenerate) and the <see cref="CheckFingerprint"/> checks for a loaded 32-byte key.</summary>
    internal static void CheckSecret(KmsSettings settings, string keyRef, ReadOnlySpan<byte> secret, HashSet<string> seen, FileFormatMessages messages)
    {
        if (KnownTestKeys.IsDegenerate(secret))
        {
            throw new KmsConfigurationException(messages.KnownTestKey);
        }

        CheckFingerprint(settings, keyRef, KeyFingerprints.OfSecret(secret), KnownTestKeys.Secrets, seen, messages);
    }

    /// <summary>G15 (same bytes twice), G10 (denylist), G12 (key on the other environment's list) and G11 (pin) for one key.</summary>
    internal static void CheckFingerprint(KmsSettings settings, string keyRef, string fingerprint, IReadOnlySet<string> denied, HashSet<string> seen, FileFormatMessages messages)
    {
        // Review S3: the same key bytes under two names.
        if (!seen.Add(fingerprint))
        {
            throw new KmsConfigurationException(messages.SharedKey);
        }

        if (denied.Contains(fingerprint))
        {
            throw new KmsConfigurationException(messages.KnownTestKey);
        }

        // G12, second line (FU-265 C3): the key actually read from disk, whatever its pin says. Its own message, so a test can tell
        // it from the settings-level check in CheckOtherEnvironmentSettings (a pinned fingerprint that is on the list).
        if (settings.FileOtherEnvironmentFingerprints.Contains(fingerprint))
        {
            throw new KmsConfigurationException(messages.OtherEnvironmentKey);
        }

        var pinned = settings.FileFingerprints.GetValueOrDefault(keyRef[Prefix.Length..]);
        if (!KeyFingerprints.IsWellFormed(pinned)
            || !CryptographicOperations.FixedTimeEquals(Encoding.ASCII.GetBytes(pinned!), Encoding.ASCII.GetBytes(fingerprint)))
        {
            throw new KmsConfigurationException(messages.Fingerprint);
        }
    }

    private static ECDsa LoadEc(string directory, string keyRef, uint euid)
    {
        var (buffer, length) = ReadChecked(Path.Combine(directory, keyRef[Prefix.Length..] + ".pem"), euid);
        try
        {
            return ParseEcPem(buffer.AsSpan(0, length), Messages);
        }
        finally
        {
            CryptographicOperations.ZeroMemory(buffer);
        }
    }

    /// <summary>
    /// A single PEM P-256 private key (PKCS#8 or SEC1, named curve) whose scalar is not tiny (G7, G10). The caller zeroes
    /// <paramref name="pem"/>; the characters made from it here are pinned and cleared.
    /// </summary>
    internal static ECDsa ParseEcPem(ReadOnlySpan<byte> pem, FileFormatMessages messages)
    {
        var chars = GC.AllocateArray<char>(pem.Length, pinned: true); // FU-265 C8: pinned, so no stray copy before it is cleared
        var key = ECDsa.Create();
        try
        {
            if (Ascii(pem, chars) is false
                || !PemEncoding.TryFind(chars, out var fields)
                || !IsPrivateKeyLabel(chars.AsSpan()[fields.Label]))
            {
                throw new KmsConfigurationException(messages.NotEcPem);
            }

            try
            {
                key.ImportFromPem(chars);
            }
            catch (CryptographicException first)
            {
                ImportFromDer(key, chars, fields, first, messages);
            }

            // Review C2: a key with explicit curve parameters has no OID; it is refused like any non-P-256 key.
            var curve = key.ExportParameters(includePrivateParameters: false).Curve;
            if (!curve.IsNamed || !string.Equals(curve.Oid?.Value, P256Oid, StringComparison.Ordinal))
            {
                throw new KmsConfigurationException(messages.NotEcPem);
            }

            if (HasTinyScalar(key))
            {
                throw new KmsConfigurationException(messages.KnownTestKey);
            }

            return key;
        }
        catch (Exception ex) when (ex is ArgumentException or CryptographicException)
        {
            key.Dispose();
            throw new KmsConfigurationException(messages.NotEcPem);
        }
        catch
        {
            key.Dispose();
            throw;
        }
        finally
        {
            Array.Clear(chars);
        }
    }

    /// <summary>
    /// Review S4: a private scalar below 2^64 (d = 1 makes the public key the generator) is a crafted key, never a generated
    /// one: the chance for a random scalar is 2^-192. The exported scalar is zeroed straight away.
    /// </summary>
    private static bool HasTinyScalar(ECDsa key)
    {
        var d = key.ExportParameters(includePrivateParameters: true).D!;
        try
        {
            return d.Length <= 8 || !d.AsSpan(0, d.Length - 8).ContainsAnyExcept((byte)0);
        }
        finally
        {
            CryptographicOperations.ZeroMemory(d);
        }
    }

    internal static byte[] LoadSecret(string directory, string keyRef, uint euid)
    {
        var (buffer, length) = ReadChecked(Path.Combine(directory, keyRef[Prefix.Length..] + ".key"), euid);
        try
        {
            return ParseSecret(buffer.AsSpan(0, length), Messages);
        }
        finally
        {
            CryptographicOperations.ZeroMemory(buffer);
        }
    }

    /// <summary>
    /// The <c>.key</c> format: base64 of exactly 32 bytes, one optional trailing newline, nothing else. Returns a pinned array
    /// the caller owns (and zeroes); the caller zeroes <paramref name="text"/>.
    /// </summary>
    internal static byte[] ParseSecret(ReadOnlySpan<byte> text, FileFormatMessages messages)
    {
        var secret = GC.AllocateArray<byte>(DataKey.Size, pinned: true);
        if (text.EndsWith("\n"u8))
        {
            text = text[..^1];
        }

        // Base64.DecodeFromUtf8 skips white space; the format allows none (only one trailing newline, removed above).
        if (text.ContainsAnyExcept(Base64Alphabet)
            || Base64.DecodeFromUtf8(text, secret, out var consumed, out var written) != OperationStatus.Done
            || consumed != text.Length
            || written != DataKey.Size)
        {
            CryptographicOperations.ZeroMemory(secret);
            throw new KmsConfigurationException(messages.NotSecret);
        }

        return secret;
    }

    /// <summary>
    /// Opens the file only after its name passes the entry checks, then checks the open descriptor again (same inode, same
    /// rules), and reads at most <see cref="MaxFileBytes"/> from it. The returned buffer is pinned; the caller zeroes it.
    /// </summary>
    internal static (byte[] Buffer, int Length) ReadChecked(string path, uint euid)
    {
        var before = PosixFiles.LStat(path) ?? throw new KmsConfigurationException(MissingKeyMessage);
        CheckEntry(before, euid);

        var buffer = GC.AllocateArray<byte>(MaxFileBytes + 1, pinned: true);
        try
        {
            using var handle = File.OpenHandle(path, FileMode.Open, FileAccess.Read, FileShare.Read);
            var after = PosixFiles.FStat(handle) ?? throw new KmsConfigurationException(MissingKeyMessage);
            if (!after.SameFileAs(before))
            {
                throw new KmsConfigurationException(ChangedKeyMessage);
            }

            CheckEntry(after, euid);
            if (after.Size > MaxFileBytes)
            {
                throw new KmsConfigurationException(TooLargeMessage);
            }

            var total = 0;
            int read;
            while (total < buffer.Length && (read = RandomAccess.Read(handle, buffer.AsSpan(total), total)) > 0)
            {
                total += read;
            }

            if (total > MaxFileBytes)
            {
                throw new KmsConfigurationException(TooLargeMessage);
            }

            return (buffer, total);
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
        {
            // The runtime's message carries the path, which names the key: keep it out of logs.
            CryptographicOperations.ZeroMemory(buffer);
            throw new KmsConfigurationException(MissingKeyMessage);
        }
        catch
        {
            CryptographicOperations.ZeroMemory(buffer);
            throw;
        }
    }

    /// <summary>
    /// Second way in when the platform import fails (seen on a shared IIS host, where Windows CNG refused the PKCS#8 import for
    /// the app-pool identity): the DER is read by <see cref="EcPrivateKeyDer"/> and imported as raw parameters. If that fails
    /// too, the message carries both HRESULTs (codes only, never key material) so the host's refusal can be told apart.
    /// </summary>
    internal static void ImportFromDer(ECDsa key, ReadOnlySpan<char> chars, PemFields fields, CryptographicException first, FileFormatMessages messages)
    {
        var base64 = chars[fields.Base64Data];
        var der = GC.AllocateArray<byte>(fields.DecodedDataLength, pinned: true);
        try
        {
            if (!Convert.TryFromBase64Chars(base64, der, out var written))
            {
                throw new KmsConfigurationException(messages.NotEcPem);
            }

            EcPrivateKeyDer.ImportInto(key, der.AsMemory(0, written), chars[fields.Label].SequenceEqual("PRIVATE KEY"));
        }
        catch (AsnContentException)
        {
            throw new KmsConfigurationException(messages.NotEcPem);
        }
        catch (CryptographicException second)
        {
            throw new KmsConfigurationException(
                FormattableString.Invariant($"{messages.NotEcPem} (platform import failed: 0x{first.HResult:x8}, 0x{second.HResult:x8})"));
        }
        finally
        {
            CryptographicOperations.ZeroMemory(der);
        }
    }

    internal static bool IsPrivateKeyLabel(ReadOnlySpan<char> label) =>
        label.SequenceEqual("PRIVATE KEY") || label.SequenceEqual("EC PRIVATE KEY");

    private static bool Ascii(ReadOnlySpan<byte> bytes, Span<char> chars)
    {
        for (var i = 0; i < bytes.Length; i++)
        {
            if (bytes[i] > 0x7F)
            {
                return false;
            }

            chars[i] = (char)bytes[i];
        }

        return true;
    }

    private SigningEntry Signing(string keyRef)
    {
        ObjectDisposedException.ThrowIf(Volatile.Read(ref disposed) == 1, this);
        return signing.TryGetValue(keyRef, out var entry)
            ? entry
            : throw new KmsConfigurationException("A File KMS signing key reference is not in the configured ring.");
    }

    private byte[] Secret(string keyRef)
    {
        ObjectDisposedException.ThrowIf(Volatile.Read(ref disposed) == 1, this);
        return secrets.TryGetValue(keyRef, out var secret)
            ? secret
            : throw new KmsConfigurationException("A File KMS symmetric key reference is not in the configured ring.");
    }

    // Non-public members: KmsSurfaceTests forbids any public member that returns key objects.
    private sealed class SigningEntry(ECDsa key)
    {
        internal readonly ECDsa Key = key;

        internal readonly Lock Gate = new();
    }
}

/// <summary>
/// The constant refusal messages of the checks every File-format provider shares (T-205): File (T-200) and HostSecrets keep
/// their own wording, so a refusal names the provider that refused.
/// </summary>
internal sealed record FileFormatMessages(
    string KeyRef,
    string SharedKey,
    string KnownTestKey,
    string Fingerprint,
    string OtherEnvironment,
    string OtherEnvironmentKey,
    string OtherEnvironmentUnset,
    string OtherEnvironmentMalformed,
    string DevKid,
    string NotEcPem,
    string NotSecret);
