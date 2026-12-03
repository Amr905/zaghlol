# Explorer run

Screens: 14. Taps: 151. Issues: 0 (exceptions 0, overflows 0, dead taps 0, dead ends 0, not reopened 0, left app 0).

## Allowed (expected, not counted)

| Screen | Kind | Where | Why it is expected |
|---|---|---|---|
| تشوف أنهي كروت؟ (x-02) | dead-tap | listtile "كل الكروت" | every card is already selected, so tapping "All cards" is a no-op |
| تشوف أنهي كروت؟ (x-02) | dead-tap | checkbox "Checkbox" | every card is already selected, so tapping "All cards" is a no-op |

## Screens

### 1. الرئيسية (`x-01`, Scaffold, depth 0)

Tappable: 7. Tapped: 29.

- inkwell "كل الكروت" -> opens "تشوف أنهي كروت؟" (BottomSheet)
- inkwell "icon U+e34d" -> opens "شارك إنجازك" (Scaffold)
- iconbutton "الإعدادات" -> opens "الإعدادات" (Scaffold)
- inkwell "مسموحلك تصرف النهارده / ⁨⁨١٬٣٧١٫٧٠⁩⁩ ج.م / لحد ما تقولي ميعاد قبضك" -> opens "الميزانية" (Scaffold)
- iconbutton "إخفاء المبالغ" -> changed the screen
- inkwell "مسموحلك تصرف النهارده / ⁨⁨****⁩⁩ ج.م / لحد ما تقولي ميعاد قبضك" -> opens "الميزانية" (seen)
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "صرفت / ⁨٢٢٠٫٤٧⁩" -> opens "الحركات" (Scaffold)
- inkwell "فاضل ⁨٠٫٠٠ USD⁩ / دخل ⁨٠⁩ · خرج ⁨٠⁩" -> opens "الشهر ده بالـUSD" (Scaffold)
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
- switch "Switch" -> changed the screen
- inkwell "راجعهم" -> opens "١ من ٤" (Scaffold)
- inkwell "حركتين مستنيين رأيك 👀" -> opens "مستني رأيك 👀" (Scaffold)
- button "شوف الكل" -> opens "الحركات" (seen)
- inkwell "🛒 / Carrefour Maadi / Debit ••1234 ⁦•••• 1234⁩ · ٩:٤٩ ص" -> opens "🛒" (Scaffold)
- inkwell "🍔 / Uber / Credit card ••4455 ⁦•••• 4455⁩ · ٢ ديسمبر" -> opens "🍔" (Scaffold)
- inkwell "🚗 / Vodafone / Wallet · ١ ديسمبر" -> opens "🚗" (Scaffold)
- inkwell "🧾 / Talabat / Cash · ٣٠ نوفمبر" -> opens "•" (Scaffold)
- inkwell "🏠 / Spinneys / Dollar account ⁦•••• 9876⁩ · ٢٩ نوفمبر" -> opens "🏠" (Scaffold)

### 2. تشوف أنهي كروت؟ (`x-02`, BottomSheet, depth 1)

Tappable: 13. Tapped: 13.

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

Tappable: 4. Tapped: 4.

- inkwell "تحت الميزانية" -> no change (already selected)
- listtile "اعرض المبالغ / وإنت مقفلها بتظهر النسب بس." -> changed the screen
- switch "Switch" -> changed the screen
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

Tappable: 7. Tapped: 6.

- iconbutton "الشهر اللي قبله" -> changed the screen
- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen
- inkwell "حط ميزانية" -> opens "الميزانية" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen

### 6. الحركات (`x-06`, Scaffold, depth 1)

Tappable: 15. Tapped: 19.

- inkwell "كل الكروت" -> opens "تشوف أنهي كروت؟" (seen)
- inkwell "شهر المرتب ده" -> opens "المدة" (BottomSheet)
- inkwell "icon U+e16a" -> changed the screen
- inkwell "المدة" -> opens "المدة" (BottomSheet)
- inkwell "التصنيف" -> opens "التصنيف" (BottomSheet)
- inkwell "النوع" -> opens "النوع" (BottomSheet)
- inkwell "EGP" -> changed the screen
- inkwell "USD" -> changed the screen
- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · ٥:٤٩ ص · بإيدك" -> opens "🏠" (Scaffold)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · ٧:٤٩ ص · بإيدك" -> opens "🎓" (Scaffold)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- button "اختار" -> changed the screen
- inkwell "Spinneys / WISE ⁦•••• 9876⁩ · ٥:٤٩ ص · بإيدك / ⁨⁨-١٧٫٩٨ USD⁩⁩" -> changed the screen
- inkwell "Metro Market / WISE ⁦•••• 9876⁩ · ٧:٤٩ ص · بإيدك / ⁨⁨-٢٤٫٨٣ USD⁩⁩" -> changed the screen
- iconbutton "إلغاء" -> changed the screen
- inkwell "🚗 / Metro Market / WISE ⁦•••• 9876⁩ · ٤:٤٩ ص · بإيدك" -> opens "🚗" (Scaffold)
- inkwell "📺 / Spinneys / WISE ⁦•••• 9876⁩ · ٦:٤٩ ص · بإيدك" -> opens "📺" (Scaffold)
- inkwell "🐷 / Metro Market / WISE ⁦•••• 9876⁩ · ٨:٤٩ ص · بإيدك" -> opens "🐷" (Scaffold)

### 7. الشهر ده بالـUSD (`x-07`, Scaffold, depth 1)

Tappable: 0. Tapped: 0.


### 8. ١ من ٤ (`x-08`, Scaffold, depth 1)

Tappable: 10. Tapped: 11.

- button "تخطي" -> changed the screen
- button "بعدين" -> closed Scaffold
- inkwell "ديبت" -> no change (already selected)
- inkwell "كريدت" -> changed the screen
- inkwell "حساب بنك" -> changed the screen
- inkwell "جنيه" -> no change (already selected)
- inkwell "دولار" -> changed the screen
- inkwell "عملة تانية" -> opens "اختار العملة" (BottomSheet)
- inkwell "تمام، اللي بعده" -> opens "نغيّر العملة؟" (Dialog)
- inkwell "ده مش بتاعي" -> changed the screen
- button "تراجع" -> changed the screen

### 9. مستني رأيك 👀 (`x-09`, Scaffold, depth 1)

Tappable: 7. Tapped: 9.

- inkwell "الكل ٢" -> no change (already selected)
- inkwell "تصنيف" -> changed the screen
- inkwell "رسايل جديدة" -> changed the screen
- listtile "شوف الرسالة الأصلية" -> changed the screen
- listtile "اخفي الرسالة الأصلية" -> changed the screen
- inkwell "اكتب التفاصيل" -> opens "تحب تسجل إيه؟" (BottomSheet)
- inkwell "سيبها" -> changed the screen
- button "تراجع" -> changed the screen
- inkwell "اطلب دعم البنك ده" -> opens "اطلب دعم بنكك" (BottomSheet)

### 10. 🛒 (`x-10`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "خزين البيت والسوبرماركت" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / synthetic note" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (Dialog)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 11. 🍔 (`x-11`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "أكل بره وكافيهات ودليفري" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (Dialog)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 12. 🚗 (`x-12`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "مواصلات وبنزين وعربية" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (Dialog)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 13. • (`x-13`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "اختار" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (Dialog)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 14. 🏠 (`x-14`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "إيجار ومصاريف البيت" -> opens "التصنيف" (BottomSheet)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (Dialog)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

