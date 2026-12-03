# Explorer run 2026-12-03 (Android emulator, mode ar, synthetic data)

Screens: 56. Taps: 387. Issues: 12 (exceptions 0, overflows 0, dead taps 4, dead ends 0, not reopened 8, left app 0).

## Issues

| Screen | Kind | Where | Detail |
|---|---|---|---|
| اختار العملة (x-06) | restore | اختار العملة | the screen could not be reopened after its state changed |
| رصيد Wallet (x-08) | dead-tap | gesture "GestureDetector" | no route, text or state change after the tap |
| رصيد Cash (x-09) | dead-tap | gesture "GestureDetector" | no route, text or state change after the tap |
| CIB (x-12) | restore | CIB | the screen could not be reopened after its state changed |
| زغلول يقرا إيه من Debit ••1234 ⁦•••• 1234⁩؟ (x-13) | restore | زغلول يقرا إيه من Debit ••1234 ⁦•••• 1234⁩؟ | the screen could not be reopened after its state changed |
| الكارت ده بيصرف من أنهي حساب؟ (x-20) | restore | الكارت ده بيصرف من أنهي حساب؟ | the screen could not be reopened after its state changed |
| أستخدم خزين البيت والسوبرماركت دايماً لـ Talabat؟ (x-24) | restore | أستخدم خزين البيت والسوبرماركت دايماً لـ Talabat؟ | the screen could not be reopened after its state changed |
| ملاحظة (x-26) | dead-tap | gesture "GestureDetector" | no route, text or state change after the tap |
| ربط تحويلة لنفسي (x-32) | dead-tap | gesture "GestureDetector" | no route, text or state change after the tap |
| زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟ (x-37) | restore | زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟ | the screen could not be reopened after its state changed |
| زغلول يقرا إيه من Wallet؟ (x-45) | restore | زغلول يقرا إيه من Wallet؟ | the screen could not be reopened after its state changed |
| زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟ (x-50) | restore | زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟ | the screen could not be reopened after its state changed |

## Allowed (expected, not counted)

| Screen | Kind | Where | Why it is expected |
|---|---|---|---|
| تفاصيل الكارت (x-14) | dead-tap | button "احفظ" | Save closes the editor (tested); the hide switch flips and shows a snackbar (tested) |
| تفاصيل الكارت (x-14) | dead-tap | listtile "اخفي الحساب ده / مش هيظهر في القوايم، وحركاته مش هتتحسب في الأرقام والميزانية والشارتات. اقفل الزرار ده وهترجع تتحسب." | Save closes the editor (tested); the hide switch flips and shows a snackbar (tested) |
| تفاصيل الكارت (x-14) | dead-tap | switch "Switch" | Save closes the editor (tested); the hide switch flips and shows a snackbar (tested) |
| • (x-22) | restore | • | the detail screen is titled by its category emoji, which a category change replaces |
| • (x-22) | restore | • | the detail screen is titled by its category emoji, which a category change replaces |
| التصنيف (x-23) | restore | التصنيف | a choice closes or changes this sheet or screen, so the control that opened it is gone (by design) |
| التصنيف (x-23) | restore | التصنيف | a choice closes or changes this sheet or screen, so the control that opened it is gone (by design) |
| الحساب (x-28) | restore | الحساب | a choice closes or changes this sheet or screen, so the control that opened it is gone (by design) |
| تمسح الحركة دي؟ (x-30) | restore | تمسح الحركة دي؟ | a choice closes or changes this sheet or screen, so the control that opened it is gone (by design) |
| ربط تحويلة لنفسي (x-32) | dead-tap | inkwell "⁨٣٢٠٫٩٩ ج.م⁩ · Wallet / قبلها بـ ٣ أيام" | the first candidate is preselected (the sheet keeps `_picked` null until a tap), so tapping it again changes nothing |

## Screens

### 1. فلوسي (`x-01`, Scaffold, depth 0)

Tappable: 6. Tapped: 14.

