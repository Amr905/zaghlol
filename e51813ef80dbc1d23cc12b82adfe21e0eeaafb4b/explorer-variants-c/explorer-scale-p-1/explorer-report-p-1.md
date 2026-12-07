# Explorer run 2026-12-07 (Android emulator, mode scale, synthetic data)

Screens: 36. Taps: 394. Issues: 1 (exceptions 0, overflows 0, dead taps 0, dead ends 0, not reopened 1, left app 0).

## Issues

| Screen | Kind | Where | Detail |
|---|---|---|---|
| ١ من ٢ (x-09) | restore | ١ من ٢ | the screen could not be reopened after its state changed |

## Allowed (expected, not counted)

| Screen | Kind | Where | Why it is expected |
|---|---|---|---|
| تشوف أنهي كروت؟ (x-02) | dead-tap | listtile "كل الكروت" | every card is already selected, so tapping "All cards" is a no-op |
| تشوف أنهي كروت؟ (x-02) | dead-tap | checkbox "Checkbox" | every card is already selected, so tapping "All cards" is a no-op |
| نستخدم التعرف على الصوت أونلاين؟ (x-33) | restore | نستخدم التعرف على الصوت أونلاين؟ | a choice closes or changes this sheet or screen, so the control that opened it is gone (by design) |

## Screens

### 1. الرئيسية (`x-01`, Scaffold, depth 0)

Tappable: 8. Tapped: 34.

- inkwell "كل الكروت" -> opens "تشوف أنهي كروت؟" (BottomSheet)
- inkwell "icon U+e34d" -> opens "شارك إنجازك" (Scaffold)
- iconbutton "الإعدادات" -> opens "الإعدادات" (Scaffold)
- inkwell "مسموحلك تصرف النهارده / ⁨⁨١٬٥٦٠٫٧٦⁩⁩ ج.م / لحد ما تقولي ميعاد قبضك" -> opens "الميزانية" (Scaffold)
- iconbutton "إخفاء المبالغ" -> changed the screen
- inkwell "مسموحلك تصرف النهارده / ⁨⁨****⁩⁩ ج.م / لحد ما تقولي ميعاد قبضك" -> opens "الميزانية" (seen)
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "صرفت / ⁨٩٨٠٫٩٤⁩" -> opens "الحركات" (Scaffold)
- inkwell "فاضل ⁨-١٧٫٩٨ USD⁩ / دخل ⁨٠⁩ · خرج ⁨١٧٫٩٨⁩" -> opens "الشهر ده بالـUSD" (Scaffold)
- button "اقفلها" -> changed the screen
- inkwell "عاش يا وحش! صارف أقل من خطتك لحد دلوقتي 👏" -> changed the screen
- inkwell "إيه يا عم، بتزغزغني؟ 😄" -> changed the screen
- inkwell "أنا هنا يا كبير، وفلوسك في عينيّا" -> changed the screen
- inkwell "كل قرش بتحوشه بيطلّعلي ريشة جديدة 🪶" -> changed the screen
- inkwell "الكابتن جاهز، وإنت القائد" -> changed the screen
- inkwell "اللي يحوش النهارده يتفسح بكره" -> changed the screen
- inkwell "أنا بقرا رسايل البنوك بس، الباقي مش شغلي" -> changed the screen
- inkwell "حمامة ولا محاسب؟ الاتنين!" -> changed the screen
- inkwell "جناحي سريع وحساباتي مظبوطة" -> changed the screen
- inkwell "عايز تعرف فلوسك راحت فين؟ افتح الحسبة" -> changed the screen
- inkwell "أنا بحسب والدهب بيلمع، وإنت بتحوّش" -> changed the screen
- iconbutton "اقفل السؤال" -> changed the screen
- iconbutton "اقفل كارت الإعداد" -> changed the screen
- switch "Switch" -> changed the screen
- button "تراجع" -> changed the screen
- inkwell "راجعها" -> opens "١ من ٤" (Scaffold)
- inkwell "شغّل" -> changed the screen
- inkwell "راجعهم" -> opens "١ من ٢" (Scaffold)
- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · ٣ ديسمبر" -> opens "🏠" (Scaffold)
- inkwell "🛍️ / Careem / NBE ⁦•••• 4455⁩ · ٢ ديسمبر" -> opens "🛍️" (Scaffold)
- inkwell "💳 / Breadfast / Wallet · ١ ديسمبر" -> opens "💳" (Scaffold)
- inkwell "📺 / Cilantro / Cash · ٣٠ نوفمبر" -> opens "📺" (Scaffold)
- inkwell "💊 / Fawry / CIB ⁦•••• 1234⁩ · ٢٩ نوفمبر" -> opens "💊" (Scaffold)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · ٢٨ نوفمبر" -> opens "🎓" (Scaffold)

