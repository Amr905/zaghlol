using System.Text;
using System.Text.RegularExpressions;

namespace Zaghlol.Application.Llm.Ask;

/// <summary>
/// Server-side scrub of the incoming question (ask-llm §1, FR-LLM-03): defence in depth behind the phone's own scrub and masker. It
/// replaces e-mail addresses, InstaPay addresses, phone numbers and runs of 8 or more digits (Arabic-Indic and fullwidth digits included; groups joined by
/// one space, dot, comma, slash, underscore or dash count as one run unless they are an amount or a date) with the same
/// neutral tokens the phone uses, and leaves the phone's own tokens (<c>⟦PHONE⟧</c>, <c>⟦CARD_1⟧</c> ...) and everything else alone. Pure: no I/O and
/// nothing logged. It cannot find names; those are the phone masker's job (FR-LLM-18) and the validator rejects plans that name one.
/// </summary>
public static partial class QuestionScrubber
{
    public const string Phone = "⟦PHONE⟧";
    public const string Email = "⟦EMAIL⟧";
    public const string InstaPay = "⟦IPA⟧";
    public const string Number = "⟦NUMBER⟧";

    public static string Scrub(string text)
    {
        ArgumentNullException.ThrowIfNull(text);

        // Digit folding is one char to one char, so the indexes of the folded text are those of the original.
        var folded = FoldDigits(text);
        var spans = new List<(int Start, int End, string Token)>();

        foreach (Match match in Address().Matches(folded))
        {
            var domain = match.Value[(match.Value.IndexOf('@', StringComparison.Ordinal) + 1)..];
            spans.Add((match.Index, match.Index + match.Length, domain.Contains('.', StringComparison.Ordinal) ? Email : InstaPay));
        }

        foreach (Match match in SpacedInstaPay().Matches(folded))
        {
            spans.Add((match.Index, match.Index + match.Length, InstaPay));
        }

        foreach (Match match in SeparatedPhone().Matches(folded))
        {
            spans.Add((match.Index, match.Index + match.Length, Phone));
        }

        // A digit run that touches an address or phone match is checked again on the parts outside that match, so a card number next to a
        // phone is still scrubbed (BUG-023 review).
        var matched = spans.ToList();
        foreach (Match match in DigitRun().Matches(folded))
        {
            foreach (var (from, to) in Uncovered(match.Index, match.Index + match.Length, matched))
            {
                foreach (Match part in DigitRun().Matches(folded[from..to]))
                {
                    var digits = part.Value.Count(char.IsAsciiDigit);
                    if (digits < 8 || KeepsAsTyped(part.Value))
                    {
                        continue;
                    }

                    var phone = part.Value.StartsWith('+') || EgyptianMobile().IsMatch(DigitsOnly(part.Value)) || Landline().IsMatch(DigitsOnly(part.Value));
                    spans.Add((from + part.Index, from + part.Index + part.Length, phone ? Phone : Number));
                }
            }
        }

        if (spans.Count == 0)
        {
            return text;
        }

        // Earlier additions win an overlap (addresses first), then left to right.
        var ordered = spans.OrderBy(s => s.Start).ThenByDescending(s => s.End).ToList();
        var output = new StringBuilder(text.Length);
        var cursor = 0;
        foreach (var (start, end, token) in ordered)
        {
            if (start < cursor)
            {
                continue;
            }

            output.Append(text, cursor, start - cursor).Append(token);
            cursor = end;
        }

        return output.Append(text, cursor, text.Length - cursor).ToString();
    }

    private static string FoldDigits(string text) => string.Create(text.Length, text, static (span, source) =>
    {
        for (var i = 0; i < source.Length; i++)
        {
            var c = source[i];
            span[i] = c switch
            {
                >= '٠' and <= '٩' => (char)('0' + (c - '٠')),
                >= '۰' and <= '۹' => (char)('0' + (c - '۰')),
                >= '０' and <= '９' => (char)('0' + (c - '０')),
                '٫' or '．' => '.',
                '٬' or '،' or '，' => ',',
                '／' => '/',
                '＿' => '_',
                '－' => '-',
                _ => c,
            };
        }
    });

    /// <summary>The parts of <c>[start, end)</c> that no span of <paramref name="taken"/> covers.</summary>
    private static List<(int From, int To)> Uncovered(int start, int end, List<(int Start, int End, string Token)> taken)
    {
        var parts = new List<(int From, int To)>();
        var at = start;
        foreach (var (s, e, _) in taken.Where(t => t.Start < end && start < t.End).OrderBy(t => t.Start))
        {
            if (s > at)
            {
                parts.Add((at, s));
            }

            at = Math.Max(at, e);
        }

        if (at < end)
        {
            parts.Add((at, end));
        }

        return parts;
    }

    /// <summary>A digit run that is an amount or a date as typed stays (FR-LLM-03 keeps amounts; BUG-023).</summary>
    private static bool KeepsAsTyped(string run) => AmountShape().IsMatch(run) || DateShape().IsMatch(run);

    private static string DigitsOnly(string value) => new([.. value.Where(char.IsAsciiDigit)]);

    [GeneratedRegex(@"[\p{L}\p{N}._%+\-]+@[\p{L}\p{N}\-]+(?:\.[\p{L}\p{N}\-]+)*", RegexOptions.CultureInvariant, 250)]
    private static partial Regex Address();

    [GeneratedRegex(@"[\p{L}\p{N}._%+\-]+ ?@ ?instapay\b", RegexOptions.CultureInvariant | RegexOptions.IgnoreCase, 250)]
    private static partial Regex SpacedInstaPay();

    [GeneratedRegex(@"(?<![0-9])(?:\+?20|0020|0)[ .\-]?1[0125](?:[ .\-]?[0-9]){8}(?![0-9])", RegexOptions.CultureInvariant, 250)]
    private static partial Regex SeparatedPhone();

    // Digit groups joined by one separator each (space, dot, comma, slash, underscore, dash), BUG-023.
    [GeneratedRegex(@"\+?[0-9]+(?:[ .,/_\-][0-9]+)*", RegexOptions.CultureInvariant, 250)]
    private static partial Regex DigitRun();

    [GeneratedRegex(@"^(?:[0-9]{1,3}(?:,[0-9]{3}){1,3}|[0-9]{1,7})(?:\.[0-9]{1,2})?\z", RegexOptions.CultureInvariant, 250)]
    private static partial Regex AmountShape();

    [GeneratedRegex(@"^(?:[0-9]{1,2}[/.\-][0-9]{1,2}[/.\-](?:[0-9]{2}|[0-9]{4})|[0-9]{4}[/.\-][0-9]{1,2}[/.\-][0-9]{1,2})\z", RegexOptions.CultureInvariant, 250)]
    private static partial Regex DateShape();

    [GeneratedRegex(@"^(?:0020|20)?0?1[0125][0-9]{8}\z", RegexOptions.CultureInvariant, 250)]
    private static partial Regex EgyptianMobile();

    [GeneratedRegex(@"^0[2-9][0-9]{7,8}\z", RegexOptions.CultureInvariant, 250)]
    private static partial Regex Landline();
}