- inkwell "ضيف" -> opens "تضيف إيه؟" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "راجعهم" -> opens "١ من ٤" (Scaffold)
- inkwell "اللي حيلتك كله / ⁨⁨٣٬٥٤٠٫٥٠⁩⁩ ج.م / ⁨⁨١٬٢٥٠ USD⁩⁩" -> opens "صافي ثروتك جه منين؟" (Scaffold)
- button "قارن" -> opens "مقارنة الكروت" (Scaffold)
- inkwell "رتّب حسب النوع" -> changed the screen
- inkwell "CIB / CIB ⁦•••• 1234⁩ / من رسالة البنك · ٣ ديسمبر ٢٠٢٦" -> opens "CIB" (Scaffold)
- inkwell "Cash / بإيدك وبصوتك / مش معروف — حط الرصيد" -> opens "Cash" (Scaffold)
- inkwell "NBE / NBE ⁦•••• 4455⁩ / محسوب من الحد والمتاح · ٣ ديسمبر ٢٠٢٦" -> opens "NBE" (Scaffold)
- inkwell "VFC / Wallet / مش معروف — حط الرصيد" -> opens "VFC" (Scaffold)
- inkwell "WISE / WISE ⁦•••• 9876⁩ / من رسالة البنك · ٣ ديسمبر ٢٠٢٦" -> opens "WISE" (Scaffold)
- button "ضيف حساب أو كارت بعملة تانية" -> opens "تضيف إيه؟" (seen)
- inkwell "تابع دهبك وشهاداتك وكل أصولك في مكان واحد" -> opens "استرجع مشترياتي" (Scaffold)

### 2. تضيف إيه؟ (`x-02`, BottomSheet, depth 1)

Tappable: 5. Tapped: 5.

- inkwell "كريدت كارد / الليميت وميعاد السداد" -> opens "من أنهي بنك؟" (Scaffold)
- inkwell "كارت ديبت / حساب بنك / مرتب ومصاريف" -> opens "من أنهي بنك؟" (seen)
- inkwell "محفظة / فودافون كاش، أورانج كاش، إي آند كاش" -> opens "من أنهي بنك؟" (seen)
- inkwell "حساب بأكتر من عملة / Wise، Revolut، Payoneer" -> opens "من أنهي بنك؟" (seen)
- inkwell "تقسيط / فاليو، سيمبل، كونتكت" -> opens "من أنهي بنك؟" (seen)

### 3. من أنهي بنك؟ (`x-03`, Scaffold, depth 2)

Tappable: 24. Tapped: 17.

- inkwell "AMAN / أمان للتقسيط" -> opens "كارت جديد" (Scaffold)
- inkwell "OC / أورنج كاش" -> opens "كارت جديد" (seen)
- inkwell "INSTA / إنستاباي" -> opens "كارت جديد" (seen)
- inkwell "E& / إي آند كاش" -> opens "كارت جديد" (seen)
- inkwell "ABK / البنك الأهلي الكويتي مصر" -> opens "كارت جديد" (seen)
- inkwell "NBE / البنك الأهلي المصري" -> opens "كارت جديد" (seen)
- inkwell "CIB / البنك التجاري الدولي" -> opens "كارت جديد" (seen)
- inkwell "ABE / البنك الزراعي المصري" -> opens "كارت جديد" (seen)
- inkwell "AB / البنك العربي" -> opens "كارت جديد" (seen)
- inkwell "AAIB / البنك العربي الأفريقي الدولي" -> opens "كارت جديد" (seen)
- inkwell "EALB / البنك العقاري المصري العربي" -> opens "كارت جديد" (seen)
- inkwell "EGB / البنك المصري الخليجي" -> opens "كارت جديد" (seen)
- inkwell "EBank / البنك المصري لتنمية الصادرات" -> opens "كارت جديد" (seen)
- inkwell "AWB / التجاري وفا بنك إيجيبت" -> opens "كارت جديد" (seen)
- inkwell "AIB / المصرف العربي الدولي" -> opens "كارت جديد" (seen)
- inkwell "UB / المصرف المتحد" -> opens "كارت جديد" (seen)
- inkwell "TELDA / بطاقة تيلدا" -> opens "كارت جديد" (seen)

### 4. كارت جديد (`x-04`, Scaffold, depth 3)

Tappable: 10. Tapped: 7.

- gesture "EGP / USD / SAR" -> changed the screen
- inkwell "EGP" -> changed the screen
- inkwell "icon U+f647" -> closed Scaffold
- listtile "الرسايل" -> changed the screen
- switch "Switch" -> changed the screen
- listtile "الإشعارات" -> changed the screen
- switch "Switch" -> changed the screen

### 5. ١ من ٤ (`x-05`, Scaffold, depth 1)

Tappable: 11. Tapped: 12.