### 2. تشوف أنهي كروت؟ (`x-02`, BottomSheet, depth 1)

Tappable: 12. Tapped: 13.

- listtile "كل الكروت" -> NOTHING HAPPENED
- checkbox "Checkbox" -> NOTHING HAPPENED
- listtile "Debit ••1234 ⁦•••• 1234⁩ / ديبت" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Credit card ••4455 ⁦•••• 4455⁩ / كريدت" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Wallet / محفظة" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Cash / كاش" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Dollar account ⁦•••• 9876⁩ / حساب بنك" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "تمام" -> closed BottomSheet

### 3. شارك إنجازك (`x-03`, Scaffold, depth 1)

Tappable: 6. Tapped: 3.

- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen
- inkwell "icon U+e16a" -> closed Scaffold

### 4. الإعدادات (`x-04`, Scaffold, depth 1)

Tappable: 9. Tapped: 10.

- inkwell "زغلول جولد / إنت على الباقة المجانية" -> opens "استرجع مشترياتي" (Scaffold)
- inkwell "التفضيلات" -> opens "التفضيلات" (Scaffold)
- inkwell "جولد وحسابك" -> opens "جولد وحسابك" (Scaffold)
- inkwell "التنبيهات" -> opens "التنبيهات" (Scaffold)
- inkwell "زغلول بيقرا منين / كله شغال" -> opens "زغلول بيقرا منين" (Scaffold)
- inkwell "التصنيفات" -> opens "التصنيفات" (Scaffold)
- inkwell "نسخة احتياطية / لسه مفيش نسخة" -> opens "نسخة احتياطية" (Scaffold)
- inkwell "إكسيل وكشوف البنوك" -> opens "إكسيل وكشوف البنوك" (Scaffold)
- inkwell "خصوصيتك" -> opens "خصوصيتك" (Scaffold)
- inkwell "عن زغلول" -> opens "عن زغلول" (Scaffold)

### 5. الميزانية (`x-05`, Scaffold, depth 1)

Tappable: 5. Tapped: 5.

- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen
- inkwell "حط ميزانية" -> opens "الميزانية" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen

### 6. الحركات (`x-06`, Scaffold, depth 1)

Tappable: 13. Tapped: 16.

- inkwell "كل الكروت" -> opens "تشوف أنهي كروت؟" (seen)
- inkwell "شهر المرتب ده" -> opens "المدة" (BottomSheet)
- inkwell "icon U+e16a" -> changed the screen
- inkwell "المدة" -> opens "المدة" (BottomSheet)
- inkwell "التصنيف" -> opens "التصنيف" (BottomSheet)
- inkwell "EGP" -> changed the screen
- inkwell "USD" -> changed the screen
- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · ٦:٣٨ م · بإيدك" -> opens "🏠" (Scaffold)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- button "اختار" -> changed the screen
- inkwell "Spinneys / WISE ⁦•••• 9876⁩ · ٦:٣٨ م · بإيدك / ⁨⁨-١٧٫٩٨ USD⁩⁩" -> changed the screen
- iconbutton "إلغاء" -> changed the screen
- inkwell "💵 / Spinneys / WISE ⁦•••• 9876⁩ · ١٠:٣٨ م · بإيدك" -> opens "💵" (Scaffold)
- inkwell "📺 / Spinneys / WISE ⁦•••• 9876⁩ · ٧:٣٨ م · بإيدك" -> opens "📺" (Scaffold)
- inkwell "🐷 / Metro Market / WISE ⁦•••• 9876⁩ · ٩:٣٨ م · بإيدك" -> opens "🐷" (Scaffold)

### 7. الشهر ده بالـUSD (`x-07`, Scaffold, depth 1)

