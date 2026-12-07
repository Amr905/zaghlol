# Explorer run 2026-12-07 (Android emulator, mode en, synthetic data)

Screens: 37. Taps: 406. Issues: 1 (exceptions 0, overflows 0, dead taps 0, dead ends 0, not reopened 1, left app 0).

## Issues

| Screen | Kind | Where | Detail |
|---|---|---|---|
| 1 of 3 (x-09) | restore | 1 of 3 | the screen could not be reopened after its state changed |

## Allowed (expected, not counted)

| Screen | Kind | Where | Why it is expected |
|---|---|---|---|
| Show which cards? (x-02) | dead-tap | listtile "All cards" | every card is already selected, so tapping "All cards" is a no-op |
| Show which cards? (x-02) | dead-tap | checkbox "Checkbox" | every card is already selected, so tapping "All cards" is a no-op |
| Use online speech recognition? (x-34) | restore | Use online speech recognition? | a choice closes or changes this sheet or screen, so the control that opened it is gone (by design) |

## Screens

### 1. الرئيسية (`x-01`, Scaffold, depth 0)

Tappable: 8. Tapped: 35.

- inkwell "All cards" -> opens "Show which cards?" (BottomSheet)
- inkwell "icon U+e34d" -> opens "Share your win" (Scaffold)
- iconbutton "Settings" -> opens "Settings" (Scaffold)
- inkwell "Safe to spend today / ⁨⁨1,560.76⁩⁩ EGP / until you tell me your payday" -> opens "Budget" (Scaffold)
- iconbutton "Hide amounts" -> changed the screen
- inkwell "Safe to spend today / ⁨⁨****⁩⁩ EGP / until you tell me your payday" -> opens "Budget" (seen)
- iconbutton "Show amounts" -> changed the screen
- inkwell "Spent / ⁨980.94⁩" -> opens "Transactions" (Scaffold)
- inkwell "⁨USD -17.98⁩ left / In ⁨0⁩ · Out ⁨17.98⁩" -> opens "This month in USD" (Scaffold)
- button "Turn it off" -> changed the screen
- inkwell "Nice one! You're spending under plan so far 👏" -> changed the screen
- inkwell "Hey, that tickles! 😄" -> changed the screen
- inkwell "Still here, keeping an eye on your money" -> changed the screen
- inkwell "Every bit you save grows me a new feather 🪶" -> changed the screen
- inkwell "Captain reporting. You're the boss." -> changed the screen
- inkwell "Save today, treat yourself tomorrow" -> changed the screen
- inkwell "I only read bank messages. The rest is none of my business." -> changed the screen
- inkwell "Pigeon or accountant? Both." -> changed the screen
- inkwell "Quick wings, tidy numbers" -> changed the screen
- inkwell "Wondering where it all went? Try Insights" -> changed the screen
- inkwell "I count, the gold shines, you save" -> changed the screen
- iconbutton "Dismiss the question" -> changed the screen
- iconbutton "Dismiss the setup card" -> changed the screen
- switch "Switch" -> changed the screen
- button "Undo" -> changed the screen
- inkwell "Review" -> opens "1 of 4" (Scaffold)
- inkwell "Turn on" -> changed the screen
- inkwell "Review" -> opens "1 of 3" (Scaffold)
- inkwell "🧾 / Talabat / Cash · Dec 4" -> opens "•" (Scaffold)
- inkwell "🏠 / Spinneys / Dollar account ⁦•••• 9876⁩ · Dec 3" -> opens "🏠" (Scaffold)
- inkwell "🛍️ / Careem / NBE ⁦•••• 4455⁩ · Dec 2" -> opens "🛍️" (Scaffold)
- inkwell "💳 / Breadfast / Wallet · Dec 1" -> opens "💳" (Scaffold)
- inkwell "📺 / Cilantro / Cash · Nov 30" -> opens "📺" (Scaffold)
- inkwell "💊 / Fawry / CIB ⁦•••• 1234⁩ · Nov 29" -> opens "💊" (Scaffold)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · Nov 28" -> opens "🎓" (Scaffold)

### 2. Show which cards? (`x-02`, BottomSheet, depth 1)

Tappable: 13. Tapped: 13.