- button "تخطي" -> changed the screen
- button "بعدين" -> closed Scaffold
- inkwell "ديبت" -> no change (already selected)
- inkwell "كريدت" -> changed the screen
- inkwell "حساب بنك" -> changed the screen
- inkwell "جنيه" -> no change (already selected)
- inkwell "دولار" -> changed the screen
- inkwell "عملة تانية" -> opens "اختار العملة" (BottomSheet)
- inkwell "تمام، اللي بعده" -> changed the screen
- inkwell "ده مش بتاعي" -> changed the screen
- inkwell "محفظة" -> no change (already selected)
- button "تراجع" -> changed the screen

### 6. اختار العملة (`x-06`, BottomSheet, depth 2)

Tappable: 9. Tapped: 3.

- listtile "EGP" -> closed BottomSheet
- listtile "USD" -> closed BottomSheet
- listtile "SAR" -> closed BottomSheet

### 7. صافي ثروتك جه منين؟ (`x-07`, Scaffold, depth 1)

Tappable: 5. Tapped: 7.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- inkwell "CIB ⁦•••• 1234⁩ / من رسالة البنك · ٣ ديسمبر ٢٠٢٦ / ديبت" -> opens "الحركات" (Scaffold)
- inkwell "NBE ⁦•••• 4455⁩ / محسوب من الحد والمتاح · ٣ ديسمبر ٢٠٢٦ / كريدت" -> opens "الحركات" (Scaffold)
- button "حط الرصيد" -> opens "رصيد Wallet" (BottomSheet)
- button "حط الرصيد" -> opens "رصيد Cash" (BottomSheet)
- inkwell "WISE ⁦•••• 9876⁩ / من رسالة البنك · ٣ ديسمبر ٢٠٢٦ / حساب بنك" -> opens "الحركات" (Scaffold)

### 8. رصيد Wallet (`x-08`, BottomSheet, depth 2)

Tappable: 2. Tapped: 2.

- inkwell "احفظ" -> changed the screen
- gesture "GestureDetector" -> NOTHING HAPPENED

### 9. رصيد Cash (`x-09`, BottomSheet, depth 2)

Tappable: 2. Tapped: 2.

- inkwell "احفظ" -> changed the screen
- gesture "GestureDetector" -> NOTHING HAPPENED

### 10. مقارنة الكروت (`x-10`, Scaffold, depth 1)

Tappable: 3. Tapped: 3.

- inkwell "⁨١٠١٫٩٨ ج.م⁩" -> opens "الحركات" (Scaffold)
- inkwell "⁨٧٣٫٤٩ ج.م⁩" -> opens "الحركات" (Scaffold)
- inkwell "اختار الكروت" -> opens "اختار الكروت" (BottomSheet)

### 11. اختار الكروت (`x-11`, BottomSheet, depth 2)

Tappable: 7. Tapped: 7.

- listtile "Wallet" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Credit card ••4455" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Debit ••1234" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "تمام" -> closed BottomSheet

### 12. CIB (`x-12`, Scaffold, depth 1)

Tappable: 4. Tapped: 6.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Debit ••1234 ⁦•••• 1234⁩؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (Scaffold)
- button "اربطه بحساب" -> opens "الكارت ده بيصرف من أنهي حساب؟" (BottomSheet)

### 13. زغلول يقرا إيه من Debit ••1234 ⁦•••• 1234⁩؟ (`x-13`, BottomSheet, depth 2)

Tappable: 5. Tapped: 5.

- listtile "رسايل البنك" -> changed the screen
- switch "Switch" -> changed the screen
- listtile "إشعارات التطبيقات" -> changed the screen
- switch "Switch" -> changed the screen
- inkwell "تمام" -> closed BottomSheet

### 14. تفاصيل الكارت (`x-14`, Scaffold, depth 2)

Tappable: 7. Tapped: 8.

- gesture "ديبت / كريدت / حساب بنك" -> changed the screen
- inkwell "ديبت" -> changed the screen
- inkwell "icon U+f647" -> closed Scaffold
- button "احفظ" -> NOTHING HAPPENED
- inkwell "ادمجه مع كارت تاني" -> opens "تدمجه مع أنهي كارت؟" (Scaffold)
- listtile "اخفي الحساب ده / مش هيظهر في القوايم، وحركاته مش هتتحسب في الأرقام والميزانية والشارتات. اقفل الزرار ده وهترجع تتحسب." -> NOTHING HAPPENED
- switch "Switch" -> NOTHING HAPPENED
- inkwell "زغلول بيقرا إيه" -> opens "زغلول يقرا إيه من Debit ••1234 ⁦•••• 1234⁩؟" (seen)

