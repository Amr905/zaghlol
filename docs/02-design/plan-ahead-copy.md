# Plan ahead — copy (PLAN-AHEAD), Egyptian Arabic + English

> **Superseded by `copy-deck.md` Part 5 (T-380).** The strings now live there under final keys; this draft is kept for history only. Do not edit it.

Draft strings for D-102…D-106 and D-107, written to `06-voice-and-tone.md`. They are **not yet in `copy-deck.md`**; the copy task merges them under that file's key rules and runs `copy_deck_check.py`. Arabic says «شهر» for the budget period (D-84). Jokes only in Captain Zaghlol's lines; money sheets and warnings stay calm. Every Arabic line still needs the native-speaker review in `06` §6. `{x}` = a value filled in by the app.

## Glossary additions
| Concept | ✅ Arabic | English |
|---|---|---|
| Savings goals | **الحصّالة** | Savings goals |
| Goal | هدف | Goal |
| Put money aside | **حط في الحصّالة** | Put money aside |
| Take out | اسحب | Take out |
| On track / behind | ماشي تمام / متأخر شوية | On track / A bit behind |
| Forecast | **الأيام الجاية** | Days ahead |
| Tightest day | أقل يوم | Tightest day |
| Fees radar | **رادار الرسوم** | Fees radar |
| Streak | أيام ورا بعض | days in a row |
| Monthly recap | **حصاد الشهر** | Monthly recap |
| Finish setup | **كمّل الإعداد** | Finish setup |

## Home (S-10)
| Key | Arabic | English |
|---|---|---|
| home.safe.afterGoals | بعد الفواتير والحصّالة · {n} أيام على القبض | After bills and goals · {n} days to payday |
| home.streak.title | {n} أيام ورا بعض تحت المسموح | {n} days in a row under your limit |
| home.streak.best | رقمك القياسي {n} | Your best: {n} |
| home.streak.zero | سلسلة جديدة بتبدأ النهارده | A new run starts today |
| home.streak.explain | اليوم بيتحسب لما مصاريفك تبقى قد المسموح أو أقل. | A day counts when you spend at or under your daily limit. |
| home.nextDue | جاي عليك: {name} بعد {n} أيام | Next: {name} in {n} days |
| home.setup.title | كمّل الإعداد | Finish setup |
| home.setup.progress | {done} من {total} | {done} of {total} |
| home.setup.capture | زغلول بيقرا رسايل البنك | Zaghlol reads your bank messages |
| home.setup.cards | كروتك اتراجعت | Cards reviewed |
| home.setup.payday | ميعاد القبض | Payday set |
| home.setup.lock | اقفل التطبيق ببصمتك | Lock the app with your fingerprint |
| home.setup.backup | نسخة احتياطية مجانية | Free backup |
| home.setup.lock.cta / backup.cta / payday.cta | شغّل / اعملها / حدده | Turn on / Do it / Set it |
| home.setup.dismissed | تقدر تكمّل من الإعدادات | You can finish from Settings |
| home.setup.done | الإعداد خلص ✓ | Setup complete ✓ |
| home.goalQ.title | بتحوّش لحاجة؟ | Saving for something? |
| home.goalQ.options | عمرة · موبايل · جواز · طوارئ · حاجة تانية | Umrah · Phone · Wedding · Emergencies · Something else |
| mascot.streak.7 | أسبوع كامل نضيف! عاش يا كبير 👏 | A full clean week! Well done 👏 |