- listtile "All cards" -> NOTHING HAPPENED
- checkbox "Checkbox" -> NOTHING HAPPENED
- listtile "Debit ••1234 ⁦•••• 1234⁩ / Debit" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Credit card ••4455 ⁦•••• 4455⁩ / Credit" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Wallet / Wallet" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Cash / Cash" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- listtile "Dollar account ⁦•••• 9876⁩ / Bank account" -> changed the screen
- checkbox "Checkbox" -> changed the screen
- inkwell "Done" -> closed BottomSheet

### 3. Share your win (`x-03`, Scaffold, depth 1)

Tappable: 6. Tapped: 3.

- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen
- inkwell "icon U+e16a" -> closed Scaffold

### 4. Settings (`x-04`, Scaffold, depth 1)

Tappable: 8. Tapped: 9.

- inkwell "Zaghlol Gold / You're on the free plan" -> opens "Restore purchases" (Scaffold)
- inkwell "Preferences" -> opens "Preferences" (Scaffold)
- inkwell "Gold & account" -> opens "Gold & account" (Scaffold)
- inkwell "Notifications" -> opens "Notifications" (Scaffold)
- inkwell "Capture / All on" -> opens "Capture" (Scaffold)
- inkwell "Categories & rules" -> opens "Categories & rules" (Scaffold)
- inkwell "Backup / No backup yet" -> opens "Backup" (Scaffold)
- inkwell "Export & import" -> opens "Export & import" (Scaffold)
- inkwell "About" -> opens "About Zaghlol" (Scaffold)

### 5. Budget (`x-05`, Scaffold, depth 1)

Tappable: 6. Tapped: 5.

- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen
- inkwell "Set budgets" -> opens "Budgets" (Scaffold)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen

### 6. Transactions (`x-06`, Scaffold, depth 1)

Tappable: 14. Tapped: 18.

- inkwell "All cards" -> opens "Show which cards?" (seen)
- inkwell "This pay month" -> opens "Dates" (BottomSheet)
- inkwell "icon U+e16a" -> changed the screen
- inkwell "Dates" -> opens "Dates" (BottomSheet)
- inkwell "Category" -> opens "Category" (BottomSheet)
- inkwell "EGP" -> changed the screen
- inkwell "USD" -> changed the screen
- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · 6:38 PM · Manual" -> opens "🏠" (Scaffold)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · 8:38 PM · Manual" -> opens "🎓" (Scaffold)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- button "Select" -> changed the screen
- inkwell "Spinneys / WISE ⁦•••• 9876⁩ · 6:38 PM · Manual / ⁨⁨USD -17.98⁩⁩" -> changed the screen
- inkwell "Metro Market / WISE ⁦•••• 9876⁩ · 8:38 PM · Manual / ⁨⁨USD -24.83⁩⁩" -> changed the screen
- iconbutton "Cancel" -> changed the screen
- inkwell "🚗 / Metro Market / WISE ⁦•••• 9876⁩ · 5:38 PM · Manual" -> opens "🚗" (Scaffold)
- inkwell "📺 / Spinneys / WISE ⁦•••• 9876⁩ · 7:38 PM · Manual" -> opens "📺" (Scaffold)
- inkwell "🐷 / Metro Market / WISE ⁦•••• 9876⁩ · 9:38 PM · Manual" -> opens "🐷" (Scaffold)

### 7. This month in USD (`x-07`, Scaffold, depth 1)

Tappable: 4. Tapped: 6.

- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- inkwell "Set a budget" -> opens "Budgets" (Scaffold)
- inkwell "Yes" -> opens "Budgets" (Scaffold)
- button "See all" -> opens "Transactions" (seen)
- inkwell "🏠 / Spinneys / Manual · Dec 3" -> opens "🏠" (Scaffold)

### 8. 1 of 4 (`x-08`, Scaffold, depth 1)

Tappable: 10. Tapped: 11.

- button "Skip" -> changed the screen
- button "Later" -> closed Scaffold
- inkwell "Debit" -> no change (already selected)
- inkwell "Credit" -> changed the screen
- inkwell "Bank account" -> changed the screen
- inkwell "Pound" -> no change (already selected)
- inkwell "Dollar" -> changed the screen
- inkwell "Other currency" -> opens "Choose a currency" (BottomSheet)
- inkwell "Looks right, next" -> opens "Change the currency?" (Dialog)
- inkwell "This isn't mine" -> changed the screen
- button "Undo" -> changed the screen

### 9. 1 of 3 (`x-09`, Scaffold, depth 1)

Tappable: 11. Tapped: 14.