### 15. تدمجه مع أنهي كارت؟ (`x-15`, Scaffold, depth 3)

Tappable: 5. Tapped: 5.

- inkwell "Credit card ••4455 / ⁦•••• 4455⁩" -> opens "تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Credit card ••4455 ⁦•••• 4455⁩؟" (Dialog)
- inkwell "Wallet" -> opens "تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Wallet؟" (Dialog)
- inkwell "Cash" -> opens "تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Cash؟" (Dialog)
- inkwell "Dollar account / ⁦•••• 9876⁩" -> opens "تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Dollar account ⁦•••• 9876⁩؟" (Dialog)
- inkwell "icon U+f647" -> closed Scaffold

### 16. تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Credit card ••4455 ⁦•••• 4455⁩؟ (`x-16`, Dialog, depth 4)

Tappable: 2. Tapped: 2.

- button "إلغاء" -> closed Dialog
- button "أيوه، ادمج" -> closed Dialog

### 17. تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Wallet؟ (`x-17`, Dialog, depth 4)

Tappable: 2. Tapped: 2.

- button "إلغاء" -> closed Dialog
- button "أيوه، ادمج" -> closed Dialog

### 18. تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Cash؟ (`x-18`, Dialog, depth 4)

Tappable: 2. Tapped: 2.

- button "إلغاء" -> closed Dialog
- button "أيوه، ادمج" -> closed Dialog

### 19. تنقل ٦ حركات من Debit ••1234 ⁦•••• 1234⁩ لـ Dollar account ⁦•••• 9876⁩؟ (`x-19`, Dialog, depth 4)

Tappable: 2. Tapped: 2.

- button "إلغاء" -> closed Dialog
- button "أيوه، ادمج" -> closed Dialog

### 20. الكارت ده بيصرف من أنهي حساب؟ (`x-20`, BottomSheet, depth 2)

Tappable: 2. Tapped: 1.

- listtile "Wallet" -> closed BottomSheet

### 21. Cash (`x-21`, Scaffold, depth 1)

Tappable: 5. Tapped: 12.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "ادمجه مع كارت تاني" -> opens "تدمجه مع أنهي كارت؟" (seen)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (seen)
- button "حط الرصيد" -> opens "رصيد Cash" (seen)
- inkwell "• / Talabat / Cash · ٩:٥٧ م · بإيدك" -> opens "•" (Scaffold)
- button "تراجع" -> changed the screen
- inkwell "📺 / Cilantro / Cash · ١٢:٥٧ ص · بإيدك" -> opens "📺" (Scaffold)
- inkwell "🎁 / Uber / Cash · ٨:٥٧ م · بإيدك" -> opens "🎁" (Scaffold)
- inkwell "🔁 / Careem / Cash · ١١:٥٧ م · بإيدك" -> opens "🔁" (Scaffold)
- inkwell "💳 / Talabat / Cash · ١٠:٥٧ م · بإيدك" -> opens "💳" (Scaffold)

### 22. • (`x-22`, Scaffold, depth 2)

Tappable: 5. Tapped: 1.

- inkwell "اختار" -> opens "التصنيف" (BottomSheet)

### 23. التصنيف (`x-23`, BottomSheet, depth 3)

Tappable: 9. Tapped: 1.

- inkwell "🛒 / خزين البيت والسوبرماركت" -> opens "أستخدم خزين البيت والسوبرماركت دايماً لـ Talabat؟" (BottomSheet)

### 24. أستخدم خزين البيت والسوبرماركت دايماً لـ Talabat؟ (`x-24`, BottomSheet, depth 4)

Tappable: 2. Tapped: 1.

- inkwell "دايماً" -> closed BottomSheet

### 25. 📺 (`x-25`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "اشتراكات وتطبيقات" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (BottomSheet)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (Dialog)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (BottomSheet)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 26. ملاحظة (`x-26`, BottomSheet, depth 3)

Tappable: 2. Tapped: 2.

- inkwell "احفظ" -> closed BottomSheet
- gesture "GestureDetector" -> NOTHING HAPPENED

### 27. عدّل الحركة (`x-27`, Scaffold, depth 3)

Tappable: 7. Tapped: 7.