## Savings goals (S-47 · S-48 · S-49)
| Key | Arabic | English |
|---|---|---|
| goals.title | الحصّالة | Savings goals |
| goals.total | محوّش لحد دلوقتي | Saved so far |
| goals.perCycle | {amount} كل قبض | {amount} every payday |
| goals.item.of | {saved} من {target} | {saved} of {target} |
| goals.item.left | فاضل {n} شهور · {amount} في الشهر | {n} months left · {amount} a month |
| goals.item.catchUp | زوّد {amount} في الشهر وتلحق ميعادك | Add {amount} a month to make your date |
| goals.status.onTrack / behind / reached / datePassed | ماشي تمام / متأخر شوية / اتقفل / الميعاد عدّى | On track / A bit behind / Reached / Date passed |
| goals.gold.note | الهدف بالجرام، مش بالجنيه | This goal is in grams, not pounds |
| goals.footer | اللي بتحوّشه بيتخصم من «مسموحلك تصرف النهارده» قبل ما تشوفه. | What you save is taken out of "safe to spend today" before you see it. |
| goals.empty.title / body | بتحوّش لإيه؟ / اعمل هدف وزغلول يحسبلك تحط كام كل قبض. | What are you saving for? / Create a goal and Zaghlol works out how much to put aside each payday. |
| goals.new | هدف جديد | New goal |
| goal.needed / planned | محتاج كل قبض / إنت مخطط | Needed each payday / You planned |
| goal.reserve.toggle | اخصمه من المسموح اليومي | Take it out of my daily limit |
| goal.add / takeOut | حط في الحصّالة / اسحب | Put money aside / Take out |
| goal.add.pickTxn | اختار حركة | Pick a transaction |
| goal.add.done | اتضاف على {goal} | Added to {goal} |
| goal.takeOut.tooMuch | المبلغ أكبر من اللي في الهدف. | That is more than this goal holds. |
| goal.history.empty | لسه مفيش حاجة. حط أول مبلغ. | Nothing here yet. Put aside your first amount. |
| goal.linked | ماشي مع رصيد {account} | Follows {account} |
| goal.form.name / target / by / perCycle | الاسم / الهدف / لحد إمتى؟ (اختياري) / كل قبض (اختياري) | Name / Target / By when? (optional) / Each payday (optional) |
| goal.form.type | مبلغ · جرامات دهب | Amount · Gold grams |
| goal.form.suggest | {amount} توصّلك في ميعادك | {amount} gets you there on time |
| goal.form.currencyLocked | الهدف ده فيه فلوس بـ {currency} بالفعل. | This goal already has savings in {currency}. |
| goal.delete.title / body | تمسح الهدف؟ / هتتمسح الإضافات اللي سجلتها. الحركات نفسها هتفضل. | Delete this goal? / Its entries will be removed. Your transactions stay. |
| goal.datePassed.cta | غيّر الميعاد | Move the date |
| mascot.goal.onTrack | ماشي بالمسطرة! {goal} فاضلها {n} قبضات بس وتتقفل. | Right on track! {goal} closes in just {n} paydays. |
| mascot.goal.milestone | نص الطريق لـ {goal}! كمّل يا بطل 👏 | Halfway to {goal}! Keep going 👏 |
| mascot.goal.reached | {goal} اتقفل! مبروك يا كبير 🎉 | {goal} is done! Congratulations 🎉 |
| mascot.goal.behind | {goal} محتاج زقة صغيرة: {amount} زيادة كل قبض. | {goal} needs a small push: {amount} more each payday. |
| ntf.goal.milestone | وصلت {pct}٪ من {goal} | You reached {pct}% of {goal} |

## Days ahead (S-26)
| Key | Arabic | English |
|---|---|---|
| fcst.title | الأيام الجاية | Days ahead |
| fcst.toPayday | {n} أيام على القبض | {n} days to payday |
| fcst.chart.title | فلوسك المتوقعة كل يوم | Expected money each day |
| fcst.estimate | ≈ تقدير | ≈ estimate |
| fcst.low | أقل يوم: {day} · هيفضل معاك ≈ {amount} | Tightest day: {day} · ≈ {amount} left |
| fcst.upcoming | اللي جاي | Coming up |
| fcst.item.avg | متوسط آخر ٣ شهور | Average of the last 3 months |
| fcst.start.balance | الحسبة بادئة من رصيدك المعروف ({time}). | Starts from your known balances ({time}). |
| fcst.start.budget | الحسبة بادئة من اللي فاضل في ميزانيتك. | Starts from what's left in your budget. |
| fcst.disclaimer | هذه أرقام تقديرية وليست رصيدًا فعليًا. | These figures are estimates, not an actual balance. |
| fcst.warnBelow | نبّهني لو نزلت عن | Warn me below |
| fcst.empty | قولي ميعاد القبض وأوريك الأيام الجاية. | Tell me your payday and I'll show you the days ahead. |
| fcst.early | الحسبة هتبقى أدق بعد أسبوعين. | Gets sharper after two weeks. |
| mascot.fcst.low | يوم {day} عليه {a} و{b} مع بعض. خليك خفيف يومين قبلها. | {day} has {a} and {b} together. Go easy for two days before. |
| ntf.fcst.low | بكرة يوم ضيق شوية. افتح «الأيام الجاية». | Tomorrow looks a bit tight. Open Days ahead. |