- button "Skip" -> changed the screen
- button "Later" -> closed Scaffold
- inkwell "Debit" -> changed the screen
- inkwell "Credit" -> changed the screen
- inkwell "Bank account" -> changed the screen
- inkwell "Looks right, next" -> changed the screen
- inkwell "Wallet" -> no change (already selected)
- inkwell "Pound" -> no change (already selected)
- inkwell "Dollar" -> changed the screen
- inkwell "Other currency" -> opens "Choose a currency" (BottomSheet)
- inkwell "This isn't mine" -> changed the screen
- button "Undo" -> changed the screen
- inkwell "Looks right, finish" -> changed the screen
- inkwell "Done" -> closed Scaffold

### 10. • (`x-10`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "Choose" -> opens "Category" (BottomSheet)
- inkwell "Note / Add a note" -> opens "Note" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Edit" -> opens "Edit transaction" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "Delete" -> opens "Delete this transaction?" (Dialog)
- inkwell "Split / money back from friends" -> opens "Split the bill" (BottomSheet)
- inkwell "This is my own transfer" -> opens "Link my own transfer" (BottomSheet)
- listtile "How Zaghlol read this" -> changed the screen

### 11. 🏠 (`x-11`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "Housing, Rent & Home" -> opens "Category" (BottomSheet)
- inkwell "Note / Add a note" -> opens "Note" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Edit" -> opens "Edit transaction" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "Mark as a fee" -> opens "Choose the fee type" (BottomSheet)
- inkwell "Split / money back from friends" -> opens "Split the bill" (BottomSheet)
- inkwell "This is my own transfer" -> opens "Link my own transfer" (BottomSheet)
- listtile "How Zaghlol read this" -> changed the screen

### 12. 🛍️ (`x-12`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "Shopping, Fashion & Tech" -> opens "Category" (BottomSheet)
- inkwell "Note / Add a note" -> opens "Note" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Edit" -> opens "Edit transaction" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "Mark as a fee" -> opens "Choose the fee type" (BottomSheet)
- inkwell "Split / money back from friends" -> opens "Split the bill" (BottomSheet)
- inkwell "This is my own transfer" -> opens "Link my own transfer" (BottomSheet)
- listtile "How Zaghlol read this" -> changed the screen

### 13. 💳 (`x-13`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "BNPL, Installments & Debt" -> opens "Category" (BottomSheet)
- inkwell "Note / synthetic note" -> opens "Note" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Edit" -> opens "Edit transaction" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "Mark as a fee" -> opens "Choose the fee type" (BottomSheet)
- inkwell "Split / money back from friends" -> opens "Split the bill" (BottomSheet)
- inkwell "This is my own transfer" -> opens "Link my own transfer" (BottomSheet)
- listtile "How Zaghlol read this" -> changed the screen

### 14. 📺 (`x-14`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "Subscriptions & Digital" -> opens "Category" (BottomSheet)
- inkwell "Note / Add a note" -> opens "Note" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Edit" -> opens "Edit transaction" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "Delete" -> opens "Delete this transaction?" (Dialog)
- inkwell "Split / money back from friends" -> opens "Split the bill" (BottomSheet)
- inkwell "This is my own transfer" -> opens "Link my own transfer" (BottomSheet)
- listtile "How Zaghlol read this" -> changed the screen

### 15. 💊 (`x-15`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "Healthcare, Meds & Gym" -> opens "Category" (BottomSheet)
- inkwell "Note / Add a note" -> opens "Note" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Edit" -> opens "Edit transaction" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "Mark as a fee" -> opens "Choose the fee type" (BottomSheet)
- inkwell "Split / money back from friends" -> opens "Split the bill" (BottomSheet)
- inkwell "This is my own transfer" -> opens "Link my own transfer" (BottomSheet)
- listtile "How Zaghlol read this" -> changed the screen

### 16. 🎓 (`x-16`, Scaffold, depth 1)

Tappable: 7. Tapped: 10.

- inkwell "Education, Kids & Courses" -> opens "Category" (BottomSheet)
- inkwell "Note / Add a note" -> opens "Note" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Edit" -> opens "Edit transaction" (Scaffold)
- inkwell "icon U+e402" -> changed the screen
- inkwell "Mark as a fee" -> opens "Choose the fee type" (BottomSheet)
- inkwell "Split / money back from friends" -> opens "Split the bill" (BottomSheet)
- inkwell "This is my own transfer" -> opens "Link my own transfer" (BottomSheet)
- listtile "How Zaghlol read this" -> changed the screen