- inkwell "مصروف" -> no change (already selected)
- inkwell "دخل" -> changed the screen
- inkwell "التصنيف / اشتراكات وتطبيقات" -> opens "التصنيف" (seen)
- inkwell "الحساب / Cash" -> opens "الحساب" (BottomSheet)
- inkwell "إمتى / ٢٦ نوفمبر ٢٠٢٦" -> opens "اختيار التاريخ" (Dialog)
- inkwell "icon U+e16a" -> closed Scaffold
- inkwell "احفظ" -> closed Scaffold

### 28. الحساب (`x-28`, BottomSheet, depth 4)

Tappable: 4. Tapped: 1.

- inkwell "Credit card ••4455 ⁦•••• 4455⁩ / كريدت · EGP" -> closed BottomSheet

### 29. اختيار التاريخ (`x-29`, Dialog, depth 4)

Tappable: 37. Tapped: 15 (capped).

- iconbutton "التبديل إلى الإدخال" -> changed the screen
- iconbutton "التبديل إلى التقويم" -> changed the screen
- iconbutton "الشهر السابق" -> changed the screen
- iconbutton "الشهر التالي" -> changed the screen
- inkwell "1" -> changed the screen
- inkwell "2" -> changed the screen
- inkwell "3" -> changed the screen
- inkwell "ديسمبر ٢٠٢٦" -> changed the screen
- inkwell "٢٠٠٩" -> changed the screen
- inkwell "4" -> changed the screen
- inkwell "5" -> changed the screen
- inkwell "6" -> changed the screen
- inkwell "7" -> changed the screen
- inkwell "8" -> changed the screen
- inkwell "9" -> changed the screen

### 30. تمسح الحركة دي؟ (`x-30`, Dialog, depth 3)

Tappable: 2. Tapped: 1.

- button "إلغاء" -> closed Dialog

### 31. تقسيم العزومة (`x-31`, BottomSheet, depth 3)

Tappable: 4. Tapped: 4.

- iconbutton "شيل " -> changed the screen
- inkwell "ضيف حد" -> changed the screen
- inkwell "قسّم بالتساوي" -> changed the screen
- inkwell "احفظ" -> changed the screen

### 32. ربط تحويلة لنفسي (`x-32`, BottomSheet, depth 3)

Tappable: 2. Tapped: 2.

- inkwell "⁨٣٢٠٫٩٩ ج.م⁩ · Wallet / قبلها بـ ٣ أيام" -> NOTHING HAPPENED
- gesture "GestureDetector" -> NOTHING HAPPENED

### 33. 🎁 (`x-33`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "عيلة وهدايا وصدقات" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 34. 🔁 (`x-34`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "إنستاباي" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 35. 💳 (`x-35`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "أقساط وجمعيات وكريدت" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 36. NBE (`x-36`, Scaffold, depth 1)

Tappable: 7. Tapped: 14.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (seen)
- inkwell "أكل بره وكافيهات ودليفري / ⁨⁨٧٣٫٤٩⁩⁩ / ٦٢%" -> changed the screen
- inkwell "خزين البيت والسوبرماركت / ⁨⁨٤٥⁩⁩ / ٣٨%" -> changed the screen
- inkwell "🛒 / Carrefour Maadi / NBE ⁦•••• 4455⁩ · ١٢:٥٧ ص · بإيدك" -> opens "🛒" (Scaffold)
- inkwell "🍔 / Uber / NBE ⁦•••• 4455⁩ · ١١:٥٧ م · بإيدك" -> opens "🍔" (Scaffold)
- inkwell "🛍️ / Careem / NBE ⁦•••• 4455⁩ · ٧:٥٧ م · بإيدك" -> opens "🛍️" (Scaffold)
- inkwell "💊 / Fawry / NBE ⁦•••• 4455⁩ · ١١:٥٧ م · بإيدك" -> opens "💊" (Scaffold)
- inkwell "🐷 / Vodafone / NBE ⁦•••• 4455⁩ · ٧:٥٧ م · بإيدك" -> opens "🐷" (Scaffold)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟" (seen)
- inkwell "كل حركات الكارت" -> opens "الحركات" (Scaffold)

### 37. زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟ (`x-37`, BottomSheet, depth 2)

Tappable: 5. Tapped: 5.

- listtile "رسايل البنك" -> changed the screen
- switch "Switch" -> changed the screen
- listtile "إشعارات التطبيقات" -> changed the screen
- switch "Switch" -> changed the screen
- inkwell "تمام" -> closed BottomSheet