## Fees radar (S-27)
| Key | Arabic | English |
|---|---|---|
| fees.title | رادار الرسوم | Fees radar |
| fees.total | رسوم دفعتها الشهر ده | Fees you paid this cycle |
| fees.delta.more / less | {amount} أكتر من {month} / {amount} أقل من {month} | {amount} more than {month} / {amount} less than {month} |
| fees.count | {n} حركة | {n} transactions |
| fees.section | راحوا فين؟ | Where did they go? |
| fees.type.fx / atm / transfer / wallet / card / late / other | فرق عملة على مشتريات بره / سحب من ATM بنك تاني / رسوم تحويل / سحب كاش من المحفظة / مصاريف كارت أو حساب / غرامة تأخير / رسوم تانية | Foreign-currency fees / ATM at another bank / Transfer fees / Wallet cash-out / Card or account fees / Late-payment fee / Other fees |
| fees.footer | زغلول بيلقط الرسوم من نفس رسايل البنك اللي بيقراها. مفيش حاجة بتطلع من موبايلك. | Zaghlol reads fees from the same bank messages. Nothing leaves your phone. |
| fees.counted | بنحسب بس الرسوم المكتوبة في الرسالة أو اللي إنت علّمتها. | Only fees stated in a message or marked by you are counted. |
| fees.empty | مفيش رسوم الشهر ده. عاش! | No fees this cycle. Nice! |
| txn.fee.line | رسوم: {amount} · {type} | Fee: {amount} · {type} |
| txn.fee.included / separate | محسوبة جوه المبلغ / اتخصمت لوحدها | Included in the amount / Charged separately |
| txn.fee.mark / unmark | دي رسوم / مش رسوم | Mark as a fee / Not a fee |
| mascot.fees.atm | {n} سحبات من ماكينة بنك تاني كلّفوك {amount}. اسحب من ماكينة بنكك وتوفّرهم. | {n} withdrawals from another bank's machine cost you {amount}. Use your own bank's machine and keep it. |
| mascot.fees.fx | مشترياتك بره كلّفتك {amount} فرق عملة الشهر ده. | Your purchases abroad cost you {amount} in currency fees this cycle. |

## Monthly recap (S-28)
| Key | Arabic | English |
|---|---|---|
| recap.title | حصاد {month} | {month} recap |
| recap.progress | {n} من {total} | {n} of {total} |
| recap.saved.label / best | وفّرت من دخلك / أحسن شهر ليك من ساعة ما بدأنا. | You saved, of your income / Your best month since we started. |
| recap.merchant | أكتر مكان روحته · {n} مرات | Most visited · {n} times |
| recap.quietDay | أهدى يوم في الأسبوع · ولا جنيه | Quietest day of the week · nothing spent |
| recap.category.down / up | {cat} نزل {pct}٪ عن {month} / {cat} زاد {pct}٪ عن {month} | {cat} down {pct}% vs {month} / {cat} up {pct}% vs {month} |
| recap.goals | حطيت {amount} في الحصّالة | You put {amount} into your goals |
| recap.share | شارك الحصاد | Share this card |
| recap.share.note | المبالغ مستخبية في الصورة. النِسب بس اللي بتظهر. | Amounts are hidden in the image. Only percentages show. |
| mascot.recap.good | شهر نضيف يا كبير. الشهر الجاي نكسر رقم التوفير؟ | A clean month. Shall we beat it next month? |
| mascot.recap.hard | شهر تقيل وعدّى. نبدأ الجديد على نضافة؟ | A heavy month, and it's behind you. Fresh start? |
| ntf.recap.ready | حصاد {month} جاهز | Your {month} recap is ready |

## Settings and chat
| Key | Arabic | English |
|---|---|---|
| ntf.settings.goals / tightDays / recap | الحصّالة / الأيام الضيقة / حصاد الشهر | Savings goals / Tight days ahead / Monthly recap |
| prefs.showStreak | ورّيني السلسلة في الرئيسية | Show my streak on Home |
| chat.chip.goal / fees / tight | فاضلي كام على {goal}؟ / دفعت رسوم كام الشهر ده؟ / أنهي يوم أضيق قبل القبض؟ | How much is left for {goal}? / How much did I pay in fees this month? / Which day is tightest before payday? |