### 17. الحسبة (`x-17`, Scaffold, depth 0)

Tappable: 10. Tapped: 11.

- inkwell "All cards" -> opens "Show which cards?" (seen)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- inkwell "Charts" -> no change (already selected)
- inkwell "Budget" -> changed the screen
- inkwell "Bills" -> changed the screen
- inkwell "Days ahead" -> opens "Days ahead" (Scaffold)
- inkwell "Add" -> opens "Add a bill or installment" (Scaffold)
- inkwell "12 / December / Home internet" -> opens "Edit bill" (Scaffold)
- inkwell "Mark paid" -> changed the screen
- inkwell "25 / December / Credit card ••4455" -> opens "Edit bill" (seen)

### 18. Days ahead (`x-18`, Scaffold, depth 1)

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
- iconbutton "More" -> changed the screen
- inkwell "Warn me below" -> opens "Warn me below" (Dialog)
- button "What is counted?" -> opens "What is counted?" (BottomSheet)

### 19. Add a bill or installment (`x-19`, Scaffold, depth 1)

Tappable: 10. Tapped: 14.

- inkwell "Subscription" -> no change (already selected)
- inkwell "Installment" -> changed the screen
- inkwell "Credit card" -> changed the screen
- inkwell "Gameya" -> changed the screen
- inkwell "EGP / USD / EUR" -> changed the screen
- inkwell "EGP" -> changed the screen
- inkwell "Monthly" -> no change (already selected)
- inkwell "Every 3 months" -> changed the screen
- inkwell "Every 6 months" -> changed the screen
- inkwell "Weekly" -> changed the screen
- inkwell "icon U+e16a" -> closed Scaffold
- inkwell "Yearly" -> changed the screen
- inkwell "Next payment" -> opens "Select date" (Dialog)
- inkwell "Save" -> changed the screen

### 20. Edit bill (`x-20`, Scaffold, depth 1)

Tappable: 10. Tapped: 15.

- inkwell "Subscription" -> changed the screen
- inkwell "Installment" -> changed the screen
- inkwell "Credit card" -> changed the screen
- inkwell "Gameya" -> changed the screen
- inkwell "EGP / USD / EUR" -> changed the screen
- inkwell "EGP" -> changed the screen
- inkwell "Monthly" -> no change (already selected)
- inkwell "Every 3 months" -> changed the screen
- inkwell "Every 6 months" -> changed the screen
- inkwell "Weekly" -> changed the screen
- inkwell "icon U+e16a" -> closed Scaffold
- inkwell "Yearly" -> changed the screen
- inkwell "Dec 12, 2026" -> opens "Select date" (Dialog)
- inkwell "Save" -> closed Scaffold
- inkwell "Delete" -> opens "Delete Home internet?" (Dialog)

### 21. فلوسي (`x-21`, Scaffold, depth 0)

Tappable: 6. Tapped: 14.

- inkwell "Add" -> opens "What are you adding?" (BottomSheet)
- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- inkwell "Net worth / ⁨⁨53,540.50⁩⁩ EGP / ⁨⁨USD 1,250⁩⁩" -> opens "Where your net worth comes from" (Scaffold)
- inkwell "Saving for something? Start a goal" -> opens "New goal" (BottomSheet)
- button "Compare" -> opens "Compare cards" (Scaffold)
- inkwell "Group by type" -> changed the screen
- inkwell "CIB / CIB ⁦•••• 1234⁩ / Bank message · Dec 7, 2026" -> opens "CIB" (Scaffold)
- inkwell "NBE / NBE ⁦•••• 4455⁩ / Available balance from the bank message · Dec 7, 2026" -> opens "NBE" (Scaffold)
- inkwell "VFC / Wallet / Unknown — set the balance" -> opens "VFC" (Scaffold)
- inkwell "Cash / Manual & voice / Unknown — set the balance" -> opens "Cash" (Scaffold)
- inkwell "WISE / WISE ⁦•••• 9876⁩ / Bank message · Dec 7, 2026" -> opens "WISE" (Scaffold)
- button "Add an account or card in another currency" -> opens "What are you adding?" (seen)
- inkwell "Track your gold, certificates and more in one place" -> opens "Restore purchases" (Scaffold)

### 22. What are you adding? (`x-22`, BottomSheet, depth 1)