### 38. 🛒 (`x-38`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "خزين البيت والسوبرماركت" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / synthetic note" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 39. 🍔 (`x-39`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "أكل بره وكافيهات ودليفري" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 40. 🛍️ (`x-40`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "لبس وشوبينج وإلكترونيات" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 41. 💊 (`x-41`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "صحة وأدوية وجيم" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 42. 🐷 (`x-42`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "تحويش ودهب واستثمار" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / synthetic note" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 43. الصرف شهر بشهر (`x-43`, Scaffold, depth 2)

Tappable: 7. Tapped: 7.

- inkwell "🛒 / Carrefour Maadi / NBE ⁦•••• 4455⁩ · ١٢:٥٧ ص · بإيدك" -> opens "🛒" (seen)
- inkwell "🍔 / Uber / NBE ⁦•••• 4455⁩ · ١١:٥٧ م · بإيدك" -> opens "🍔" (seen)
- inkwell "🛍️ / Careem / NBE ⁦•••• 4455⁩ · ٧:٥٧ م · بإيدك" -> opens "🛍️" (seen)
- inkwell "💊 / Fawry / NBE ⁦•••• 4455⁩ · ١١:٥٧ م · بإيدك" -> opens "💊" (seen)
- inkwell "🐷 / Vodafone / NBE ⁦•••• 4455⁩ · ٧:٥٧ م · بإيدك" -> opens "🐷" (seen)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Credit card ••4455 ⁦•••• 4455⁩؟" (seen)
- inkwell "كل حركات الكارت" -> opens "الحركات" (Scaffold)

### 44. VFC (`x-44`, Scaffold, depth 1)

Tappable: 7. Tapped: 15.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Wallet؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (seen)
- button "حط الرصيد" -> opens "رصيد Wallet" (seen)
- button "حط المبلغ اللي في الحساب دلوقتي" -> opens "رصيد Wallet" (seen)
- inkwell "مواصلات وبنزين وعربية / ⁨⁨١٠١٫٩٨⁩⁩ / ١٠٠%" -> changed the screen
- inkwell "🚗 / Vodafone / Wallet · ١٠:٥٧ م · بإيدك" -> opens "🚗" (Scaffold)
- inkwell "💳 / Breadfast / Wallet · ٦:٥٧ م · بإيدك" -> opens "💳" (seen)
- inkwell "🎬 / Salary / Wallet · ٩:٥٧ م · بإيدك" -> opens "🎬" (Scaffold)
- inkwell "🍔 / Fawry / Wallet · ٨:٥٧ م · بإيدك" -> opens "🍔" (seen)
- inkwell "🛍️ / Vodafone / Wallet · ١١:٥٧ م · بإيدك" -> opens "🛍️" (seen)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Wallet؟" (seen)
- inkwell "كل حركات الكارت" -> opens "الحركات" (Scaffold)

### 45. زغلول يقرا إيه من Wallet؟ (`x-45`, BottomSheet, depth 2)

Tappable: 5. Tapped: 5.

- listtile "رسايل البنك" -> changed the screen
- switch "Switch" -> changed the screen
- listtile "إشعارات التطبيقات" -> changed the screen
- switch "Switch" -> changed the screen
- inkwell "تمام" -> closed BottomSheet

### 46. 🚗 (`x-46`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "مواصلات وبنزين وعربية" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 47. 🎬 (`x-47`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "فسح وسفر وخروجات" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- inkwell "دي فلوس راجعة عن…" -> opens "وزّعها على مصاريف" (BottomSheet)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 48. وزّعها على مصاريف (`x-48`, BottomSheet, depth 3)

Tappable: 15. Tapped: 15 (capped).

- inkwell "Carrefour Maadi / ٣ ديسمبر ٢٠٢٦ · ⁨-٤٥٫٠٠ ج.م⁩" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "Uber / ٢ ديسمبر ٢٠٢٦ · ⁨-٧٣٫٤٩ ج.م⁩" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "Vodafone / ١ ديسمبر ٢٠٢٦ · ⁨-١٠١٫٩٨ ج.م⁩" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "Talabat / ٢٩ نوفمبر ٢٠٢٦ · ⁨-١٢٧٫٥٠ ج.م⁩" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "Careem / ٢٧ نوفمبر ٢٠٢٦ · ⁨-١٨٤٫٤٨ ج.م⁩" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "Breadfast / ٢٦ نوفمبر ٢٠٢٦ · ⁨-٢١٠٫٠٠ ج.م⁩" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "Cilantro / ٢٦ نوفمبر ٢٠٢٦ · ⁨-٢٣٨٫٤٩ ج.م⁩" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "احفظ" -> changed the screen

