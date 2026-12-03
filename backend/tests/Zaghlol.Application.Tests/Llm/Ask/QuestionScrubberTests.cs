using Zaghlol.Application.Llm.Ask;

namespace Zaghlol.Application.Tests.Llm.Ask;

/// <summary>T-349 / FR-LLM-03: the server-side scrub, defence in depth behind the phone (same tokens as <c>client_scrub.dart</c>).</summary>
public class QuestionScrubberTests
{
    [Theory]
    [InlineData("call 01001234567 please", "call ⟦PHONE⟧ please")]
    [InlineData("اتصل ٠١٠٠١٢٣٤٥٦٧ دلوقتي", "اتصل ⟦PHONE⟧ دلوقتي")]
    [InlineData("my number is +20 100 123 4567 ok", "my number is ⟦PHONE⟧ ok")]
    [InlineData("0100.123.4567", "⟦PHONE⟧")]
    [InlineData("mail me at ahmed.s@example.com now", "mail me at ⟦EMAIL⟧ now")]
    [InlineData("send to ahmed@instapay today", "send to ⟦IPA⟧ today")]
    [InlineData("send to ahmed @ instapay today", "send to ⟦IPA⟧ today")]
    [InlineData("card 4111 1111 1111 1111 spent", "card ⟦NUMBER⟧ spent")]
    [InlineData("account 123456789012 balance", "account ⟦NUMBER⟧ balance")]
    [InlineData("حساب ١٢٣٤٥٦٧٨٩٠١٢", "حساب ⟦NUMBER⟧")]
    // BUG-023 (QA 3 Dec): groups joined by a dot, slash, comma or underscore, Arabic separators and phones typed in pairs.
    [InlineData("spent with 4111.1111.1111.1111?", "spent with ⟦NUMBER⟧?")]
    [InlineData("spent with 4111/1111/1111/1111", "spent with ⟦NUMBER⟧")]
    [InlineData("spent with 4111,1111,1111,1111", "spent with ⟦NUMBER⟧")]
    [InlineData("spent with 4111_1111_1111_1111", "spent with ⟦NUMBER⟧")]
    [InlineData("كارت ٤١١١٫١١١١٫١١١١٫١١١١", "كارت ⟦NUMBER⟧")]
    [InlineData("sent to 01 00 12 34 567", "sent to ⟦PHONE⟧")]
    [InlineData("sent to 0 1 0 0 1 2 3 4 5 6 7", "sent to ⟦PHONE⟧")]
    [InlineData("phone 01001234567/4111111111111111", "phone ⟦PHONE⟧/⟦NUMBER⟧")]
    [InlineData("card 4111111111111111 01001234567", "card ⟦NUMBER⟧ ⟦PHONE⟧")]
    [InlineData("spent with 4,111,111,111,111,111", "spent with ⟦NUMBER⟧")]
    public void SensitiveLiteralsBecomeNeutralTokens(string text, string expected) => Assert.Equal(expected, QuestionScrubber.Scrub(text));

    [Theory]
    [InlineData("how much did I spend on ⟦CARD_1⟧ and ⟦MERCHANT_2⟧")]
    [InlineData("لو قللت الأكل 50% لمدة 12 شهر وحوشت 2500.50 جنيه")]
    [InlineData("card ending 1234 spent 1,234,567 last year")]
    [InlineData("⟦PHONE⟧ ⟦EMAIL⟧ ⟦IPA⟧ ⟦NUMBER⟧")]
    [InlineData("a plain question with no secrets")]
    [InlineData("if I save 1,250,000.50 or 1250000.50 EGP")]
    [InlineData("spent on 15/12/2025 and 2025-12-15 and ١٥/١٢/٢٠٢٥")]
    public void AmountsPercentagesPeriodsShortNumbersAndThePhonesOwnTokensStay(string text) => Assert.Equal(text, QuestionScrubber.Scrub(text));

    [Fact]
    public void ScrubbingTwiceChangesNothingMore()
    {
        var once = QuestionScrubber.Scrub("01001234567 and a@b.com and 4111111111111111");
        Assert.Equal(once, QuestionScrubber.Scrub(once));
        Assert.DoesNotContain("0100", once, StringComparison.Ordinal);
    }
}