Tappable: 5. Tapped: 5.

- inkwell "Credit card / Limit and due date" -> opens "Which bank?" (Scaffold)
- inkwell "Debit card / bank account / Salary and spending" -> opens "Which bank?" (Scaffold)
- inkwell "Wallet / Vodafone Cash, Orange Cash, e& cash" -> opens "Which bank?" (Scaffold)
- inkwell "Multi-currency account / Wise, Revolut, Payoneer" -> opens "Which bank?" (Scaffold)
- inkwell "Buy now, pay later / valU, Sympl, Contact" -> opens "Which bank?" (Scaffold)

### 23. Where your net worth comes from (`x-23`, Scaffold, depth 1)

Tappable: 5. Tapped: 7.

- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- inkwell "CIB ⁦•••• 1234⁩ / Bank message · Dec 7, 2026 / Debit" -> opens "Transactions" (seen)
- inkwell "NBE ⁦•••• 4455⁩ / Available balance from the bank message · Dec 7, 2026 / Bank account" -> opens "Transactions" (seen)
- button "Set balance" -> opens "Balance of Wallet" (BottomSheet)
- button "Set balance" -> opens "Balance of Cash" (BottomSheet)
- inkwell "WISE ⁦•••• 9876⁩ / Bank message · Dec 7, 2026 / Bank account" -> opens "Transactions" (seen)

### 24. New goal (`x-24`, BottomSheet, depth 1)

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
- inkwell "Amount" -> no change (already selected)
- inkwell "Gold grams · Gold" -> opens "Restore purchases" (Scaffold)
- gesture "EGP / USD / EUR" -> changed the screen
- inkwell "EGP" -> changed the screen
- inkwell "Pick a month" -> opens "Select date" (Dialog)
- listtile "Take it out of my daily limit" -> changed the screen

### 25. Compare cards (`x-25`, Scaffold, depth 1)

Tappable: 6. Tapped: 2.

- inkwell "EGP" -> no change (already selected)
- inkwell "USD" -> changed the screen

### 26. CIB (`x-26`, Scaffold, depth 1)

Tappable: 7. Tapped: 14.

- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Show menu" -> changed the screen
- inkwell "Capture controls" -> opens "What should Zaghlol read from Debit ••1234 ⁦•••• 1234⁩?" (BottomSheet)
- iconbutton "Card details" -> opens "Card details" (Scaffold)
- button "Link to an account" -> opens "Which account does this card spend from?" (BottomSheet)
- inkwell "Groceries & Supermarkets / ⁨⁨45⁩⁩ / 100%" -> changed the screen
- inkwell "🛒 / Carrefour Maadi / CIB ⁦•••• 1234⁩ · 10:38 PM · Manual" -> opens "🛒" (Scaffold)
- inkwell "💊 / Fawry / CIB ⁦•••• 1234⁩ · 9:38 PM · Manual" -> opens "💊" (seen)
- inkwell "🐷 / Vodafone / CIB ⁦•••• 1234⁩ · 5:38 PM · Manual" -> opens "🐷" (Scaffold)
- inkwell "🏦 / Breadfast / CIB ⁦•••• 1234⁩ · 8:38 PM · Manual" -> opens "🏦" (Scaffold)
- inkwell "⚡ / Carrefour Maadi / CIB ⁦•••• 1234⁩ · 4:38 PM · Manual" -> opens "⚡" (Scaffold)
- inkwell "What Zaghlol reads / SMS ✓ · Notifications ✓" -> opens "What should Zaghlol read from Debit ••1234 ⁦•••• 1234⁩?" (BottomSheet)
- inkwell "All card transactions" -> opens "Transactions" (seen)

### 27. NBE (`x-27`, Scaffold, depth 1)

Tappable: 7. Tapped: 15.

- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Show menu" -> changed the screen
- inkwell "Capture controls" -> opens "What should Zaghlol read from Credit card ••4455 ⁦•••• 4455⁩?" (BottomSheet)
- iconbutton "Card details" -> opens "Card details" (Scaffold)
- button "Set current amount" -> opens "Balance of Credit card ••4455" (BottomSheet)
- inkwell "Shopping, Fashion & Tech / ⁨⁨184.48⁩⁩ / 72%" -> changed the screen
- inkwell "Dining, Cafes & Delivery / ⁨⁨73.49⁩⁩ / 28%" -> changed the screen
- inkwell "🍔 / Uber / NBE ⁦•••• 4455⁩ · 9:38 PM · Manual" -> opens "🍔" (Scaffold)
- inkwell "🛍️ / Careem / NBE ⁦•••• 4455⁩ · 5:38 PM · Manual" -> opens "🛍️" (seen)
- inkwell "💼 / Talabat / NBE ⁦•••• 4455⁩ · 4:38 PM · Manual" -> opens "💼" (Scaffold)
- inkwell "🛒 / Cilantro / NBE ⁦•••• 4455⁩ · 7:38 PM · Manual" -> opens "🛒" (Scaffold)
- inkwell "🏠 / Salary / NBE ⁦•••• 4455⁩ · 10:38 PM · Manual" -> opens "🏠" (seen)
- inkwell "What Zaghlol reads / SMS ✓ · Notifications ✓" -> opens "What should Zaghlol read from Credit card ••4455 ⁦•••• 4455⁩?" (BottomSheet)
- inkwell "All card transactions" -> opens "Transactions" (seen)

### 28. VFC (`x-28`, Scaffold, depth 1)

Tappable: 7. Tapped: 16.

- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Show menu" -> changed the screen
- inkwell "Capture controls" -> opens "What should Zaghlol read from Wallet?" (BottomSheet)
- iconbutton "Card details" -> opens "Card details" (Scaffold)
- button "Set balance" -> opens "Balance of Wallet" (BottomSheet)
- button "Set current amount" -> opens "Balance of Wallet" (BottomSheet)
- inkwell "BNPL, Installments & Debt / ⁨⁨210⁩⁩ / 67%" -> changed the screen
- inkwell "Transport, Fuel & Rides / ⁨⁨101.98⁩⁩ / 33%" -> changed the screen
- inkwell "🚗 / Vodafone / VF CASH · 8:38 PM · Manual" -> opens "🚗" (Scaffold)
- inkwell "💳 / Breadfast / VF CASH · 4:38 PM · Manual" -> opens "💳" (seen)
- inkwell "🎬 / Salary / VF CASH · 7:38 PM · Manual" -> opens "🎬" (Scaffold)
- inkwell "🍔 / Fawry / VF CASH · 6:38 PM · Manual" -> opens "🍔" (Scaffold)
- inkwell "🛍️ / Vodafone / VF CASH · 9:38 PM · Manual" -> opens "🛍️" (seen)
- inkwell "What Zaghlol reads / SMS ✓ · Notifications ✓" -> opens "What should Zaghlol read from Wallet?" (BottomSheet)
- inkwell "All card transactions" -> opens "Transactions" (seen)

### 29. Cash (`x-29`, Scaffold, depth 1)

Tappable: 5. Tapped: 13.

- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Show menu" -> changed the screen
- inkwell "Merge with another card" -> opens "Merge into which card?" (Scaffold)
- iconbutton "Card details" -> opens "Card details" (Scaffold)
- button "Set balance" -> opens "Balance of Cash" (BottomSheet)
- inkwell "Subscriptions & Digital / ⁨⁨238.49⁩⁩ / 65%" -> changed the screen
- inkwell "Other / ⁨⁨127.50⁩⁩ / 35%" -> changed the screen
- inkwell "• / Talabat / Cash · 7:38 PM · Manual" -> opens "•" (seen)
- inkwell "📺 / Cilantro / Cash · 10:38 PM · Manual" -> opens "📺" (seen)
- inkwell "🎁 / Uber / Cash · 6:38 PM · Manual" -> opens "🎁" (Scaffold)
- inkwell "🔁 / Careem / Cash · 9:38 PM · Manual" -> opens "🔁" (Scaffold)
- inkwell "💳 / Talabat / Cash · 8:38 PM · Manual" -> opens "💳" (seen)

### 30. WISE (`x-30`, Scaffold, depth 1)

Tappable: 7. Tapped: 14.