### 49. WISE (`x-49`, Scaffold, depth 1)

Tappable: 7. Tapped: 13.

- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عرض القائمة" -> changed the screen
- inkwell "زغلول يقرا إيه من الكارت" -> opens "زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟" (BottomSheet)
- iconbutton "تفاصيل الكارت" -> opens "تفاصيل الكارت" (seen)
- button "حط المبلغ اللي في الحساب دلوقتي" -> opens "رصيد Dollar account" (BottomSheet)
- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · ٨:٥٧ م · بإيدك" -> opens "🏠" (Scaffold)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · ١٠:٥٧ م · بإيدك" -> opens "🎓" (Scaffold)
- inkwell "💵 / Spinneys / WISE ⁦•••• 9876⁩ · ١٢:٥٧ ص · بإيدك" -> opens "💵" (Scaffold)
- inkwell "🚗 / Metro Market / WISE ⁦•••• 9876⁩ · ٧:٥٧ م · بإيدك" -> opens "🚗" (seen)
- inkwell "📺 / Spinneys / WISE ⁦•••• 9876⁩ · ٩:٥٧ م · بإيدك" -> opens "📺" (seen)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟" (seen)
- inkwell "كل حركات الكارت" -> opens "الحركات" (Scaffold)

### 50. زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟ (`x-50`, BottomSheet, depth 2)

Tappable: 5. Tapped: 5.

- listtile "رسايل البنك" -> changed the screen
- switch "Switch" -> changed the screen
- listtile "إشعارات التطبيقات" -> changed the screen
- switch "Switch" -> changed the screen
- inkwell "تمام" -> closed BottomSheet

### 51. رصيد Dollar account (`x-51`, BottomSheet, depth 2)

Tappable: 1. Tapped: 1.

- inkwell "احفظ" -> changed the screen

### 52. 🏠 (`x-52`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "إيجار ومصاريف البيت" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 53. 🎓 (`x-53`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "تعليم ومدارس وكورسات" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 54. 💵 (`x-54`, Scaffold, depth 2)

Tappable: 7. Tapped: 10.

- inkwell "كاش" -> opens "التصنيف" (seen)
- inkwell "ملاحظة / ضيف ملاحظة" -> opens "ملاحظة" (seen)
- iconbutton "إخفاء المبالغ" -> changed the screen
- iconbutton "إظهار المبالغ" -> changed the screen
- iconbutton "عدّل" -> opens "عدّل الحركة" (seen)
- inkwell "icon U+e402" -> changed the screen
- inkwell "امسح" -> opens "تمسح الحركة دي؟" (seen)
- inkwell "تقسيم / فلوس راجعة من صحابك" -> opens "تقسيم العزومة" (seen)
- inkwell "دي تحويلة لنفسي" -> opens "ربط تحويلة لنفسي" (seen)
- listtile "إزاي زغلول قرا الرسالة" -> changed the screen

### 55. الشهر ده (`x-55`, Scaffold, depth 2)

Tappable: 7. Tapped: 7.

- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · ٨:٥٧ م · بإيدك" -> opens "🏠" (seen)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · ١٠:٥٧ م · بإيدك" -> opens "🎓" (seen)
- inkwell "💵 / Spinneys / WISE ⁦•••• 9876⁩ · ١٢:٥٧ ص · بإيدك" -> opens "💵" (seen)
- inkwell "🚗 / Metro Market / WISE ⁦•••• 9876⁩ · ٧:٥٧ م · بإيدك" -> opens "🚗" (seen)
- inkwell "📺 / Spinneys / WISE ⁦•••• 9876⁩ · ٩:٥٧ م · بإيدك" -> opens "📺" (seen)
- inkwell "زغلول بيقرا إيه / الرسايل ✓ · الإشعارات ✓" -> opens "زغلول يقرا إيه من Dollar account ⁦•••• 9876⁩؟" (seen)
- inkwell "كل حركات الكارت" -> opens "الحركات" (Scaffold)

### 56. استرجع مشترياتي (`x-56`, Scaffold, depth 1)

Tappable: 2. Tapped: 1.

- inkwell "icon U+e16a" -> closed Scaffold