Tappable: 3. Tapped: 6.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "حط ميزانية" -> opens "الميزانية" (seen)
- inkwell "icon U+e16a" -> changed the screen
- button "شوف الكل" -> opens "الحركات" (seen)
- inkwell "🏠 / Spinneys / بإيدك · ٣ ديسمبر" -> opens "🏠" (Scaffold)

### 8. ١ من ٤ (`x-08`, Scaffold, depth 1)

Tappable: 11. Tapped: 12.

- button "تخطي" -> changed the screen
- button "بعدين" -> closed Scaffold
- inkwell "ديبت" -> no change (already selected)
- inkwell "كريدت" -> changed the screen
- inkwell "حساب بنك" -> changed the screen
- inkwell "تمام، اللي بعده" -> changed the screen
- inkwell "ده مش بتاعي" -> changed the screen
- inkwell "محفظة" -> no change (already selected)
- inkwell "جنيه" -> no change (already selected)
- inkwell "دولار" -> changed the screen
- inkwell "عملة تانية" -> opens "اختار العملة" (BottomSheet)
- button "تراجع" -> changed the screen

### 9. ١ من ٢ (`x-09`, Scaffold, depth 1)

Tappable: 11. Tapped: 14.

- button "تخطي" -> changed the screen
- button "بعدين" -> closed Scaffold
- inkwell "ديبت" -> changed the screen
- inkwell "كريدت" -> changed the screen
- inkwell "حساب بنك" -> changed the screen
- inkwell "محفظة" -> changed the screen
- inkwell "جنيه" -> no change (already selected)
- inkwell "دولار" -> changed the screen
- inkwell "عملة تانية" -> opens "اختار العملة" (BottomSheet)
- inkwell "تمام، اللي بعده" -> opens "نغيّر العملة؟" (Dialog)
- inkwell "ده مش بتاعي" -> changed the screen
- button "تراجع" -> changed the screen
- inkwell "تمام، خلصت" -> changed the screen
- inkwell "تمام" -> closed Scaffold

### 10. 🏠 (`x-10`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "إيجار ومصاريف البيت" -> opens "التصنيف" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "دي رسوم" -> opens "اختار نوع الرسوم" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 11. 🛍️ (`x-11`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "لبس وشوبينج وإلكترونيات" -> opens "التصنيف" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "دي رسوم" -> opens "اختار نوع الرسوم" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 12. 💳 (`x-12`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "أقساط وجمعيات وكريدت" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / synthetic note" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "دي رسوم" -> opens "اختار نوع الرسوم" (BottomSheet)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 13. 📺 (`x-13`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "اشتراكات وتطبيقات" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (Dialog)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 14. 💊 (`x-14`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "صحة وأدوية وجيم" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "دي رسوم" -> opens "اختار نوع الرسوم" (BottomSheet)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 15. 🎓 (`x-15`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "تعليم ومدارس وكورسات" -> opens "التصنيف" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "دي رسوم" -> opens "اختار نوع الرسوم" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 16. الحسبة (`x-16`, Scaffold, depth 0)

Tappable: 10. Tapped: 11.

- inkwell "كل الكروت" -> opens "تشوف أنهي كروت؟" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "الشارتات" -> no change (already selected)
- inkwell "الميزانية" -> changed the screen
- inkwell "الفواتير" -> changed the screen
- inkwell "الأيام الجاية" -> opens "الأيام الجاية" (Scaffold)
- inkwell "ضيف" -> opens "ضيف فاتورة أو قسط" (Scaffold)
- inkwell "١٢ / ديسمبر / Home internet" -> opens "عدّل الفاتورة" (Scaffold)
- inkwell "اتدفع" -> changed the screen
- inkwell "٢٥ / ديسمبر / Credit card ••4455" -> opens "عدّل الفاتورة" (seen)

### 17. الأيام الجاية (`x-17`, Scaffold, depth 1)

Tappable: 28. Tapped: 30.

- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- gesture "GestureDetector" -> changed the screen
- iconbutton "أكتر" -> changed the screen
- inkwell "نبهني لو نزلت عن" -> opens "نبهني لو نزلت عن" (Dialog)
- button "إيه اللي بيتحسب؟" -> opens "إيه اللي بيتحسب؟" (BottomSheet)

### 18. ضيف فاتورة أو قسط (`x-18`, Scaffold, depth 1)