- iconbutton "Hide amounts" -> changed the screen
- iconbutton "Show amounts" -> changed the screen
- iconbutton "Show menu" -> changed the screen
- inkwell "Capture controls" -> opens "What should Zaghlol read from Dollar account ⁦•••• 9876⁩?" (BottomSheet)
- iconbutton "Card details" -> opens "Card details" (Scaffold)
- button "Set current amount" -> opens "Balance of Dollar account" (BottomSheet)
- inkwell "Housing, Rent & Home / ⁨⁨17.98⁩⁩ / 100%" -> changed the screen
- inkwell "🏠 / Spinneys / WISE ⁦•••• 9876⁩ · 6:38 PM · Manual" -> opens "🏠" (seen)
- inkwell "🎓 / Metro Market / WISE ⁦•••• 9876⁩ · 8:38 PM · Manual" -> opens "🎓" (seen)
- inkwell "💵 / Spinneys / WISE ⁦•••• 9876⁩ · 10:38 PM · Manual" -> opens "💵" (Scaffold)
- inkwell "🚗 / Metro Market / WISE ⁦•••• 9876⁩ · 5:38 PM · Manual" -> opens "🚗" (Scaffold)
- inkwell "📺 / Spinneys / WISE ⁦•••• 9876⁩ · 7:38 PM · Manual" -> opens "📺" (seen)
- inkwell "What Zaghlol reads / SMS ✓ · Notifications ✓" -> opens "What should Zaghlol read from Dollar account ⁦•••• 9876⁩?" (BottomSheet)
- inkwell "All card transactions" -> opens "Transactions" (seen)

### 31. Restore purchases (`x-31`, Scaffold, depth 1)

Tappable: 2. Tapped: 2.

- inkwell "icon U+e16a" -> closed Scaffold
- button "Restore purchases" -> changed the screen

### 32. زغلول (`x-32`, Scaffold, depth 0)

Tappable: 4. Tapped: 9.

- inkwell "icon U+e402" -> changed the screen
- inkwell "Clear chat" -> changed the screen
- chip "Overall this month" -> changed the screen
- chip "This month vs last" -> changed the screen
- chip "Where do I spend most?" -> changed the screen
- chip "What was my biggest expense?" -> changed the screen
- chip "Roast me" -> changed the screen
- chip "How much did I save?" -> changed the screen
- inkwell "icon U+e392" -> changed the screen

### 33. سجّل بسرعة (`x-33`, BottomSheet, depth 0)

Tappable: 5. Tapped: 5.

- inkwell "Say / With your voice, in two seconds" -> opens "Use online speech recognition?" (BottomSheet)
- inkwell "Type / An expense or income" -> opens "Add expense" (Scaffold)
- inkwell "Scan / A screenshot or receipt" -> opens "Scan a screenshot" (Scaffold)
- inkwell "Gold / Asset / Gold, certificate, currency" -> opens "Restore purchases" (seen)
- inkwell "I exchanged currency / From one currency to another" -> opens "Currency exchange" (Scaffold)

### 34. Use online speech recognition? (`x-34`, BottomSheet, depth 1)

Tappable: 2. Tapped: 1.

- inkwell "Allow" -> closed BottomSheet

### 35. Add expense (`x-35`, Scaffold, depth 1)

Tappable: 9. Tapped: 9.

- inkwell "Expense" -> no change (already selected)
- inkwell "Income" -> changed the screen
- inkwell "Transfer" -> changed the screen
- inkwell "EGP" -> opens "Currency" (BottomSheet)
- inkwell "From / Debit ••1234 ⁦•••• 1234⁩" -> opens "From" (BottomSheet)
- inkwell "To / Choose" -> opens "To" (BottomSheet)
- inkwell "When / Today" -> opens "Select date" (Dialog)
- inkwell "icon U+e16a" -> opens "Discard changes?" (Dialog)
- inkwell "Save" -> changed the screen

### 36. Scan a screenshot (`x-36`, Scaffold, depth 1)

Tappable: 1. Tapped: 1.

- inkwell "icon U+e16a" -> closed Scaffold

### 37. Currency exchange (`x-37`, Scaffold, depth 1)

Tappable: 8. Tapped: 10.

- gesture "Debit ••1234 •1234 / Credit card ••4455 •4455 / Wallet" -> changed the screen
- inkwell "Debit ••1234 •1234" -> changed the screen
- gesture "EGP / USD / EUR" -> changed the screen
- inkwell "EGP" -> changed the screen
- gesture "Debit ••1234 •1234 / Credit card ••4455 •4455 / Wallet" -> changed the screen
- inkwell "Credit card ••4455 •4455" -> changed the screen
- gesture "EGP / USD / EUR" -> changed the screen
- inkwell "USD" -> changed the screen
- listtile "Date / Mon, Dec 7" -> opens "Select date" (Dialog)
- inkwell "Save exchange" -> changed the screen