Tappable: 8. Tapped: 14.

- inkwell "اشتراك" -> no change (already selected)
- inkwell "قسط" -> changed the screen
- inkwell "كريدت كارد" -> changed the screen
- inkwell "جمعية" -> changed the screen
- inkwell "EGP / USD / EUR" -> changed the screen
- inkwell "EGP" -> changed the screen
- inkwell "كل شهر" -> no change (already selected)
- inkwell "كل تلات شهور" -> changed the screen
- inkwell "icon U+e16a" -> closed Scaffold
- inkwell "كل ستة شهور" -> changed the screen
- inkwell "كل أسبوع" -> changed the screen
- inkwell "كل سنة" -> changed the screen
- inkwell "الدفعة الجاية" -> opens "اختيار التاريخ" (Dialog)
- inkwell "احفظ" -> changed the screen

### 19. عدّل الفاتورة (`x-19`, Scaffold, depth 1)

Tappable: 8. Tapped: 15.

- inkwell "اشتراك" -> changed the screen
- inkwell "قسط" -> changed the screen
- inkwell "كريدت كارد" -> changed the screen
- inkwell "جمعية" -> changed the screen
- inkwell "EGP / USD / EUR" -> changed the screen
- inkwell "EGP" -> changed the screen
- inkwell "كل شهر" -> no change (already selected)
- inkwell "كل تلات شهور" -> changed the screen
- inkwell "icon U+e16a" -> closed Scaffold
- inkwell "كل ستة شهور" -> changed the screen
- inkwell "كل أسبوع" -> changed the screen
- inkwell "كل سنة" -> changed the screen
- inkwell "١٢ ديسمبر ٢٠٢٦" -> opens "اختيار التاريخ" (Dialog)
- inkwell "احفظ" -> closed Scaffold
- inkwell "امسح" -> opens "تمسح Home internet؟" (Dialog)

### 20. فلوسي (`x-20`, Scaffold, depth 0)

Tappable: 6. Tapped: 14.

- inkwell "ضيف" -> opens "تضيف إيه؟" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "اللي حيلتك كله / ⁨⁨٣٬٥٤٠٫٥٠⁩⁩ ج.م / ⁨⁨١٬٢٥٠ USD⁩⁩" -> opens "صافي ثروتك جه منين؟" (Scaffold)
- inkwell "بتحوّش لحاجة؟ ابدأ هدف" -> opens "هدف جديد" (BottomSheet)
- button "قارن" -> opens "مقارنة الكروت" (Scaffold)
- inkwell "رتّب حسب النوع" -> changed the screen
- inkwell "CIB / CIB ⁦•••• 1234⁩ / من رسالة البنك · ٧ ديسمبر ٢٠٢٦" -> opens "CIB" (Scaffold)
- inkwell "NBE / NBE ⁦•••• 4455⁩ / محسوب من الحد والمتاح · ٧ ديسمبر ٢٠٢٦" -> opens "NBE" (Scaffold)
- inkwell "VFC / Wallet / مش معروف — حط الرصيد" -> opens "VFC" (Scaffold)
- inkwell "Cash / بإيدك وبصوتك / مش معروف — حط الرصيد" -> opens "Cash" (Scaffold)
- inkwell "WISE / WISE ⁦•••• 9876⁩ / من رسالة البنك · ٧ ديسمبر ٢٠٢٦" -> opens "WISE" (Scaffold)
- button "ضيف حساب أو كارت بعملة تانية" -> opens "تضيف إيه؟" (seen)
- inkwell "تابع دهبك وشهاداتك وكل أصولك في مكان واحد" -> opens "استرجع مشترياتي" (Scaffold)

### 21. تضيف إيه؟ (`x-21`, BottomSheet, depth 1)

Tappable: 5. Tapped: 5.

- inkwell "كريدت كارد / الليميت وميعاد السداد" -> opens "من أنهي بنك؟" (Scaffold)
- inkwell "كارت ديبت / حساب بنك / مرتب ومصاريف" -> opens "من أنهي بنك؟" (Scaffold)
- inkwell "محفظة / فودافون كاش، أورانج كاش، إي آند كاش" -> opens "من أنهي بنك؟" (Scaffold)
- inkwell "حساب بأكتر من عملة / Wise، Revolut، Payoneer" -> opens "من أنهي بنك؟" (Scaffold)
- inkwell "تقسيط / فاليو، سيمبل، كونتكت" -> opens "من أنهي بنك؟" (Scaffold)

### 22. صافي ثروتك جه منين؟ (`x-22`, Scaffold, depth 1)

Tappable: 4. Tapped: 7.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "CIB ⁦•••• 1234⁩ / من رسالة البنك · ٧ ديسمبر ٢٠٢٦ / حساب بنك" -> opens "الحركات" (seen)
- inkwell "NBE ⁦•••• 4455⁩ / محسوب من الحد والمتاح · ٧ ديسمبر ٢٠٢٦ / كريدت" -> opens "الحركات" (seen)
- button "حط الرصيد" -> opens "رصيد Wallet" (BottomSheet)
- button "حط الرصيد" -> opens "رصيد Cash" (BottomSheet)
- inkwell "WISE ⁦•••• 9876⁩ / من رسالة البنك · ٧ ديسمبر ٢٠٢٦ / حساب بنك" -> opens "الحركات" (seen)

### 23. هدف جديد (`x-23`, BottomSheet, depth 1)

Tappable: 13. Tapped: 15 (capped).

- inkwell "icon U+f0128" -> no change (already selected)
- inkwell "icon U+f772" -> changed the screen
- inkwell "icon U+f019b" -> changed the screen
- inkwell "icon U+f7f5" -> changed the screen
- inkwell "icon U+f6b3" -> changed the screen
- inkwell "icon U+f738" -> changed the screen
- inkwell "icon U+f012e" -> changed the screen
- inkwell "icon U+f7df" -> changed the screen
- inkwell "icon U+f03c0" -> changed the screen
- inkwell "مبلغ" -> no change (already selected)
- inkwell "جرامات دهب · جولد" -> opens "استرجع مشترياتي" (Scaffold)
- gesture "ج.م / USD / EUR" -> changed the screen
- inkwell "ج.م" -> changed the screen
- inkwell "اختار الشهر" -> opens "اختيار التاريخ" (Dialog)
- listtile "اخصمه من المسموح اليومي" -> changed the screen

### 24. مقارنة الكروت (`x-24`, Scaffold, depth 1)

Tappable: 6. Tapped: 2.

- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen

### 25. CIB (`x-25`, Scaffold, depth 1)

Tappable: 5. Tapped: 14.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Debit ••1234 ⁦•••• 1234⁩؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (Scaffold)
- button "حط المبلغ اللي في الحساب دلوقتي" -> opens "رصيد Debit ••1234" (BottomSheet)
- inkwell "خزين البيت والسوبرماركت / ⁨⁨٤٥⁩⁩ / ١٠٠%" -> changed the screen
- inkwell "🛒 / Carrefour Maadi / CIB ⁦•••• 1234⁩ · ١٠:٣٨ م · بإيدك" -> opens "🛒" (Scaffold)
- inkwell "💊 / Fawry / CIB ⁦•••• 1234⁩ · ٩:٣٨ م · بإيدك" -> opens "💊" (seen)
- inkwell "🐷 / Vodafone / CIB ⁦•••• 1234⁩ · ٥:٣٨ م · بإيدك" -> opens "🐷" (Scaffold)
- inkwell "🏦 / Breadfast / CIB ⁦•••• 1234⁩ · ٨:٣٨ م · بإيدك" -> opens "🏦" (Scaffold)
- inkwell "⚡ / Carrefour Maadi / CIB ⁦•••• 1234⁩ · ٤:٣٨ م · بإيدك" -> opens "⚡" (Scaffold)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Debit ••1234 ⁦•••• 1234⁩؟" (BottomSheet)
- inkwell "كل حركات الكارت" -> opens "الحركات" (seen)

### 26. NBE (`x-26`, Scaffold, depth 1)

Tappable: 6. Tapped: 14.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (Scaffold)
- inkwell "لبس وشوبينج وإلكترونيات / ⁨⁨١٨٤٫٤٨⁩⁩ / ٧٢%" -> changed the screen
- inkwell "أكل بره وكافيهات ودليفري / ⁨⁨٧٣٫٤٩⁩⁩ / ٢٨%" -> changed the screen
- inkwell "🍔 / Uber / NBE ⁦•••• 4455⁩ · ٩:٣٨ م · بإيدك" -> opens "🍔" (Scaffold)
- inkwell "🛍️ / Careem / NBE ⁦•••• 4455⁩ · ٥:٣٨ م · بإيدك" -> opens "🛍️" (seen)
- inkwell "💼 / Talabat / NBE ⁦•••• 4455⁩ · ٤:٣٨ م · بإيدك" -> opens "💼" (Scaffold)
- inkwell "🛒 / Cilantro / NBE ⁦•••• 4455⁩ · ٧:٣٨ م · بإيدك" -> opens "🛒" (Scaffold)
- inkwell "🏠 / Salary / NBE ⁦•••• 4455⁩ · ١٠:٣٨ م · بإيدك" -> opens "🏠" (seen)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟" (BottomSheet)
- inkwell "كل حركات الكارت" -> opens "الحركات" (seen)

### 27. VFC (`x-27`, Scaffold, depth 1)

Tappable: 6. Tapped: 16.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Wallet؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (Scaffold)
- button "حط الرصيد" -> opens "رصيد Wallet" (BottomSheet)
- button "حط المبلغ اللي في الحساب دلوقتي" -> opens "رصيد Wallet" (BottomSheet)
- inkwell "أقساط وجمعيات وكريدت / ⁨⁨٢١٠⁩⁩ / ٦٧%" -> changed the screen
- inkwell "مواصلات وبنزين وعربية / ⁨⁨١٠١٫٩٨⁩⁩ / ٣٣%" -> changed the screen
- inkwell "🚗 / Vodafone / VF CASH · ٨:٣٨ م · بإيدك" -> opens "🚗" (Scaffold)
- inkwell "💳 / Breadfast / VF CASH · ٤:٣٨ م · بإيدك" -> opens "💳" (seen)
- inkwell "🎬 / Salary / VF CASH · ٧:٣٨ م · بإيدك" -> opens "🎬" (Scaffold)
- inkwell "🍔 / Fawry / VF CASH · ٦:٣٨ م · بإيدك" -> opens "🍔" (Scaffold)
- inkwell "🛍️ / Vodafone / VF CASH · ٩:٣٨ م · بإيدك" -> opens "🛍️" (seen)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Wallet؟" (BottomSheet)
- inkwell "كل حركات الكارت" -> opens "الحركات" (seen)

### 28. Cash (`x-28`, Scaffold, depth 1)

Tappable: 5. Tapped: 13.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "ادمجه مع كارت تاني" -> opens "تدمجه مع أنهي كارت؟" (Scaffold)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (Scaffold)
- button "حط الرصيد" -> opens "رصيد Cash" (BottomSheet)
- inkwell "اشتراكات وتطبيقات / ⁨⁨٢٣٨٫٤٩⁩⁩ / ٦٥%" -> changed the screen
- inkwell "تانية / ⁨⁨١٢٧٫٥٠⁩⁩ / ٣٥%" -> changed the screen
- inkwell "• / Talabat / Cash · ٧:٣٨ م · بإيدك" -> opens "•" (Scaffold)
- inkwell "📺 / Cilantro / Cash · ١٠:٣٨ م · بإيدك" -> opens "📺" (seen)
- inkwell "🎁 / Uber / Cash · ٦:٣٨ م · بإيدك" -> opens "🎁" (Scaffold)
- inkwell "🔁 / Careem / Cash · ٩:٣٨ م · بإيدك" -> opens "🔁" (Scaffold)
- inkwell "💳 / Talabat / Cash · ٨:٣٨ م · بإيدك" -> opens "💳" (seen)

### 29. WISE (`x-29`, Scaffold, depth 1)

Tappable: 5. Tapped: 14.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (Scaffold)
- button "حط المبلغ اللي في الحساب دلوقتي" -> opens "رصيد Dollar account" (BottomSheet)
- inkwell "إيجار ومصاريف البيت / ⁨⁨١٧٫٩٨ ⁩⁩ / ١٠٠%" -> changed the screen
- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · ٦:٣٨ م · بإيدك" -> opens "🏠" (seen)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · ٨:٣٨ م · بإيدك" -> opens "🎓" (seen)
- inkwell "💵 / Spinneys / WISE ⁦•••• 9876⁩ · ١٠:٣٨ م · بإيدك" -> opens "💵" (Scaffold)
- inkwell "🚗 / Metro Market / WISE ⁦•••• 9876⁩ · ٥:٣٨ م · بإيدك" -> opens "🚗" (Scaffold)
- inkwell "📺 / Spinneys / WISE ⁦•••• 9876⁩ · ٧:٣٨ م · بإيدك" -> opens "📺" (seen)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟" (BottomSheet)
- inkwell "كل حركات الكارت" -> opens "الحركات" (seen)

### 30. استرجع مشترياتي (`x-30`, Scaffold, depth 1)

Tappable: 2. Tapped: 2.

- inkwell "icon U+e16a" -> closed Scaffold
- button "استرجع مشترياتي" -> changed the screen

### 31. زغلول (`x-31`, Scaffold, depth 0)

Tappable: 4. Tapped: 9.

- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح المحادثة" -> changed the screen
- chip "الإجمالي الشهر ده" -> changed the screen
- chip "قارن الشهر ده باللي فات" -> changed the screen
- chip "أكتر أماكن بصرف فيها" -> changed the screen
- chip "إيه أكبر حاجة صرفتها؟" -> changed the screen
- chip "اقصف جبهتي" -> changed the screen
- chip "حوشت كام الشهر ده؟" -> changed the screen
- inkwell "icon U+e392" -> changed the screen

### 32. سجّل بسرعة (`x-32`, BottomSheet, depth 0)

Tappable: 5. Tapped: 5.

- inkwell "قولها / بصوتك في ثانيتين" -> opens "نستخدم التعرف على الصوت أونلاين؟" (BottomSheet)
- inkwell "اكتبها / مصروف أو دخل" -> opens "مصروف جديد" (Scaffold)
- inkwell "صوّرها / سكرين شوت أو إيصال" -> opens "اقرا سكرين شوت" (Scaffold)
- inkwell "جولد / أصل / دهب، شهادة، عملة" -> opens "استرجع مشترياتي" (seen)
- inkwell "غيّرت عملة / من عملة لعملة، زي دولار لجنيه" -> opens "تغيير عملة" (Scaffold)

### 33. نستخدم التعرف على الصوت أونلاين؟ (`x-33`, BottomSheet, depth 1)

Tappable: 2. Tapped: 1.

- inkwell "وافق" -> closed BottomSheet

### 34. مصروف جديد (`x-34`, Scaffold, depth 1)

Tappable: 9. Tapped: 9.

- inkwell "مصروف" -> no change (already selected)
- inkwell "دخل" -> changed the screen
- inkwell "تحويل" -> changed the screen
- inkwell "EGP" -> opens "العملة" (BottomSheet)
- inkwell "من حساب / Debit ••1234 ⁦•••• 1234⁩" -> opens "من حساب" (BottomSheet)
- inkwell "لحساب / اختار" -> opens "لحساب" (BottomSheet)
- inkwell "إمتى / النهارده" -> opens "اختيار التاريخ" (Dialog)
- inkwell "icon U+e16a" -> opens "تسيب اللي كتبته؟" (Dialog)
- inkwell "احفظ" -> changed the screen

### 35. اقرا سكرين شوت (`x-35`, Scaffold, depth 1)

Tappable: 1. Tapped: 1.

- inkwell "icon U+e16a" -> closed Scaffold

### 36. تغيير عملة (`x-36`, Scaffold, depth 1)

Tappable: 8. Tapped: 10.

- gesture "Debit ••1234 •١٢٣٤ / Credit card ••4455 •٤٤٥٥ / Wallet" -> changed the screen
- inkwell "Debit ••1234 •١٢٣٤" -> changed the screen
- gesture "EGP / USD / EUR" -> changed the screen
- inkwell "EGP" -> changed the screen
- gesture "Debit ••1234 •١٢٣٤ / Credit card ••4455 •٤٤٥٥ / Wallet" -> changed the screen
- inkwell "Credit card ••4455 •٤٤٥٥" -> changed the screen
- gesture "EGP / USD / EUR" -> changed the screen
- inkwell "USD" -> changed the screen
- listtile "التاريخ / الاثنين، ٧ ديسمبر" -> opens "اختيار التاريخ" (Dialog)
- inkwell "احفظ التغيير" -> changed the screen

