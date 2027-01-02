import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Brand name, shown as the app title.
  ///
  /// In ar, this message translates to:
  /// **'زغلول'**
  String get appName;

  /// No description provided for @commonNavHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get commonNavHome;

  /// No description provided for @commonNavInsights.
  ///
  /// In ar, this message translates to:
  /// **'الحسبة'**
  String get commonNavInsights;

  /// No description provided for @commonNavMoney.
  ///
  /// In ar, this message translates to:
  /// **'فلوسي'**
  String get commonNavMoney;

  /// No description provided for @commonNavZaghlol.
  ///
  /// In ar, this message translates to:
  /// **'زغلول'**
  String get commonNavZaghlol;

  /// No description provided for @commonNavAddA11y.
  ///
  /// In ar, this message translates to:
  /// **'سجّل بسرعة'**
  String get commonNavAddA11y;

  /// No description provided for @commonNavAddLabel.
  ///
  /// In ar, this message translates to:
  /// **'سجّل'**
  String get commonNavAddLabel;

  /// Badge count on a bottom-bar tab (1 to 9).
  ///
  /// In ar, this message translates to:
  /// **'{count}'**
  String commonNavBadgeCount(int count);

  /// Badge text when the count is above 9.
  ///
  /// In ar, this message translates to:
  /// **'٩+'**
  String get commonNavBadgeMax;

  /// Title of the app lock screen (S-05).
  ///
  /// In ar, this message translates to:
  /// **'زغلول مقفول'**
  String get appLockTitle;

  /// Button that opens the phone's biometric or passcode prompt.
  ///
  /// In ar, this message translates to:
  /// **'افتح'**
  String get appLockUnlock;

  /// Reason shown inside the OS biometric prompt.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد إنك إنت عشان تفتح زغلول'**
  String get appLockReason;

  /// Shown after a failed unlock.
  ///
  /// In ar, this message translates to:
  /// **'مظبطتش. جرّب تاني.'**
  String get appLockFailed;

  /// Shown when the phone has no screen lock.
  ///
  /// In ar, this message translates to:
  /// **'فعّل قفل الشاشة (PIN أو نمط أو باسورد) في تليفونك وبعدين جرّب تاني.'**
  String get appLockUnavailable;

  /// Shown when the OS blocks the prompt after too many wrong tries.
  ///
  /// In ar, this message translates to:
  /// **'حاولت كتير. استنى شوية وجرّب تاني.'**
  String get appLockLockedOut;

  /// Title of the rooted or jailbroken warning (FR-SEC-07).
  ///
  /// In ar, this message translates to:
  /// **'حماية تليفونك أضعف'**
  String get appLockRootedTitle;

  /// Body of the rooted or jailbroken warning. It warns and never blocks.
  ///
  /// In ar, this message translates to:
  /// **'التليفون ده شكله معمول له روت أو جيلبريك، فحماية بياناتك عليه أضعف. التطبيق شغال عادي، بس خد بالك.'**
  String get appLockRootedBody;

  /// Button that closes the rooted warning.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get appLockRootedOk;

  /// T · sheet
  ///
  /// In ar, this message translates to:
  /// **'تحب تسجل إيه؟'**
  String get homeQuickAddTitle;

  /// L · opens S-31
  ///
  /// In ar, this message translates to:
  /// **'قولها'**
  String get homeQuickAddSay;

  /// L · opens S-13
  ///
  /// In ar, this message translates to:
  /// **'اكتبها'**
  String get homeQuickAddType;

  /// L · opens S-32
  ///
  /// In ar, this message translates to:
  /// **'صوّرها'**
  String get homeQuickAddScan;

  /// L · with common_gold_badge; Free opens S-68
  ///
  /// In ar, this message translates to:
  /// **'أصل'**
  String get homeQuickAddAsset;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'قول لزغلول'**
  String get homeQuickAddSayA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'اكتب حركة'**
  String get homeQuickAddTypeA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'اقرا سكرين شوت'**
  String get homeQuickAddScanA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'ضيف أصل'**
  String get homeQuickAddAssetA11y;

  /// S · quick add card subtitle
  ///
  /// In ar, this message translates to:
  /// **'بصوتك في ثانيتين'**
  String get homeQuickAddSayHint;

  /// S · quick add card subtitle
  ///
  /// In ar, this message translates to:
  /// **'مصروف أو دخل'**
  String get homeQuickAddTypeHint;

  /// S · quick add card subtitle
  ///
  /// In ar, this message translates to:
  /// **'سكرين شوت أو إيصال'**
  String get homeQuickAddScanHint;

  /// S · quick add card subtitle
  ///
  /// In ar, this message translates to:
  /// **'دهب، شهادة، عملة'**
  String get homeQuickAddAssetHint;

  /// No description provided for @ingestionReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستني رأيك 👀'**
  String get ingestionReviewTitle;

  /// No description provided for @notificationsChannelName.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات'**
  String get notificationsChannelName;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get commonActionSave;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get commonActionCancel;

  /// B · closes a sheet
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get commonActionDone;

  /// B · glossary «تمام»
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get commonActionConfirm;

  /// B · glossary «سيبها»
  ///
  /// In ar, this message translates to:
  /// **'سيبها'**
  String get commonActionDismiss;

  /// B · snackbar action, 5 s (C-19)
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get commonActionUndo;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني'**
  String get commonActionTryAgain;

  /// B · stepper header
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get commonActionSkip;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get commonActionContinue;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'مش دلوقتي'**
  String get commonActionNotNow;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'بعدين'**
  String get commonActionLater;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'عدّل'**
  String get commonActionEdit;

  /// B · destructive variant
  ///
  /// In ar, this message translates to:
  /// **'امسح'**
  String get commonActionDelete;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اقفل'**
  String get commonActionClose;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get commonActionBackA11y;

  /// A · ⋮ menu
  ///
  /// In ar, this message translates to:
  /// **'اختيارات تانية'**
  String get commonActionMoreA11y;

  /// B · glossary
  ///
  /// In ar, this message translates to:
  /// **'شوف الكل'**
  String get commonActionSeeAll;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'شيل الفلتر'**
  String get commonActionClearFilter;

  /// B · opens OS settings
  ///
  /// In ar, this message translates to:
  /// **'افتح الإعدادات'**
  String get commonActionOpenSettings;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'صلّحها'**
  String get commonActionFix;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'أيوه'**
  String get commonActionYes;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'لأ'**
  String get commonActionNo;

  /// B · S-11 nav bar
  ///
  /// In ar, this message translates to:
  /// **'اختار'**
  String get commonActionSelect;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اختار الكل'**
  String get commonActionSelectAll;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ابعت'**
  String get commonActionSend;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اربط'**
  String get commonActionLink;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'فك الربط'**
  String get commonActionUnlink;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'أكتر'**
  String get commonActionMore;

  /// C · passphrase reveal
  ///
  /// In ar, this message translates to:
  /// **'اعرض'**
  String get commonActionShow;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اخفي'**
  String get commonActionHide;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اعرف أكتر'**
  String get commonActionLearnMore;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'دوّر'**
  String get commonActionSearchA11y;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تسيب اللي كتبته؟'**
  String get commonDiscardTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اللي ما اتحفظش هيروح.'**
  String get commonDiscardBody;

  /// B · destructive
  ///
  /// In ar, this message translates to:
  /// **'متحفظش'**
  String get commonDiscardConfirm;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'كمّل تعديل'**
  String get commonDiscardKeep;

  /// A · Home gear
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get commonNavSettingsA11y;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كل الكروت'**
  String get commonCardFilterAll;

  /// C · count:int, n · shown when 2+ cards are selected
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{كارت واحد} =2{كارتين} few{{n} كروت} many{{n} كارت} other{{n} كارت}}'**
  String commonCardFilterCount(int count, String n);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تشوف أنهي كروت؟'**
  String get commonCardFilterSheetTitle;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'شيل فلتر الكروت'**
  String get commonCardFilterClearA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الفلتر شغال: {cards}'**
  String commonCardFilterActiveA11y(String cards);

  /// C · currency = ISO code or «ج.م»
  ///
  /// In ar, this message translates to:
  /// **'≈ {currency}'**
  String commonCurrencyApproxChip(String currency);

  /// L · FR-CUR-04
  ///
  /// In ar, this message translates to:
  /// **'تقريبي بسعر {date}'**
  String commonCurrencyApproxCaption(String date);

  /// A · read before a ≈ amount
  ///
  /// In ar, this message translates to:
  /// **'تقريباً'**
  String get commonCurrencyApproxA11y;

  /// C · C-21, older than 24 h
  ///
  /// In ar, this message translates to:
  /// **'سعر قديم'**
  String get commonBadgeStale;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'السعر ده عدى عليه أكتر من يوم'**
  String get commonBadgeStaleA11y;

  /// A · C-04 masked •••
  ///
  /// In ar, this message translates to:
  /// **'المبلغ مخفي'**
  String get commonMoneyMaskedA11y;

  /// A · C-11 pager
  ///
  /// In ar, this message translates to:
  /// **'صفحة {index} من {total}: {currency}'**
  String commonMoneyCurrencyPagerA11y(
    String currency,
    String index,
    String total,
  );

  /// C
  ///
  /// In ar, this message translates to:
  /// **'رسالة SMS'**
  String get commonSourceSms;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'إشعار'**
  String get commonSourceNotification;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'Apple Pay'**
  String get commonSourceApplePay;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اختصار'**
  String get commonSourceShortcut;

  /// C · OCR
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get commonSourceScan;

  /// C · PDF / online-bank file
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب'**
  String get commonSourceStatement;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'ملف CSV'**
  String get commonSourceCsv;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'صوت'**
  String get commonSourceVoice;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'بإيدك'**
  String get commonSourceManual;

  /// C · share/paste, FR-ING-A-04. Maps to DB source = 'share' (database-schema.md; Q-02 closed)
  ///
  /// In ar, this message translates to:
  /// **'رسالة اتبعتت'**
  String get commonSourceShared;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get commonTxnTypeExpense;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get commonTxnTypeIncome;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تحويل'**
  String get commonTxnTypeTransfer;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تحويلة لنفسك'**
  String get commonTxnTypeInternal;

  /// C · from a merchant (BR-XFR-08)
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get commonTxnTypeRefund;

  /// C · from people (BR-XFR-08)
  ///
  /// In ar, this message translates to:
  /// **'فلوس راجعة'**
  String get commonTxnTypeReimbursement;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اترفضت'**
  String get commonTxnTypeDeclined;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'ديبت'**
  String get commonAccountTypeDebit;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كريدت'**
  String get commonAccountTypeCredit;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'حساب بنك'**
  String get commonAccountTypeAccount;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'محفظة'**
  String get commonAccountTypeWallet;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تقسيط'**
  String get commonAccountTypeBnpl;

  /// C · default account FR-ACC-03
  ///
  /// In ar, this message translates to:
  /// **'كاش'**
  String get commonAccountTypeCash;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'أكتر من عملة'**
  String get commonAccountTypeMultiCurrency;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'رسايل البنك'**
  String get commonChannelSms;

  /// C · compact status row
  ///
  /// In ar, this message translates to:
  /// **'الرسايل'**
  String get commonChannelSmsShort;

  /// L · Android only
  ///
  /// In ar, this message translates to:
  /// **'إشعارات التطبيقات'**
  String get commonChannelNotifications;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get commonChannelNotificationsShort;

  /// L · iOS only
  ///
  /// In ar, this message translates to:
  /// **'Apple Pay'**
  String get commonChannelApplePay;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'شغال'**
  String get commonChannelOnA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'مقفول'**
  String get commonChannelOffA11y;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get commonDateToday;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'امبارح'**
  String get commonDateYesterday;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'دلوقتي'**
  String get commonDateJustNow;

  /// C · count:int, n · whole minutes, 0–59. =0 (under one minute) reads the same as common_date_justNow, so callers pass 0 rather than switching keys. 60 or more → common_date_hoursAgo
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{دلوقتي} =1{من دقيقة} =2{من دقيقتين} few{من {n} دقايق} many{من {n} دقيقة} other{من {n} دقيقة}}'**
  String commonDateMinutesAgo(int count, String n);

  /// C · count:int, n · whole hours, 1–23; 24 or more → {date}. 0 can't occur (that's minutes), so no =0 (listed in §0.4)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{من ساعة} =2{من ساعتين} few{من {n} ساعات} many{من {n} ساعة} other{من {n} ساعة}}'**
  String commonDateHoursAgo(int count, String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{date}، {time}'**
  String commonDateDateTime(String date, String time);

  /// L · en dash; RTL reads start first (from the right)
  ///
  /// In ar, this message translates to:
  /// **'{start} – {end}'**
  String commonDateRange(String end, String start);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'شهر المرتب ده'**
  String get commonPeriodThisCycle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'شهر المرتب اللي فات'**
  String get commonPeriodLastCycle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get commonPeriodThisMonth;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'شهر معين'**
  String get commonPeriodPickMonth;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'من تاريخ لتاريخ'**
  String get commonPeriodCustom;

  /// C · count:int, n · scan depth A-11
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آخر شهر} =2{آخر شهرين} few{آخر {n} شهور} many{آخر {n} شهر} other{آخر {n} شهر}}'**
  String commonPeriodLastMonths(int count, String n);

  /// L · count:int, n · inserted mid-sentence as {period}
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{في آخر شهر} =2{في آخر شهرين} few{في آخر {n} شهور} many{في آخر {n} شهر} other{في آخر {n} شهر}}'**
  String commonPeriodInLastMonths(int count, String n);

  /// C · n = formatted number without its sign
  ///
  /// In ar, this message translates to:
  /// **'{n}'**
  String commonProgressPercent(String n);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'{n} ميجا'**
  String commonFileSizeMb(String n);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'{n} كيلو'**
  String commonFileSizeKb(String n);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'أندرويد'**
  String get commonPlatformAndroid;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'آيفون'**
  String get commonPlatformIos;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ أكبر من صفر'**
  String get commonValidationAmountRequired;

  /// S · more than 12 integer digits
  ///
  /// In ar, this message translates to:
  /// **'المبلغ ده كبير أوي، راجعه'**
  String get commonValidationAmountTooLarge;

  /// S · count:int = currency exponent, n, currency
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{{currency} مفيهوش كسور} =1{{currency} بيقبل رقم واحد بعد العلامة} =2{{currency} بيقبل رقمين بس بعد العلامة} few{{currency} بيقبل {n} أرقام بس بعد العلامة} many{{currency} بيقبل {n} رقم بعد العلامة} other{{currency} بيقبل {n} رقم بعد العلامة}}'**
  String commonValidationAmountDecimals(int count, String currency, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار العملة'**
  String get commonValidationCurrencyRequired;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'التاريخ ميكونش في المستقبل'**
  String get commonValidationDateFuture;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البداية لازم يبقى قبل النهاية'**
  String get commonValidationDateRange;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتب آخر أربع أرقام'**
  String get commonValidationLast4;

  /// Name field is over the length cap.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{خلّي الاسم حرف واحد بس} =2{خلّي الاسم حرفين بس} few{خلّي الاسم {n} حروف بس} many{خلّي الاسم {n} حرف بس} other{خلّي الاسم {n} حرف بس}}'**
  String commonValidationNameTooLong(int count, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم'**
  String get commonValidationNameRequired;

  /// S · count:int = max (30), n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{الاسم ميزيدش عن حرف واحد} =2{الاسم ميزيدش عن حرفين} few{الاسم ميزيدش عن {n} حروف} many{الاسم ميزيدش عن {n} حرف} other{الاسم ميزيدش عن {n} حرف}}'**
  String commonValidationNameLength(int count, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الاسم ده مستخدم قبل كده'**
  String get commonValidationNameTaken;

  /// S · count:int = 200, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{الملاحظة ميزيدش عن حرف واحد} =2{الملاحظة ميزيدش عن حرفين} few{الملاحظة ميزيدش عن {n} حروف} many{الملاحظة ميزيدش عن {n} حرف} other{الملاحظة ميزيدش عن {n} حرف}}'**
  String commonValidationNoteLength(int count, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار التصنيف'**
  String get commonValidationCategoryRequired;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار الحساب'**
  String get commonValidationAccountRequired;

  /// S · radio groups
  ///
  /// In ar, this message translates to:
  /// **'اختار واحدة'**
  String get commonValidationChoiceRequired;

  /// S · C-29, DB read failure; uses common_action_tryAgain
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أفتح ده دلوقتي. بياناتك في أمان على موبايلك.'**
  String get commonErrorLoadFailed;

  /// S · the form is kept
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أحفظ. جرّب تاني، واللي كتبته لسه موجود.'**
  String get commonErrorSaveFailed;

  /// S · review: saving a card failed; the card stays in the list
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أحفظ الحركة دي. جرّب تاني، وهتفضل في المراجعة.'**
  String get reviewErrorSaveFailed;

  /// S · 06-voice-and-tone.md §2
  ///
  /// In ar, this message translates to:
  /// **'مش قادر أوصل للسيرفر دلوقتي. فلوسك في أمان على موبايلك، جرّب تاني كمان شوية.'**
  String get commonErrorNetwork;

  /// C · always paired with the crown icon
  ///
  /// In ar, this message translates to:
  /// **'جولد'**
  String get commonGoldBadge;

  /// B · opens S-68
  ///
  /// In ar, this message translates to:
  /// **'افتحها مع جولد'**
  String get commonGoldUnlock;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'متاحة في زغلول جولد'**
  String get commonGoldLockedA11y;

  /// A · label on every ZaghlolAvatar
  ///
  /// In ar, this message translates to:
  /// **'الكابتن زغلول'**
  String get mascotAvatarLabelA11y;

  /// A · Rive pull, pull to refresh on Home and lists
  ///
  /// In ar, this message translates to:
  /// **'بحدّث…'**
  String get mascotPullRefreshingA11y;

  /// N · Rive saved · after saving a transaction (S-13 or Quick add). Picked at random from line1…3
  ///
  /// In ar, this message translates to:
  /// **'اتسجلت ✓'**
  String get mascotSavedLine1;

  /// N · Rive saved
  ///
  /// In ar, this message translates to:
  /// **'تمام، حطيتها في الحسبة ✓'**
  String get mascotSavedLine2;

  /// N · Rive saved
  ///
  /// In ar, this message translates to:
  /// **'اتقيدت يا كبير ✓'**
  String get mascotSavedLine3;

  /// M · Rive tap · user taps Zaghlol. The next unused line rotates each tap
  ///
  /// In ar, this message translates to:
  /// **'إيه يا عم، بتزغزغني؟ 😄'**
  String get mascotTapLine1;

  /// M · Rive tap
  ///
  /// In ar, this message translates to:
  /// **'أنا هنا يا كبير، وفلوسك في عينيّا'**
  String get mascotTapLine2;

  /// M · Rive tap · currency-neutral (F-20)
  ///
  /// In ar, this message translates to:
  /// **'كل قرش بتحوشه بيطلّعلي ريشة جديدة 🪶'**
  String get mascotTapLine3;

  /// M · Rive tap
  ///
  /// In ar, this message translates to:
  /// **'الكابتن جاهز، وإنت القائد'**
  String get mascotTapLine4;

  /// M · Rive tap
  ///
  /// In ar, this message translates to:
  /// **'اللي يحوش النهارده يتفسح بكره'**
  String get mascotTapLine5;

  /// M · Rive tap · also restates the privacy promise
  ///
  /// In ar, this message translates to:
  /// **'أنا بقرا رسايل البنوك بس، الباقي مش شغلي'**
  String get mascotTapLine6;

  /// M · Rive tap
  ///
  /// In ar, this message translates to:
  /// **'حمامة ولا محاسب؟ الاتنين!'**
  String get mascotTapLine7;

  /// M · Rive tap
  ///
  /// In ar, this message translates to:
  /// **'جناحي سريع وحساباتي مظبوطة'**
  String get mascotTapLine8;

  /// C · each locale shows the other language's name, in that language's own script
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get onboardingWelcomeLanguageToggle;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'غيّر اللغة للإنجليزي'**
  String get onboardingWelcomeLanguageToggleA11y;

  /// T · M · Rive tourGuide, first launch (FR-MAS-01). Waves once; still pose with reduce motion
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك! أنا الكابتن زغلول'**
  String get onboardingWelcomeTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'هعرفك فلوسك بتروح فين من رسايل البنك، من غير ما تكتب حاجة.'**
  String get onboardingWelcomeSubtitle;

  /// S · FR-ONB-01, with a lock icon (not an emoji)
  ///
  /// In ar, this message translates to:
  /// **'بيانات فلوسك بتفضل على موبايلك'**
  String get onboardingWelcomePointOnPhone;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مش هنطلب باسورد البنك أبداً'**
  String get onboardingWelcomePointNoPassword;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'من غير إعلانات'**
  String get onboardingWelcomePointNoAds;

  /// B · primary. Opens S-02 or S-03
  ///
  /// In ar, this message translates to:
  /// **'يلا نبدأ'**
  String get onboardingWelcomeStart;

  /// L · text button, opens S-04 (FR-ONB-12). Gender-neutral (F-15)
  ///
  /// In ar, this message translates to:
  /// **'استخدمت زغلول قبل كده'**
  String get onboardingWelcomeRestore;

  /// L · text link, opens S-71 read-only
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الخصوصية'**
  String get onboardingWelcomePrivacyLink;

  /// C · C-26 stepper header
  ///
  /// In ar, this message translates to:
  /// **'خطوة {step} من {total}'**
  String onboardingAndroidSetupStep(String step, String total);

  /// T · M · Rive tourGuide, setup step
  ///
  /// In ar, this message translates to:
  /// **'خليني أقرا رسايل البنك'**
  String get onboardingAndroidSetupSmsTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'وهرتبلك كل مصاريفك لوحدي.'**
  String get onboardingAndroidSetupSmsSubtitle;

  /// S · what is read (FR-ING-A-02)
  ///
  /// In ar, this message translates to:
  /// **'بقرا رسايل البنوك والمحافظ وإنستاباي بس'**
  String get onboardingAndroidSetupSmsPointSenders;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'رسايلك الشخصية عمرها ما بتتقري ولا بتتحفظ'**
  String get onboardingAndroidSetupSmsPointPersonal;

  /// S · claim limited to financial data (tone gate 4, R-11, BR-SYNC-03)
  ///
  /// In ar, this message translates to:
  /// **'بيانات فلوسك بتفضل على الموبايل ده'**
  String get onboardingAndroidSetupSmsPointOnPhone;

  /// B · primary, opens the system SMS dialog
  ///
  /// In ar, this message translates to:
  /// **'اسمح بقراية الرسايل'**
  String get onboardingAndroidSetupSmsAllow;

  /// N · success
  ///
  /// In ar, this message translates to:
  /// **'الرسايل اتسمحت ✓'**
  String get onboardingAndroidSetupSmsGranted;

  /// L · Rive scanning (loops while the scan runs)
  ///
  /// In ar, this message translates to:
  /// **'بقرا رسايلك القديمة…'**
  String get onboardingAndroidSetupScanTitle;

  /// S · period = common_period_lastMonths (A-11 default 6)
  ///
  /// In ar, this message translates to:
  /// **'{period} · كمّل وأنا شغال'**
  String onboardingAndroidSetupScanDepth(String period);

  /// L · count:int, n · polite live region, announced at most every 5 s
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه بدوّر…} =1{لقيت حركة واحدة} =2{لقيت حركتين} few{لقيت {n} حركات} many{لقيت {n} حركة} other{لقيت {n} حركة}}'**
  String onboardingAndroidSetupScanCount(int count, String n);

  /// L · followed by bank chips (data)
  ///
  /// In ar, this message translates to:
  /// **'البنوك اللي لقيتها:'**
  String get onboardingAndroidSetupScanBanks;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'وكمان إشعارات تطبيقات البنوك؟'**
  String get onboardingAndroidSetupNotifTitle;

  /// S · FR-ING-A-03/07
  ///
  /// In ar, this message translates to:
  /// **'في بنوك ومحافظ بتبعت إشعار في التطبيق بس من غير SMS، زي Wise وRevolut وPayoneer.'**
  String get onboardingAndroidSetupNotifBody;

  /// S · what is read (FR-ING-A-03: registry apps only)
  ///
  /// In ar, this message translates to:
  /// **'بقرا إشعارات تطبيقات البنوك والمحافظ بس، مش الواتساب ولا أي حاجة تانية.'**
  String get onboardingAndroidSetupNotifPrivacy;

  /// B · primary, opens OS notification access
  ///
  /// In ar, this message translates to:
  /// **'شغّل الإشعارات'**
  String get onboardingAndroidSetupNotifTurnOn;

  /// S · shown under the button
  ///
  /// In ar, this message translates to:
  /// **'في الشاشة الجاية، دوّر على «زغلول» وشغّله.'**
  String get onboardingAndroidSetupNotifOsHint;

  /// N · success, on return from OS
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات اشتغلت ✓'**
  String get onboardingAndroidSetupNotifGranted;

  /// N · on return, still off. No blame
  ///
  /// In ar, this message translates to:
  /// **'لسه مقفولة. تقدر تشغلها بعدين من الإعدادات.'**
  String get onboardingAndroidSetupNotifStillOff;

  /// T · C-20 warning (FR-ING-A-05)
  ///
  /// In ar, this message translates to:
  /// **'قراية الرسايل مقفولة'**
  String get onboardingAndroidSetupDegradedTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'لسه تقدر تتابع مصاريفك بطرق تانية:'**
  String get onboardingAndroidSetupDegradedBody;

  /// L · row action onboarding_androidSetup_degradedNotifOn
  ///
  /// In ar, this message translates to:
  /// **'إشعارات تطبيقات البنوك'**
  String get onboardingAndroidSetupDegradedNotif;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'شغّلها'**
  String get onboardingAndroidSetupDegradedNotifOn;

  /// S · row action onboarding_androidSetup_degradedShareHow
  ///
  /// In ar, this message translates to:
  /// **'ابعت أو الزق رسالة البنك لزغلول'**
  String get onboardingAndroidSetupDegradedShare;

  /// L · text button · opens the capture_shareHow_* sheet
  ///
  /// In ar, this message translates to:
  /// **'إزاي؟'**
  String get onboardingAndroidSetupDegradedShareHow;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'سجّل الكاش بصوتك أو بإيدك'**
  String get onboardingAndroidSetupDegradedManual;

  /// B · when the OS still allows a prompt
  ///
  /// In ar, this message translates to:
  /// **'اسمح تاني'**
  String get onboardingAndroidSetupDegradedRetry;

  /// S · when the OS blocks re-prompting; with common_action_openSettings
  ///
  /// In ar, this message translates to:
  /// **'علشان تشغلها، افتح الإعدادات واسمح لزغلول بالرسايل.'**
  String get onboardingAndroidSetupDegradedSettingsHint;

  /// S · prodNoSms flavour (ADR-004, deployment.md) (FR-ING-A-05). Where it appears is open, see Q-03
  ///
  /// In ar, this message translates to:
  /// **'النسخة دي من زغلول مش بتقرا SMS، بس الإشعارات والمشاركة شغالين تمام.'**
  String get onboardingAndroidSetupPlayUnavailable;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'خطوة {step} من {total}'**
  String onboardingIosSetupStep(String step, String total);

  /// T · M · Rive tourGuide
  ///
  /// In ar, this message translates to:
  /// **'هنستخدم الاختصارات'**
  String get onboardingIosSetupShortcutTitle;

  /// S · under the title. Split out of the title for length (F-7)
  ///
  /// In ar, this message translates to:
  /// **'الآيفون مش بيسمح للتطبيقات تقرا الرسايل، فالاختصارات هي اللي هتبعتهالي.'**
  String get onboardingIosSetupShortcutWhy;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ضغطة واحدة بتضيف:'**
  String get onboardingIosSetupShortcutLead;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'رسايل البنك'**
  String get onboardingIosSetupShortcutSmsTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'بيلقط رسايل البنوك وإنستاباي، عربي وإنجليزي'**
  String get onboardingIosSetupShortcutSmsSub;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مدفوعات Apple Pay'**
  String get onboardingIosSetupShortcutApplePayTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'بيسجل أي دفع بالموبايل في ساعتها'**
  String get onboardingIosSetupShortcutApplePaySub;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة بس، وبعدها كل حاجة بتتسجل لوحدها.'**
  String get onboardingIosSetupShortcutOnce;

  /// B · primary, opens the Shortcuts import
  ///
  /// In ar, this message translates to:
  /// **'ضيف اختصار زغلول'**
  String get onboardingIosSetupShortcutAdd;

  /// L · text button, expands the steps below
  ///
  /// In ar, this message translates to:
  /// **'إزاي بيشتغل؟ (نص دقيقة)'**
  String get onboardingIosSetupHowItWorks;

  /// S · list numbers are drawn by the UI, not the copy
  ///
  /// In ar, this message translates to:
  /// **'لما توصلك رسالة من بنك، الآيفون بيشغّل الاختصار لوحده.'**
  String get onboardingIosSetupHowStep1;

  /// S · precise claim about the message, not "no server"
  ///
  /// In ar, this message translates to:
  /// **'الاختصار بيدّي نص الرسالة لزغلول على نفس الموبايل، مش بيبعته لأي حد.'**
  String get onboardingIosSetupHowStep2;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'زغلول يقرا المبلغ والتاجر ويسجلها. خلاص كده.'**
  String get onboardingIosSetupHowStep3;

  /// S · spinner, ≤ 2 s
  ///
  /// In ar, this message translates to:
  /// **'ثانية، بشوف الاختصارات اتضافت ولا لأ…'**
  String get onboardingIosSetupChecking;

  /// S · error, no joke
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أفتح تطبيق الاختصارات. نزّله من الـ App Store وجرّب تاني.'**
  String get onboardingIosSetupShortcutsMissing;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تعالى نتأكد إن كله تمام'**
  String get onboardingIosSetupCheckTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيبص على الاختصارات اللي اتضافت.'**
  String get onboardingIosSetupCheckSubtitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'رسايل البنوك (عربي)'**
  String get onboardingIosSetupCheckSmsAr;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'رسايل البنوك (إنجليزي)'**
  String get onboardingIosSetupCheckSmsEn;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مدفوعات Apple Pay'**
  String get onboardingIosSetupCheckApplePay;

  /// L · count:int = total, n, done. «أوتوميشن» doesn't change in AR; every form is written out for the parity test. Can't be 0 (§0.4)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{{done} من {n} أوتوميشن} =2{{done} من {n} أوتوميشن} few{{done} من {n} أوتوميشن} many{{done} من {n} أوتوميشن} other{{done} من {n} أوتوميشن}}'**
  String onboardingIosSetupCheckCount(int count, String done, String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'محتاجة «Run Immediately»'**
  String get onboardingIosSetupCheckNeedsRun;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'شغال'**
  String get onboardingIosSetupCheckOkA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'ناقص'**
  String get onboardingIosSetupCheckMissingA11y;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'إزاي تصلحها؟'**
  String get onboardingIosSetupFixTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'افتح Shortcuts وبعدين Automation'**
  String get onboardingIosSetupFixStep1;

  /// S · automationName is the Latin automation name, e.g. Zaghlol – Wallet
  ///
  /// In ar, this message translates to:
  /// **'اختار «{automationName}»'**
  String onboardingIosSetupFixStep2(String automationName);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'شغّل «Run Immediately»'**
  String get onboardingIosSetupFixStep3;

  /// S · no false failure (FR-ING-I-07)
  ///
  /// In ar, this message translates to:
  /// **'مش متأكدين لسه؟ هنعرف أول ما توصلك رسالة بنك.'**
  String get onboardingIosSetupCheckUnknown;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اتأكد تاني'**
  String get onboardingIosSetupCheckAgain;

  /// N · success
  ///
  /// In ar, this message translates to:
  /// **'كله تمام ✓ زغلول جاهز'**
  String get onboardingIosSetupCheckAllGood;

  /// T · M · Rive tourGuide (FR-ONB-09)
  ///
  /// In ar, this message translates to:
  /// **'يلا نسجل أول مصروف!'**
  String get onboardingIosSetupFirstTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'لحد ما توصل أول رسالة بنك، قولي صرفت إيه النهارده.'**
  String get onboardingIosSetupFirstBody;

  /// B · opens S-31
  ///
  /// In ar, this message translates to:
  /// **'قولها'**
  String get onboardingIosSetupFirstSay;

  /// L · spoken example. AR uses number words (§0.3)
  ///
  /// In ar, this message translates to:
  /// **'«دفعت خمسة وأربعين قهوة»'**
  String get onboardingIosSetupFirstSayHint;

  /// B · opens S-13
  ///
  /// In ar, this message translates to:
  /// **'اكتبها'**
  String get onboardingIosSetupFirstType;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'المبلغ والتصنيف'**
  String get onboardingIosSetupFirstTypeHint;

  /// S · opens S-61 supported banks (FR-ING-I-08)
  ///
  /// In ar, this message translates to:
  /// **'بتستخدم Wise أو Revolut أو Payoneer؟'**
  String get onboardingIosSetupFirstOnlineBanks;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'شوف إزاي تتابعهم على الآيفون'**
  String get onboardingIosSetupFirstOnlineBanksSub;

  /// L · the common_gold_badge must show on this row (FR-EXP-04/06); Free opens S-68
  ///
  /// In ar, this message translates to:
  /// **'عندك كشف حساب؟'**
  String get onboardingIosSetupFirstStatement;

  /// S · says Gold in the text too, so Free users aren't promised it (F-8)
  ///
  /// In ar, this message translates to:
  /// **'ضيف شهور فاتت مرة واحدة مع جولد'**
  String get onboardingIosSetupFirstStatementSub;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'استرجاع نسخة'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreReplaceConfirm.
  ///
  /// In ar, this message translates to:
  /// **'كده كل اللي على التليفون ده هيتمسح وينزل مكانه اللي في النسخة. نكمّل؟'**
  String get backupRestoreReplaceConfirm;

  /// No description provided for @backupRestoreReplaceAction.
  ///
  /// In ar, this message translates to:
  /// **'استبدل'**
  String get backupRestoreReplaceAction;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'النسخة بتاعتك فين؟'**
  String get backupRestoreWhereTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'Google Drive'**
  String get backupRestoreOptionDrive;

  /// L · iOS only
  ///
  /// In ar, this message translates to:
  /// **'iCloud'**
  String get backupRestoreOptionICloud;

  /// S · button loading state during provider sign-in (F-5a)
  ///
  /// In ar, this message translates to:
  /// **'بدخل على {provider}…'**
  String backupRestoreSigningIn(String provider);

  /// S · spinner
  ///
  /// In ar, this message translates to:
  /// **'بدوّر على نسخة زغلول…'**
  String get backupRestoreSearching;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'لقيت نسخة'**
  String get backupRestoreFoundTitle;

  /// L · size = common_fileSize_mb
  ///
  /// In ar, this message translates to:
  /// **'{date} · {size}'**
  String backupRestoreFoundMeta(String date, String size);

  /// L · appVersion stays Latin, e.g. 1.0
  ///
  /// In ar, this message translates to:
  /// **'من: {platform} · إصدار {appVersion}'**
  String backupRestoreFoundFrom(String appVersion, String platform);

  /// L · Gold list, newest first
  ///
  /// In ar, this message translates to:
  /// **'النسخ اللي عندك'**
  String get backupRestoreVersionsTitle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get backupRestoreVersionNewest;

  /// L · C-32, single field
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر النسخة'**
  String get backupRestorePassphraseLabel;

  /// B · primary
  ///
  /// In ar, this message translates to:
  /// **'استرجع'**
  String get backupRestoreRestore;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة السر'**
  String get backupRestorePassphraseRequired;

  /// S · unlimited retries
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر دي مش بتفتح النسخة دي'**
  String get backupRestorePassphraseWrong;

  /// L · text button
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get backupRestoreForgotLink;

  /// S · EC-27, calm and plain
  ///
  /// In ar, this message translates to:
  /// **'للأسف مش هينفع نرجّعها. النسخة مبتتفتحش غير بكلمة السر دي، ومحدش يقدر يفتحها من غيرها، ولا حتى إحنا. تقدر تبدأ من جديد.'**
  String get backupRestoreForgotBody;

  /// L · Rive counting + C-27 with common_progress_percent
  ///
  /// In ar, this message translates to:
  /// **'بسترجع بياناتك…'**
  String get backupRestoreRestoring;

  /// S · no cancel once decryption has started
  ///
  /// In ar, this message translates to:
  /// **'سيب زغلول مفتوح لحد ما يخلص'**
  String get backupRestoreKeepOpen;

  /// T · C-28
  ///
  /// In ar, this message translates to:
  /// **'مفيش نسخة زغلول على الحساب ده'**
  String get backupRestoreEmptyTitle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'جرّب حساب تاني'**
  String get backupRestoreTryAnotherAccount;

  /// B · opens S-02 or S-03
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من جديد'**
  String get backupRestoreStartFresh;

  /// S · offline / network. provider = Google Drive or iCloud
  ///
  /// In ar, this message translates to:
  /// **'مش قادر أوصل لـ {provider} دلوقتي. اتأكد من النت وجرّب تاني.'**
  String backupRestoreErrorNetwork(String provider);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الدخول على {provider} ما كملش. جرّب تاني.'**
  String backupRestoreErrorSignIn(String provider);

  /// S · EC-26
  ///
  /// In ar, this message translates to:
  /// **'النسخة دي معمولة بإصدار أحدث من زغلول. حدّث التطبيق الأول.'**
  String get backupRestoreErrorNewer;

  /// B · store link
  ///
  /// In ar, this message translates to:
  /// **'حدّث زغلول'**
  String get backupRestoreUpdate;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'النسخة دي مش بتتقري.'**
  String get backupRestoreErrorCorrupted;

  /// B · Gold only (versions)
  ///
  /// In ar, this message translates to:
  /// **'جرّب نسخة أقدم'**
  String get backupRestoreTryOlder;

  /// N · Home C-20 after restore
  ///
  /// In ar, this message translates to:
  /// **'بياناتك رجعت ✓ دلوقتي اسمح لزغلول يقرا على الموبايل ده.'**
  String get backupRestoreDoneBanner;

  /// B · opens S-02 or S-03
  ///
  /// In ar, this message translates to:
  /// **'يلا نظبطها'**
  String get backupRestoreDoneAction;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'زغلول مقفول'**
  String get securityLockTitle;

  /// B · method from the available biometric
  ///
  /// In ar, this message translates to:
  /// **'{method, select, faceId{افتح بالـ Face ID} touchId{افتح بالـ Touch ID} fingerprint{افتح ببصمتك} face{افتح ببصمة الوش} other{افتح القفل}}'**
  String securityLockUnlock(String method);

  /// L · text button (A-08)
  ///
  /// In ar, this message translates to:
  /// **'{platform, select, ios{استخدم كود الآيفون} other{استخدم قفل الموبايل}}'**
  String securityLockUsePasscode(String platform);

  /// L · OS biometric prompt title / iOS localizedReason
  ///
  /// In ar, this message translates to:
  /// **'افتح زغلول'**
  String get securityLockPromptReason;

  /// S · Android BiometricPrompt subtitle
  ///
  /// In ar, this message translates to:
  /// **'علشان محدش يشوف فلوسك غيرك'**
  String get securityLockPromptSubtitle;

  /// N · OS shows its own detail
  ///
  /// In ar, this message translates to:
  /// **'مفتحش. جرّب تاني.'**
  String get securityLockFailed;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'البصمة مش متاحة دلوقتي، افتح بقفل الموبايل.'**
  String get securityLockBiometricsGone;

  /// T · M · Rive proud, scan finished (FR-ONB-06)
  ///
  /// In ar, this message translates to:
  /// **'خلصت! 🎉'**
  String get onboardingScanResultsTitle;

  /// S · count:int, n, period = common_period_inLastMonths
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{لقيت حركة واحدة {period}} =2{لقيت حركتين {period}} few{لقيت {n} حركات {period}} many{لقيت {n} حركة {period}} other{لقيت {n} حركة {period}}}'**
  String onboardingScanResultsFound(int count, String n, String period);

  /// C · under a number
  ///
  /// In ar, this message translates to:
  /// **'اتصنفوا لوحدهم'**
  String get onboardingScanResultsStatAuto;

  /// C · tap opens S-14
  ///
  /// In ar, this message translates to:
  /// **'مستنيين رأيك'**
  String get onboardingScanResultsStatReview;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كروت وحسابات'**
  String get onboardingScanResultsStatCards;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'دي كروتك؟'**
  String get onboardingScanResultsCardsTitle;

  /// L · count:int, n, type = common_accountType_* or onboarding_scanResults_guessCredit
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{{type} · حركة واحدة} =2{{type} · حركتين} few{{type} · {n} حركات} many{{type} · {n} حركة} other{{type} · {n} حركة}}'**
  String onboardingScanResultsCardSubtitle(int count, String n, String type);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'شكله كريدت كارد'**
  String get onboardingScanResultsGuessCredit;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كريدت؟'**
  String get onboardingScanResultsCreditBadge;

  /// M · Rive detective · auto-created account that looks like a credit card (FR-ACC-05)
  ///
  /// In ar, this message translates to:
  /// **'{card} شكله كريدت كارد. قولي الليميت وميعاد السداد عشان أفكرك قبلها.'**
  String onboardingScanResultsCreditPrompt(String card);

  /// B · opens S-43 credit fields
  ///
  /// In ar, this message translates to:
  /// **'أيوه، ظبطه'**
  String get onboardingScanResultsCreditYes;

  /// S · leads to S-62
  ///
  /// In ar, this message translates to:
  /// **'كارت مش بتاعك أو كارت شغل؟ دوس عليه واقفل قرايته.'**
  String get onboardingScanResultsNotMineHint;

  /// B · primary, opens S-10
  ///
  /// In ar, this message translates to:
  /// **'ورّيني فلوسي'**
  String get onboardingScanResultsShowMe;

  /// N · count:int, n, card · FR-CAP-07 re-scan
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{ملقيتش حركات جديدة لـ {card}} =1{ضفت حركة واحدة لـ {card}} =2{ضفت حركتين لـ {card}} few{ضفت {n} حركات لـ {card}} many{ضفت {n} حركة لـ {card}} other{ضفت {n} حركة لـ {card}}}'**
  String onboardingScanResultsRescanToast(String card, int count, String n);

  /// T · part: morning 05:00–11:59, afternoon 12:00–16:59, evening 17:00–04:59 (local time). See Q-05
  ///
  /// In ar, this message translates to:
  /// **'{part, select, morning{صباح الفل يا كبير ☀️} afternoon{مساء الفل يا كبير ☀️} evening{مساء الفل يا كبير 🌙} other{أهلاً يا كبير 👋}}'**
  String homeGreetingByTime(String part);

  /// T · first Home visit after onboarding
  ///
  /// In ar, this message translates to:
  /// **'أهلاً يا كبير 👋'**
  String get homeGreetingFirstVisit;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مسموحلك تصرف النهارده'**
  String get homeHeroSafeToSpend;

  /// C · suffix after the display amount
  ///
  /// In ar, this message translates to:
  /// **'في اليوم'**
  String get homeHeroPerDay;

  /// L · count:int, n · followed by  ·  and common_date_range
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{القبض النهارده} =1{فاضل يوم على القبض} =2{فاضل يومين على القبض} few{فاضل {n} أيام على القبض} many{فاضل {n} يوم على القبض} other{فاضل {n} يوم على القبض}}'**
  String homeHeroDaysToPayday(int count, String n);

  /// S · A-43, replaces the payday line when no payday is set
  ///
  /// In ar, this message translates to:
  /// **'لحد ما تقولي ميعاد قبضك'**
  String get homeHeroCalendarMonth;

  /// L · no payday and no budget (first visit, mockup 25)
  ///
  /// In ar, this message translates to:
  /// **'صرفت الشهر ده'**
  String get homeHeroSpentThisMonth;

  /// L · payday set, no budget (EC-24)
  ///
  /// In ar, this message translates to:
  /// **'صرفت الشهر ده'**
  String get homeHeroSpentThisCycle;

  /// L · payday set, no budget (EC-24, D-82): the cycle named after its month
  ///
  /// In ar, this message translates to:
  /// **'صرفت في {month}'**
  String homeHeroSpentInCycleMonth(String month);

  /// S · replaces safe-to-spend, never shows zeros
  ///
  /// In ar, this message translates to:
  /// **'حط ميزانية عشان تعرف تصرف كام في اليوم'**
  String get homeHeroSetBudgetHint;

  /// B · opens S-23
  ///
  /// In ar, this message translates to:
  /// **'حط ميزانية'**
  String get homeHeroSetBudget;

  /// S · safe-to-spend = 0 with budget > 0 (BR-BUD-03 clamps it with max(0, …), so it's never negative). The hero still shows the amount 0, with this as its caption. Calm, no joke. See Q-06
  ///
  /// In ar, this message translates to:
  /// **'ميزانية الشهر ده خلصت، حاسب على الباقي'**
  String get homeHeroBudgetUsedUp;

  /// C · C-10
  ///
  /// In ar, this message translates to:
  /// **'دخلك'**
  String get homeHeroKpiIncome;

  /// C · tap opens S-11 filtered
  ///
  /// In ar, this message translates to:
  /// **'صرفت'**
  String get homeHeroKpiSpent;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'فاضلك'**
  String get homeHeroKpiLeft;

  /// C · T-272 (D-86): muted line under the income KPI when part of the month's money in came from exchanging another currency. Never income, never spending.
  ///
  /// In ar, this message translates to:
  /// **'منهم {amount} من تغيير عملة'**
  String homeHeroKpiIncomeFromExchange(String amount);

  /// C · T-272 (D-86): muted line under the spent KPI when money of this currency was exchanged to another currency. Not spending.
  ///
  /// In ar, this message translates to:
  /// **'وغيّرت {amount}'**
  String homeHeroKpiExchangedOut(String amount);

  /// S · T-279: title of the per-currency view (D-86). {currency} is the ISO code.
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده بالـ{currency}'**
  String currencyViewTitle(String currency);

  /// S · T-279: per-currency view with no activity, or an unknown currency code.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة بالعملة دي الشهر ده'**
  String get currencyViewEmptyTitle;

  /// S · T-279: hint under the empty title.
  ///
  /// In ar, this message translates to:
  /// **'أول ما تدخل أو تصرف بيها هتلاقيها هنا.'**
  String get currencyViewEmptyBody;

  /// S · T-279 (budget.offer.foreign): offered once per currency per month; never creates a budget by itself.
  ///
  /// In ar, this message translates to:
  /// **'تعمل ميزانية بالـ{currency}؟'**
  String currencyViewBudgetOffer(String currency);

  /// C · T-278 (D-86): title of the row of small currency cards under the Home hero. Max 24.
  ///
  /// In ar, this message translates to:
  /// **'فلوسك بعملات تانية'**
  String get homeCurrencyCardsTitle;

  /// C · T-278: what is left in that currency this month, on a currency card. Max 18.
  ///
  /// In ar, this message translates to:
  /// **'فاضل {amount}'**
  String homeCurrencyCardLeft(String amount);

  /// C · T-278: second line of a currency card: this month's money in and out (spending plus exchanged away), same currency.
  ///
  /// In ar, this message translates to:
  /// **'دخل {income} · خرج {out}'**
  String homeCurrencyCardInOut(String income, String out);

  /// C · T-278: chip after the third currency card; opens a sheet with the rest. Max 4.
  ///
  /// In ar, this message translates to:
  /// **'+{count}'**
  String homeCurrencyCardMore(String count);

  /// C · T-278: screen-reader label of the +N chip.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عملة كمان} =2{عملتين كمان} few{{n} عملات كمان} other{{n} عملة كمان}}'**
  String homeCurrencyCardMoreA11y(int count, String n);

  /// C · T-278: screen-reader label of one currency card.
  ///
  /// In ar, this message translates to:
  /// **'{currency}: فاضل {left}. دخل {income}، وخرج {out}. اضغط تفتح الشهر بالعملة دي'**
  String homeCurrencyCardA11y(
    String currency,
    String left,
    String income,
    String out,
  );

  /// C · T-272 manual exchange screen title
  ///
  /// In ar, this message translates to:
  /// **'تغيير عملة'**
  String get exchangeEntryTitle;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'تغيير العملة مش مصروف ولا دخل. كل ناحية بتتحسب بعملتها في الشهر.'**
  String get exchangeEntryIntro;

  /// C · T-272 the amount given
  ///
  /// In ar, this message translates to:
  /// **'دفعت'**
  String get exchangeEntrySent;

  /// C · T-272 the amount received
  ///
  /// In ar, this message translates to:
  /// **'وصلني'**
  String get exchangeEntryReceived;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get exchangeEntryAccount;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get exchangeEntryCurrency;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get exchangeEntryDate;

  /// C · T-272 the rate from the two amounts
  ///
  /// In ar, this message translates to:
  /// **'السعر: ١ {from} = {rate} {to}'**
  String exchangeEntryRate(String from, String rate, String to);

  /// C · T-272 validation
  ///
  /// In ar, this message translates to:
  /// **'اختار عملتين مختلفتين'**
  String get exchangeEntrySameCurrency;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'احفظ التغيير'**
  String get exchangeEntrySave;

  /// C · T-272 snackbar
  ///
  /// In ar, this message translates to:
  /// **'اتسجل التغيير'**
  String get exchangeEntrySaved;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نحفظ التغيير. جرب تاني.'**
  String get exchangeEntryFailed;

  /// L · last pager page, only when the ≈ view is on (FR-CUR-04)
  ///
  /// In ar, this message translates to:
  /// **'كله تقريباً بالـ {currency}'**
  String homeHeroApproxTitle(String currency);

  /// A · payday = home_hero_daysToPayday text
  ///
  /// In ar, this message translates to:
  /// **'مسموحلك تصرف {amount} النهارده. {payday}. دخلك {income}، صرفت {spent}، فاضلك {left}.'**
  String homeHeroSummaryA11y(
    String amount,
    String income,
    String left,
    String payday,
    String spent,
  );

  /// M · Rive shocked · BR-MAS-01a: category ≥ 85% before day 20
  ///
  /// In ar, this message translates to:
  /// **'حاسب يا كبير! {category} وصل {percent} من ميزانيته ولسه بدري في الشهر.'**
  String homeMascotShockedCategory(String category, String percent);

  /// M · Rive shocked · same trigger, alternate line
  ///
  /// In ar, this message translates to:
  /// **'{category} قرّب يخلص يا كبير، {percent} راحوا ولسه بدري. نهدّي شوية؟'**
  String homeMascotShockedCategoryAlt(String category, String percent);

  /// M · Rive shocked · BR-MAS-01b: more than 30% above the 3-cycle average
  ///
  /// In ar, this message translates to:
  /// **'الأكل بره والدليفري زايدين {percent} عن العادي بتاعك. المطبخ وحشك؟ 🍳'**
  String homeMascotShockedDining(String percent);

  /// M · Rive detective · BR-MAS-03 duplicate POS (A-34). Money alert, so no emoji
  ///
  /// In ar, this message translates to:
  /// **'اتخصم منك {amount} مرتين من {merchant} في دقايق. بص عليها كده.'**
  String homeMascotDetectiveDuplicate(String amount, String merchant);

  /// B · opens S-12
  ///
  /// In ar, this message translates to:
  /// **'بص عليها'**
  String get homeMascotDetectiveDuplicateAction;

  /// M · Rive detective · BR-MAS-03 subscription detected
  ///
  /// In ar, this message translates to:
  /// **'شكلها اشتراك شهري: {merchant} بـ {amount}. أتابعهولك؟'**
  String homeMascotDetectiveSubscription(String amount, String merchant);

  /// B · confirms the recurring item (S-24)
  ///
  /// In ar, this message translates to:
  /// **'تابعه'**
  String get homeMascotDetectiveSubscriptionTrack;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'مش اشتراك'**
  String get homeMascotDetectiveSubscriptionNot;

  /// M · Rive detective · BR-MAS-03 / BR-XFR-01 self-transfer paired
  ///
  /// In ar, this message translates to:
  /// **'{amount} راحوا من {fromCard} لـ {toCard}. دي تحويلة لنفسك، فمش هحسبها مصروف 👌'**
  String homeMascotDetectiveSelfTransfer(
    String amount,
    String fromCard,
    String toCard,
  );

  /// M · Rive proud · BR-MAS-02: under the ideal burn line, ≥ 7 days into the cycle
  ///
  /// In ar, this message translates to:
  /// **'عاش يا وحش! صارف أقل من خطتك لحد دلوقتي 👏'**
  String get homeMascotProudOnTrack;

  /// M · Rive proud · BR-MAS-02, only when the computed delta is > 0
  ///
  /// In ar, this message translates to:
  /// **'عاش يا وحش! وفرت {amount} زيادة عن الشهر اللي فات 👏'**
  String homeMascotProudSavedMore(String amount);

  /// M · Rive proud · BR-MAS-02 goal met
  ///
  /// In ar, this message translates to:
  /// **'هدف الشهر اتحقق! 🎯 إنت قدها'**
  String get homeMascotProudGoal;

  /// L · T-280, home.approx.line
  ///
  /// In ar, this message translates to:
  /// **'≈ {amount} دخلك كله تقريباً'**
  String homeApproxLine(String amount);

  /// A · read before the amount; tap opens the sheet
  ///
  /// In ar, this message translates to:
  /// **'تقريبي: {amount} دخلك كله، بكل العملات'**
  String homeApproxLineA11y(String amount);

  /// S · bank rate for the exchanged part, daily rate for the rest
  ///
  /// In ar, this message translates to:
  /// **'سعر البنك + سعر {date}'**
  String homeApproxRateNoteBoth(String date);

  /// S · only the daily rate was used
  ///
  /// In ar, this message translates to:
  /// **'سعر {date}'**
  String homeApproxRateNoteDaily(String date);

  /// S · everything foreign was already exchanged
  ///
  /// In ar, this message translates to:
  /// **'سعر البنك'**
  String get homeApproxRateNoteBank;

  /// S · a daily rate older than 24 h
  ///
  /// In ar, this message translates to:
  /// **'سعر قديم'**
  String get homeApproxStale;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الحسبة دي تقريبية'**
  String get homeApproxSheetTitle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'بنحسبها بسعر البنك للي غيّرته، وبسعر النهارده للباقي. فلوسك متسجلة بعملتها زي ما هي.'**
  String get homeApproxSheetBody;

  /// L · the target currency's own money in
  ///
  /// In ar, this message translates to:
  /// **'اللي دخلك بالعملة دي (بما فيه اللي غيّرته)'**
  String get homeApproxSheetOwn;

  /// L · the part of a foreign currency not exchanged
  ///
  /// In ar, this message translates to:
  /// **'{amount} لسه معاك'**
  String homeApproxSheetHeld(String amount);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'{amount} غيّرتها، واتحسبت مرة واحدة بالفعل'**
  String homeApproxSheetExchanged(String amount);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'{amount} غيّرتها بسعر البنك {rate}، واتحسبت مرة واحدة بالفعل'**
  String homeApproxSheetExchangedBank(String amount, String rate);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'سعر {date}: {from} الواحد بـ {rate}'**
  String homeApproxSheetDailyRate(String date, String from, String rate);

  /// M · Captain, Proud coach; mascot.fx.firstForeign
  ///
  /// In ar, this message translates to:
  /// **'عندك فلوس بعملة تانية! سايبهالك في كارت لوحدها، ولما تغيّرها هزوّد شهر الجنيه باللي وصلك بالظبط.'**
  String get homeMascotFirstForeign;

  /// C · turns the ≈ line off
  ///
  /// In ar, this message translates to:
  /// **'اقفلها'**
  String get homeApproxNoticeOff;

  /// C · dismisses the notice
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get homeApproxNoticeOk;

  /// A · × on C-14
  ///
  /// In ar, this message translates to:
  /// **'اقفل الرسالة'**
  String get homeMascotDismissA11y;

  /// M · Rive detective · salary-like credit detected
  ///
  /// In ar, this message translates to:
  /// **'لقيت مرتب {amount} بينزل يوم {day} كل شهر. ده ميعاد قبضك؟'**
  String homePromptPayday(String amount, String day);

  /// B · only when the detected day is 1–28 (BR-BUD-01). The second button is common_action_no
  ///
  /// In ar, this message translates to:
  /// **'أيوه، يوم {day}'**
  String homePromptPaydayYes(String day);

  /// M · Rive detective · D-68: salary detected on day 29, 30 or 31 → suggest payday = 1 (calendar month). The salary counts in the month it arrives; no copy needed for that
  ///
  /// In ar, this message translates to:
  /// **'لقيت مرتب {amount} بينزل آخر الشهر. نحسب شهرك من أول الشهر لآخره؟'**
  String homePromptPaydayMonthStart(String amount);

  /// B · D-68; the second button is common_action_no
  ///
  /// In ar, this message translates to:
  /// **'أيوه، من أول الشهر'**
  String get homePromptPaydayMonthStartYes;

  /// M · Rive tourGuide · first full cycle completed
  ///
  /// In ar, this message translates to:
  /// **'خلصت أول شهر معايا! تحب نحط ميزانية للشهر الجاي؟'**
  String get homePromptBudget;

  /// B · opens S-23
  ///
  /// In ar, this message translates to:
  /// **'يلا'**
  String get homePromptBudgetYes;

  /// M · Rive tourGuide · A-65, 7 days of data
  ///
  /// In ar, this message translates to:
  /// **'بقالك أسبوع بتسجل معايا. اعمل نسخة احتياطية ببلاش عشان بياناتك تفضل في أمان لو حصل حاجة للموبايل.'**
  String get homePromptBackup;

  /// B · opens S-66
  ///
  /// In ar, this message translates to:
  /// **'اعمل نسخة'**
  String get homePromptBackupYes;

  /// S · card title, may wrap · FR-ONB-04, a one-tap switch, offered only once transactions are visible
  ///
  /// In ar, this message translates to:
  /// **'{method, select, faceId{اقفل زغلول بالـ Face ID؟} touchId{اقفل زغلول بالـ Touch ID؟} fingerprint{اقفل زغلول ببصمتك؟} face{اقفل زغلول ببصمة الوش؟} other{اقفل زغلول بقفل الموبايل؟}}'**
  String homePromptAppLockTitle(String method);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'محدش يشوف فلوسك غيرك'**
  String get homePromptAppLockSub;

  /// N · success
  ///
  /// In ar, this message translates to:
  /// **'القفل اشتغل ✓'**
  String get homePromptAppLockOn;

  /// L · card at the top, FR-ONB-11
  ///
  /// In ar, this message translates to:
  /// **'كمّل الإعداد'**
  String get homePromptFinishSetup;

  /// C · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فاضل خطوة واحدة} =2{فاضل خطوتين} few{فاضل {n} خطوات} many{فاضل {n} خطوة} other{فاضل {n} خطوة}}'**
  String homePromptFinishSetupSteps(int count, String n);

  /// N · count:int, n · only when count > 0; opens S-14
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حركة واحدة مستنية رأيك 👀} =2{حركتين مستنيين رأيك 👀} few{{n} حركات مستنية رأيك 👀} many{{n} حركة مستنية رأيك 👀} other{{n} حركة مستنية رأيك 👀}}'**
  String homeBannerReview(int count, String n);

  /// N · count:int, n · C-20 info with C-27 progress; the feed fills live
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{بقرا رسايلك…} =1{بقرا رسايلك… لقيت حركة واحدة لحد دلوقتي} =2{بقرا رسايلك… لقيت حركتين لحد دلوقتي} few{بقرا رسايلك… لقيت {n} حركات لحد دلوقتي} many{بقرا رسايلك… لقيت {n} حركة لحد دلوقتي} other{بقرا رسايلك… لقيت {n} حركة لحد دلوقتي}}'**
  String homeBannerScanning(int count, String n);

  /// N · C-20 error + common_action_tryAgain
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أقرا رسايلك'**
  String get homeBannerScanFailed;

  /// N · Android "capture limited" (EC-13) + common_action_fix (opens S-61)
  ///
  /// In ar, this message translates to:
  /// **'قراية رسايل البنك مقفولة، فممكن حركات تفوتني.'**
  String get homeBannerSmsOff;

  /// N · Android, notification access revoked + common_action_fix
  ///
  /// In ar, this message translates to:
  /// **'إشعارات تطبيقات البنوك اتقفلت، فممكن حركات تفوتني.'**
  String get homeBannerNotifOff;

  /// N · iOS checker failing + common_action_fix (opens S-03 step 2)
  ///
  /// In ar, this message translates to:
  /// **'الاختصارات محتاجة تتظبط عشان ميفوتنيش حاجة.'**
  String get homeBannerShortcutsBroken;

  /// N · count:int, n · FR-ING-I-07 (7 days while active)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مفيش رسايل بنك اتسجلت من امبارح. الاختصارات لسه شغالة؟} =2{مفيش رسايل بنك اتسجلت من يومين. الاختصارات لسه شغالة؟} few{مفيش رسايل بنك اتسجلت من {n} أيام. الاختصارات لسه شغالة؟} many{مفيش رسايل بنك اتسجلت من {n} يوم. الاختصارات لسه شغالة؟} other{مفيش رسايل بنك اتسجلت من {n} يوم. الاختصارات لسه شغالة؟}}'**
  String homeBannerShortcutsQuiet(int count, String n);

  /// B · opens S-03 step 2
  ///
  /// In ar, this message translates to:
  /// **'اتأكد'**
  String get homeBannerShortcutsCheck;

  /// N · FR-SEC-07, shown once + common_action_learnMore (opens S-71). Warning only, never blocks
  ///
  /// In ar, this message translates to:
  /// **'{platform, select, ios{الآيفون ده متعمله جيلبريك، فحماية بياناتك أضعف.} other{الموبايل ده متعمله روت، فحماية بياناتك أضعف.}}'**
  String homeBannerRooted(String platform);

  /// L · glossary; + common_action_seeAll
  ///
  /// In ar, this message translates to:
  /// **'اللي اتصرف قريب'**
  String get homeFeedTitle;

  /// T · C-28, Rive sleep
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حركات'**
  String get homeEmptyTitle;

  /// S · Android with SMS on: no button
  ///
  /// In ar, this message translates to:
  /// **'أول ما توصلك رسالة بنك هتظهر هنا لوحدها.'**
  String get homeEmptyBodyWaiting;

  /// S · every other case
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول مصروف وأنا أكمّل معاك.'**
  String get homeEmptyBodyAdd;

  /// B · opens S-30
  ///
  /// In ar, this message translates to:
  /// **'ضيف أول مصروف'**
  String get homeEmptyAdd;

  /// S · filter-caused empty + common_action_clearFilter. cards = a card label or common_cardFilter_count
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات لـ {cards} في الشهر ده'**
  String homeEmptyFilter(String cards);

  /// L · source = common_source_*; separators are not mirrored
  ///
  /// In ar, this message translates to:
  /// **'{card} · {time} · {source}'**
  String transactionsRowSubtitle(String card, String source, String time);

  /// L · ⇄ icon, muted
  ///
  /// In ar, this message translates to:
  /// **'تحويلة لنفسك'**
  String get transactionsRowInternalTitle;

  /// T-281 list row and detail title; arrow points from what you gave to what you got (mirrors in LTR); amounts are LTR runs
  ///
  /// In ar, this message translates to:
  /// **'غيّرت {from} ← {to}'**
  String transactionsExchangeTitle(String from, String to);

  /// T-281 second line of the exchange row
  ///
  /// In ar, this message translates to:
  /// **'سعر البنك {rate} · مش مصروف'**
  String transactionsExchangeRate(String rate);

  /// T-281 second line when the two amounts give no rate
  ///
  /// In ar, this message translates to:
  /// **'مش مصروف'**
  String get transactionsExchangeNotSpending;

  /// T-281 screen-reader label of the exchange row
  ///
  /// In ar, this message translates to:
  /// **'تغيير عملة: دفعت {from} ووصلك {to}، {rate}، {time}'**
  String transactionsExchangeRowA11y(
    String from,
    String to,
    String rate,
    String time,
  );

  /// L · title of an InstaPay row (US-P04)
  ///
  /// In ar, this message translates to:
  /// **'إنستاباي'**
  String get transactionsInstapayTitle;

  /// L · second line of an outgoing InstaPay row; name as stored
  ///
  /// In ar, this message translates to:
  /// **'إلى {name}'**
  String transactionsInstapayTo(String name);

  /// L · second line of an incoming InstaPay row; name as stored
  ///
  /// In ar, this message translates to:
  /// **'من {name}'**
  String transactionsInstapayFrom(String name);

  /// L · FR-HOME-03; colour is never the only cue
  ///
  /// In ar, this message translates to:
  /// **'{fromCard} لـ {toCard} · مش محسوبة في المصاريف'**
  String transactionsRowInternalSubtitle(String fromCard, String toCard);

  /// L · BR-TXN-03, strikethrough amount
  ///
  /// In ar, this message translates to:
  /// **'اترفضت · مش محسوبة'**
  String get transactionsRowDeclined;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دفعت {paid} · رجعلك {back}'**
  String transactionsRowReimbursed(String back, String paid);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مرتجع من {merchant}'**
  String transactionsRowRefund(String merchant);

  /// A · dot indicator
  ///
  /// In ar, this message translates to:
  /// **'مستنية رأيك'**
  String get transactionsRowNeedsReviewA11y;

  /// A · whole-row label
  ///
  /// In ar, this message translates to:
  /// **'{merchant}، {amount}، {category}، {card}، {time}'**
  String transactionsRowLabelA11y(
    String amount,
    String card,
    String category,
    String merchant,
    String time,
  );

  /// C · swipe from the start edge; also an a11y action
  ///
  /// In ar, this message translates to:
  /// **'غيّر التصنيف'**
  String get transactionsRowSwipeCategory;

  /// L · swipe from the end edge; also an a11y action
  ///
  /// In ar, this message translates to:
  /// **'تقسيم / فلوس راجعة'**
  String get transactionsRowSwipeSplit;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get transactionsListTitle;

  /// L · next to a search icon, whose label is common_action_searchA11y · FTS, debounced 250 ms; Arabic-Indic digits accepted (CLAUDE.md §2.5)
  ///
  /// In ar, this message translates to:
  /// **'تاجر، ملاحظة أو مبلغ…'**
  String get transactionsListSearchHint;

  /// C · chip; shows the selected common_period_* once set
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get transactionsListFilterPeriod;

  /// Filter chip: rows without a category
  ///
  /// In ar, this message translates to:
  /// **'من غير تصنيف'**
  String get transactionsListFilterUncategorized;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get transactionsListFilterCategory;

  /// C · options = common_txnType_*
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get transactionsListFilterType;

  /// C · options = common_source_*
  ///
  /// In ar, this message translates to:
  /// **'جت منين'**
  String get transactionsListFilterSource;

  /// C · chip with a multi-selection count
  ///
  /// In ar, this message translates to:
  /// **'{label} · {n}'**
  String transactionsListFilterCount(String label, String n);

  /// T · custom range sheet
  ///
  /// In ar, this message translates to:
  /// **'اختار المدة'**
  String get transactionsListRangeTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get transactionsListRangeFrom;

  /// L · end ≤ today
  ///
  /// In ar, this message translates to:
  /// **'لحد'**
  String get transactionsListRangeTo;

  /// A · day header, one per currency
  ///
  /// In ar, this message translates to:
  /// **'إجمالي اليوم {amount}'**
  String transactionsListDayTotalA11y(String amount);

  /// T · C-28, Rive sleep
  ///
  /// In ar, this message translates to:
  /// **'حركاتك هتظهر هنا'**
  String get transactionsListEmptyTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'من رسايل البنك، أو سجّلها بإيدك.'**
  String get transactionsListEmptyBody;

  /// B · opens S-13
  ///
  /// In ar, this message translates to:
  /// **'ضيف مصروف'**
  String get transactionsListEmptyAdd;

  /// S · query is isolated
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة شبه «{query}»'**
  String transactionsListNoResults(String query);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات بالفلاتر دي'**
  String get transactionsListNoResultsFilters;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'امسح البحث والفلاتر'**
  String get transactionsListClearAll;

  /// T · selection mode; n = formatted count
  ///
  /// In ar, this message translates to:
  /// **'اخترت {n}'**
  String transactionsListSelectedTitle(String n);

  /// C · bottom action bar
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get transactionsListBulkCategory;

  /// C · the bar's other actions are common_action_delete and common_action_cancel (§0.10 reuse rule)
  ///
  /// In ar, this message translates to:
  /// **'الكارت'**
  String get transactionsListBulkAccount;

  /// C · T-286: note above the selection bar when an exchange row is selected; Category and Card are off, Delete still works
  ///
  /// In ar, this message translates to:
  /// **'تغيير العملة ملوش تصنيف ومينفعش يتنقل لكارت تاني لوحده. تقدر تمسحه عادي.'**
  String get transactionsListBulkExchangeLocked;

  /// S · switch after a category change; creates rules (FR-CAT)
  ///
  /// In ar, this message translates to:
  /// **'استخدم ده دايماً للتجار دول'**
  String get transactionsListBulkRule;

  /// N · count:int, n + common_action_undo (restores all)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{اتغيرت حركة واحدة} =2{اتغيرت حركتين} few{اتغيرت {n} حركات} many{اتغيرت {n} حركة} other{اتغيرت {n} حركة}}'**
  String transactionsListBulkChanged(int count, String n);

  /// T · count:int, n · C-18 destructive
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تمسح حركة واحدة؟} =2{تمسح الحركتين؟} few{تمسح {n} حركات؟} many{تمسح {n} حركة؟} other{تمسح {n} حركة؟}}'**
  String transactionsListBulkDeleteTitle(int count, String n);

  /// S · delete asks first and has no Undo; other bulk changes have Undo (FR-TXN-06; Q-08 closed)
  ///
  /// In ar, this message translates to:
  /// **'مش هتقدر ترجعها بعد كده.'**
  String get transactionsListBulkDeleteBody;

  /// N · count:int, n · no Undo
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{اتمسحت حركة واحدة} =2{اتمسحت حركتين} few{اتمسحت {n} حركات} many{اتمسحت {n} حركة} other{اتمسحت {n} حركة}}'**
  String transactionsListBulkDeleted(int count, String n);

  /// A · check circle
  ///
  /// In ar, this message translates to:
  /// **'اختار {merchant}'**
  String transactionsListSelectRowA11y(String merchant);

  /// L · foreign only; symbols allowed here (§0.5)
  ///
  /// In ar, this message translates to:
  /// **'الأصلي: {amount}'**
  String transactionsDetailOriginal(String amount);

  /// L · T-309 an estimated amount (daily rate, the bank hasn't confirmed)
  ///
  /// In ar, this message translates to:
  /// **'≈ {amount}'**
  String transactionsFxApproxAmount(String amount);

  /// L · T-309 under a converted amount: original × rate
  ///
  /// In ar, this message translates to:
  /// **'{original} × {rate}'**
  String transactionsFxRateLine(String original, String rate);

  /// C · T-309 detail chip on an estimate
  ///
  /// In ar, this message translates to:
  /// **'تقريبي لحد ما البنك يأكد'**
  String get transactionsFxEstimateChip;

  /// L · T-309
  ///
  /// In ar, this message translates to:
  /// **'الأصلي'**
  String get transactionsDetailFieldOriginal;

  /// L · T-309
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get transactionsDetailFieldRate;

  /// L · T-309 rate, where it came from, its date
  ///
  /// In ar, this message translates to:
  /// **'{rate} · {source} · {date}'**
  String transactionsFxRateValue(String rate, String source, String date);

  /// L · T-309
  ///
  /// In ar, this message translates to:
  /// **'سعر البنك'**
  String get transactionsFxSourceBank;

  /// L · T-309
  ///
  /// In ar, this message translates to:
  /// **'سعر النهارده'**
  String get transactionsFxSourceDaily;

  /// L · T-309
  ///
  /// In ar, this message translates to:
  /// **'سعرك'**
  String get transactionsFxSourceUser;

  /// L · T-309 the fee row linked to the purchase
  ///
  /// In ar, this message translates to:
  /// **'الرسوم'**
  String get transactionsDetailFieldFee;

  /// L · T-309 banner on a purchase kept in its own currency
  ///
  /// In ar, this message translates to:
  /// **'ما عرفناش السعر، اكتب المبلغ بالجنيه'**
  String get transactionsFxRateMissing;

  /// B · T-309 type the billed amount
  ///
  /// In ar, this message translates to:
  /// **'عندي المبلغ بالجنيه'**
  String get transactionsFxActionBilled;

  /// B · T-309 same, account not in EGP
  ///
  /// In ar, this message translates to:
  /// **'عندي المبلغ بالـ{currency}'**
  String transactionsFxActionBilledOther(String currency);

  /// B · T-309 type the rate
  ///
  /// In ar, this message translates to:
  /// **'غيّر السعر'**
  String get transactionsFxActionRate;

  /// T · T-309 sheet title
  ///
  /// In ar, this message translates to:
  /// **'البنك خصم كام؟'**
  String get transactionsFxBilledTitle;

  /// T · T-309 sheet title; codes
  ///
  /// In ar, this message translates to:
  /// **'١ {from} بكام {to}؟'**
  String transactionsFxRateTitle(String from, String to);

  /// E · T-309
  ///
  /// In ar, this message translates to:
  /// **'اكتب السعر صح، زي ٥٠٫٢٥'**
  String get transactionsFxRateInvalid;

  /// S · T-309 toast
  ///
  /// In ar, this message translates to:
  /// **'تمام، المبلغ بقى مظبوط'**
  String get transactionsFxSaved;

  /// A · T-309 day header with an estimate
  ///
  /// In ar, this message translates to:
  /// **'فيه مبالغ تقريبية'**
  String get transactionsListDayApproxA11y;

  /// L · opens S-41
  ///
  /// In ar, this message translates to:
  /// **'الكارت'**
  String get transactionsDetailFieldCard;

  /// L · value = common_date_dateTime
  ///
  /// In ar, this message translates to:
  /// **'إمتى'**
  String get transactionsDetailFieldDate;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'فاضل في الحساب'**
  String get transactionsDetailFieldBalance;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'جت منين'**
  String get transactionsDetailFieldSource;

  /// L · empty shows "—" (not localized)
  ///
  /// In ar, this message translates to:
  /// **'رقم العملية'**
  String get transactionsDetailFieldReference;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get transactionsDetailFieldNote;

  /// L · text button
  ///
  /// In ar, this message translates to:
  /// **'ضيف ملاحظة'**
  String get transactionsDetailNoteAdd;

  /// L · ≤ 200 (common_validation_noteLength)
  ///
  /// In ar, this message translates to:
  /// **'اكتب ملاحظة…'**
  String get transactionsDetailNoteHint;

  /// L · expenses, opens S-15 Mode A
  ///
  /// In ar, this message translates to:
  /// **'تقسيم / فلوس راجعة من صحابك'**
  String get transactionsDetailSplit;

  /// L · opens S-16
  ///
  /// In ar, this message translates to:
  /// **'دي تحويلة لنفسي'**
  String get transactionsDetailLinkTransfer;

  /// L · incoming only, opens S-15 Mode B (FR-XFR-06)
  ///
  /// In ar, this message translates to:
  /// **'دي فلوس راجعة عن…'**
  String get transactionsDetailMoneyBackFor;

  /// L · internal; + common_action_unlink
  ///
  /// In ar, this message translates to:
  /// **'مربوطة مع {amount} في {card}'**
  String transactionsDetailLinkedWith(String amount, String card);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'تحويلة لنفسك، مش محسوبة لا مصروف ولا دخل'**
  String get transactionsDetailInternalBanner;

  /// N · BR-TXN-03
  ///
  /// In ar, this message translates to:
  /// **'العملية اترفضت، مش محسوبة'**
  String get transactionsDetailDeclinedBanner;

  /// S · FR-XFR-03
  ///
  /// In ar, this message translates to:
  /// **'مرتجع من {merchant} عن مشتريات {date} · الصافي {net}'**
  String transactionsDetailRefundCard(String date, String merchant, String net);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'شوف الأصلية'**
  String get transactionsDetailRefundView;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'مش مرتبطة'**
  String get transactionsDetailRefundNotRelated;

  /// S · FR-XFR-08, never auto-applied; + yes/no
  ///
  /// In ar, this message translates to:
  /// **'دي من فاتورة {merchant}؟'**
  String transactionsDetailReimbSuggest(String merchant);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'شكلها مكررة مع حركة {date} بنفس المبلغ'**
  String transactionsDetailDuplicate(String date);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'سيب الاتنين'**
  String get transactionsDetailDuplicateKeep;

  /// B · destructive
  ///
  /// In ar, this message translates to:
  /// **'امسح دي'**
  String get transactionsDetailDuplicateDelete;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دفعت {paid} · رجعلك {back} · نصيبك {share}'**
  String transactionsDetailReimbSummary(String back, String paid, String share);

  /// L · collapsible (spec "SMS inspector")
  ///
  /// In ar, this message translates to:
  /// **'إزاي زغلول قرا الرسالة'**
  String get transactionsDetailHowTitle;

  /// A · raw text is shown on screen only, never logged (CLAUDE.md §2.6)
  ///
  /// In ar, this message translates to:
  /// **'نص الرسالة الأصلي'**
  String get transactionsDetailHowRawA11y;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'المبلغ {amount}'**
  String transactionsDetailHowAmount(String amount);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'التاجر {merchant}'**
  String transactionsDetailHowMerchant(String merchant);

  /// C · FR-PAR-06
  ///
  /// In ar, this message translates to:
  /// **'ثقة {percent}'**
  String transactionsDetailHowConfidence(String percent);

  /// C · Latin ID, e.g. nbe.card_purchase.ar.v2
  ///
  /// In ar, this message translates to:
  /// **'القالب {templateId}'**
  String transactionsDetailHowTemplate(String templateId);

  /// S · manual, voice, CSV
  ///
  /// In ar, this message translates to:
  /// **'مفيش رسالة للحركة دي.'**
  String get transactionsDetailHowNone;

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'اتغير التصنيف'**
  String get transactionsDetailCategoryChanged;

  /// T · C-18 destructive
  ///
  /// In ar, this message translates to:
  /// **'تمسح الحركة دي؟'**
  String get transactionsDetailDeleteTitle;

  /// S · auto-captured; re-scan is Android only. Uses the standard ios/other select (§0.4)
  ///
  /// In ar, this message translates to:
  /// **'{platform, select, ios{مش هتقدر ترجعها بعد كده.} other{جت من رسالة، ومش هترجع غير لو دوّرت في الرسايل من جديد.}}'**
  String transactionsDetailDeleteBodyAuto(String platform);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مش هتقدر ترجعها بعد كده.'**
  String get transactionsDetailDeleteBodyManual;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'اتمسحت'**
  String get transactionsDetailDeleted;

  /// N · deleted elsewhere; goes back
  ///
  /// In ar, this message translates to:
  /// **'الحركة دي مبقتش موجودة'**
  String get transactionsDetailGone;

  /// T-281 detail banner
  ///
  /// In ar, this message translates to:
  /// **'تغيير عملة، مش محسوب لا مصروف ولا دخل'**
  String get transactionsExchangeBanner;

  /// T-281 detail field
  ///
  /// In ar, this message translates to:
  /// **'دفعت'**
  String get transactionsExchangeFieldSent;

  /// T-281 detail field
  ///
  /// In ar, this message translates to:
  /// **'وصلني'**
  String get transactionsExchangeFieldReceived;

  /// T-281 detail field: account of the money given
  ///
  /// In ar, this message translates to:
  /// **'من حساب'**
  String get transactionsExchangeFieldFrom;

  /// T-281 detail field: account of the money got
  ///
  /// In ar, this message translates to:
  /// **'لحساب'**
  String get transactionsExchangeFieldTo;

  /// T-281 detail field
  ///
  /// In ar, this message translates to:
  /// **'سعر البنك'**
  String get transactionsExchangeFieldRate;

  /// T-281 detail rate value; one and rate are rendered in the user's digits
  ///
  /// In ar, this message translates to:
  /// **'{one} {from} = {rate} {to}'**
  String transactionsExchangeRateValue(
    String one,
    String from,
    String rate,
    String to,
  );

  /// T-281 delete dialog
  ///
  /// In ar, this message translates to:
  /// **'تمسح تغيير العملة ده؟'**
  String get transactionsExchangeDeleteTitle;

  /// T-281 delete dialog body
  ///
  /// In ar, this message translates to:
  /// **'الناحيتين هيتمسحوا مع بعض.'**
  String get transactionsExchangeDeleteBody;

  /// T-281 snackbar after delete; with Undo
  ///
  /// In ar, this message translates to:
  /// **'اتمسح تغيير العملة'**
  String get transactionsExchangeDeleted;

  /// T · FR-CAT-05 sheet, owned by the categorization module (F-19)
  ///
  /// In ar, this message translates to:
  /// **'أستخدم {category} دايماً لـ {merchant}؟'**
  String categorizationRuleTitle(String category, String merchant);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'دايماً'**
  String get categorizationRuleAlways;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'المرة دي بس'**
  String get categorizationRuleOnce;

  /// S · count:int, n · checkbox (A-13), hidden when count = 0 (§0.4)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{وكمان غيّر الحركة القديمة} =2{وكمان غيّر الحركتين القدام} few{وكمان غيّر الـ {n} حركات القديمة} many{وكمان غيّر الـ {n} حركة القديمة} other{وكمان غيّر الـ {n} حركة القديمة}}'**
  String categorizationRuleApplyPast(int count, String n);

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'تمام، هفتكر ده ✓'**
  String get categorizationRuleSaved;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'{type, select, income{دخل جديد} transfer{تحويل جديد} other{مصروف جديد}}'**
  String transactionsEditTitleAdd(String type);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'عدّل الحركة'**
  String get transactionsEditTitleEdit;

  /// A · segments use common_txnType_expense/income/transfer
  ///
  /// In ar, this message translates to:
  /// **'نوع الحركة'**
  String get transactionsEditTypeA11y;

  /// A · C-22; numeric pad; Arabic-Indic and Western input accepted
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get transactionsEditAmountA11y;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get transactionsEditCurrency;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دوّر على عملة'**
  String get transactionsEditCurrencySearch;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'الأكتر استخدام'**
  String get transactionsEditCurrencyFeatured;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'كل العملات'**
  String get transactionsEditCurrencyAll;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get transactionsEditCategory;

  /// C · empty picker
  ///
  /// In ar, this message translates to:
  /// **'اختار'**
  String get transactionsEditChoose;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'التاجر أو الشخص'**
  String get transactionsEditMerchant;

  /// L · default common_accountType_cash (FR-CARD-05)
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get transactionsEditAccount;

  /// L · transfer
  ///
  /// In ar, this message translates to:
  /// **'من حساب'**
  String get transactionsEditFrom;

  /// L · transfer
  ///
  /// In ar, this message translates to:
  /// **'لحساب'**
  String get transactionsEditTo;

  /// L · multi-currency account
  ///
  /// In ar, this message translates to:
  /// **'من أنهي رصيد؟'**
  String get transactionsEditWhichBalance;

  /// L · default common_date_today
  ///
  /// In ar, this message translates to:
  /// **'إمتى'**
  String get transactionsEditDate;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get transactionsEditNote;

  /// S · validation, transfer from ≠ to
  ///
  /// In ar, this message translates to:
  /// **'اختار حسابين مختلفين'**
  String get transactionsEditSameAccount;

  /// S · FR-ING-A-04 confirm-before-save
  ///
  /// In ar, this message translates to:
  /// **'ده اللي فهمته من الرسالة اللي بعتها. راجعه واحفظ.'**
  String get transactionsEditFromShared;

  /// L · prefilled from S-14 "Enter details"
  ///
  /// In ar, this message translates to:
  /// **'نص الرسالة'**
  String get transactionsEditRawTitle;

  /// C · n = formatted count
  ///
  /// In ar, this message translates to:
  /// **'الكل {n}'**
  String ingestionReviewFilterAll(String n);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تصنيف'**
  String get ingestionReviewFilterCategory;

  /// C · unread or unrecognized
  ///
  /// In ar, this message translates to:
  /// **'رسايل جديدة'**
  String get ingestionReviewFilterMessages;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تحويلات'**
  String get ingestionReviewFilterTransfers;

  /// L · counterparty may be an IPA handle (LTR, isolated)
  ///
  /// In ar, this message translates to:
  /// **'{amount} لـ {counterparty}'**
  String ingestionReviewCatOut(String amount, String counterparty);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} من {counterparty}'**
  String ingestionReviewCatIn(String amount, String counterparty);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} عند {merchant}'**
  String ingestionReviewCatAt(String amount, String merchant);

  /// L · followed by category chips (catalog names) and common_action_more
  ///
  /// In ar, this message translates to:
  /// **'كانت إيه دي؟'**
  String get ingestionReviewCatQuestion;

  /// L · checkbox
  ///
  /// In ar, this message translates to:
  /// **'افتكر ده لأي تحويلة لـ {counterparty}'**
  String ingestionReviewRememberCounterparty(String counterparty);

  /// L · checkbox
  ///
  /// In ar, this message translates to:
  /// **'افتكر ده لـ {merchant} على طول'**
  String ingestionReviewRememberMerchant(String merchant);

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'اتحطت في {category}'**
  String ingestionReviewCategorized(String category);

  /// C · badge
  ///
  /// In ar, this message translates to:
  /// **'بنك جديد'**
  String get ingestionReviewNewBank;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'من {sender}'**
  String ingestionReviewGenFrom(String sender);

  /// S · FR-PAR-13
  ///
  /// In ar, this message translates to:
  /// **'توقعنا: {amount} عند {merchant}'**
  String ingestionReviewGenGuessOut(String amount, String merchant);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'توقعنا: {amount}'**
  String ingestionReviewGenGuessNoMerchant(String amount);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'توقعنا: {amount} دخلوا'**
  String ingestionReviewGenGuessIn(String amount);

  /// S · FR-PAR-06. The card's buttons are common_action_confirm, common_action_edit (opens S-13 prefilled) and common_action_dismiss
  ///
  /// In ar, this message translates to:
  /// **'مش متأكد أوي، بص عليها قبل ما أسجلها'**
  String get ingestionReviewGenLowConfidence;

  /// L · text button (FR-PAR-14)
  ///
  /// In ar, this message translates to:
  /// **'اطلب دعم البنك ده'**
  String get ingestionReviewRequestBank;

  /// S · FR-ING-A-06
  ///
  /// In ar, this message translates to:
  /// **'رسالة من {sender} مقدرتش أفهمها'**
  String ingestionReviewUnreadTitle(String sender);

  /// B · raw text on screen only
  ///
  /// In ar, this message translates to:
  /// **'شوف الرسالة'**
  String get ingestionReviewUnreadShow;

  /// B · expands the original SMS text on the review card
  ///
  /// In ar, this message translates to:
  /// **'شوف الرسالة الأصلية'**
  String get ingestionReviewShowOriginal;

  /// B · collapses the original SMS text
  ///
  /// In ar, this message translates to:
  /// **'اخفي الرسالة الأصلية'**
  String get ingestionReviewHideOriginal;

  /// B · saves a doubtful suggestion exactly as shown, one tap
  ///
  /// In ar, this message translates to:
  /// **'احفظها'**
  String get ingestionReviewKeep;

  /// B · reason Keep is disabled (no amount read)
  ///
  /// In ar, this message translates to:
  /// **'مش هينفع أحفظها: مفيش مبلغ'**
  String get ingestionReviewKeepNoAmount;

  /// B · reason Keep is disabled (bank, kind or channel unknown)
  ///
  /// In ar, this message translates to:
  /// **'مش هينفع أحفظها: البنك أو النوع مش واضح'**
  String get ingestionReviewKeepMissing;

  /// B · opens S-13 with transactions_edit_rawTitle
  ///
  /// In ar, this message translates to:
  /// **'اكتب التفاصيل'**
  String get ingestionReviewUnreadEnter;

  /// S · BR-XFR-02 / EC-16; confirm with common_action_confirm
  ///
  /// In ar, this message translates to:
  /// **'{amount} في {card}، تبع أنهي تحويلة؟'**
  String ingestionReviewXferTitle(String amount, String card);

  /// L · radio
  ///
  /// In ar, this message translates to:
  /// **'{amount} من {card} · {time}'**
  String ingestionReviewXferOption(String amount, String card, String time);

  /// L · radio
  ///
  /// In ar, this message translates to:
  /// **'مش تحويلة مني'**
  String get ingestionReviewXferNotMine;

  /// A · swipe from the start edge; the button is always visible
  ///
  /// In ar, this message translates to:
  /// **'وافق على الاقتراح'**
  String get ingestionReviewSwipeAcceptA11y;

  /// A · swipe from the end edge, with undo
  ///
  /// In ar, this message translates to:
  /// **'سيبها'**
  String get ingestionReviewSwipeDismissA11y;

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'اتشالت من المراجعة'**
  String get ingestionReviewDismissed;

  /// T-250: review card on an old due reminder that was saved as spending
  ///
  /// In ar, this message translates to:
  /// **'ده كان تذكير بميعاد سداد، مش مصروف — نشيله؟'**
  String get ingestionReviewOldDueQuestion;

  /// T-250: removes the transaction (undo in the snackbar)
  ///
  /// In ar, this message translates to:
  /// **'شيله'**
  String get ingestionReviewOldDueRemove;

  /// T-250: keeps the transaction as spending; never asked again
  ///
  /// In ar, this message translates to:
  /// **'خليه'**
  String get ingestionReviewOldDueKeep;

  /// T-250: snackbar after Remove, with common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'شلناه من مصاريفك'**
  String get ingestionReviewOldDueRemoved;

  /// T-257: snackbar when Remove finds the offer no longer applies
  ///
  /// In ar, this message translates to:
  /// **'اتعامل معاها قبل كده، مفيش حاجة تتعمل هنا'**
  String get ingestionReviewOldDueAlreadyHandled;

  /// T-250: snackbar after Keep
  ///
  /// In ar, this message translates to:
  /// **'تمام، هيفضل زي ما هو'**
  String get ingestionReviewOldDueKept;

  /// C · T-272: unexplained balance rise on an account while another currency had income lately. Opens the exchange entry prefilled.
  ///
  /// In ar, this message translates to:
  /// **'غيّرت عملة؟ رصيدك بالـ{currency} زاد حوالي {amount} ومشفناش فلوس داخلة.'**
  String ingestionReviewExchangeJumpQuestion(String currency, String amount);

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'أيوه، سجلها'**
  String get ingestionReviewExchangeJumpYes;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'لأ'**
  String get ingestionReviewExchangeJumpNo;

  /// T · C-28, Rive proud
  ///
  /// In ar, this message translates to:
  /// **'كله تمام! مفيش حاجة مستنية رأيك ✨'**
  String get ingestionReviewEmptyTitle;

  /// C · T-296 review header, count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{رسالة واحدة محتاجة نظرة} =2{رسالتين محتاجين نظرة} few{{n} رسايل محتاجين نظرة} many{{n} رسالة محتاجين نظرة} other{{n} رسالة محتاجين نظرة}}'**
  String ingestionReviewHeaderTitle(int count, String n);

  /// T · T-296 review header helper line
  ///
  /// In ar, this message translates to:
  /// **'اسحب عشان تقبل أو تشيل، أو دوس على الكارت وظبّطه.'**
  String get ingestionReviewHeaderHelper;

  /// T · A-66 sheet, after confirming a generic parse
  ///
  /// In ar, this message translates to:
  /// **'أقرا رسايل {sender} على طول؟'**
  String ingestionAlwaysSenderTitle(String sender);

  /// S · count:int, n · count = confirmations still needed (A-66: 3 in total); 0 once all are done
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{من هنا ورايح هسجل رسايله لوحدي.} =1{هتفضل توصلك هنا للمراجعة لحد ما تأكد رسالة واحدة منه، وبعد كده هسجلها لوحدي.} =2{هتفضل توصلك هنا للمراجعة لحد ما تأكد رسالتين منه، وبعد كده هسجلها لوحدي.} few{هتفضل توصلك هنا للمراجعة لحد ما تأكد {n} رسايل منه، وبعد كده هسجلها لوحدي.} many{هتفضل توصلك هنا للمراجعة لحد ما تأكد {n} رسالة منه، وبعد كده هسجلها لوحدي.} other{هتفضل توصلك هنا للمراجعة لحد ما تأكد {n} رسالة منه، وبعد كده هسجلها لوحدي.}}'**
  String ingestionAlwaysSenderBody(int count, String n);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'أيوه، على طول'**
  String get ingestionAlwaysSenderYes;

  /// T · shared by S-14 and S-61
  ///
  /// In ar, this message translates to:
  /// **'اطلب دعم بنكك'**
  String get ingestionRequestBankTitle;

  /// L · prefilled with the sender in S-14
  ///
  /// In ar, this message translates to:
  /// **'اسم البنك'**
  String get ingestionRequestBankName;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'البلد'**
  String get ingestionRequestBankCountry;

  /// L · options common_source_sms / common_source_notification
  ///
  /// In ar, this message translates to:
  /// **'تنبيهاته بتوصل إزاي؟'**
  String get ingestionRequestBankChannel;

  /// S · FR-PAR-14 / BR-SYNC-03 (SRS adds the channel, see Q-09). Sent with common_action_send
  ///
  /// In ar, this message translates to:
  /// **'هنبعت اسم البنك وبلده ونوع التنبيه بس. عمرنا ما هنبعت الرسالة نفسها.'**
  String get ingestionRequestBankPrivacy;

  /// N · no promise of a date
  ///
  /// In ar, this message translates to:
  /// **'وصل طلبك ✓ شكراً!'**
  String get ingestionRequestBankSent;

  /// S · network or offline; draft kept
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أبعته دلوقتي. حفظته، وتقدر تبعته تاني بعدين.'**
  String get ingestionRequestBankFailed;

  /// S · min = 2, max = 60, both formatted Strings
  ///
  /// In ar, this message translates to:
  /// **'اسم البنك لازم يكون من {min} لـ {max} حرف'**
  String ingestionRequestBankNameLength(String max, String min);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار البلد'**
  String get ingestionRequestBankCountryRequired;

  /// T · glossary
  ///
  /// In ar, this message translates to:
  /// **'تقسيم العزومة'**
  String get transfersSplitTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{merchant} · {amount}'**
  String transfersSplitHeader(String amount, String merchant);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الناس'**
  String get transfersSplitPeople;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ضيف حد'**
  String get transfersSplitAddPerson;

  /// L · 1–30 characters
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get transfersSplitPersonHint;

  /// A · apostrophe right after a brace: see §0.10 ARB note
  ///
  /// In ar, this message translates to:
  /// **'نصيب {name}'**
  String transfersSplitShareA11y(String name);

  /// L · row action / a11y action (F-5d)
  ///
  /// In ar, this message translates to:
  /// **'شيل {name}'**
  String transfersSplitRemovePerson(String name);

  /// B · this is the default
  ///
  /// In ar, this message translates to:
  /// **'قسّم بالتساوي'**
  String get transfersSplitEqual;

  /// C · status
  ///
  /// In ar, this message translates to:
  /// **'رجع'**
  String get transfersSplitPaidBack;

  /// C · status (FR-XFR-05)
  ///
  /// In ar, this message translates to:
  /// **'مستني'**
  String get transfersSplitWaiting;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} · {source} · {date}'**
  String transfersSplitPaidDetail(String amount, String date, String source);

  /// L · glossary «دفعت إنت فعلاً» (BR-XFR-04)
  ///
  /// In ar, this message translates to:
  /// **'دفعت إنت فعلاً'**
  String get transfersSplitYourShare;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'اقتراحات'**
  String get transfersSplitSuggestions;

  /// S · + common_action_link; never auto (FR-XFR-08)
  ///
  /// In ar, this message translates to:
  /// **'{amount} من {person} · {date}، من العزومة دي؟'**
  String transfersSplitSuggestion(String amount, String date, String person);

  /// L · on a linked repayment (FR-XFR-09) (F-5d)
  ///
  /// In ar, this message translates to:
  /// **'شيلها من العزومة دي'**
  String get transfersSplitUnassign;

  /// N + common_action_undo · FR-XFR-09
  ///
  /// In ar, this message translates to:
  /// **'اتشالت، ورجعت تتحسب دخل عادي'**
  String get transfersSplitUnassigned;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'اتحفظ التقسيم ✓'**
  String get transfersSplitSaved;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} من {person}'**
  String transfersAssignHeader(String amount, String person);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'وزّعها على مصاريف'**
  String get transfersAssignTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دوّر في المصاريف الأخيرة'**
  String get transfersAssignSearch;

  /// S · BR-XFR-06
  ///
  /// In ar, this message translates to:
  /// **'مش متوزع: {amount}، هيفضل دخل'**
  String transfersAssignUnassigned(String amount);

  /// S · count:int = 60, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مفيش مصاريف من امبارح} =2{مفيش مصاريف في آخر يومين} few{مفيش مصاريف في آخر {n} أيام} many{مفيش مصاريف في آخر {n} يوم} other{مفيش مصاريف في آخر {n} يوم}}'**
  String transfersAssignEmpty(int count, String n);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'دوّر في كل المصاريف'**
  String get transfersAssignSearchAll;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'اتوزعت ✓'**
  String get transfersAssignSaved;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'كل نصيب لازم يكون أكبر من صفر'**
  String get transfersSplitErrorShareZero;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مجموع الأنصبة أكبر من المصروف'**
  String get transfersSplitErrorSharesExceed;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'وزعت أكتر من المبلغ اللي جالك'**
  String get transfersAssignErrorExceedsIncoming;

  /// S · BR-XFR-06
  ///
  /// In ar, this message translates to:
  /// **'الفلوس الراجعة أكتر من المصروف نفسه'**
  String get transfersAssignErrorExceedsExpense;

  /// S · amounts are never converted
  ///
  /// In ar, this message translates to:
  /// **'عملة مختلفة، مينفعش تربطهم'**
  String get transfersSplitErrorCurrency;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'ربط تحويلة لنفسي'**
  String get transfersLinkTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} · {card} · {date}'**
  String transfersLinkSource(String amount, String card, String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'اختار الحركة اللي تقابلها'**
  String get transfersLinkPick;

  /// C · count:int, n · gap under 60 min (0 = same minute)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{في نفس الدقيقة} =1{بعدها بدقيقة} =2{بعدها بدقيقتين} few{بعدها بـ {n} دقايق} many{بعدها بـ {n} دقيقة} other{بعدها بـ {n} دقيقة}}'**
  String transfersLinkAfterMinutes(int count, String n);

  /// C · count:int, n · gap under 60 min
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{في نفس الدقيقة} =1{قبلها بدقيقة} =2{قبلها بدقيقتين} few{قبلها بـ {n} دقايق} many{قبلها بـ {n} دقيقة} other{قبلها بـ {n} دقيقة}}'**
  String transfersLinkBeforeMinutes(int count, String n);

  /// C · count:int, n · gap of 1–23 h (F-5e); can't be 0 (§0.4)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بعدها بساعة} =2{بعدها بساعتين} few{بعدها بـ {n} ساعات} many{بعدها بـ {n} ساعة} other{بعدها بـ {n} ساعة}}'**
  String transfersLinkAfterHours(int count, String n);

  /// C · count:int, n · gap of 1–23 h
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبلها بساعة} =2{قبلها بساعتين} few{قبلها بـ {n} ساعات} many{قبلها بـ {n} ساعة} other{قبلها بـ {n} ساعة}}'**
  String transfersLinkBeforeHours(int count, String n);

  /// C · count:int, n · whole calendar days, gap of 24 h or more. =0 covers a calendar-day count of 0 if a caller passes it
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{في نفس اليوم} =1{بعدها بيوم} =2{بعدها بيومين} few{بعدها بـ {n} أيام} many{بعدها بـ {n} يوم} other{بعدها بـ {n} يوم}}'**
  String transfersLinkAfterDays(int count, String n);

  /// C · count:int, n · as above
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{في نفس اليوم} =1{قبلها بيوم} =2{قبلها بيومين} few{قبلها بـ {n} أيام} many{قبلها بـ {n} يوم} other{قبلها بـ {n} يوم}}'**
  String transfersLinkBeforeDays(int count, String n);

  /// L · cross-currency (A-61); rate includes the target currency. The sheet's button is common_action_link
  ///
  /// In ar, this message translates to:
  /// **'سعر التحويل ≈ {rate} لكل {fromCurrency}'**
  String transfersLinkImpliedRate(String fromCurrency, String rate);

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'اتربطوا ✓ ومش هيتحسبوا مصروف'**
  String get transfersLinkLinked;

  /// T · C-28
  ///
  /// In ar, this message translates to:
  /// **'ملقيتش حركة تقابلها'**
  String get transfersLinkEmptyTitle;

  /// S · EC-15
  ///
  /// In ar, this message translates to:
  /// **'ممكن البنك التاني مش بيبعت رسايل. تقدر تعلّمها تحويلة لنفسك برضه، ومش هتتحسب مصروف.'**
  String get transfersLinkEmptyBody;

  /// B · one-sided internal
  ///
  /// In ar, this message translates to:
  /// **'علّمها تحويلة لنفسي'**
  String get transfersLinkMarkAnyway;

  /// S · same currency
  ///
  /// In ar, this message translates to:
  /// **'المبلغين لازم يكونوا زي بعض'**
  String get transfersLinkErrorAmounts;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار حساب تاني'**
  String get transfersLinkErrorAccount;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'لازم واحدة خارجة وواحدة داخلة'**
  String get transfersLinkErrorDirection;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'فلوسي'**
  String get accountsOverviewTitle;

  /// B · opens menu
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get accountsOverviewAdd;

  /// L · opens accounts_addType_*
  ///
  /// In ar, this message translates to:
  /// **'كارت أو حساب'**
  String get accountsOverviewAddAccount;

  /// L · with common_gold_badge; Free opens S-68
  ///
  /// In ar, this message translates to:
  /// **'أصل (دهب، شهادة…)'**
  String get accountsOverviewAddAsset;

  /// L · glossary; one figure per currency, no cross-currency sum
  ///
  /// In ar, this message translates to:
  /// **'اللي حيلتك كله'**
  String get accountsOverviewNetWorth;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'عملات تانية'**
  String get accountsOverviewOtherCurrenciesA11y;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كروتك وحساباتك'**
  String get accountsOverviewAccountsTitle;

  /// T · Money tab section
  ///
  /// In ar, this message translates to:
  /// **'حسابات وكروت ديبت'**
  String get accountsGroupBank;

  /// T · Money tab section
  ///
  /// In ar, this message translates to:
  /// **'كروت كريدت وتقسيط'**
  String get accountsGroupCredit;

  /// T · Money tab section
  ///
  /// In ar, this message translates to:
  /// **'محافظ وكروت مسبقة الدفع'**
  String get accountsGroupWallets;

  /// T · Money tab section
  ///
  /// In ar, this message translates to:
  /// **'كاش'**
  String get accountsGroupCash;

  /// C · Money tab toggle chip: sections by account type
  ///
  /// In ar, this message translates to:
  /// **'رتّب حسب النوع'**
  String get accountsGroupToggle;

  /// L · credit row, used and limit
  ///
  /// In ar, this message translates to:
  /// **'مستخدم {used} من {limit}'**
  String accountsOverviewUsedOf(String used, String limit);

  /// S · credit bar semantics
  ///
  /// In ar, this message translates to:
  /// **'مستخدم {percent} من الليميت'**
  String accountsOverviewUsedBarA11y(String percent);

  /// C · credit row, statement due date
  ///
  /// In ar, this message translates to:
  /// **'السداد {date}'**
  String accountsOverviewDueOn(String date);

  /// S · account picker subtitle: account type and currency code
  ///
  /// In ar, this message translates to:
  /// **'{type} · {currency}'**
  String accountsTypeCurrency(String type, String currency);

  /// L · text button, opens S-42
  ///
  /// In ar, this message translates to:
  /// **'قارن'**
  String get accountsOverviewCompare;

  /// C · when = common_date_minutesAgo or a date (FR-ACC-02)
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث {when}'**
  String accountsOverviewAsOf(String when);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'متاح من {limit}'**
  String accountsOverviewCreditAvailable(String limit);

  /// L · count:int, n · multi-currency row (FR-ACC-06)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{وكمان عملة واحدة} =2{وكمان عملتين} few{وكمان {n} عملات} many{وكمان {n} عملة} other{وكمان {n} عملة}}'**
  String accountsOverviewMoreCurrencies(int count, String n);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'بإيدك وبصوتك'**
  String get accountsOverviewCashSub;

  /// C · ignored card (C-07)
  ///
  /// In ar, this message translates to:
  /// **'مش متتبع'**
  String get accountsOverviewNotTracked;

  /// L · row at the end of the list, only when at least one account is hidden. Opens the hidden list (S-40 spec, accounts_hidden_*, §2.12), where each account can be unhidden or opened in S-43 (D-69). Trailing count: accounts_overview_hiddenCount
  ///
  /// In ar, this message translates to:
  /// **'الحسابات المخفية'**
  String get accountsOverviewHiddenEntry;

  /// L · glossary, + common_gold_badge
  ///
  /// In ar, this message translates to:
  /// **'دهبك وشهاداتك'**
  String get accountsOverviewAssetsTitle;

  /// L · text button, opens S-45
  ///
  /// In ar, this message translates to:
  /// **'الأسعار'**
  String get accountsOverviewPrices;

  /// S · locked preview + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'تابع دهبك وشهاداتك وكل أصولك في مكان واحد'**
  String get accountsOverviewAssetsLocked;

  /// L · only when the zakah flag is on
  ///
  /// In ar, this message translates to:
  /// **'الزكاة'**
  String get accountsOverviewZakah;

  /// T · C-28, Rive sleep
  ///
  /// In ar, this message translates to:
  /// **'الحسابات بتظهر لوحدها من رسايل البنك'**
  String get accountsOverviewEmptyTitle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ضيف حساب بإيدك'**
  String get accountsOverviewEmptyAdd;

  /// T · sheet
  ///
  /// In ar, this message translates to:
  /// **'تضيف إيه؟'**
  String get accountsAddTypeTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الكروت بتتضاف لوحدها أول ما توصل رسالة. ضيف بإيدك لو لسه مفيش رسايل.'**
  String get accountsAddTypeInfo;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كريدت كارد'**
  String get accountsAddTypeCredit;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الليميت وميعاد السداد'**
  String get accountsAddTypeCreditSub;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كارت ديبت / حساب بنك'**
  String get accountsAddTypeDebit;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مرتب ومصاريف'**
  String get accountsAddTypeDebitSub;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'محفظة'**
  String get accountsAddTypeWallet;

  /// S · mobile-wallet examples; InstaPay removed because it's a transfer rail (Q-10). Brand names still need OQ-09 clearance
  ///
  /// In ar, this message translates to:
  /// **'فودافون كاش، أورانج كاش، إي آند كاش'**
  String get accountsAddTypeWalletSub;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'حساب بأكتر من عملة'**
  String get accountsAddTypeMulti;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'Wise، Revolut، Payoneer'**
  String get accountsAddTypeMultiSub;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'تقسيط'**
  String get accountsAddTypeBnpl;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'فاليو، سيمبل، كونتكت'**
  String get accountsAddTypeBnplSub;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'من أنهي بنك؟'**
  String get accountsAddBankTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دوّر على بنك…'**
  String get accountsAddBankSearch;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'بنوك مصر'**
  String get accountsAddBankEgypt;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'بنوك برّه وأونلاين'**
  String get accountsAddBankAbroad;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بنكي مش موجود'**
  String get accountsAddBankNotListed;

  /// S · generic parser (FR-PAR-13); no promise
  ///
  /// In ar, this message translates to:
  /// **'ضيفه باسمه، وزغلول هيحاول يفهم رسايله'**
  String get accountsAddBankNotListedSub;

  /// S · + not-listed row
  ///
  /// In ar, this message translates to:
  /// **'مفيش بنك بالاسم ده'**
  String get accountsAddBankNoResults;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار بنك'**
  String get accountsAddBankRequired;

  /// N · success
  ///
  /// In ar, this message translates to:
  /// **'الكارت اتضاف! ✨'**
  String get accountsAddedTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'السداد يوم {day} كل شهر'**
  String accountsAddedDueDay(String day);

  /// S · value shows "—"
  ///
  /// In ar, this message translates to:
  /// **'هيتحدث مع أول رسالة فيها الرصيد المتاح'**
  String get accountsAddedWaitingBalance;

  /// S · S-41 empty state, Rive sleep
  ///
  /// In ar, this message translates to:
  /// **'أول ما توصلك رسالة من {bank} على {last4} هتظهر هنا لوحدها.'**
  String accountsAddedEmptyBody(String bank, String last4);

  /// L · common_gold_badge; Free opens S-68
  ///
  /// In ar, this message translates to:
  /// **'ضيف كشف حساب الكارت'**
  String get accountsAddedImport;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'PDF من تطبيق البنك'**
  String get accountsAddedImportSub;

  /// L · opens S-13 on this card (FR-CARD-05)
  ///
  /// In ar, this message translates to:
  /// **'سجّل حركة بإيدك'**
  String get accountsAddedManual;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'على الكارت ده'**
  String get accountsAddedManualSub;

  /// L · glossary, credit
  ///
  /// In ar, this message translates to:
  /// **'فاضل في الكارت'**
  String get accountsDetailAvailable;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{available} من {limit}'**
  String accountsDetailAvailableOf(String available, String limit);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مستخدم {percent} من الليميت'**
  String accountsDetailLimitUsed(String percent);

  /// L · debit / account
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get accountsDetailBalance;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث {when}'**
  String accountsDetailAsOf(String when);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'هيظهر مع أول رسالة فيها رصيد'**
  String get accountsDetailBalanceUnknown;

  /// L · T-266
  ///
  /// In ar, this message translates to:
  /// **'الحساب المربوط'**
  String get accountsLinkTitle;

  /// S · T-266
  ///
  /// In ar, this message translates to:
  /// **'الكارت ده مش مربوط بحساب'**
  String get accountsLinkNone;

  /// B · T-266
  ///
  /// In ar, this message translates to:
  /// **'اربطه بحساب'**
  String get accountsLinkPick;

  /// B · T-266
  ///
  /// In ar, this message translates to:
  /// **'غيّر'**
  String get accountsLinkChange;

  /// B · T-266
  ///
  /// In ar, this message translates to:
  /// **'فك الربط'**
  String get accountsLinkUnlink;

  /// S · T-266
  ///
  /// In ar, this message translates to:
  /// **'الكارت ده على حسابك في {account}؟'**
  String accountsLinkSuggest(String account);

  /// B · T-266
  ///
  /// In ar, this message translates to:
  /// **'أيوه، اربطه'**
  String get accountsLinkSuggestYes;

  /// T · T-266
  ///
  /// In ar, this message translates to:
  /// **'الكارت ده بيصرف من أنهي حساب؟'**
  String get accountsLinkSheetTitle;

  /// S · T-266
  ///
  /// In ar, this message translates to:
  /// **'صرف الكارت والرصيد اللي في رسايله هيتحسبوا على الحساب ده. مش هنربط حاجة من غير ما تختار.'**
  String get accountsLinkSheetHint;

  /// S · T-266
  ///
  /// In ar, this message translates to:
  /// **'ضيف حساب البنك الأول، وبعدين اربط الكارت بيه.'**
  String get accountsLinkNoTargets;

  /// C · T-266
  ///
  /// In ar, this message translates to:
  /// **'الرصيد على حساب {account}'**
  String accountsLinkBalanceOn(String account);

  /// T · T-266
  ///
  /// In ar, this message translates to:
  /// **'تفك ربط الكارت؟'**
  String get accountsLinkUnlinkTitle;

  /// S · T-266
  ///
  /// In ar, this message translates to:
  /// **'اللي فات هيفضل زي ما هو. من دلوقتي صرف الكارت هيتحسب على الكارت لوحده، ورصيد الحساب مش هيتغير.'**
  String get accountsLinkUnlinkBody;

  /// S · T-266
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نحفظ الربط، جرّب تاني.'**
  String get accountsLinkFailed;

  /// S · T-266 · ACC_LINKED: a merge or retype would break a card link
  ///
  /// In ar, this message translates to:
  /// **'الكارت ده مربوط بحساب، والتغيير ده هيفك الربط. فك ربط الكارت الأول وبعدين جرّب تاني.'**
  String get accountsLinkBlocked;

  /// T · T-266
  ///
  /// In ar, this message translates to:
  /// **'الكروت على الحساب ده'**
  String get accountsCardsOnAccount;

  /// T · T-310 · account detail: this cycle's in / out / left
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get accountsMonthTitle;

  /// L · T-310
  ///
  /// In ar, this message translates to:
  /// **'داخل'**
  String get accountsMonthIn;

  /// L · T-310
  ///
  /// In ar, this message translates to:
  /// **'خارج'**
  String get accountsMonthOut;

  /// L · T-310
  ///
  /// In ar, this message translates to:
  /// **'فاضل'**
  String get accountsMonthLeft;

  /// C · T-310 · under an account on the Money tab: its linked cards
  ///
  /// In ar, this message translates to:
  /// **'بتسحب من الحساب ده'**
  String get accountsCardsDrawFrom;

  /// T · T-310 · Money tab group header per currency
  ///
  /// In ar, this message translates to:
  /// **'{code, select, EGP{بالجنيه} USD{بالدولار} EUR{باليورو} other{بـ{code}}}'**
  String accountsCurrencyGroup(String code);

  /// C · T-310 · 'in <currency>' inside a sentence
  ///
  /// In ar, this message translates to:
  /// **'{code, select, EGP{بالجنيه} USD{بالدولار} EUR{باليورو} other{بـ{code}}}'**
  String accountsCurrencyIs(String code);

  /// S · T-310 · ACC_CURRENCY_MISMATCH: card and account are in different currencies
  ///
  /// In ar, this message translates to:
  /// **'الكارت ده {card} والحساب {account}'**
  String accountsLinkCurrencyMismatch(String card, String account);

  /// B · T-310 · opens the add-account flow with a currency picker
  ///
  /// In ar, this message translates to:
  /// **'ضيف حساب أو كارت بعملة تانية'**
  String get accountsOverviewAddOtherCurrency;

  /// B · T-266
  ///
  /// In ar, this message translates to:
  /// **'حط المبلغ اللي في الحساب دلوقتي'**
  String get accountsSetCurrentAmount;

  /// C · T-266
  ///
  /// In ar, this message translates to:
  /// **'كارت على {account}'**
  String accountsOverviewLinkedTo(String account);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ميعاد السداد {date}'**
  String accountsDetailDue(String date);

  /// L · + period chip common_period_*
  ///
  /// In ar, this message translates to:
  /// **'صرفت'**
  String get accountsDetailSpent;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'توزيع الصرف على التصنيفات'**
  String get accountsDetailDonutA11y;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'أكتر أماكن صرفت فيها'**
  String get accountsDetailTopMerchants;

  /// L · subtitle common_period_lastMonths
  ///
  /// In ar, this message translates to:
  /// **'الصرف شهر بشهر'**
  String get accountsDetailTrend;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دخل ومرتجعات'**
  String get accountsDetailIncomeRefunds;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'آخر الحركات'**
  String get accountsDetailRecent;

  /// L · sets the card filter, opens S-11
  ///
  /// In ar, this message translates to:
  /// **'كل حركات الكارت'**
  String get accountsDetailAllTransactions;

  /// L · value lists common_channel_*Short + ✓/✗, opens S-62
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيقرا إيه'**
  String get accountsDetailCapture;

  /// L · ⋮ menu
  ///
  /// In ar, this message translates to:
  /// **'زغلول يقرا إيه من الكارت'**
  String get accountsDetailMenuCapture;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ادمجه مع كارت تاني'**
  String get accountsDetailMenuMerge;

  /// L · D-100 (2): hidden = excluded from totals
  ///
  /// In ar, this message translates to:
  /// **'اخفي الحساب'**
  String get accountsDetailMenuHide;

  /// S · Rive sleep
  ///
  /// In ar, this message translates to:
  /// **'مفيش صرف على الكارت ده في الفترة دي'**
  String get accountsDetailEmpty;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'{platform, select, ios{مش متتبع: الرسايل وApple Pay مقفولين للكارت ده} other{مش متتبع: الرسايل والإشعارات مقفولة للكارت ده}}'**
  String accountsDetailIgnoredBanner(String platform);

  /// B · Android then offers capture_rescanOffer_*
  ///
  /// In ar, this message translates to:
  /// **'تابعه تاني'**
  String get accountsDetailTrackAgain;

  /// N · D-100 (2)
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مش بيتحسب: حركاته مش داخلة في أرقامك ولا ميزانيتك ولا شارتاتك.'**
  String get accountsDetailExcludedBanner;

  /// B · D-100 (2)
  ///
  /// In ar, this message translates to:
  /// **'ده بتاعي'**
  String get accountsDetailInclude;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'مقارنة الكروت'**
  String get accountsCompareTitle;

  /// L · same currency only
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get accountsCompareTotal;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اختار الكروت'**
  String get accountsCompareChoose;

  /// S · count:int = 6 (UX-A-03), n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تقدر تختار كارت واحد} =2{تقدر تختار لحد كارتين} few{تقدر تختار لحد {n} كروت} many{تقدر تختار لحد {n} كارت} other{تقدر تختار لحد {n} كارت}}'**
  String accountsCompareMax(int count, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الكروت اللي بعملة تانية بتظهر لما تختار عملتها'**
  String get accountsCompareOtherCurrency;

  /// S · C-28
  ///
  /// In ar, this message translates to:
  /// **'المقارنة محتاجة كارتين على الأقل فيهم صرف'**
  String get accountsCompareEmpty;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'{category}، {card}: {amount}'**
  String accountsCompareCellA11y(String amount, String card, String category);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الكارت'**
  String get accountsEditTitleEdit;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'كارت جديد'**
  String get accountsEditTitleNew;

  /// L · 1–30, unique
  ///
  /// In ar, this message translates to:
  /// **'اسم الكارت'**
  String get accountsEditName;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'البنك'**
  String get accountsEditBank;

  /// L · read-only when auto-created
  ///
  /// In ar, this message translates to:
  /// **'اتعرف من الرسايل'**
  String get accountsEditBankAuto;

  /// L · LTR input, Western digits shown
  ///
  /// In ar, this message translates to:
  /// **'آخر أربع أرقام'**
  String get accountsEditLast4;

  /// S · sample = a synthetic pattern from the institution template, e.g. 1234 (never a real SMS)
  ///
  /// In ar, this message translates to:
  /// **'في الرسالة بيبان كده: «{sample}»، عشان زغلول يعرف الكارت.'**
  String accountsEditLast4Hint(String sample);

  /// L · common_accountType_*
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get accountsEditType;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get accountsEditCurrency;

  /// L · multi-currency
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة'**
  String get accountsEditBalances;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ضيف عملة'**
  String get accountsEditAddCurrency;

  /// L · credit only, ≥ 0
  ///
  /// In ar, this message translates to:
  /// **'الليميت'**
  String get accountsEditLimit;

  /// L · credit only, 1–31
  ///
  /// In ar, this message translates to:
  /// **'يوم السداد'**
  String get accountsEditDueDay;

  /// S · count:int (default 3, BR-SUB-03), n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{هفكرك يوم السداد نفسه.} =1{هفكرك قبل ميعاد السداد بيوم.} =2{هفكرك قبل ميعاد السداد بيومين.} few{هفكرك قبل ميعاد السداد بـ {n} أيام.} many{هفكرك قبل ميعاد السداد بـ {n} يوم.} other{هفكرك قبل ميعاد السداد بـ {n} يوم.}}'**
  String accountsEditDueReminder(int count, String n);

  /// T · section heading, create mode inline toggles (common_channel_*)
  ///
  /// In ar, this message translates to:
  /// **'زغلول يقرا إيه من الكارت ده؟'**
  String get accountsEditCaptureTitle;

  /// L · edit mode, opens S-62
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيقرا إيه'**
  String get accountsEditCaptureLink;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ادمجه مع كارت تاني'**
  String get accountsEditMerge;

  /// L · switch
  ///
  /// In ar, this message translates to:
  /// **'اخفي الحساب ده'**
  String get accountsEditHide;

  /// S · D-100 (2)
  ///
  /// In ar, this message translates to:
  /// **'مش هيظهر في القوايم، وحركاته مش هتتحسب في الأرقام والميزانية والشارتات. اقفل الزرار ده وهترجع تتحسب.'**
  String get accountsEditHideHint;

  /// N + common_action_undo · D-100 (2)
  ///
  /// In ar, this message translates to:
  /// **'الحساب اتخفى. حركاته مش بتتحسب دلوقتي.'**
  String get accountsEditHidden;

  /// T · T-311
  ///
  /// In ar, this message translates to:
  /// **'راجع حساباتك وكروتك'**
  String get accountReviewTitle;

  /// L · step progress, digits rendered by the caller
  ///
  /// In ar, this message translates to:
  /// **'{current} من {total}'**
  String accountReviewProgress(String current, String total);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ده اللي لقيته في رسايلك. راجعه معايا في ثواني.'**
  String get accountReviewIntro;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه مفيش حركات} =1{حركة واحدة · آخر واحدة {date}} =2{حركتين · آخر واحدة {date}} few{{n} حركات · آخر واحدة {date}} many{{n} حركة · آخر واحدة {date}} other{{n} حركة · آخر واحدة {date}}}'**
  String accountReviewActivity(int count, String n, String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get accountReviewTypeLabel;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get accountReviewCurrencyLabel;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'جنيه'**
  String get accountReviewCurrencyEgp;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'دولار'**
  String get accountReviewCurrencyUsd;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'عملة تانية'**
  String get accountReviewCurrencyOther;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'اختار العملة'**
  String get accountReviewCurrencyPickTitle;

  /// H
  ///
  /// In ar, this message translates to:
  /// **'العملة مقفولة هنا لأن الحساب ليه حد ائتماني أو مربوط بكارت.'**
  String get accountReviewCurrencyLocked;

  /// N · cur = ISO code when there is one foreign currency, else other
  ///
  /// In ar, this message translates to:
  /// **'مشترياته {cur, select, USD{بالدولار} EUR{باليورو} other{بعملة تانية}} هتتحسب بالجنيه لأن الكارت جنيه.'**
  String accountReviewForeignNote(String cur);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الكارت ده بيصرف من أنهي حساب؟'**
  String get accountReviewLinkTitle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'مش مربوط'**
  String get accountReviewLinkNone;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'مقترح'**
  String get accountReviewLinkSuggested;

  /// H
  ///
  /// In ar, this message translates to:
  /// **'مش هنربطه غير لما تختار وتدوس «تمام، اللي بعده».'**
  String get accountReviewLinkHint;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get accountReviewNameLabel;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم للحساب.'**
  String get accountReviewNameError;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'تمام، اللي بعده'**
  String get accountReviewNext;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'تمام، خلصت'**
  String get accountReviewFinish;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ده مش بتاعي'**
  String get accountReviewNotMine;

  /// N + common_action_undo · D-69
  ///
  /// In ar, this message translates to:
  /// **'تمام، مش هنحسب معاملات الكارت ده في مصاريفك. تقدر ترجعه من الحسابات.'**
  String get accountReviewNotMineDone;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أحفظ. جرّب تاني، واللي كتبته لسه موجود.'**
  String get accountReviewSaveFailed;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'مينفعش تغيّر عملة الحساب ده لأنه ليه حد ائتمان أو متربط بكارت.'**
  String get accountReviewCurrencyBlocked;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'الكارت والحساب اللي بيصرف منه لازم يكونوا بنفس العملة.'**
  String get accountReviewCurrencyMismatch;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مبقاش موجود (اتدمج أو اتشال). كمّل على اللي بعده.'**
  String get accountReviewGone;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مربوط بكارت. فك الربط الأول وبعدين غيّر النوع.'**
  String get accountReviewLinkedBlocked;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'نغيّر العملة؟'**
  String get accountReviewCurrencyConfirmTitle;

  /// D · from/to = currency codes
  ///
  /// In ar, this message translates to:
  /// **'حركاته القديمة هتفضل بـ{from} زي ما هي، ومفيش حاجة هتتحوّل. من دلوقتي الحساب ده بيتحسب بـ{to}.'**
  String accountReviewCurrencyConfirmBody(String from, String to);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'أيوه، غيّر'**
  String get accountReviewCurrencyConfirmYes;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'خلصنا!'**
  String get accountReviewDoneTitle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'كل حساباتك وكروتك اتراجعت.'**
  String get accountReviewDoneBody;

  /// B · Money tab
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فيه حساب أو كارت محتاج مراجعة} =2{فيه حسابين أو كروتين محتاجين مراجعة} few{فيه {n} حسابات وكروت محتاجة مراجعة} many{فيه {n} حساب وكارت محتاجين مراجعة} other{فيه {n} حساب وكارت محتاجين مراجعة}}'**
  String accountReviewBanner(int count, String n);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'راجعهم'**
  String get accountReviewBannerAction;

  /// B · Home
  ///
  /// In ar, this message translates to:
  /// **'لقيت حسابات وكروت جديدة. تراجعهم معايا واحد واحد؟'**
  String get accountReviewHomeTip;

  /// B · S-06
  ///
  /// In ar, this message translates to:
  /// **'راجع حساباتك واحد واحد'**
  String get accountReviewScanButton;

  /// S · same bank + last-4
  ///
  /// In ar, this message translates to:
  /// **'الكارت ده موجود، افتحه؟'**
  String get accountsEditDuplicate;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'افتحه'**
  String get accountsEditOpenExisting;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الليميت ميكونش بالسالب'**
  String get accountsEditErrorLimit;

  /// S · min = 1, max = 31
  ///
  /// In ar, this message translates to:
  /// **'اختار يوم من {min} لـ {max}'**
  String accountsEditErrorDueDay(String max, String min);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'اتحفظ ✓'**
  String get accountsEditSaved;

  /// T · toast after saving a transaction (T-295)
  ///
  /// In ar, this message translates to:
  /// **'اتسجلت!'**
  String get savedToastTitle;

  /// T · category:String, amount:String (own currency)
  ///
  /// In ar, this message translates to:
  /// **'فاضلك في {category} {amount}'**
  String savedToastBudgetLeft(String category, String amount);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تدمجه مع أنهي كارت؟'**
  String get accountsMergePickTitle;

  /// T · count:int, n · see Q-12
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{تدمج {fromCard} في {toCard}؟} =1{تنقل حركة واحدة من {fromCard} لـ {toCard}؟} =2{تنقل حركتين من {fromCard} لـ {toCard}؟} few{تنقل {n} حركات من {fromCard} لـ {toCard}؟} many{تنقل {n} حركة من {fromCard} لـ {toCard}؟} other{تنقل {n} حركة من {fromCard} لـ {toCard}؟}}'**
  String accountsMergeConfirmTitle(
    int count,
    String fromCard,
    String n,
    String toCard,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الكارتين هيبقوا كارت واحد.'**
  String get accountsMergeConfirmBody;

  /// L · checkbox (EC-60)
  ///
  /// In ar, this message translates to:
  /// **'انقل إعدادات القراية كمان'**
  String get accountsMergeCopyCapture;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ادمج'**
  String get accountsMergeConfirm;

  /// S · warning dialog
  ///
  /// In ar, this message translates to:
  /// **'الكارتين من بنكين مختلفين. متأكد إنهم نفس الكارت؟'**
  String get accountsMergeDifferentBank;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'أيوه، ادمج'**
  String get accountsMergeDifferentBankConfirm;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مينفعش تدمج الكارت في نفسه'**
  String get accountsMergeErrorSelf;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'اتدمجوا ✓'**
  String get accountsMergeDone;

  /// T · glossary
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيقرا منين'**
  String get captureSettingsTitle;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'المصادر'**
  String get captureSettingsSources;

  /// C · Android permission granted
  ///
  /// In ar, this message translates to:
  /// **'شغال'**
  String get captureSettingsOn;

  /// C · + common_action_fix when a permission is revoked
  ///
  /// In ar, this message translates to:
  /// **'مقفول'**
  String get captureSettingsOff;

  /// C · iOS Apple Pay / Shortcuts row when the setup checker passes (F-5b)
  ///
  /// In ar, this message translates to:
  /// **'شغال'**
  String get captureSettingsActive;

  /// C · iOS checker can't tell (FR-ING-I-07). Never shown as a failure; + capture_settings_checkSetup
  ///
  /// In ar, this message translates to:
  /// **'لسه مش متأكدين'**
  String get captureSettingsUnknown;

  /// C · iOS SMS row subtitle
  ///
  /// In ar, this message translates to:
  /// **'عن طريق الاختصارات'**
  String get captureSettingsSmsIos;

  /// B · iOS, opens S-03 step 2
  ///
  /// In ar, this message translates to:
  /// **'اتأكد من الإعداد'**
  String get captureSettingsCheckSetup;

  /// L · opens capture_shareHow_*
  ///
  /// In ar, this message translates to:
  /// **'ابعت أو الزق رسالة'**
  String get captureSettingsShare;

  /// L · section (FR-CAP-06)
  ///
  /// In ar, this message translates to:
  /// **'مش متتبعين'**
  String get captureSettingsNotTracked;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'كل كروتك متتبعة'**
  String get captureSettingsNotTrackedEmpty;

  /// L · channels = list of common_channel_*Short joined by the locale's list format. Row title = card or bank. + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'{channels} مقفولة'**
  String captureSettingsIgnoredChannels(String channels);

  /// L · FR-CAP-03
  ///
  /// In ar, this message translates to:
  /// **'متتابعش كارت أو بنك'**
  String get captureSettingsAddIgnore;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'أدوات'**
  String get captureSettingsTools;

  /// L · Android
  ///
  /// In ar, this message translates to:
  /// **'دوّر في الرسايل القديمة تاني'**
  String get captureSettingsRescan;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'البنوك اللي زغلول بيفهمها'**
  String get captureSettingsBanks;

  /// L · opens ingestion_requestBank_*
  ///
  /// In ar, this message translates to:
  /// **'اطلب دعم بنكك'**
  String get captureSettingsRequestBank;

  /// L · common_gold_badge; Free opens S-68
  ///
  /// In ar, this message translates to:
  /// **'قوالب رسايل خاصة بيك'**
  String get captureSettingsTemplates;

  /// N · Android SPOOL_DECRYPT_FAILED
  ///
  /// In ar, this message translates to:
  /// **'في رسايل مقدرتش أقراها. دوّر في الرسايل تاني عشان ميفوتكش حاجة.'**
  String get captureSettingsUnreadable;

  /// T · sheet
  ///
  /// In ar, this message translates to:
  /// **'متتابعش كارت أو بنك'**
  String get captureIgnoreTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'البنك'**
  String get captureIgnoreBank;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'آخر أربع أرقام (اختياري)'**
  String get captureIgnoreLast4;

  /// S · FR-CAP-05
  ///
  /// In ar, this message translates to:
  /// **'سيبه فاضي عشان تبطّل تتابع البنك كله'**
  String get captureIgnoreLast4Hint;

  /// L · common_channel_* checkboxes
  ///
  /// In ar, this message translates to:
  /// **'متقراش من:'**
  String get captureIgnoreChannels;

  /// S · BR-CAP-01; spec wording (screens/70). It doesn't claim "won't look", because the institution and card are identified in memory before the message is discarded (F-4)
  ///
  /// In ar, this message translates to:
  /// **'اللي تقفله، زغلول هيتجاهل رسايله ومش هيحفظ منها حاجة.'**
  String get captureIgnorePrivacy;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار البنك'**
  String get captureIgnoreErrorBank;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار مصدر واحد على الأقل'**
  String get captureIgnoreErrorChannel;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'سيبه فاضي أو اكتب أربع أرقام'**
  String get captureIgnoreErrorLast4;

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'تمام، مش هتابعه'**
  String get captureIgnoreSaved;

  /// T · FR-CAP-07
  ///
  /// In ar, this message translates to:
  /// **'دوّر في الرسايل القديمة'**
  String get captureRescanTitle;

  /// L · options common_period_lastMonths 6–24 (A-11)
  ///
  /// In ar, this message translates to:
  /// **'لحد إمتى؟'**
  String get captureRescanDepth;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get captureRescanStart;

  /// L · count:int, n · Rive scanning, C-27 with cancel
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{بدوّر…} =1{بدوّر… لقيت حركة جديدة} =2{بدوّر… لقيت حركتين جداد} few{بدوّر… لقيت {n} حركات جديدة} many{بدوّر… لقيت {n} حركة جديدة} other{بدوّر… لقيت {n} حركة جديدة}}'**
  String captureRescanRunning(int count, String n);

  /// No description provided for @workingBirdA11y.
  ///
  /// In ar, this message translates to:
  /// **'زغلول شغال على الموضوع'**
  String get workingBirdA11y;

  /// No description provided for @workingBirdFailedA11y.
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيقولك حصلت مشكلة'**
  String get workingBirdFailedA11y;

  /// N · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{ملقيتش حركات جديدة ✓} =1{ضفت حركة جديدة ✓} =2{ضفت حركتين جداد ✓} few{ضفت {n} حركات جديدة ✓} many{ضفت {n} حركة جديدة ✓} other{ضفت {n} حركة جديدة ✓}}'**
  String captureRescanDone(int count, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اللي اتسجل قبل كده مش هيتكرر'**
  String get captureRescanNoDuplicates;

  /// T · after un-ignoring (Android)
  ///
  /// In ar, this message translates to:
  /// **'أدوّر في الرسايل القديمة على حركات {card}؟'**
  String captureRescanOfferTitle(String card);

  /// S · BR-CAP-04
  ///
  /// In ar, this message translates to:
  /// **'الرسايل اللي اتقفلت قبل كده متحفظتش، بس ممكن ألاقيها لسه في صندوق الرسايل.'**
  String get captureRescanOfferBody;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'دوّر'**
  String get captureRescanOfferYes;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'البنوك اللي زغلول بيفهمها'**
  String get captureBanksTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دوّر على بنك…'**
  String get captureBanksSearch;

  /// S · + capture_settings_requestBank
  ///
  /// In ar, this message translates to:
  /// **'مفيش بنك بالاسم ده'**
  String get captureBanksNoResults;

  /// L · per-bank line on both platforms. channels = common_channel_*Short from the registry (F-5c)
  ///
  /// In ar, this message translates to:
  /// **'بيتسجل من: {channels}'**
  String captureBanksChannels(String channels);

  /// S · FR-ING-I-08. Statements are Gold (FR-EXP-04/06), so the copy says so (F-8)
  ///
  /// In ar, this message translates to:
  /// **'على الآيفون، {bank} بيتسجل من Apple Pay والسكرين شوت، وكشوف الحساب مع جولد. الآيفون مش بيسمح لزغلول يقرا إشعارات التطبيقات التانية.'**
  String captureBanksIosNote(String bank);

  /// T · shared by S-02 and S-61
  ///
  /// In ar, this message translates to:
  /// **'إزاي تبعت رسالة لزغلول'**
  String get captureShareHowTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'افتح رسالة البنك في تطبيق الرسايل'**
  String get captureShareHowStep1;

  /// S · OS labels may differ, see Q-04
  ///
  /// In ar, this message translates to:
  /// **'دوس عليها شوية واختار «مشاركة» أو «نسخ»'**
  String get captureShareHowStep2;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار زغلول، أو افتح زغلول والزقها'**
  String get captureShareHowStep3;

  /// S · FR-ING-A-04
  ///
  /// In ar, this message translates to:
  /// **'هتشوفها قبل ما تتسجل.'**
  String get captureShareHowNote;

  /// T · sheet; switches use common_channel_*
  ///
  /// In ar, this message translates to:
  /// **'زغلول يقرا إيه من {card}؟'**
  String captureCardControlsTitle(String card);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار براحتك، وتقدر تغير في أي وقت'**
  String get captureCardControlsSubtitle;

  /// L · switch subtitle
  ///
  /// In ar, this message translates to:
  /// **'عن طريق اختصارات الآيفون'**
  String get captureCardControlsSmsIos;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الدفع بالموبايل'**
  String get captureCardControlsApplePaySub;

  /// S · BR-CAP-01; spec wording (screens/70:60-61) (F-4)
  ///
  /// In ar, this message translates to:
  /// **'لما تقفل حاجة هنا، رسايل الكارت ده هتتجاهل ومش هتتحفظ.'**
  String get captureCardControlsInfo;

  /// T · last channel switched off (FR-CAP-04). Serious, no emoji
  ///
  /// In ar, this message translates to:
  /// **'تبطّل تتابع {card}؟'**
  String captureStopTrackingTitle(String card);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الحركات اللي اتسجلت قبل كده:'**
  String get captureStopTrackingExisting;

  /// L · radio, default
  ///
  /// In ar, this message translates to:
  /// **'سيبهم زي ما هم'**
  String get captureStopTrackingKeep;

  /// L · radio; count:int, n · hidden when the card has no transactions (§0.4)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{امسح حركة واحدة} =2{امسح الحركتين} few{امسح الـ {n} حركات} many{امسح الـ {n} حركة} other{امسح الـ {n} حركة}}'**
  String captureStopTrackingDelete(int count, String n);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'بطّل المتابعة'**
  String get captureStopTrackingConfirm;

  /// T · count:int, n · second confirmation
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تمسح حركة واحدة نهائي؟} =2{تمسح الحركتين نهائي؟} few{تمسح {n} حركات نهائي؟} many{تمسح {n} حركة نهائي؟} other{تمسح {n} حركة نهائي؟}}'**
  String captureStopTrackingDeleteTitle(int count, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش رجوع. الحركات دي هتتمسح من الموبايل وكل الأرقام هتتحدث.'**
  String get captureStopTrackingDeleteBody;

  /// B · destructive
  ///
  /// In ar, this message translates to:
  /// **'امسح نهائي'**
  String get captureStopTrackingDeleteConfirm;

  /// N + common_action_undo (restores the switches only; deleted data stays deleted)
  ///
  /// In ar, this message translates to:
  /// **'مش هتابع {card} تاني'**
  String captureStopTrackingDone(String card);

  /// B · S-31 and S-32 fallback
  ///
  /// In ar, this message translates to:
  /// **'اكتبها بإيدك'**
  String get commonActionTypeInstead;

  /// C · n = grams, up to three decimals (FR-WLT-02)
  ///
  /// In ar, this message translates to:
  /// **'{n} جرام'**
  String commonUnitGrams(String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} في الشهر'**
  String commonUnitPerMonth(String amount);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} في السنة'**
  String commonUnitPerYear(String amount);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{amount} في اليوم'**
  String commonUnitPerDay(String amount);

  /// C · count:int, n · inserted into sentences as {visits}
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{زيارة واحدة} =2{زيارتين} few{{n} زيارات} many{{n} زيارة} other{{n} زيارة}}'**
  String commonUnitVisits(int count, String n);

  /// C · count:int, n · inserted as {orders}
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{أوردر واحد} =2{أوردرين} few{{n} أوردرات} many{{n} أوردر} other{{n} أوردر}}'**
  String commonUnitOrders(int count, String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كل أسبوع'**
  String get commonCadenceWeekly;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كل شهر'**
  String get commonCadenceMonthly;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كل تلات شهور'**
  String get commonCadenceQuarterly;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كل ستة شهور'**
  String get commonCadenceSemiannual;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كل سنة'**
  String get commonCadenceYearly;

  /// C · asset type (FR-WLT-02)
  ///
  /// In ar, this message translates to:
  /// **'دهب'**
  String get commonAssetTypeGold;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'شهادة بنك'**
  String get commonAssetTypeCertificate;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كاش بعملة'**
  String get commonAssetTypeForeignCash;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'أسهم وصناديق'**
  String get commonAssetTypeStocks;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'عقار'**
  String get commonAssetTypeProperty;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'عربية'**
  String get commonAssetTypeCar;

  /// C · karat = 24, 21 or 18 from the digits layer
  ///
  /// In ar, this message translates to:
  /// **'عيار {karat}'**
  String commonKaratLabel(String karat);

  /// C · the gold pound
  ///
  /// In ar, this message translates to:
  /// **'جنيه دهب'**
  String get commonKaratCoin;

  /// M · Rive tap
  ///
  /// In ar, this message translates to:
  /// **'عايز تعرف فلوسك راحت فين؟ افتح الحسبة'**
  String get mascotTapLine9;

  /// M · Rive tap
  ///
  /// In ar, this message translates to:
  /// **'أنا بحسب والدهب بيلمع، وإنت بتحوّش'**
  String get mascotTapLine10;

  /// Payday sheet title (T-294)
  ///
  /// In ar, this message translates to:
  /// **'وصل المرتب!'**
  String get paydaySheetTitle;

  /// Payday sheet amount, in the salary's own currency
  ///
  /// In ar, this message translates to:
  /// **'+{amount}'**
  String paydaySheetAmount(String amount);

  /// Payday sheet line, shown only with an EGP cycle and a per-day figure
  ///
  /// In ar, this message translates to:
  /// **'زغلول حسبها: تقدر تصرف حوالي {perDay} في اليوم لحد المرتب الجاي.'**
  String paydaySheetPerDay(String perDay);

  /// Payday sheet button, opens the budget
  ///
  /// In ar, this message translates to:
  /// **'خطّط الشهر'**
  String get paydaySheetPlan;

  /// Payday sheet button, closes
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get paydaySheetDone;

  /// Screen-reader label of the payday sheet header
  ///
  /// In ar, this message translates to:
  /// **'وصل المرتب، {amount}'**
  String paydaySheetA11y(String amount);

  /// No description provided for @mascotTipUseScan.
  ///
  /// In ar, this message translates to:
  /// **'عندك فاتورة ورق؟ صوّرها من زرار الإضافة وأنا أقرا المبلغ والمحل 📸'**
  String get mascotTipUseScan;

  /// No description provided for @mascotTipUseShare.
  ///
  /// In ar, this message translates to:
  /// **'شفت إيصال أو سكرين شوت؟ شاركه لزغلول من قايمة المشاركة وأنا أكمّل'**
  String get mascotTipUseShare;

  /// No description provided for @mascotTipUseSay.
  ///
  /// In ar, this message translates to:
  /// **'زهقت من الكتابة؟ دوس إضافة واختار «قول» واحكيلي صرفت إيه 🎤'**
  String get mascotTipUseSay;

  /// No description provided for @mascotTipUseLinkCard.
  ///
  /// In ar, this message translates to:
  /// **'اربط كارت الخصم بحسابه، ومشترياتك بالكارت تتخصم من رصيد الحساب مرة واحدة'**
  String get mascotTipUseLinkCard;

  /// No description provided for @mascotTipUsePayday.
  ///
  /// In ar, this message translates to:
  /// **'قبضك مش أول الشهر؟ حدد يوم القبض وأنا أظبطلك الشهر على المرتب'**
  String get mascotTipUsePayday;

  /// No description provided for @mascotTipUseStatement.
  ///
  /// In ar, this message translates to:
  /// **'عندك كشف حساب من البنك؟ ضيفه وأنا أقراه وأرجّع الشهور اللي فاتت (CIB وNBE ومصر وQNB)'**
  String get mascotTipUseStatement;

  /// No description provided for @mascotTipUseReview.
  ///
  /// In ar, this message translates to:
  /// **'فيه حركات مستنية رأيك؟ في المراجعة تختار: سيبها، عدّل، أو تجاهل 👀'**
  String get mascotTipUseReview;

  /// No description provided for @mascotTipUseSearchPerson.
  ///
  /// In ar, this message translates to:
  /// **'بتدوّر على تحويل إنستاباي؟ اكتب اسم الشخص في البحث وهتلاقيه'**
  String get mascotTipUseSearchPerson;

  /// No description provided for @mascotTipUseHide.
  ///
  /// In ar, this message translates to:
  /// **'فيه حد جنبك؟ دوس على العين فوق وأخبّي الأرقام في ثانية 🙈'**
  String get mascotTipUseHide;

  /// No description provided for @mascotTipUseBudget.
  ///
  /// In ar, this message translates to:
  /// **'حط ميزانية لكل تصنيف، وأنا أقولك فاضل منها كام'**
  String get mascotTipUseBudget;

  /// No description provided for @mascotTipUseSalary.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مرتبك مرة، وأنا أعرف إمتى نزل وأحسب الشهر من يوم القبض'**
  String get mascotTipUseSalary;

  /// No description provided for @mascotTipUseAsk.
  ///
  /// In ar, this message translates to:
  /// **'اسألني من تبويب زغلول: «صرفت كام على الأكل الشهر ده؟» وأنا أجاوب'**
  String get mascotTipUseAsk;

  /// No description provided for @mascotTipUseDue.
  ///
  /// In ar, this message translates to:
  /// **'كارت ائتمان؟ قولي الحد وميعاد السداد وأنا أفكّرك قبلها بكام يوم'**
  String get mascotTipUseDue;

  /// No description provided for @mascotTipUseInsights.
  ///
  /// In ar, this message translates to:
  /// **'عايز تعرف فلوسك بتروح فين؟ افتح «الحسبة» وشوف الشارتات 📊'**
  String get mascotTipUseInsights;

  /// No description provided for @mascotTipSmartAsk.
  ///
  /// In ar, this message translates to:
  /// **'اسألني بالمصري: «صرفت كام على الأكل الشهر ده؟» وهجاوبك من حركاتك على موبايلك'**
  String get mascotTipSmartAsk;

  /// No description provided for @mascotTipSmartVoice.
  ///
  /// In ar, this message translates to:
  /// **'بفهم المصري! قول «دفعت مية وخمسين خضار وخمسة وأربعين قهوة» وأسجّلهم اتنين 🎤'**
  String get mascotTipSmartVoice;

  /// No description provided for @mascotTipSmartSms.
  ///
  /// In ar, this message translates to:
  /// **'لما رسالة البنك توصلني بقراها وأسجل الحركة لوحدي، وبياناتك مابتطلعش من موبايلك'**
  String get mascotTipSmartSms;

  /// No description provided for @mascotTipSmartCategory.
  ///
  /// In ar, this message translates to:
  /// **'كل مرة بتغيّر تصنيف محل، أحفظها وأعملها لوحدي المرة الجاية'**
  String get mascotTipSmartCategory;

  /// No description provided for @mascotTipSmartDue.
  ///
  /// In ar, this message translates to:
  /// **'لو رسالة الكارت فيها ميعاد سداد، أفكّرك قبله من غير ما تكتب حاجة'**
  String get mascotTipSmartDue;

  /// No description provided for @mascotTipSmartPayday.
  ///
  /// In ar, this message translates to:
  /// **'لما المرتب ينزل أعرفه وأظبط شهرك عليه، وأقولك مبروك 🎉'**
  String get mascotTipSmartPayday;

  /// No description provided for @mascotTipSmartDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'لو نفس الخصم جه مرتين في دقايق، أنبهك قبل ما يتحسب مرتين'**
  String get mascotTipSmartDuplicate;

  /// No description provided for @mascotTipSmartReceipt.
  ///
  /// In ar, this message translates to:
  /// **'بقرا الفاتورة المصورة: المحل والمبلغ والتاريخ، وانت بس تتأكد 👌'**
  String get mascotTipSmartReceipt;

  /// No description provided for @mascotTipSmartInstapay.
  ///
  /// In ar, this message translates to:
  /// **'تحويلات إنستاباي بتظهر باسم الشخص، فتعرف مين خد وجاب من مين بسهولة'**
  String get mascotTipSmartInstapay;

  /// No description provided for @mascotTipSmartTransfer.
  ///
  /// In ar, this message translates to:
  /// **'لو نقلت فلوس من حساب لحساب تاني بتوعك، ببقى عارف إنها مش صرف 👌'**
  String get mascotTipSmartTransfer;

  /// No description provided for @mascotTipHabitCoffee.
  ///
  /// In ar, this message translates to:
  /// **'القهوة الصغيرة بتكبر في آخر الشهر. مش بقول حاجة، بس بحسب ☕'**
  String get mascotTipHabitCoffee;

  /// No description provided for @mascotTipHabitPigeon.
  ///
  /// In ar, this message translates to:
  /// **'أنا حمامة بحب الحبوب، وإنت بتحب الدليفري. كل واحد فينا له نقطة ضعف 😄'**
  String get mascotTipHabitPigeon;

  /// No description provided for @mascotTipHabitCheck.
  ///
  /// In ar, this message translates to:
  /// **'دقيقة في اليوم تبص فيها على صرفك، أحسن من ساعة في آخر الشهر'**
  String get mascotTipHabitCheck;

  /// No description provided for @mascotTipHabitSale.
  ///
  /// In ar, this message translates to:
  /// **'الخصم الكبير مش توفير لو ماكنتش ناوي تشتري أصلاً 😉'**
  String get mascotTipHabitSale;

  /// No description provided for @mascotTipHabitSmall.
  ///
  /// In ar, this message translates to:
  /// **'القرش بيجيب القرش، والجنيه بيجيب ريشة جديدة لزغلول 🪶'**
  String get mascotTipHabitSmall;

  /// No description provided for @mascotTipHabitWait.
  ///
  /// In ar, this message translates to:
  /// **'استنى يوم قبل أي حاجة نفسك فيها. لو لسه عايزها، ألف هنا 🛍️'**
  String get mascotTipHabitWait;

  /// No description provided for @mascotTipHabitTreat.
  ///
  /// In ar, this message translates to:
  /// **'مسموح تدلع نفسك، المهم يبقى بحساب وماحدش يزعل 😄'**
  String get mascotTipHabitTreat;

  /// No description provided for @mascotTipHabitSubs.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكات كتير في الشهر؟ بص عليها كل فترة، يمكن فيه واحد نسيته 👀'**
  String get mascotTipHabitSubs;

  /// No description provided for @mascotTipShowMe.
  ///
  /// In ar, this message translates to:
  /// **'وريني'**
  String get mascotTipShowMe;

  /// C · C-35 segment 1
  ///
  /// In ar, this message translates to:
  /// **'الشارتات'**
  String get insightsTabsCharts;

  /// C · segment 2
  ///
  /// In ar, this message translates to:
  /// **'الميزانية'**
  String get insightsTabsBudget;

  /// C · segment 3
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get insightsTabsBills;

  /// T · period sheet. Items use common_period_*; Apply uses common_action_done
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get insightsPeriodTitle;

  /// L · custom range
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get insightsPeriodStart;

  /// L · custom range. Validation: common_validation_dateRange
  ///
  /// In ar, this message translates to:
  /// **'لحد'**
  String get insightsPeriodEnd;

  /// L · filter context line under each chart title (C-13). period = common_period_* or common_date_range
  ///
  /// In ar, this message translates to:
  /// **'{cards} · {currency} · {period}'**
  String insightsChartsContext(String cards, String currency, String period);

  /// B · the FR-CHT-03 name. Also the S-21 button
  ///
  /// In ar, this message translates to:
  /// **'اشرحلي'**
  String get insightsChartsExplain;

  /// S · C-13 locked, blurred preview + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'شوف الشارت كله مع جولد'**
  String get insightsChartsLockedSub;

  /// S · C-13 empty (EC-23)
  ///
  /// In ar, this message translates to:
  /// **'هيشتغل بعد أول شهر كامل'**
  String get insightsChartsEmptyCycle;

  /// S · charts 8 and 11 when they have nothing to show
  ///
  /// In ar, this message translates to:
  /// **'ضيف حسابات أو أصول علشان الشارت ده يشتغل'**
  String get insightsChartsEmptyNetWorth;

  /// B · opens S-40
  ///
  /// In ar, this message translates to:
  /// **'افتح فلوسي'**
  String get insightsChartsEmptyNetWorthAction;

  /// S · plus common_action_clearFilter
  ///
  /// In ar, this message translates to:
  /// **'مفيش بيانات للفلتر ده في الفترة دي'**
  String get insightsChartsEmptyFilter;

  /// S · C-29 inline; plus common_action_tryAgain
  ///
  /// In ar, this message translates to:
  /// **'الشارت ده مفتحش. باقي الشارتات تمام.'**
  String get insightsChartsCardError;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'بحمّل الشارتات'**
  String get insightsChartsLoadingA11y;

  /// T-223: net worth thin state, today's number
  ///
  /// In ar, this message translates to:
  /// **'صافي ثروتك النهارده: {amount}'**
  String insightsChartsNetWorthNow(String amount);

  /// C · donut remainder slice
  ///
  /// In ar, this message translates to:
  /// **'تانية'**
  String get insightsChartsOtherSlice;

  /// Muted note under the category donut: cash payments covered by an earlier withdrawal (not a slice, not in the total)
  ///
  /// In ar, this message translates to:
  /// **'اتدفع من كاش اتسحب قبل كده: {amount}'**
  String insightsCoveredEarlier(String amount);

  /// T · chart 1 (Free)
  ///
  /// In ar, this message translates to:
  /// **'الداخل والخارج'**
  String get insightsChartTitleCashFlow;

  /// T · chart 2 (Free)
  ///
  /// In ar, this message translates to:
  /// **'صرفت فين'**
  String get insightsChartTitleCategories;

  /// T · chart 3 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'سرعة الصرف لحد القبض'**
  String get insightsChartTitleBurnRate;

  /// T · chart 4 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'ميزان خمسين تلاتين عشرين'**
  String get insightsChartTitleRule503020;

  /// T · chart 5 (Gold), day of week and hour
  ///
  /// In ar, this message translates to:
  /// **'إمتى بتصرف؟'**
  String get insightsChartTitleWeekPattern;

  /// T · chart 6 (Free, top five)
  ///
  /// In ar, this message translates to:
  /// **'أكتر أماكن صرفت فيها'**
  String get insightsChartTitleMerchants;

  /// T · chart 7 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده قصاد متوسط تلات شهور'**
  String get insightsChartTitleVsAverage;

  /// T · chart 8 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'أقساطك في الستة شهور الجايين'**
  String get insightsChartTitleInstallments;

  /// T · chart 9 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات في السنة كلها'**
  String get insightsChartTitleSubscriptions;

  /// T · chart 10 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'الصرف على كروتك ومحافظك'**
  String get insightsChartTitleCards;

  /// T · chart 11 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'نمو اللي حيلتك كله'**
  String get insightsChartTitleNetWorth;

  /// T · chart 12 (Gold)
  ///
  /// In ar, this message translates to:
  /// **'الغلاء على سلتك إنت'**
  String get insightsChartTitleInflation;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'دخلك'**
  String get insightsLegendIncome;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'صرفت'**
  String get insightsLegendSpent;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اللي اتحوش'**
  String get insightsLegendSaved;

  /// C · chart 3
  ///
  /// In ar, this message translates to:
  /// **'فعلي'**
  String get insightsLegendActual;

  /// C · chart 3 dotted line
  ///
  /// In ar, this message translates to:
  /// **'الخط المثالي'**
  String get insightsLegendIdeal;

  /// C · chart 3 marker
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get insightsLegendToday;

  /// C · chart 3 end marker
  ///
  /// In ar, this message translates to:
  /// **'القبض'**
  String get insightsLegendPayday;

  /// C · chart 4
  ///
  /// In ar, this message translates to:
  /// **'أساسيات'**
  String get insightsLegendNeeds;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'رفاهيات'**
  String get insightsLegendWants;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تحويش'**
  String get insightsLegendSavings;

  /// C · chart 4 target mark
  ///
  /// In ar, this message translates to:
  /// **'المثالي'**
  String get insightsLegendTarget;

  /// C · chart 7
  ///
  /// In ar, this message translates to:
  /// **'متوسطك'**
  String get insightsLegendAverage;

  /// C · chart 7
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get insightsLegendThisCycle;

  /// C · chart 8
  ///
  /// In ar, this message translates to:
  /// **'أقساط'**
  String get insightsLegendInstallments;

  /// C · chart 8
  ///
  /// In ar, this message translates to:
  /// **'كروت وجمعية'**
  String get insightsLegendCardDues;

  /// C · chart 9
  ///
  /// In ar, this message translates to:
  /// **'في الشهر'**
  String get insightsLegendMonthly;

  /// C · chart 9, the ×12 bars
  ///
  /// In ar, this message translates to:
  /// **'في السنة'**
  String get insightsLegendYearly;

  /// L · chart 12
  ///
  /// In ar, this message translates to:
  /// **'متوسط فاتورة السوبرماركت'**
  String get insightsLegendSupermarket;

  /// L · chart 12
  ///
  /// In ar, this message translates to:
  /// **'متوسط أوردر الدليفري'**
  String get insightsLegendDelivery;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الداخل والخارج: دخلك {income}، صرفت {spent}، وحوشت {saved}'**
  String insightsChartA11yCashFlow(String income, String spent, String saved);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'فلوسك راحت فين: {category} الأكبر بـ {amount}، يعني {percent}'**
  String insightsChartA11yCategories(
    String category,
    String amount,
    String percent,
  );

  /// A
  ///
  /// In ar, this message translates to:
  /// **'سرعة الصرف: صرفت {spent} من {budget} في اليوم {cycleDay}'**
  String insightsChartA11yBurnRate(
    String spent,
    String budget,
    String cycleDay,
  );

  /// A
  ///
  /// In ar, this message translates to:
  /// **'ميزان خمسين تلاتين عشرين: {needsPct} أساسيات، {wantsPct} رفاهيات، {savingsPct} تحويش'**
  String insightsChartA11yRule503020(
    String needsPct,
    String wantsPct,
    String savingsPct,
  );

  /// A
  ///
  /// In ar, this message translates to:
  /// **'إمتى بتصرف: أعلى يوم {peakDay} بمتوسط {amount}'**
  String insightsChartA11yWeekPattern(String peakDay, String amount);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'أكتر الأماكن: {merchant} الأول بـ {amount}'**
  String insightsChartA11yMerchants(String merchant, String amount);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده قصاد متوسطك: أكبر زيادة في {category} بـ {percent}'**
  String insightsChartA11yVsAverage(String category, String percent);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الأقساط: الشهر ده {sum}'**
  String insightsChartA11yInstallments(String sum);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات: {monthly} في الشهر، يعني {yearly} في السنة'**
  String insightsChartA11ySubscriptions(String monthly, String yearly);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الكروت: {card} الأكبر بـ {percent} من الصرف'**
  String insightsChartA11yCards(String card, String percent);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'اللي حيلتك كله: من {startAmount} لـ {endAmount}'**
  String insightsChartA11yNetWorth(String startAmount, String endAmount);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الغلاء: فاتورة السوبرماركت من {startAmount} لـ {endAmount}'**
  String insightsChartA11yInflation(String startAmount, String endAmount);

  /// A · opens S-11 filtered
  ///
  /// In ar, this message translates to:
  /// **'{category}: {amount}، {percent}. اضغط تشوف الحركات'**
  String insightsChartDetailLegendRowA11y(
    String category,
    String amount,
    String percent,
  );

  /// A · chart 10, opens S-41
  ///
  /// In ar, this message translates to:
  /// **'{card}: {amount}. اضغط تفتح الكارت'**
  String insightsChartDetailCardRowA11y(String card, String amount);

  /// A · Rive professor, typing dots
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيكتب'**
  String get insightsChartDetailTypingA11y;

  /// C · label on the tip line
  ///
  /// In ar, this message translates to:
  /// **'نصيحة'**
  String get insightsChartDetailTipLabel;

  /// C · with common_gold_badge; shown on the deep part
  ///
  /// In ar, this message translates to:
  /// **'تحليل أعمق'**
  String get insightsChartDetailDeepLabel;

  /// S · Free only, once under the basic tip, plus common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'عايز تحليل أعمق؟ جولد بيقارن بالشهر اللي فات ويتوقع آخر الشهر.'**
  String get insightsChartDetailDeepUpsell;

  /// M · need:select (cycle/months/accounts/installments/subscriptions/other) · empty explainer
  ///
  /// In ar, this message translates to:
  /// **'{need, select, cycle{محتاج شهر كامل علشان أشرحلك الشارت ده} months{محتاج تلات شهور علشان أقارنك بنفسك} accounts{ضيف حسابات أو أصول وأنا أشرحلك} installments{ضيف قسط أو التزام وأنا أشرحلك} subscriptions{لسه مفيش اشتراكات. أول ما ألاقي واحد هشرحلك} other{محتاج بيانات أكتر علشان أشرح الشارت ده}}'**
  String insightsChartDetailNeedsData(String need);

  /// N · bubble hidden, chart stays
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أشرح الشارت ده دلوقتي'**
  String get insightsChartDetailExplainFailed;

  /// T · whole-screen locked state + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'الشارت ده في جولد'**
  String get insightsChartDetailLockedTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اتفرج على شكله، وافتحه كله مع جولد'**
  String get insightsChartDetailLockedBody;

  /// S · Gold deep, charts 1, 2, 3, 5, 7 · state:select(over/other). Only when a budget exists
  ///
  /// In ar, this message translates to:
  /// **'{state, select, over{بالسرعة دي هتقفل الشهر على {projected}، يعني فوق ميزانيتك} other{بالسرعة دي هتقفل الشهر على {projected}، يعني في حدود ميزانيتك}}'**
  String insightsDeepProjection(String state, String projected);

  /// S · Gold deep · only when three merchants qualify
  ///
  /// In ar, this message translates to:
  /// **'أكتر التجار اللي ورا التغيير: {merchant} و{merchant2} و{merchant3}'**
  String insightsDeepDrivers(
    String merchant,
    String merchant2,
    String merchant3,
  );

  /// E · state:select(short/other): short = spent more than earned. No emoji in the short branch
  ///
  /// In ar, this message translates to:
  /// **'{state, select, short{في {now} دخلك {income} وصرفت {spent}، يعني صرفت أكتر من دخلك بـ {gap}. خلينا نظبطها سوا.} other{في {now} دخلك {income} وصرفت {spent}، يعني حوشت {saved}. ده {percent} من دخلك. الله ينور!}}'**
  String insightsExplainCashFlowBasic(
    String state,
    String income,
    String spent,
    String gap,
    String saved,
    String percent,
    String now,
  );

  /// S · state, category = largest category, target
  ///
  /// In ar, this message translates to:
  /// **'{state, select, short{لو قللت {category} بـ {target} الشهر الجاي، ده هيساعدك تقفل الفرق.} other{حوّل {target} على الأقل من الفايض ده للتحويش قبل ما يتصرف.}}'**
  String insightsExplainCashFlowTip(
    String state,
    String category,
    String target,
  );

  /// E · Gold · trend (up = better)
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{صافي {now} أحسن من {prev} بـ {delta}.} down{صافي {now} أقل من {prev} بـ {delta}.} other{صافي {now} زي {prev} تقريباً.}}'**
  String insightsExplainCashFlowDeep(
    String trend,
    String delta,
    String now,
    String prev,
  );

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'ثبّت هدف تحوّش {target} كل شهر، يعني {yearly} في السنة.'**
  String insightsExplainCashFlowDeepTip(String target, String yearly);

  /// E
  ///
  /// In ar, this message translates to:
  /// **'{category} واخد {percent} من صرفك، يعني {amount}. وبعده {category2} بـ {percent2}.'**
  String insightsExplainCategoriesBasic(
    String category,
    String percent,
    String amount,
    String category2,
    String percent2,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'حط سقف لـ{category} أقل بـ {target} من الشهر ده، وهتوفر الفرق.'**
  String insightsExplainCategoriesTip(String category, String target);

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{{category} زاد عن {prev} بـ {delta}.} down{{category} قل عن {prev} بـ {delta}.} other{{category} تقريباً زي {prev}.}}'**
  String insightsExplainCategoriesDeep(
    String trend,
    String category,
    String delta,
    String prev,
  );

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'قلّل {category} بـ {target} كل شهر، يعني {yearly} في السنة.'**
  String insightsExplainCategoriesDeepTip(
    String category,
    String target,
    String yearly,
  );

  /// E · state:select(over/other). perDay = BR-BUD-03
  ///
  /// In ar, this message translates to:
  /// **'{state, select, over{إنت في اليوم {cycleDay} من الشهر وصارف {spent} من {budget}، يعني فوق الخط المثالي. الباقي يكفي {perDay} في اليوم بس.} other{إنت في اليوم {cycleDay} من الشهر وصارف {spent} من {budget}، يعني تحت الخط المثالي. مسموحلك {perDay} في اليوم.}}'**
  String insightsExplainBurnRateBasic(
    String state,
    String cycleDay,
    String spent,
    String budget,
    String perDay,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'{state, select, over{نزّل صرفك اليومي لـ {perDay} لحد القبض علشان الميزانية تكفي.} other{كمّل على نفس الإيقاع، والفرق ده هيبقى فايض آخر الشهر. تقدر تصرف {perDay} في اليوم.}}'**
  String insightsExplainBurnRateTip(String state, String perDay);

  /// E · Gold · trend (up = spending more than last cycle)
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{في نفس اليوم في الشهر اللي فات كنت صارف أقل بـ {delta}.} down{في نفس اليوم في الشهر اللي فات كنت صارف أكتر بـ {delta}.} other{صرفك زي نفس اليوم في الشهر اللي فات تقريباً.}}'**
  String insightsExplainBurnRateDeep(String trend, String delta);

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'لو قللت {target} من صرفك اليومي هتفضل تحت الخط لحد القبض.'**
  String insightsExplainBurnRateDeepTip(String target);

  /// E · state:select(wantsHigh/savingsLow/other). The rule is fifty, thirty, twenty; the chart title carries it
  ///
  /// In ar, this message translates to:
  /// **'{state, select, wantsHigh{صرفك في {now}: {needsPct} أساسيات و{wantsPct} رفاهيات و{savingsPct} تحويش. الرفاهيات أعلى من القاعدة المعروفة.} savingsLow{صرفك في {now}: {needsPct} أساسيات و{wantsPct} رفاهيات و{savingsPct} تحويش. التحويش أقل من القاعدة المعروفة.} other{صرفك في {now}: {needsPct} أساسيات و{wantsPct} رفاهيات و{savingsPct} تحويش. ده قريب من القاعدة المعروفة.}}'**
  String insightsExplainRule503020Basic(
    String state,
    String needsPct,
    String wantsPct,
    String savingsPct,
    String now,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'{state, select, wantsHigh{نزّل الرفاهيات {target} الشهر الجاي وحوّلهم للتحويش.} savingsLow{حاول تزود التحويش {target} الشهر الجاي.} other{حافظ على التحويش ده، وزوده {target} لو قدرت.}}'**
  String insightsExplainRule503020Tip(String state, String target);

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{التحويش زاد عن {prev} لـ {savingsPct}.} down{التحويش نزل عن {prev} لـ {savingsPct}.} other{التحويش ثابت تقريباً عن {prev}.}}'**
  String insightsExplainRule503020Deep(
    String trend,
    String savingsPct,
    String prev,
  );

  /// S · Gold · percent = the next 5-point step
  ///
  /// In ar, this message translates to:
  /// **'لو التحويش وصل لـ {percent}، هتحوّش {yearly} في السنة.'**
  String insightsExplainRule503020DeepTip(String percent, String yearly);

  /// E
  ///
  /// In ar, this message translates to:
  /// **'يوم {peakDay} و{peakDay2} واخدين {percent} من صرفك الأسبوعي، وأكتر وقت إيدك بتفرط فيه حوالين {time}.'**
  String insightsExplainWeekPatternBasic(
    String peakDay,
    String peakDay2,
    String percent,
    String time,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'حط سقف {target} ليوم {peakDay} الجاي.'**
  String insightsExplainWeekPatternTip(String target, String peakDay);

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{متوسط صرفك يوم {peakDay} {amount}، وده أعلى من {prev}.} down{متوسط صرفك يوم {peakDay} {amount}، وده أقل من {prev}.} other{متوسط صرفك يوم {peakDay} {amount}، زي {prev} تقريباً.}}'**
  String insightsExplainWeekPatternDeep(
    String trend,
    String peakDay,
    String amount,
    String prev,
  );

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'لو قللت خروجة {peakDay} بـ {target} كل أسبوع، هتوفر {yearly} في السنة.'**
  String insightsExplainWeekPatternDeepTip(
    String peakDay,
    String target,
    String yearly,
  );

  /// E · visits = common_unit_visits
  ///
  /// In ar, this message translates to:
  /// **'{merchant} في المركز الأول بـ {amount} (عدد المرات: {visits})، وبعده {merchant2} بـ {amount2}.'**
  String insightsExplainMerchantsBasic(
    String merchant,
    String amount,
    String visits,
    String merchant2,
    String amount2,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'جمّع مشترياتك من {merchant} في زيارة واحدة كل أسبوع.'**
  String insightsExplainMerchantsTip(String merchant);

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'أول تلات تجار واخدين {percent} من صرفك. {trend, select, up{و{merchant} زاد عن {prev} بـ {delta}.} down{و{merchant} قل عن {prev} بـ {delta}.} other{و{merchant} زي {prev} تقريباً.}}'**
  String insightsExplainMerchantsDeep(
    String percent,
    String trend,
    String merchant,
    String delta,
    String prev,
  );

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'لو قللت {merchant} بالربع هتوفر {target} في الشهر، يعني {yearly} في السنة.'**
  String insightsExplainMerchantsDeepTip(
    String merchant,
    String target,
    String yearly,
  );

  /// E · state:select(both/rise/drop/other). Needs three earlier cycles (insights_chartDetail_needsData)
  ///
  /// In ar, this message translates to:
  /// **'{state, select, both{{category} زاد {percent} عن متوسط آخر تلات شهور، لكن {category2} نزل {percent2}. برافو على ده.} rise{{category} زاد {percent} عن متوسط آخر تلات شهور.} drop{{category2} نزل {percent2} عن متوسط آخر تلات شهور. برافو عليك.} other{صرفك الشهر ده قريب من متوسط آخر تلات شهور.}}'**
  String insightsExplainVsAverageBasic(
    String state,
    String category,
    String percent,
    String category2,
    String percent2,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'{state, select, both{لو رجّعت {category} لمتوسطك هتوفر {target}.} rise{لو رجّعت {category} لمتوسطك هتوفر {target}.} drop{كمّل على نفس النظام في {category2}.} other{كمّل على نفس الإيقاع.}}'**
  String insightsExplainVsAverageTip(
    String state,
    String category,
    String target,
    String category2,
  );

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{في الإجمالي إنت فوق متوسطك بـ {delta}.} down{في الإجمالي إنت تحت متوسطك بـ {delta}.} other{في الإجمالي إنت على متوسطك تقريباً.}}'**
  String insightsExplainVsAverageDeep(String trend, String delta);

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'حط حد لـ {category} على قد متوسطك، يعني {target} في الشهر.'**
  String insightsExplainVsAverageDeepTip(String category, String target);

  /// E · item = the next installment to finish
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده عليك {sum} أقساط والتزامات. {item} هيخلص في {month}.'**
  String insightsExplainInstallmentsBasic(
    String sum,
    String item,
    String month,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'متدخلش في قسط جديد قبل ما {item} يخلص.'**
  String insightsExplainInstallmentsTip(String item);

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'في الستة شهور الجايين هتدفع {amount} كلهم، بمتوسط {average} في الشهر.'**
  String insightsExplainInstallmentsDeep(String amount, String average);

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'لما {item} يخلص هيفضل لك {monthly} كل شهر.'**
  String insightsExplainInstallmentsDeepTip(String item, String monthly);

  /// E
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات {monthly} في الشهر، يعني {yearly} في السنة. الصغير بيبان فكة، بس لما بيتجمع بيفرق.'**
  String insightsExplainSubscriptionsBasic(String monthly, String yearly);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'راجع {item}، ولو مش بتستخدمه الغيه وهتوفر {target} في السنة.'**
  String insightsExplainSubscriptionsTip(String item, String target);

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{الاشتراكات زادت {delta} في الشهر عن تلات شهور فاتت.} down{الاشتراكات قلت {delta} في الشهر عن تلات شهور فاتت.} other{الاشتراكات ثابتة عن تلات شهور فاتت.}}'**
  String insightsExplainSubscriptionsDeep(String trend, String delta);

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'لو ألغيت أغلى اتنين مش بتستخدمهم هتوفر {target} في السنة.'**
  String insightsExplainSubscriptionsDeepTip(String target);

  /// E · state:select(credit/other): credit when the top card is a credit card with a limit
  ///
  /// In ar, this message translates to:
  /// **'{state, select, credit{{percent} من صرفك طلع من {card}، وبعده {card2} بـ {percent2}. استخدامك من ليميت الكريدت {utilisation}.} other{{percent} من صرفك طلع من {card}، وبعده {card2} بـ {percent2}.}}'**
  String insightsExplainCardsBasic(
    String state,
    String percent,
    String card,
    String card2,
    String percent2,
    String utilisation,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'{state, select, credit{خلّي استخدام الكريدت تحت النص وسدّده قبل ميعاده.} other{ركّز مصاريفك اليومية على كارت واحد علشان تتابعها أسهل.}}'**
  String insightsExplainCardsTip(String state);

  /// E · Gold · the apostrophe after a brace needs the early gen-l10n check (§0.10)
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{نصيب {card} من صرفك زاد عن {prev}.} down{نصيب {card} من صرفك قل عن {prev}.} other{نصيب {card} من صرفك ثابت عن {prev}.}}'**
  String insightsExplainCardsDeep(String trend, String card, String prev);

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'صرفت {amount} من {card} الشهر ده. حط له سقف {target} للشهر الجاي.'**
  String insightsExplainCardsDeepTip(String amount, String card, String target);

  /// E · one currency or unit at a time, no cross-currency sum
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{اللي حيلتك زاد من {startAmount} في {month} لـ {endAmount} في {month2}.} down{اللي حيلتك نزل من {startAmount} في {month} لـ {endAmount} في {month2}.} other{اللي حيلتك ثابت تقريباً حوالين {endAmount}.}}'**
  String insightsExplainNetWorthBasic(
    String trend,
    String startAmount,
    String month,
    String endAmount,
    String month2,
  );

  /// S · assetType = common_assetType_*
  ///
  /// In ar, this message translates to:
  /// **'{assetType} هو أكبر جزء من اللي حيلتك بـ {percent}. خد بالك لو كله في حاجة واحدة.'**
  String insightsExplainNetWorthTip(String assetType, String percent);

  /// E · Gold
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{اللي حيلتك زاد {percent}، وأكتر حاجة زوّدته {assetType2}.} down{اللي حيلتك نزل {percent}، وأكتر حاجة أثرت فيه {assetType2}.} other{مفيش تغيير كبير في الفترة دي.}}'**
  String insightsExplainNetWorthDeep(
    String trend,
    String percent,
    String assetType2,
  );

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'بنفس المعدل ده ممكن توصل لـ {projected} بعد سنة. ده تقدير بس.'**
  String insightsExplainNetWorthDeepTip(String projected);

  /// E
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{متوسط فاتورة السوبرماركت كان {startAmount} في {month} ودلوقتي {endAmount}، يعني زاد {percent}.} down{متوسط فاتورة السوبرماركت كان {startAmount} في {month} ودلوقتي {endAmount}، يعني نزل {percent}.} other{متوسط فاتورة السوبرماركت ثابت حوالين {endAmount}.}}'**
  String insightsExplainInflationBasic(
    String trend,
    String startAmount,
    String month,
    String endAmount,
    String percent,
  );

  /// S
  ///
  /// In ar, this message translates to:
  /// **'جرّب بدائل أرخص في {category}، هي أكتر حاجة سعرها زاد عليك.'**
  String insightsExplainInflationTip(String category);

  /// E · Gold · only when the delivery average rose; otherwise the sentence is dropped
  ///
  /// In ar, this message translates to:
  /// **'متوسط أوردر الدليفري بقى {average} بدل {previous}.'**
  String insightsExplainInflationDeep(String average, String previous);

  /// S · Gold
  ///
  /// In ar, this message translates to:
  /// **'لو نزّلت متوسط الفاتورة {target}، هتوفر {yearly} في السنة بنفس عدد الزيارات.'**
  String insightsExplainInflationDeepTip(String target, String yearly);

  /// L · cycle header, dates per common_date_*
  ///
  /// In ar, this message translates to:
  /// **'{start} لحد {end}'**
  String budgetOverviewCycle(String start, String end);

  /// C · count:int, n · includes today, so 0 can't occur
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آخر يوم} =2{فاضل يومين} few{فاضل {n} أيام} many{فاضل {n} يوم} other{فاضل {n} يوم}}'**
  String budgetOverviewDaysLeft(int count, String n);

  /// L · shown when no payday is set (A-43)
  ///
  /// In ar, this message translates to:
  /// **'الشهر الميلادي'**
  String get budgetOverviewCalendarMonth;

  /// L · text link, opens S-72
  ///
  /// In ar, this message translates to:
  /// **'حدد يوم القبض'**
  String get budgetOverviewSetPayday;

  /// L · overall bar, with common_progress_percent
  ///
  /// In ar, this message translates to:
  /// **'{spent} من {budget}'**
  String budgetOverviewOverall(String spent, String budget);

  /// L · BR-BUD-03. At 0 use home_hero_budgetUsedUp
  ///
  /// In ar, this message translates to:
  /// **'مسموحلك {perDay} في اليوم'**
  String budgetOverviewSafePerDay(String perDay);

  /// S · FR-BUD-02, shown when the currency switcher is not EGP
  ///
  /// In ar, this message translates to:
  /// **'الميزانية دي بـ{currency} بس'**
  String budgetOverviewCurrencyNote(String currency);

  /// L · C-12
  ///
  /// In ar, this message translates to:
  /// **'{spent} / {limit}'**
  String budgetOverviewRowAmounts(String spent, String limit);

  /// C · 80–99% (default threshold)
  ///
  /// In ar, this message translates to:
  /// **'قربت تخلص'**
  String get budgetOverviewStatusNear;

  /// C · exactly 100%
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get budgetOverviewStatusFull;

  /// C · above 100%, danger colour plus these words
  ///
  /// In ar, this message translates to:
  /// **'عدّت بـ {gap}'**
  String budgetOverviewStatusOver(String gap);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'{category}: صرفت {spent} من {limit}، {percent}'**
  String budgetOverviewRowA11y(
    String category,
    String spent,
    String limit,
    String percent,
  );

  /// L
  ///
  /// In ar, this message translates to:
  /// **'من غير ميزانية'**
  String get budgetOverviewNotBudgeted;

  /// S · opens S-11 filtered
  ///
  /// In ar, this message translates to:
  /// **'صرف في تصنيفات ملهاش حد'**
  String get budgetOverviewNotBudgetedSub;

  /// B · opens S-23
  ///
  /// In ar, this message translates to:
  /// **'عدّل الميزانية'**
  String get budgetOverviewEdit;

  /// A · arrow mirrors in RTL
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي قبله'**
  String get budgetOverviewPrevA11y;

  /// A · arrow mirrors in RTL
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي بعده'**
  String get budgetOverviewNextA11y;

  /// T · C-28, Rive tourGuide
  ///
  /// In ar, this message translates to:
  /// **'حط حدود وشوف مسموحلك تصرف كام'**
  String get budgetOverviewEmptyTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'صرف الشهر ده ظاهر تحت لحد ما تحط ميزانية.'**
  String get budgetOverviewEmptyBody;

  /// B · opens S-23
  ///
  /// In ar, this message translates to:
  /// **'حط ميزانية'**
  String get budgetOverviewEmptyAction;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'بحمّل الميزانية'**
  String get budgetOverviewLoadingA11y;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الميزانية'**
  String get budgetEditTitle;

  /// L · picker, required (common_validation_currencyRequired)
  ///
  /// In ar, this message translates to:
  /// **'عملة الميزانية'**
  String get budgetEditCurrency;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get budgetEditOverall;

  /// L · radio
  ///
  /// In ar, this message translates to:
  /// **'مجموع التصنيفات'**
  String get budgetEditOverallSum;

  /// L · radio, shows an amount field
  ///
  /// In ar, this message translates to:
  /// **'إجمالي أحدده أنا'**
  String get budgetEditOverallSet;

  /// L · section
  ///
  /// In ar, this message translates to:
  /// **'حد كل تصنيف'**
  String get budgetEditCategories;

  /// S · under the fields, zero or blank = no budget
  ///
  /// In ar, this message translates to:
  /// **'سيبه فاضي لو مش عايز حد'**
  String get budgetEditLimitHint;

  /// L · FR-BUD-03
  ///
  /// In ar, this message translates to:
  /// **'نبّهني لما أوصل لـ'**
  String get budgetEditAlerts;

  /// L · percentage field
  ///
  /// In ar, this message translates to:
  /// **'التنبيه الأول'**
  String get budgetEditAlertFirst;

  /// L · percentage field
  ///
  /// In ar, this message translates to:
  /// **'التنبيه التاني'**
  String get budgetEditAlertSecond;

  /// L · switch, FR-BUD-05
  ///
  /// In ar, this message translates to:
  /// **'رحّل اللي فاضل للشهر الجاي'**
  String get budgetEditRollover;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اللي ما اتصرفش بيتضاف لميزانية الشهر الجاي.'**
  String get budgetEditRolloverHint;

  /// L · opens the annual list, FR-BUD-06
  ///
  /// In ar, this message translates to:
  /// **'ميزانيات سنوية'**
  String get budgetEditAnnual;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'للحاجات اللي بتتدفع مرة في السنة، زي المصاريف المدرسية'**
  String get budgetEditAnnualHint;

  /// L · opens the S-72 stepper
  ///
  /// In ar, this message translates to:
  /// **'يوم القبض'**
  String get budgetEditPayday;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الحد مينفعش يكون بالسالب'**
  String get budgetEditErrorLimit;

  /// S · min/max = 1 and 150
  ///
  /// In ar, this message translates to:
  /// **'النسبة لازم تبقى بين {min} و{max}'**
  String budgetEditErrorThreshold(String min, String max);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'التنبيه الأول لازم يبقى أقل من التاني'**
  String get budgetEditErrorOrder;

  /// N · success
  ///
  /// In ar, this message translates to:
  /// **'الميزانية اتحفظت ✓'**
  String get budgetEditSaved;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'ميزانيات سنوية'**
  String get budgetAnnualTitle;

  /// S · C-28 with budget_annual_add
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش ميزانيات سنوية'**
  String get budgetAnnualEmpty;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ضيف ميزانية سنوية'**
  String get budgetAnnualAdd;

  /// S · due and subs are Money, one line per currency
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده: {due} مستحقة · {subs} اشتراكات في الشهر'**
  String recurringBillsSummary(String due, String subs);

  /// M · Rive detective · BR-SUB-01
  ///
  /// In ar, this message translates to:
  /// **'شكلها اشتراك شهري: {merchant} {amount}'**
  String recurringBillsDetected(String merchant, String amount);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'تابعه'**
  String get recurringBillsTrack;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'مش اشتراك'**
  String get recurringBillsNotSub;

  /// L · C-36 timeline
  ///
  /// In ar, this message translates to:
  /// **'الجاي'**
  String get recurringBillsUpcoming;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'{name} · القسط {index} من {total}'**
  String recurringBillsInstallmentRow(String name, String index, String total);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'آخر قسط! 🎉'**
  String get recurringBillsLastOne;

  /// B · glossary «اتدفع»
  ///
  /// In ar, this message translates to:
  /// **'اتدفع'**
  String get recurringBillsMarkPaid;

  /// L-1 · names the bill and its due date in the mark-paid confirmation
  ///
  /// In ar, this message translates to:
  /// **'«{name}» — ميعاد الدفع {date}'**
  String notificationMarkPaidConfirmBody(String name, String date);

  /// L-1 · confirm before a notification action marks a bill paid
  ///
  /// In ar, this message translates to:
  /// **'تعلّم الفاتورة دي إنها اتدفعت؟'**
  String get notificationMarkPaidConfirmTitle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اتدفع ✓'**
  String get recurringBillsPaid;

  /// L · FR-SUB-05
  ///
  /// In ar, this message translates to:
  /// **'اتسجل لوحده من الحركة'**
  String get recurringBillsAutoPaid;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get recurringBillsDueToday;

  /// C · count:int, n · 0 is recurring_bills_dueToday
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بكرة} =2{بعد يومين} few{بعد {n} أيام} many{بعد {n} يوم} other{بعد {n} يوم}}'**
  String recurringBillsDueIn(int count, String n);

  /// C · count:int, n · danger colour plus these words, no emoji
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{متأخر يوم} =2{متأخر يومين} few{متأخر {n} أيام} many{متأخر {n} يوم} other{متأخر {n} يوم}}'**
  String recurringBillsOverdue(int count, String n);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اشتراك'**
  String get recurringBillsKindSubscription;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'قسط'**
  String get recurringBillsKindInstallment;

  /// S-24 row sub-line for a card due
  ///
  /// In ar, this message translates to:
  /// **'كريدت كارد'**
  String get recurringBillsKindCard;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'جمعية'**
  String get recurringBillsKindGameya;

  /// S · A-17
  ///
  /// In ar, this message translates to:
  /// **'الجمعية بتتسجل بإيدك'**
  String get recurringBillsGameyaManual;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات'**
  String get recurringBillsSubsTitle;

  /// C · the ×12 column header (FR-SUB-02)
  ///
  /// In ar, this message translates to:
  /// **'في السنة كلها'**
  String get recurringBillsSubsYear;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'{monthly} في الشهر · {yearly} في السنة'**
  String recurringBillsSubRow(String monthly, String yearly);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'المجموع {monthly} في الشهر، يعني {yearly} في السنة'**
  String recurringBillsSubsTotal(String monthly, String yearly);

  /// L · text button, opens S-25
  ///
  /// In ar, this message translates to:
  /// **'ضيف فاتورة أو قسط'**
  String get recurringBillsAdd;

  /// T · C-28, Rive tourGuide
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش فواتير ولا أقساط'**
  String get recurringBillsEmptyTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'هلاقي الاشتراكات لوحدي من حركاتك، وتقدر تضيف أي قسط بإيدك.'**
  String get recurringBillsEmptyBody;

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'اتسجل إن {name} اتدفع ✓'**
  String recurringBillsPaidSnack(String name);

  /// B · tag on a bill that zaghlol found and added by itself
  ///
  /// In ar, this message translates to:
  /// **'اتضافت لوحدها'**
  String get recurringBillsAutoAdded;

  /// B · one-tap undo on an auto-added bill
  ///
  /// In ar, this message translates to:
  /// **'مش فاتورة'**
  String get recurringBillsNotABill;

  /// N · name
  ///
  /// In ar, this message translates to:
  /// **'تمام، مش هضيف {name} تاني'**
  String recurringBillsNotABillDone(String name);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'ضفتلك فاتورة'**
  String get notificationsAutoAddedTitle;

  /// N · name
  ///
  /// In ar, this message translates to:
  /// **'لقيت إن {name} بتتخصم كل فترة، فضفتها في الفواتير. لو مش فاتورة شيلها بضغطة.'**
  String notificationsAutoAddedOne(String name);

  /// N · count:int, n · how many bills were added at once (two or more)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =2{لقيت فاتورتين بتتخصم كل فترة وضفتهم في الفواتير.} few{لقيت {n} فواتير بتتخصم كل فترة وضفتهم في الفواتير.} many{لقيت {n} فاتورة بتتخصم كل فترة وضفتهم في الفواتير.} other{لقيت {n} فاتورة بتتخصم كل فترة وضفتهم في الفواتير.}}'**
  String notificationsAutoAddedMany(int count, String n);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'ضفتلك فاتورة جديدة في الفواتير.'**
  String get notificationsAutoAddedHidden;

  /// A · status = recurring_bills_dueToday / dueIn / overdue / paid
  ///
  /// In ar, this message translates to:
  /// **'{name}، {amount}، {status}'**
  String recurringBillsRowA11y(String name, String amount, String status);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'ضيف فاتورة أو قسط'**
  String get recurringBillEditTitleAdd;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'عدّل الفاتورة'**
  String get recurringBillEditTitleEdit;

  /// L · segments use recurring_bills_kind*
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get recurringBillEditType;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get recurringBillEditName;

  /// L · hint text
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: قسط التلاجة'**
  String get recurringBillEditNamePlaceholder;

  /// L · C-22, currency picker beside it
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get recurringBillEditAmount;

  /// L · options common_cadence_*
  ///
  /// In ar, this message translates to:
  /// **'بيتكرر'**
  String get recurringBillEditRepeats;

  /// L · may be in the future
  ///
  /// In ar, this message translates to:
  /// **'الدفعة الجاية'**
  String get recurringBillEditNextDue;

  /// L · installments and gameya only
  ///
  /// In ar, this message translates to:
  /// **'اتدفع'**
  String get recurringBillEditPaid;

  /// C · between the two number fields
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get recurringBillEditPaidOf;

  /// L · count:int, n · stepper 0–30, default 3 (BR-SUB-03)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{فكّرني يوم الميعاد} =1{فكّرني قبلها بيوم} =2{فكّرني قبلها بيومين} few{فكّرني قبلها بـ {n} أيام} many{فكّرني قبلها بـ {n} يوم} other{فكّرني قبلها بـ {n} يوم}}'**
  String recurringBillEditRemind(int count, String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الحساب (اختياري)'**
  String get recurringBillEditAccount;

  /// T · destructive, no emoji
  ///
  /// In ar, this message translates to:
  /// **'تمسح {name}؟'**
  String recurringBillEditDeleteTitle(String name);

  /// S · confirm button common_action_delete, cancel common_action_cancel. Assumption, see Q-22
  ///
  /// In ar, this message translates to:
  /// **'هتتشال من الفواتير. الحركات اللي اتسجلت قبل كده مش هتتمسح.'**
  String get recurringBillEditDeleteBody;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اللي اتدفع مينفعش يزيد عن الإجمالي'**
  String get recurringBillEditErrorPaid;

  /// S · max = 120
  ///
  /// In ar, this message translates to:
  /// **'عدد الدفعات لازم يبقى من واحد لـ {max}'**
  String recurringBillEditErrorTotal(String max);

  /// S · max = 30
  ///
  /// In ar, this message translates to:
  /// **'التذكير من صفر لـ {max} يوم'**
  String recurringBillEditErrorRemind(String max);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار ميعاد الدفعة الجاية'**
  String get recurringBillEditErrorDue;

  /// N · success
  ///
  /// In ar, this message translates to:
  /// **'الفاتورة اتحفظت ✓'**
  String get recurringBillEditSaved;

  /// C · T-272: Add sheet row for a manual currency exchange (D-86)
  ///
  /// In ar, this message translates to:
  /// **'غيّرت عملة'**
  String get homeQuickAddExchange;

  /// C · T-272
  ///
  /// In ar, this message translates to:
  /// **'من عملة لعملة، زي دولار لجنيه'**
  String get homeQuickAddExchangeHint;

  /// A · T-272
  ///
  /// In ar, this message translates to:
  /// **'سجّل تغيير عملة'**
  String get homeQuickAddExchangeA11y;

  /// S · Free only (FR-VOI-04)
  ///
  /// In ar, this message translates to:
  /// **'فاضلك {remaining} من {max} تسجيل صوتي الشهر ده'**
  String homeQuickAddVoiceLeft(String remaining, String max);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'قول اللي دفعته'**
  String get voiceLoggerTitle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'مثلاً'**
  String get voiceLoggerExampleLabel;

  /// S · FR-VOI-02/05. Egyptian number words, so the Arabic has no digits
  ///
  /// In ar, this message translates to:
  /// **'دفعت ميت وخمسين جنيه خضار وخمسة وأربعين قهوة وتلاتين تاكسي'**
  String get voiceLoggerExample;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بسمعك…'**
  String get voiceLoggerListening;

  /// L · T-406: calm hint while the user pauses mid-sentence
  ///
  /// In ar, this message translates to:
  /// **'لسه بسمعك، خد وقتك'**
  String get voiceLoggerPausing;

  /// B · stop button, the record icon doesn't mirror
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get voiceLoggerDone;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'وقّف التسجيل'**
  String get voiceLoggerStopA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'اللي سمعته لحد دلوقتي: {text}'**
  String voiceLoggerTranscriptA11y(String text);

  /// L · up to 2 s (NFR-PERF-05), Rive thinking
  ///
  /// In ar, this message translates to:
  /// **'بفهم اللي قلته…'**
  String get voiceLoggerUnderstanding;

  /// T · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فهمت حاجة واحدة} =2{فهمت حاجتين} few{فهمت {n} حاجات} many{فهمت {n} حاجة} other{فهمت {n} حاجة}} 👌'**
  String voiceLoggerParsedTitle(int count, String n);

  /// L · applies to all items
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get voiceLoggerAccount;

  /// L · applies to all items
  ///
  /// In ar, this message translates to:
  /// **'إمتى'**
  String get voiceLoggerWhen;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'بينطبق على الكل'**
  String get voiceLoggerApplyAll;

  /// C · error state on an item (EC-30). Save is disabled until it is fixed or removed
  ///
  /// In ar, this message translates to:
  /// **'المبلغ كام؟'**
  String get voiceLoggerAmountMissing;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'عدّل البند ده'**
  String get voiceLoggerEditA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'شيل البند ده'**
  String get voiceLoggerRemoveA11y;

  /// B · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{احفظ} =2{احفظ الاتنين} few{احفظ {n}} many{احفظ {n}} other{احفظ {n}}}'**
  String voiceLoggerSave(int count, String n);

  /// N + common_action_undo · count:int, n · one voice log counts once (A-14)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{اتسجلت حركة واحدة ✓} =2{اتسجلت حركتين ✓} few{اتسجلوا {n} حركات ✓} many{اتسجلوا {n} حركة ✓} other{اتسجلوا {n} حركة ✓}}'**
  String voiceLoggerSaved(int count, String n);

  /// T · actions common_action_tryAgain and common_action_typeInstead
  ///
  /// In ar, this message translates to:
  /// **'مسمعتش مبلغ'**
  String get voiceLoggerEmptyTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'جرّب تقول: «ميت وخمسين خضار»'**
  String get voiceLoggerEmptyBody;

  /// T · EC-32, Rive oops. Action common_action_typeInstead
  ///
  /// In ar, this message translates to:
  /// **'الصوت بالعربي مش شغال على الموبايل ده'**
  String get voiceLoggerUnavailable;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تقدر تكتب الحركة بإيدك في ثواني.'**
  String get voiceLoggerUnavailableBody;

  /// T · D-42, only if on-device Arabic isn't available
  ///
  /// In ar, this message translates to:
  /// **'نستخدم التعرف على الصوت أونلاين؟'**
  String get voiceLoggerOnlineTitle;

  /// E · platform:select(ios/other) · explicit consent, no jokes. Privacy review of the wording: Q-21
  ///
  /// In ar, this message translates to:
  /// **'موبايلك مفيهوش تعرّف على العربي من غير نت. لو وافقت، خدمة الكلام بتاعة {platform, select, ios{آبل} other{جوجل}} هتحوّل صوتك لنص أونلاين. زغلول مش بيحتفظ بالتسجيل.'**
  String voiceLoggerOnlineBody(String platform);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'وافق'**
  String get voiceLoggerOnlineAllow;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'لأ، هكتب'**
  String get voiceLoggerOnlineDeny;

  /// T · C-25
  ///
  /// In ar, this message translates to:
  /// **'محتاج الميكروفون'**
  String get voiceLoggerMicTitle;

  /// S · plus common_action_openSettings and common_action_typeInstead
  ///
  /// In ar, this message translates to:
  /// **'علشان أسمع اللي بتقوله. مش بحتفظ بتسجيل صوتك.'**
  String get voiceLoggerMicBody;

  /// T · Free, 15 used (A-15)
  ///
  /// In ar, this message translates to:
  /// **'خلّصت تسجيلاتك الصوتية الشهر ده'**
  String get voiceLoggerLimitTitle;

  /// S · plus common_gold_unlock and common_action_typeInstead
  ///
  /// In ar, this message translates to:
  /// **'استخدمت {max} تسجيل صوتي الشهر ده، وبيرجعوا أول الشهر الجاي. جولد من غير حدود.'**
  String voiceLoggerLimitBody(String max);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'اقرا سكرين شوت'**
  String get captureScanTitle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اختار صورة'**
  String get captureScanChoose;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'صوّر بالكاميرا'**
  String get captureScanCamera;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اختار من المعرض'**
  String get captureScanGallery;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'زغلول مش قادر يفتح الكاميرا. افتحهاله من الإعدادات، أو اختار صورة من المعرض.'**
  String get captureScanCameraDenied;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اللي اتقرأ'**
  String get captureScanWhatIRead;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'الموبايل قرا إيه'**
  String get captureScanWhatIReadTitle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة اتقرأت.'**
  String get captureScanWhatIReadEmpty;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اختار صورة تانية'**
  String get captureScanChooseAnother;

  /// L · Rive scanning
  ///
  /// In ar, this message translates to:
  /// **'بقرا الصورة…'**
  String get captureScanReading;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الصورة بتتقري على موبايلك.'**
  String get captureScanOnDevice;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ده اللي لقيته'**
  String get captureScanFound;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get captureScanAmount;

  /// L · counterparty, often an IPA handle (LTR)
  ///
  /// In ar, this message translates to:
  /// **'لمين / من مين'**
  String get captureScanParty;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'رقم العملية'**
  String get captureScanReference;

  /// L · validation common_validation_dateFuture
  ///
  /// In ar, this message translates to:
  /// **'إمتى'**
  String get captureScanDate;

  /// L · required
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get captureScanCategory;

  /// L · required (common_validation_accountRequired)
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get captureScanAccount;

  /// A · pencil next to each found field
  ///
  /// In ar, this message translates to:
  /// **'عدّل'**
  String get captureScanEditA11y;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'ده اللي فهمته من الصورة اللي بعتها. راجعه واحفظ.'**
  String get captureScanFromShare;

  /// T · scan: OCR failed or found almost no text; actions capture_scan_chooseAnother and common_action_typeInstead
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أقرا كلام في الصورة دي'**
  String get captureScanNoTextTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'جرّب صورة أوضح وفيها نور كويس، أو اكتب الحركة بإيدك.'**
  String get captureScanNoTextBody;

  /// T · scan: text was read but no total amount; action capture_scan_enterAmount opens manual entry prefilled with merchant and date
  ///
  /// In ar, this message translates to:
  /// **'قريت الفاتورة بس مش لاقي الإجمالي'**
  String get captureScanNoTotalTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ بنفسك وأنا هكمّل الباقي.'**
  String get captureScanNoTotalBody;

  /// B · opens the manual editor with the merchant and date read from the receipt
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ'**
  String get captureScanEnterAmount;

  /// T · same amount and reference or time
  ///
  /// In ar, this message translates to:
  /// **'اتسجلت قبل كده من رسالة البنك'**
  String get captureScanDuplicateTitle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'شوفها'**
  String get captureScanDuplicateView;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'احفظها برضه'**
  String get captureScanDuplicateSave;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الملف ده مش صورة أقدر أقراها'**
  String get captureScanUnsupported;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'قراية الصور لسه مش شغالة على موبايلك'**
  String get captureScanUnavailableTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'شغال عليها. دلوقتي اكتب الحركة بإيدك وأنا هسجلها.'**
  String get captureScanUnavailableBody;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الملف ده كبير عليا أوي'**
  String get captureShareRefusedTooLarge;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الملف ده مش نوع أقدر أقراه'**
  String get captureShareRefusedUnsupported;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أفتح اللي بعتّه'**
  String get captureShareRefusedUnreadable;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اللي بعتّه كان فاضي'**
  String get captureShareRefusedEmpty;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'محتاج أشوف صورك'**
  String get captureScanPhotoTitle;

  /// S · plus common_action_openSettings
  ///
  /// In ar, this message translates to:
  /// **'علشان تختار السكرين شوت. ببص على الصورة اللي تختارها بس.'**
  String get captureScanPhotoBody;

  /// L · one hero line per karat. grams = common_unit_grams
  ///
  /// In ar, this message translates to:
  /// **'دهب عيار {karat}: {grams}'**
  String wealthOverviewUnitGold(String karat, String grams);

  /// L · count:int, n · hero line, shown only when coins are held
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{جنيه دهب واحد} =2{جنيهين دهب} few{{n} جنيهات دهب} many{{n} جنيه دهب} other{{n} جنيه دهب}}'**
  String wealthOverviewUnitCoins(int count, String n);

  /// A · list = the hero lines joined with the locale list format
  ///
  /// In ar, this message translates to:
  /// **'اللي حيلتك كله: {list}'**
  String wealthOverviewUnitsA11y(String list);

  /// L · asset row
  ///
  /// In ar, this message translates to:
  /// **'دهب عيار {karat}'**
  String wealthOverviewGoldTitle(String karat);

  /// L · value = grams × price. Stale price adds common_badge_stale
  ///
  /// In ar, this message translates to:
  /// **'{grams} · ≈ {value}'**
  String wealthOverviewGoldSub(String grams, String value);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'شهادة {bank}'**
  String wealthOverviewCertTitle(String bank);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عائد {percent} · {principal}'**
  String wealthOverviewCertSub(String percent, String principal);

  /// L · FR-WLT-04
  ///
  /// In ar, this message translates to:
  /// **'الصرف الجاي {date}: {payout}'**
  String wealthOverviewCertPayout(String date, String payout);

  /// C · stocks, property and car rows
  ///
  /// In ar, this message translates to:
  /// **'قيمة تقديرية'**
  String get wealthOverviewManualValue;

  /// S · EC-35
  ///
  /// In ar, this message translates to:
  /// **'مفيش سعر لـ {currency} لسه، فهو ظاهر بعملته بس'**
  String wealthOverviewNoRate(String currency);

  /// S · Gold, plus accounts_overview_addAsset
  ///
  /// In ar, this message translates to:
  /// **'لسه ماضفتش أصول. ضيف دهبك أو شهاداتك.'**
  String get wealthOverviewAssetsEmpty;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'{name}، {value}'**
  String wealthOverviewAssetRowA11y(String name, String value);

  /// C · count:int, n · trailing text on the accounts_overview_hiddenEntry row, which exists only while 1 or more accounts are hidden
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حساب واحد} =2{حسابين} few{{n} حسابات} many{{n} حساب} other{{n} حساب}}'**
  String accountsOverviewHiddenCount(int count, String n);

  /// T · the hidden list's title (same words as accounts_overview_hiddenEntry)
  ///
  /// In ar, this message translates to:
  /// **'الحسابات المخفية'**
  String get accountsHiddenTitle;

  /// S · D-69
  ///
  /// In ar, this message translates to:
  /// **'الحسابات دي مش ظاهرة في القوايم، بس حركاتها لسه محسوبة في الأرقام والميزانية والشارتات.'**
  String get accountsHiddenIntro;

  /// B · on each row, no confirmation needed
  ///
  /// In ar, this message translates to:
  /// **'رجّعه'**
  String get accountsHiddenUnhide;

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'الحساب رجع للقايمة'**
  String get accountsHiddenUnhidden;

  /// S · C-28, shown if the user unhides the last one while the list is open
  ///
  /// In ar, this message translates to:
  /// **'مفيش حسابات مخفية'**
  String get accountsHiddenEmpty;

  /// A · opens S-43
  ///
  /// In ar, this message translates to:
  /// **'{card}، مخفي. اضغط تفتح الحساب'**
  String accountsHiddenRowA11y(String card);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'ضيف أصل'**
  String get wealthAssetTitleAdd;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'عدّل الأصل'**
  String get wealthAssetTitleEdit;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get wealthAssetType;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get wealthAssetOptional;

  /// L · options common_karat_label and common_karat_coin
  ///
  /// In ar, this message translates to:
  /// **'العيار'**
  String get wealthAssetGoldKarat;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الوزن بالجرام'**
  String get wealthAssetGoldGrams;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'لحد تلات أرقام بعد العلامة'**
  String get wealthAssetGoldGramsHint;

  /// L · when the karat option is the coin
  ///
  /// In ar, this message translates to:
  /// **'عدد الجنيهات'**
  String get wealthAssetCoinCount;

  /// L · hawl start for Zakah
  ///
  /// In ar, this message translates to:
  /// **'اشتريته إمتى'**
  String get wealthAssetBoughtOn;

  /// L · optional, with a currency picker
  ///
  /// In ar, this message translates to:
  /// **'دفعت فيه كام'**
  String get wealthAssetPricePaid;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'البنك'**
  String get wealthAssetCertBank;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get wealthAssetCertPrincipal;

  /// L · percent field
  ///
  /// In ar, this message translates to:
  /// **'نسبة العائد'**
  String get wealthAssetCertRate;

  /// L · options common_cadence_*
  ///
  /// In ar, this message translates to:
  /// **'العائد بيتصرف'**
  String get wealthAssetCertPayout;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بتخلص إمتى'**
  String get wealthAssetCertMaturity;

  /// L · any ISO currency
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get wealthAssetCashCurrency;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get wealthAssetCashAmount;

  /// L · stocks, property, car
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get wealthAssetName;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عملة التداول'**
  String get wealthAssetStocksCurrency;

  /// L · entered by hand
  ///
  /// In ar, this message translates to:
  /// **'القيمة الحالية'**
  String get wealthAssetValue;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتبها بإيدك وحدّثها من وقت للتاني.'**
  String get wealthAssetValueHint;

  /// T · destructive, no emoji
  ///
  /// In ar, this message translates to:
  /// **'تمسح الأصل ده؟'**
  String get wealthAssetDeleteTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'هيتشال من اللي حيلتك كله ومن أي حساب مبني عليه.'**
  String get wealthAssetDeleteBody;

  /// N · success
  ///
  /// In ar, this message translates to:
  /// **'الأصل اتحفظ ✓'**
  String get wealthAssetSaved;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار نوع الأصل'**
  String get wealthAssetErrorType;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الوزن لازم يبقى أكبر من صفر'**
  String get wealthAssetErrorGrams;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'لحد تلات أرقام بعد العلامة بس'**
  String get wealthAssetErrorGramsDecimals;

  /// S · max = 100
  ///
  /// In ar, this message translates to:
  /// **'العائد من صفر لـ {max}٪'**
  String wealthAssetErrorRate(String max);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء لازم يبقى بعد تاريخ الشراء'**
  String get wealthAssetErrorMaturity;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الأسعار'**
  String get wealthPricesTitle;

  /// L · when = date and time or common_date_hoursAgo
  ///
  /// In ar, this message translates to:
  /// **'اتحدثت {when}'**
  String wealthPricesUpdated(String when);

  /// L · rows use common_karat_label
  ///
  /// In ar, this message translates to:
  /// **'الدهب (سعر الجرام)'**
  String get wealthPricesGoldSection;

  /// L · only currencies the user holds, plus featured ones
  ///
  /// In ar, this message translates to:
  /// **'العملات مقابل {currency}'**
  String wealthPricesCurrenciesSection(String currency);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'عيار {karat}: {price} للجرام'**
  String wealthPricesGoldRowA11y(String karat, String price);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'{currency}: {rate}'**
  String wealthPricesCurrencyRowA11y(String currency, String rate);

  /// L · text button on each row
  ///
  /// In ar, this message translates to:
  /// **'غيّر السعر'**
  String get wealthPricesOverride;

  /// T · sheet
  ///
  /// In ar, this message translates to:
  /// **'سعرك إنت'**
  String get wealthPricesOverrideTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'السعر بـ {currency}'**
  String wealthPricesOverrideField(String currency);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'استخدم سعري'**
  String get wealthPricesOverrideUse;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'السعر اللي بتحطه بيتستخدم لحد ما ترجّع الأصلي.'**
  String get wealthPricesOverrideNote;

  /// C · badge on overridden rows
  ///
  /// In ar, this message translates to:
  /// **'سعرك'**
  String get wealthPricesYours;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'رجّع الأصلي'**
  String get wealthPricesReset;

  /// T · Rive sleep
  ///
  /// In ar, this message translates to:
  /// **'لسه ما نزّلتش الأسعار'**
  String get wealthPricesNeverTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالنت مرة، أو اكتب السعر بإيدك.'**
  String get wealthPricesNeverBody;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اكتب السعر بإيدك'**
  String get wealthPricesEnterManually;

  /// N · EC-34
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أحدّث الأسعار. شايف آخر سعر معروف.'**
  String get wealthPricesFetchFailed;

  /// S · NFR-PRIV-03. It speaks about financial data only
  ///
  /// In ar, this message translates to:
  /// **'تحديث الأسعار مبيبعتش أي حاجة عن فلوسك أو أصولك.'**
  String get wealthPricesPrivacy;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الزكاة'**
  String get zakahMainTitle;

  /// S · always visible (FR-ZAK-05), above the disclaimer
  ///
  /// In ar, this message translates to:
  /// **'ده تقدير تقريبي مش فتوى. اسأل أهل العلم قبل ما تخرج زكاتك.'**
  String get zakahMainDisclaimerSummary;

  /// S · simple standard Arabic (disclaimer exception). Legal and scholar sign-off: Q-23
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب تقديري وليس فتوى. يُرجى مراجعة أهل العلم قبل إخراج الزكاة.'**
  String get zakahMainDisclaimer;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'النصاب اتحقق'**
  String get zakahMainNisabReached;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش نصاب'**
  String get zakahMainNisabNotReached;

  /// S · grams = common_unit_grams (BR-ZAK-01)
  ///
  /// In ar, this message translates to:
  /// **'النصاب {grams} من الدهب عيار {karat}، يعني حوالين {value}'**
  String zakahMainNisabInfo(String grams, String karat, String value);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'حسابك تحت النصاب دلوقتي، فالتقدير مفيهوش مبلغ مستحق. هفضل أتابع معاك.'**
  String get zakahMainNisabNotReachedBody;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دهب عيار {karat} · {grams}'**
  String zakahMainLotGold(String karat, String grams);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كاش وأرصدة بـ{currency}: {amount}'**
  String zakahMainLotCash(String currency, String amount);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'أسهم وصناديق بـ{currency}: {amount}'**
  String zakahMainLotInvest(String currency, String amount);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'شهادات بنك: {amount}'**
  String zakahMainLotCertificate(String amount);

  /// Gold coin lot row: title and amount; order follows the locale.
  ///
  /// In ar, this message translates to:
  /// **'{title} · {amount}'**
  String zakahMainLotCoin(String title, String amount);

  /// L · BR-ZAK-04
  ///
  /// In ar, this message translates to:
  /// **'بعد خصم الديون المستحقة {debts}'**
  String zakahMainDebtsLine(String debts);

  /// L · BR-ZAK-02
  ///
  /// In ar, this message translates to:
  /// **'الحول: {done} من {total} يوم'**
  String zakahMainHawlProgress(String done, String total);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الحول تم'**
  String get zakahMainHawlDone;

  /// L · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{هتستحق بكرة} =2{هتستحق بعد يومين} few{هتستحق بعد {n} أيام} many{هتستحق بعد {n} يوم} other{هتستحق بعد {n} يوم}}'**
  String zakahMainDueIn(int count, String n);

  /// C · the due date in the Hijri calendar
  ///
  /// In ar, this message translates to:
  /// **'هجري: {hijri}'**
  String zakahMainDueHijri(String hijri);

  /// L · native unit (grams of gold, or the currency), FR-ZAK-03
  ///
  /// In ar, this message translates to:
  /// **'المستحق: {dueNative}'**
  String zakahMainDue(String dueNative);

  /// L · cost in EGP, with common_currency_approxCaption
  ///
  /// In ar, this message translates to:
  /// **'تقريباً {cost}'**
  String zakahMainDueCost(String cost);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'حالة الدفع'**
  String get zakahMainStatusLabel;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'لسه'**
  String get zakahMainStatusPending;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اتدفع جزء'**
  String get zakahMainStatusPartial;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اتدفعت'**
  String get zakahMainStatusPaid;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'اتدفعت يوم {date}'**
  String zakahMainPaidOn(String date);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الأسعار قديمة، فالمبالغ بالجنيه تقريبية.'**
  String get zakahMainStaleNote;

  /// T · C-28
  ///
  /// In ar, this message translates to:
  /// **'ضيف أصل علشان نحسب الزكاة'**
  String get zakahMainEmptyTitle;

  /// B · opens S-44
  ///
  /// In ar, this message translates to:
  /// **'ضيف أصل'**
  String get zakahMainEmptyAdd;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'بتتحسب إزاي؟'**
  String get zakahMainHowTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'النصاب {grams} دهب عيار {karat}، بسعر النهارده.'**
  String zakahMainHowNisab(String grams, String karat);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الحول سنة هجرية، يعني {days} يوم من يوم ما حصلت على الأصل.'**
  String zakahMainHowHawl(String days);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'المستحق {percent} من كل أصل بوحدته: الدهب بالجرام والكاش بعملته.'**
  String zakahMainHowRate(String percent);

  /// S · BR-ZAK-03
  ///
  /// In ar, this message translates to:
  /// **'دهب عيار {karat} بيتحسب بنسبة {percent} ناحية النصاب.'**
  String zakahMainHowPurity(String karat, String percent);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الديون لسه مش بتتخصم. لو عليك ديون حل ميعادها، اسأل عالم شرعي هتأثر على زكاتك إزاي.'**
  String get zakahMainHowDebts;

  /// A · status = zakah_main_status*
  ///
  /// In ar, this message translates to:
  /// **'{lot}، {status}، المستحق {dueNative}'**
  String zakahMainLotA11y(String lot, String status, String dueNative);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اسأل'**
  String get chatMainSegAsk;

  /// C · flag only
  ///
  /// In ar, this message translates to:
  /// **'نصايح'**
  String get chatMainSegTips;

  /// M · Rive tourGuide, first open
  ///
  /// In ar, this message translates to:
  /// **'اسألني أي حاجة عن فلوسك، بالمصري أو بالإنجليزي. بجاوبك من بياناتك اللي على موبايلك.'**
  String get chatMainGreeting;

  /// L · glossary. EN is shorter than the AR
  ///
  /// In ar, this message translates to:
  /// **'اسألني أي حاجة عن فلوسك…'**
  String get chatMainInputHint;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'ابعت السؤال'**
  String get chatMainSendA11y;

  /// S · count:int = 300, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{السؤال ميزيدش عن حرف واحد} =2{السؤال ميزيدش عن حرفين} few{السؤال ميزيدش عن {n} حروف} many{السؤال ميزيدش عن {n} حرف} other{السؤال ميزيدش عن {n} حرف}}'**
  String chatMainTooLong(int count, String n);

  /// L · the card filter applies to answers
  ///
  /// In ar, this message translates to:
  /// **'الإجابات على {cards}'**
  String chatMainFilterNote(String cards);

  /// L · toggle. The 🔥 is an icon, not text
  ///
  /// In ar, this message translates to:
  /// **'اقصف جبهتي'**
  String get chatMainRoast;

  /// S · R9
  ///
  /// In ar, this message translates to:
  /// **'بيغيّر الأسلوب بس، والأرقام زي ما هي.'**
  String get chatMainRoastHint;

  /// L · overflow menu
  ///
  /// In ar, this message translates to:
  /// **'امسح المحادثة'**
  String get chatMainClear;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'المحادثة اتمسحت'**
  String get chatMainCleared;

  /// L · opens S-11 with the same filters
  ///
  /// In ar, this message translates to:
  /// **'افتح في الحركات'**
  String get chatMainOpenTransactions;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيكتب'**
  String get chatMainTypingA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'إنت قلت: {text}'**
  String chatMainUserA11y(String text);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'زغلول رد: {text}'**
  String chatMainZaghlolA11y(String text);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'رسم صغير بيقارن الأرقام اللي فوق'**
  String get chatMainChartA11y;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'صرفت كام على القهوة؟'**
  String get chatChipCoffee;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'أكتر أماكن بصرف فيها'**
  String get chatChipTopMerchants;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'إيه الفواتير الجاية؟'**
  String get chatChipDues;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'فاضلي كام في الميزانية؟'**
  String get chatChipBudgetLeft;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'إيه أكبر حاجة صرفتها؟'**
  String get chatChipBiggest;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'حوشت كام الشهر ده؟'**
  String get chatChipSavings;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'قارن الشهر ده باللي فات'**
  String get chatChipCompare;

  /// L · only for a card the user has
  ///
  /// In ar, this message translates to:
  /// **'صرفت كام بكارت {card}؟'**
  String chatChipCard(String card);

  /// M · FR-CHAT-03; three chips follow. No number is ever made up
  ///
  /// In ar, this message translates to:
  /// **'لسه مبعرفش أجاوب على ده. جرّب واحد من دول:'**
  String get chatFallbackText;

  /// M · slot ambiguous; candidates appear as chips
  ///
  /// In ar, this message translates to:
  /// **'تقصد أنهي واحد؟'**
  String get chatAnswerPickOne;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get chatPeriodToday;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'امبارح'**
  String get chatPeriodYesterday;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع ده'**
  String get chatPeriodThisWeek;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع اللي فات'**
  String get chatPeriodLastWeek;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'شهر المرتب ده'**
  String get chatPeriodThisCycle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'شهر المرتب اللي فات'**
  String get chatPeriodLastCycle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get chatPeriodThisMonth;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get chatPeriodLastMonth;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'من أول السنة'**
  String get chatPeriodSinceYearStart;

  /// L · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{في آخر شهر} =2{في آخر شهرين} few{في آخر {n} شهور} many{في آخر {n} شهر} other{في آخر {n} شهر}}'**
  String chatPeriodLastMonths(int count, String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'من {start} لحد {end}'**
  String chatPeriodRange(String start, String end);

  /// L · count:int, n · for upcoming dues
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بكرة} =2{في اليومين الجايين} few{في الـ {n} أيام الجايين} many{في الـ {n} يوم الجايين} other{في الـ {n} يوم الجايين}}'**
  String chatPeriodNextDays(int count, String n);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'لحد القبض'**
  String get chatPeriodUntilPayday;

  /// L · printed before each answer when there are 2+ currencies
  ///
  /// In ar, this message translates to:
  /// **'{currency, select, EGP{بالجنيه:} USD{بالدولار:} EUR{باليورو:} GBP{بالجنيه الإسترليني:} SAR{بالريال السعودي:} AED{بالدرهم الإماراتي:} KWD{بالدينار الكويتي:} other{بـ{currency}:}}'**
  String chatAnswerCurrencyLead(String currency);

  /// E · spend_on
  ///
  /// In ar, this message translates to:
  /// **'صرفت {amount} على {subject} {span}.'**
  String chatAnswerSpendOn(String amount, String subject, String span);

  /// E · times = common_unit_visits or common_unit_orders
  ///
  /// In ar, this message translates to:
  /// **'صرفت {amount} على {subject} {span} في {times}.'**
  String chatAnswerSpendOnCount(
    String amount,
    String subject,
    String span,
    String times,
  );

  /// E · trend:select(up/down/other)
  ///
  /// In ar, this message translates to:
  /// **'صرفت {amount} {span}، {trend, select, up{أكتر من {spanB} بـ {delta}} down{أقل من {spanB} بـ {delta}} other{زي {spanB} تقريباً}}.'**
  String chatAnswerCompare(
    String amount,
    String span,
    String trend,
    String spanB,
    String delta,
  );

  /// E
  ///
  /// In ar, this message translates to:
  /// **'أكتر الأماكن {span}: {list}.'**
  String chatAnswerTopMerchants(String span, String list);

  /// E
  ///
  /// In ar, this message translates to:
  /// **'رصيد {account} {amount}، آخر تحديث {when}.'**
  String chatAnswerBalance(String account, String amount, String when);

  /// E
  ///
  /// In ar, this message translates to:
  /// **'فاضل في {account} {available} من {limit}.'**
  String chatAnswerBalanceCredit(
    String account,
    String available,
    String limit,
  );

  /// E
  ///
  /// In ar, this message translates to:
  /// **'لسه معرفش رصيد {account}. هيظهر مع أول رسالة فيها الرصيد.'**
  String chatAnswerBalanceUnknown(String account);

  /// E · budget_remaining
  ///
  /// In ar, this message translates to:
  /// **'فاضلك {left} من ميزانية {subject}.'**
  String chatAnswerBudgetLeft(String left, String subject);

  /// E · overall budget
  ///
  /// In ar, this message translates to:
  /// **'فاضلك {left} من الميزانية، يعني {perDay} في اليوم لحد القبض.'**
  String chatAnswerBudgetLeftPerDay(String left, String perDay);

  /// E · calm, no emoji
  ///
  /// In ar, this message translates to:
  /// **'{subject} عدّى ميزانيته بـ {gap}.'**
  String chatAnswerBudgetOver(String subject, String gap);

  /// E · plus budget_overview_emptyAction
  ///
  /// In ar, this message translates to:
  /// **'مفيش ميزانية متحطة لـ {subject}. تحب تحطها؟'**
  String chatAnswerBudgetNone(String subject);

  /// E · count:int, n · upcoming_dues. =0 is the no-data case for dues
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش فواتير ولا أقساط {span}.} =1{عليك دفعة واحدة {span}: {list}.} =2{عليك دفعتين {span}: {list}، المجموع {amount}.} few{عليك {n} دفعات {span}: {list}، المجموع {amount}.} many{عليك {n} دفعة {span}: {list}، المجموع {amount}.} other{عليك {n} دفعة {span}: {list}، المجموع {amount}.}}'**
  String chatAnswerDues(
    int count,
    String span,
    String list,
    String amount,
    String n,
  );

  /// E
  ///
  /// In ar, this message translates to:
  /// **'أكبر حاجة صرفتها {span} كانت {amount} عند {merchant} يوم {date}.'**
  String chatAnswerBiggest(
    String span,
    String amount,
    String merchant,
    String date,
  );

  /// T-429 · biggest expense without a place
  ///
  /// In ar, this message translates to:
  /// **'أكبر حاجة صرفتها {span} كانت {amount} يوم {date}.'**
  String chatAnswerBiggestNoPlace(String span, String amount, String date);

  /// T-429 · biggest expense without a place
  ///
  /// In ar, this message translates to:
  /// **'أكبر حاجة صرفتها {span} كانت {amount} ({category}) يوم {date}.'**
  String chatAnswerBiggestNoPlaceCategory(
    String span,
    String amount,
    String category,
    String date,
  );

  /// E · state:select(short/other).
  ///
  /// In ar, this message translates to:
  /// **'{state, select, short{{span} صرفت أكتر من دخلك بـ {gap}.} other{{span} حوشت {saved}، يعني {percent} من دخلك.}}'**
  String chatAnswerSavings(
    String state,
    String span,
    String gap,
    String saved,
    String percent,
  );

  /// E · how much the user exchanged (T-282): span, given, received, unit (currency code), rate (a money amount).
  ///
  /// In ar, this message translates to:
  /// **'{span} غيّرت {given} وخدت {received}. سعر البنك: {unit} الواحد بـ {rate}.'**
  String chatAnswerExchange(
    String span,
    String given,
    String received,
    String unit,
    String rate,
  );

  /// E · spend_on_card
  ///
  /// In ar, this message translates to:
  /// **'صرفت {amount} بكارت {card} {span}.'**
  String chatAnswerSpendCard(String amount, String card, String span);

  /// E · EC-33
  ///
  /// In ar, this message translates to:
  /// **'مفيش صرف على {subject} من {start} لحد {end}.'**
  String chatAnswerNoData(String subject, String start, String end);

  /// E · EC-33
  ///
  /// In ar, this message translates to:
  /// **'مفيش بيانات للفترة دي.'**
  String get chatAnswerNoDataGeneric;

  /// E · with common_action_tryAgain
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة وأنا بقرا بياناتك. جرّب تاني.'**
  String get chatAnswerError;

  /// M · Rive tourGuide, when the toggle is switched on
  ///
  /// In ar, this message translates to:
  /// **'تمام، قلبي جامد وإنت كمان! هقصف على الصرف بس، مش عليك.'**
  String get chatRoastOn;

  /// M
  ///
  /// In ar, this message translates to:
  /// **'رجعنا للجد. الأرقام زي ما هي.'**
  String get chatRoastOff;

  /// M · after a typed "roast me" while the toggle is off
  ///
  /// In ar, this message translates to:
  /// **'ده كان قصف سريع. تحب أفتح مود القصف؟'**
  String get chatRoastOfferToggle;

  /// M · fact: delivery orders and amount
  ///
  /// In ar, this message translates to:
  /// **'{orders} بـ {amount} دليفري {span}؟ السواق حافظ عنوانك أكتر مني! 😄'**
  String chatRoastDelivery(String orders, String amount, String span);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'{amount} دليفري {span}.. المطبخ مستني زيارة منك!'**
  String chatRoastDeliveryAlt(String amount, String span);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'{amount} قهوة {span}؟ كده إنت شريك في مزرعة البن! ☕'**
  String chatRoastCoffee(String amount, String span);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'القهوة {span} بـ {amount}. للأسف الكافيين مبيدفعش فواتيرك 😄'**
  String chatRoastCoffeeAlt(String span, String amount);

  /// M · never an essential category
  ///
  /// In ar, this message translates to:
  /// **'{category} واخد {percent} من صرفك. ده مش بند، ده هواية!'**
  String chatRoastTopCategory(String category, String percent);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'{category} واخد {percent} من صرفك ولسه بيطلب كمان!'**
  String chatRoastTopCategoryAlt(String category, String percent);

  /// M · fact: biggest single non-essential expense
  ///
  /// In ar, this message translates to:
  /// **'{amount} مرة واحدة عند {merchant}؟ ده مش مشوار، ده قرار كبير!'**
  String chatRoastSplurge(String amount, String merchant);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'{amount} عند {merchant} دفعة واحدة {span}. ده يوم تاريخي في المحفظة!'**
  String chatRoastSplurgeAlt(String amount, String merchant, String span);

  /// M · fact: peak spending day (chart 5)
  ///
  /// In ar, this message translates to:
  /// **'محفظتك بتخاف من يوم {peakDay}، وعندها حق!'**
  String chatRoastWeekend(String peakDay);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'يوم {peakDay} بتصرف في المتوسط {amount}. باقي الأيام بتغير منه!'**
  String chatRoastWeekendAlt(String peakDay, String amount);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'اشتراكاتك بتاخد {yearly} في السنة. فيهم حاجة بتفتحها فعلاً؟'**
  String chatRoastSubscriptions(String yearly);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'اشتراكاتك بـ {yearly} في السنة شغالة حتى وإنت نايم!'**
  String chatRoastSubscriptionsAlt(String yearly);

  /// M · fact: delivery orders after the hour in chart 5
  ///
  /// In ar, this message translates to:
  /// **'أوردرات بعد الساعة {time}؟ التطبيق صاحي أكتر منك!'**
  String chatRoastLateNight(String time);

  /// M · only when a gold price exists (R8). grams = common_unit_grams
  ///
  /// In ar, this message translates to:
  /// **'{amount} على {category} كانوا يجيبوا {grams} دهب عيار {karat}. بس كانت حلوة، صح؟'**
  String chatRoastGoldEquivalent(
    String amount,
    String category,
    String grams,
    String karat,
  );

  /// M · R4: the only line used when spending exceeds income or a bill is overdue. No emoji
  ///
  /// In ar, this message translates to:
  /// **'النهارده مش هقصف جبهتك، الأرقام محتاجة جد. تحب نبص على أكبر بند سوا؟'**
  String get chatRoastGentle;

  /// M · no eligible fact
  ///
  /// In ar, this message translates to:
  /// **'دورت على حاجة أقصفك بيها ومالقيتش! إنت منظم غصب عني 👏'**
  String get chatRoastClean;

  /// S · above the disclaimer, always visible
  ///
  /// In ar, this message translates to:
  /// **'دي أفكار عامة مش نصيحة مالية.'**
  String get roiTipsDisclaimerSummary;

  /// S · simple standard Arabic (disclaimer exception). Legal sign-off: Q-23
  ///
  /// In ar, this message translates to:
  /// **'هذه اقتراحات عامة وليست نصيحة مالية أو استثمارية. الأرقام تقديرية وقد تختلف عن الواقع.'**
  String get roiTipsDisclaimer;

  /// S · years:select(two/other). Figures are rough examples from the user's own spending
  ///
  /// In ar, this message translates to:
  /// **'{years, select, two{السنة الأولى: توفير حوالين {year1}. السنة التانية: حوالين {year2}.} other{السنة الأولى: توفير حوالين {year1}.}}'**
  String roiTipsProjection(String years, String year1, String year2);

  /// B · opens S-73
  ///
  /// In ar, this message translates to:
  /// **'شارك'**
  String get roiTipsShare;

  /// B · hides the tip
  ///
  /// In ar, this message translates to:
  /// **'مش ليّا'**
  String get roiTipsNotForMe;

  /// N + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'اتشالت. مش هتظهرلك تاني.'**
  String get roiTipsDismissed;

  /// A · count:int, n · the badge on the Tips segment
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{نصيحة جديدة واحدة} =2{نصيحتين جداد} few{{n} نصايح جديدة} many{{n} نصيحة جديدة} other{{n} نصيحة جديدة}}'**
  String roiTipsBadgeA11y(int count, String n);

  /// T · C-28
  ///
  /// In ar, this message translates to:
  /// **'مفيش نصايح دلوقتي'**
  String get roiTipsEmptyTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'هقولك أول ما ألاقي حاجة تفيدك.'**
  String get roiTipsEmptyBody;

  /// S · plus common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'نصايح مبنية على صرفك إنت، مع جولد'**
  String get roiTipsLockedBody;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'ماكينة قهوة بدل الكافيهات'**
  String get roiRuleCoffeeTitle;

  /// E · alt = installment + running cost
  ///
  /// In ar, this message translates to:
  /// **'بتصرف {monthly} في الشهر في الكافيهات. ماكينة بالتقسيط مع البن واللبن تقريباً {alt} في الشهر.'**
  String roiRuleCoffeeBody(String monthly, String alt);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'أكل البيت بدل الدليفري كل يوم'**
  String get roiRuleDeliveryTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'الدليفري واخد {monthly} في الشهر. جهاز طبخ صغير بالتقسيط وأكل البيت تقريباً {alt} في الشهر.'**
  String roiRuleDeliveryBody(String monthly, String alt);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'فلتر مية بدل الإزايز'**
  String get roiRuleWaterTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'إزايز المية والجراكن بـ {monthly} في الشهر. فلتر مية بالتقسيط مع تغيير الشمعات تقريباً {alt} في الشهر.'**
  String roiRuleWaterBody(String monthly, String alt);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'فلوسك واقفة من غير عائد'**
  String get roiRuleIdleCashTitle;

  /// E · the rate is an example, not an offer and not guaranteed
  ///
  /// In ar, this message translates to:
  /// **'في حسابك {idle} زيادة عن ميزانيتك بقالهم أكتر من عشرين يوم من غير عائد. صندوق نقدي أو شهادة ممكن يشغّلوهم. معدل مثال للتوضيح: {exampleRate}.'**
  String roiRuleIdleCashBody(String idle, String exampleRate);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'مشاويرك المتكررة بالتطبيقات'**
  String get roiRuleCommuteTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'مشاويرك بتطبيقات التوصيل بـ {monthly} في الشهر. وسيلة مواصلات بالتقسيط مع مواصلات عامة للمشاوير الطويلة تقريباً {alt} في الشهر.'**
  String roiRuleCommuteBody(String monthly, String alt);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'سدد الكريدت كارد كله'**
  String get roiRuleCardInterestTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'عليك {balance} على الكريدت كارد وعندك كاش أكتر منه. السداد الكامل قبل ميعاد الكشف بيوفر الفوايد. معدل مثال للتوضيح: {exampleRate} في الشهر.'**
  String roiRuleCardInterestBody(String balance, String exampleRate);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'اشتراك سنوي واحد بدل كذا اشتراك'**
  String get roiRuleSubscriptionsTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'بتدفع {monthly} في الشهر على اشتراكات كتير. باقة سنوية مشتركة ممكن تنزلها لحوالين {alt} في الشهر.'**
  String roiRuleSubscriptionsBody(String monthly, String alt);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'اشتري الأساسيات مرة واحدة يوم القبض'**
  String get roiRuleStaplesTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'بتشتري الأساسيات على مرات صغيرة بـ {monthly} في الشهر. شراء بالجملة مرة واحدة يوم القبض ممكن يخليها حوالين {alt}.'**
  String roiRuleStaplesBody(String monthly, String alt);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'انسخ'**
  String get commonActionCopy;

  /// B · opens the support link (mail, UX-A-06). Used with common_support_codeLabel wherever support is offered
  ///
  /// In ar, this message translates to:
  /// **'كلّم الدعم'**
  String get commonActionContactSupport;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول'**
  String get commonActionSignIn;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اخرج من الحساب'**
  String get commonActionSignOut;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'إدارة'**
  String get commonActionManage;

  /// L · D-57(f), the install ID shown so support can find the phone
  ///
  /// In ar, this message translates to:
  /// **'كود الدعم'**
  String get commonSupportCodeLabel;

  /// L · Latin, LTR, selectable; never mirrored
  ///
  /// In ar, this message translates to:
  /// **'{supportCode}'**
  String commonSupportCodeValue(String supportCode);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'اتنسخ ✓'**
  String get commonSupportCodeCopied;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'انسخ كود الدعم {supportCode}'**
  String commonSupportCodeCopyA11y(String supportCode);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'ادّي كود الدعم ده للدعم عشان يلاقي موبايلك.'**
  String get commonSupportHint;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsMainTitle;

  /// L · count:int, n · FR-ONB-11, shown only while a step is skipped
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فاضل خطوة واحدة في الإعداد} =2{فاضل خطوتين في الإعداد} few{فاضل {n} خطوات في الإعداد} many{فاضل {n} خطوة في الإعداد} other{فاضل {n} خطوة في الإعداد}}'**
  String settingsMainFinishSetup(int count, String n);

  /// L · Gold row title for Free
  ///
  /// In ar, this message translates to:
  /// **'زغلول جولد'**
  String get settingsMainGoldCardTitle;

  /// L · plan = monthly / yearly / other
  ///
  /// In ar, this message translates to:
  /// **'{plan, select, monthly{جولد · شهري} yearly{جولد · سنوي} other{جولد}}'**
  String settingsMainGoldActive(String plan);

  /// L · opens S-68
  ///
  /// In ar, this message translates to:
  /// **'إنت على الباقة المجانية'**
  String get settingsMainFreePlanNote;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get settingsMainSectionGeneral;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get settingsMainSectionData;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'التفضيلات'**
  String get settingsMainPreferences;

  /// L · Zaghlol's own alerts (Q-17)
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات'**
  String get settingsMainNotifications;

  /// L · glossary
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيقرا منين'**
  String get settingsMainCapture;

  /// C · state = ok / attention / other
  ///
  /// In ar, this message translates to:
  /// **'{state, select, ok{كله شغال} attention{محتاج انتباه} other{لسه متظبطش}}'**
  String settingsMainCaptureSub(String state);

  /// L · glossary
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات'**
  String get settingsMainCategories;

  /// L · glossary
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية'**
  String get settingsMainBackup;

  /// L · state = never / other
  ///
  /// In ar, this message translates to:
  /// **'{state, select, never{لسه مفيش نسخة} other{آخر نسخة {date}}}'**
  String settingsMainBackupSub(String state, String date);

  /// L · glossary
  ///
  /// In ar, this message translates to:
  /// **'إكسيل وكشوف البنوك'**
  String get settingsMainExports;

  /// L · glossary
  ///
  /// In ar, this message translates to:
  /// **'خصوصيتك'**
  String get settingsMainPrivacy;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عن زغلول'**
  String get settingsMainAbout;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات'**
  String get categoriesListTitle;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات'**
  String get categoriesListTabCategories;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'القواعد'**
  String get categoriesListTabRules;

  /// L · count:int, n · row subtitle
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تصنيف فرعي واحد} =2{تصنيفين فرعيين} few{{n} تصنيفات فرعية} many{{n} تصنيف فرعي} other{{n} تصنيف فرعي}}'**
  String categoriesListSubCount(int count, String n);

  /// S · read-only for Free
  ///
  /// In ar, this message translates to:
  /// **'دي تصنيفات زغلول الأساسية. جولد بيخليك تضيف تصنيفات فرعية.'**
  String get categoriesListSystemNote;

  /// L · + common_gold_badge; Free opens S-68
  ///
  /// In ar, this message translates to:
  /// **'تصنيف جديد'**
  String get categoriesListNew;

  /// L · + common_gold_badge
  ///
  /// In ar, this message translates to:
  /// **'تصنيف فرعي جديد'**
  String get categoriesListNewSub;

  /// L · count:int, n · section header
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش قواعد} =1{قاعدة واحدة} =2{قاعدتين} few{{n} قواعد} many{{n} قاعدة} other{{n} قاعدة}}'**
  String categoriesListRulesCount(int count, String n);

  /// L · search field
  ///
  /// In ar, this message translates to:
  /// **'دوّر في القواعد'**
  String get categoriesListRulesSearch;

  /// A · each rule row
  ///
  /// In ar, this message translates to:
  /// **'{merchant} بيتصنف {category}'**
  String categoriesListRuleA11y(String merchant, String category);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'غيّر تصنيف القاعدة'**
  String get categoriesListRuleEditA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'امسح القاعدة'**
  String get categoriesListRuleDeleteA11y;

  /// S · empty rules state, Rive tourGuide allowed
  ///
  /// In ar, this message translates to:
  /// **'لما تصلّح تصنيف، هسألك لو عايزني أفتكره.'**
  String get categoriesListRulesEmpty;

  /// T · C-18 dialog
  ///
  /// In ar, this message translates to:
  /// **'تمسح القاعدة دي؟'**
  String get categoriesListRuleDeleteTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'زغلول مش هيطبّقها على الحركات الجاية.'**
  String get categoriesListRuleDeleteBody;

  /// N · + common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'القاعدة اتمسحت'**
  String get categoriesListRuleDeleted;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش قاعدة بالاسم ده'**
  String get categoriesListNoResults;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تصنيف جديد'**
  String get categoriesEditTitleNew;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'عدّل التصنيف'**
  String get categoriesEditTitleEdit;

  /// L · 1 to 30 characters, unique (common_validation_nameRequired, …nameLength, …nameTaken)
  ///
  /// In ar, this message translates to:
  /// **'اسم التصنيف'**
  String get categoriesEditName;

  /// L · parent picker
  ///
  /// In ar, this message translates to:
  /// **'تحت تصنيف'**
  String get categoriesEditParent;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مفيش (تصنيف رئيسي)'**
  String get categoriesEditParentNone;

  /// L · bucket picker (BR-CAT-02)
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get categoriesEditBucket;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'أساسيات'**
  String get categoriesEditBucketNeeds;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'رفاهيات'**
  String get categoriesEditBucketWants;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'التزامات'**
  String get categoriesEditBucketObligations;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تحويش'**
  String get categoriesEditBucketSavings;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get categoriesEditBucketIncome;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'عطاء'**
  String get categoriesEditBucketGiving;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار النوع'**
  String get categoriesEditBucketRequired;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الأيقونة'**
  String get categoriesEditIcon;

  /// L · from the approved palette
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get categoriesEditColor;

  /// B · destructive, edit mode only
  ///
  /// In ar, this message translates to:
  /// **'امسح التصنيف'**
  String get categoriesEditDelete;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تمسح \"{category}\"؟'**
  String categoriesEditDeleteTitle(String category);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار تصنيف تتنقل له حركاته قبل ما نمسحه.'**
  String get categoriesEditDeleteBody;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'انقل الحركات لـ'**
  String get categoriesEditMoveTo;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار تصنيف تتنقل له الحركات'**
  String get categoriesEditMoveRequired;

  /// B · destructive
  ///
  /// In ar, this message translates to:
  /// **'امسح وانقل'**
  String get categoriesEditDeleteConfirm;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'التصنيف اتمسح والحركات اتنقلت'**
  String get categoriesEditDeleted;

  /// S · locked state + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات الخاصة بيك مع جولد'**
  String get categoriesEditLockedBody;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'قالب رسالة جديد'**
  String get templatesBuilderTitle;

  /// L · block 1
  ///
  /// In ar, this message translates to:
  /// **'الصق رسالة أو اختار واحدة'**
  String get templatesBuilderPickTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'من اللي مستني رأيك'**
  String get templatesBuilderFromReview;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الصق رسالة'**
  String get templatesBuilderPaste;

  /// S · empty state
  ///
  /// In ar, this message translates to:
  /// **'الصق رسالة من البنك عشان نبدأ'**
  String get templatesBuilderEmpty;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الرسالة بتفضل على موبايلك ومش بتتبعت لحد.'**
  String get templatesBuilderPrivate;

  /// L · block 2
  ///
  /// In ar, this message translates to:
  /// **'علّم الأجزاء'**
  String get templatesBuilderTagTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'دوس على الجزء وبعدين اختار هو إيه.'**
  String get templatesBuilderTapHint;

  /// C · required
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get templatesBuilderTagAmount;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get templatesBuilderTagCurrency;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'التاجر'**
  String get templatesBuilderTagMerchant;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'آخر أربع أرقام'**
  String get templatesBuilderTagLast4;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get templatesBuilderTagBalance;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get templatesBuilderTagDate;

  /// L · options common_txnType_expense / common_txnType_income
  ///
  /// In ar, this message translates to:
  /// **'الاتجاه'**
  String get templatesBuilderDirection;

  /// L · required
  ///
  /// In ar, this message translates to:
  /// **'اسم المرسل'**
  String get templatesBuilderSender;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'زي ما بيظهر على الرسايل'**
  String get templatesBuilderSenderHint;

  /// L · block 3
  ///
  /// In ar, this message translates to:
  /// **'جرّب القالب'**
  String get templatesBuilderTestTitle;

  /// S · done, total
  ///
  /// In ar, this message translates to:
  /// **'الرسايل الشبه دي اللي القالب فهمها: {done} من {total}'**
  String templatesBuilderTestResult(String done, String total);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'في رسالة مافهمتهاش'**
  String get templatesBuilderTestFailTitle;

  /// S · state = amount / direction / other
  ///
  /// In ar, this message translates to:
  /// **'{state, select, amount{مش لاقي المبلغ فيها.} direction{مش عارف دي صرف ولا دخل.} other{شكلها مختلف عن القالب.}}'**
  String templatesBuilderTestFailReason(String state);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'احفظ القالب'**
  String get templatesBuilderSave;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'القالب اتحفظ ✓'**
  String get templatesBuilderSaved;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'علّم المبلغ الأول'**
  String get templatesBuilderErrorAmount;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المرسل'**
  String get templatesBuilderErrorSender;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'القالب لازم يقرا الرسالة اللي عملته عليها'**
  String get templatesBuilderErrorSelfParse;

  /// S · locked state + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'علّم زغلول يفهم رسايل بنك مش مدعوم، مع جولد'**
  String get templatesBuilderLockedBody;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية'**
  String get backupSettingsTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'النسخة تتحفظ فين؟'**
  String get backupSettingsWhere;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get backupSettingsAccount;

  /// L · text button
  ///
  /// In ar, this message translates to:
  /// **'غيّر'**
  String get backupSettingsAccountChange;

  /// L · size = common_fileSize_mb
  ///
  /// In ar, this message translates to:
  /// **'آخر نسخة: {date} · {size}'**
  String backupSettingsLast(String date, String size);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'لسه ما عملتش نسخة'**
  String get backupSettingsNever;

  /// S · Free, never backed up
  ///
  /// In ar, this message translates to:
  /// **'النسخة الأولى ببلاش، وبتحمي بياناتك لو الموبايل ضاع.'**
  String get backupSettingsFreeNudge;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اعمل نسخة دلوقتي'**
  String get backupSettingsNow;

  /// S · Free (FR-BAK-08)
  ///
  /// In ar, this message translates to:
  /// **'النسخة الجديدة بتحل محل القديمة.'**
  String get backupSettingsFreeReplaces;

  /// L · + common_gold_badge
  ///
  /// In ar, this message translates to:
  /// **'نسخ تلقائي'**
  String get backupSettingsAuto;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'مقفول'**
  String get backupSettingsAutoOff;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كل يوم'**
  String get backupSettingsAutoDaily;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كل أسبوع'**
  String get backupSettingsAutoWeekly;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كل شهر'**
  String get backupSettingsAutoMonthly;

  /// S · + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'النسخ التلقائي مع جولد'**
  String get backupSettingsAutoLocked;

  /// L · Gold, up to five
  ///
  /// In ar, this message translates to:
  /// **'النسخ المحفوظة'**
  String get backupSettingsVersions;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'جولد بيحتفظ بخمس نسخ'**
  String get backupSettingsVersionsLocked;

  /// S · FR-BAK-09
  ///
  /// In ar, this message translates to:
  /// **'لو بقيت جولد، نسختك الحالية بتبقى أول نسخة في السجل.'**
  String get backupSettingsGoldKeeps;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر النسخة'**
  String get backupSettingsPassphrase;

  /// L · text button
  ///
  /// In ar, this message translates to:
  /// **'غيّر'**
  String get backupSettingsPassphraseChange;

  /// L · opens S-04
  ///
  /// In ar, this message translates to:
  /// **'استرجاع نسخة'**
  String get backupSettingsRestore;

  /// S · FR-BAK-06
  ///
  /// In ar, this message translates to:
  /// **'في النسخة: حركاتك وإعداداتك وتصنيفاتك وقواعدك والكروت اللي مش بتتابعها.'**
  String get backupSettingsIncludes;

  /// S · FR-BAK-07
  ///
  /// In ar, this message translates to:
  /// **'مفيهاش مفاتيح الحماية ولا أذونات الموبايل. هتفعّلهم من جديد بعد الاسترجاع.'**
  String get backupSettingsExcludes;

  /// N · count:int, n · Free, older than 30 days (A-67); + backup_settings_now
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آخر نسخة بقالها يوم} =2{آخر نسخة بقالها يومين} few{آخر نسخة بقالها {n} أيام} many{آخر نسخة بقالها {n} يوم} other{آخر نسخة بقالها {n} يوم}}'**
  String backupSettingsStale(int count, String n);

  /// L · C-27 with common_progress_percent, Rive counting
  ///
  /// In ar, this message translates to:
  /// **'بعمل النسخة…'**
  String get backupSettingsRunning;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تقدر تلغي قبل ما الرفع يخلص.'**
  String get backupSettingsCancelNote;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'النسخة اتعملت ✓'**
  String get backupSettingsDone;

  /// S · maps NetworkFailure in backup
  ///
  /// In ar, this message translates to:
  /// **'النسخة ماتعملتش لأن النت مش ثابت. النسخة اللي فاتت لسه موجودة.'**
  String get backupSettingsErrorNetwork;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'المساحة على {provider} خلصت. فضّي مساحة وجرّب تاني. النسخة اللي فاتت لسه موجودة.'**
  String backupSettingsErrorStorage(String provider);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الدخول على {provider} خلص. سجّل دخول تاني وجرّب تاني.'**
  String backupSettingsErrorAuth(String provider);

  /// S · ICLOUD_UNAVAILABLE
  ///
  /// In ar, this message translates to:
  /// **'iCloud مش شغال على الموبايل ده. سجّل دخول بحساب Apple من إعدادات الآيفون وشغّل iCloud Drive.'**
  String get backupSettingsErrorIcloud;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'النسخة الاحتياطية ماتعملتش. جرّب تاني.'**
  String get backupSettingsErrorGeneric;

  /// S · T-270 · dev/staging builds only, DRIVE_NOT_CONFIGURED; the define names stay in Latin
  ///
  /// In ar, this message translates to:
  /// **'النسخة الاحتياطية على Google Drive مش هتشتغل في نسخة التجربة دي: اتعملت من غير الـ client ID بتاع تسجيل الدخول بجوجل (ZAGHLOL_GOOGLE_SERVER_CLIENT_ID على أندرويد، ZAGHLOL_GOOGLE_IOS_CLIENT_ID على الآيفون). بياناتك في أمان على موبايلك. اعمل build للتطبيق تاني بالـ client ID من مشروع Google Cloud.'**
  String get backupSettingsErrorNotConfiguredDev;

  /// S · T-270 · store builds, DRIVE_NOT_CONFIGURED
  ///
  /// In ar, this message translates to:
  /// **'النسخة الاحتياطية على Google Drive مش متاحة في النسخة دي من زغلول. بياناتك في أمان على موبايلك. حدّث التطبيق وجرّب تاني.'**
  String get backupSettingsErrorNotConfigured;

  /// S · T-270 · iCloud took the file but hasn't confirmed the upload
  ///
  /// In ar, this message translates to:
  /// **'النسخة اتحفظت في iCloud على الموبايل، بس لسه بتترفع. هتتحسب نسختك الاحتياطية أول ما الرفع يخلص، فخلّي الموبايل على النت.'**
  String get backupSettingsPendingUpload;

  /// T · first backup
  ///
  /// In ar, this message translates to:
  /// **'اختار كلمة سر للنسخة'**
  String get backupPassphraseTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get backupPassphraseNew;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'اكتبها تاني'**
  String get backupPassphraseConfirm;

  /// C · strength meter
  ///
  /// In ar, this message translates to:
  /// **'ضعيفة'**
  String get backupPassphraseWeak;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كويسة'**
  String get backupPassphraseFair;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'قوية'**
  String get backupPassphraseStrong;

  /// S · FR-BAK-01
  ///
  /// In ar, this message translates to:
  /// **'لو نسيت كلمة السر، محدش يقدر يفتح نسختك، ولا حتى إحنا.'**
  String get backupPassphraseWarning;

  /// L · checkbox, required
  ///
  /// In ar, this message translates to:
  /// **'فاهم إنها مش بتترجّع'**
  String get backupPassphraseUnderstand;

  /// S · UX-A-01, fixed length
  ///
  /// In ar, this message translates to:
  /// **'استخدم عشرة حروف على الأقل'**
  String get backupPassphraseTooShort;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر في الخانتين مش زي بعض'**
  String get backupPassphraseMismatch;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'علّم إنك فاهم الأول'**
  String get backupPassphraseAckRequired;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'احفظ وابدأ النسخة'**
  String get backupPassphraseSave;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'غيّر كلمة سر النسخة'**
  String get backupPassphraseChangeTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية'**
  String get backupPassphraseCurrent;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية مش صح'**
  String get backupPassphraseCurrentWrong;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر اتغيرت ✓'**
  String get backupPassphraseChanged;

  /// T · glossary
  ///
  /// In ar, this message translates to:
  /// **'إكسيل وكشوف البنوك'**
  String get exportsMainTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'تصدير'**
  String get exportsMainExportSection;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الصيغة'**
  String get exportsMainFormat;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'CSV'**
  String get exportsMainFormatCsv;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'Excel'**
  String get exportsMainFormatExcel;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get exportsMainDates;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات'**
  String get exportsMainCategories;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'كل التصنيفات'**
  String get exportsMainCategoriesAll;

  /// L · options common_cardFilter_all and the card filter sheet
  ///
  /// In ar, this message translates to:
  /// **'الكروت'**
  String get exportsMainCards;

  /// L · fixed count
  ///
  /// In ar, this message translates to:
  /// **'معاينة أول عشرين صف'**
  String get exportsMainPreview;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات في الفترة دي'**
  String get exportsMainPreviewEmpty;

  /// S · + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'المعاينة ببلاش. التصدير مع جولد.'**
  String get exportsMainFreePreview;

  /// B · + common_gold_badge
  ///
  /// In ar, this message translates to:
  /// **'صدّر'**
  String get exportsMainExport;

  /// S · FR-EXP-07
  ///
  /// In ar, this message translates to:
  /// **'كل صف فيه عملته، ومفيش أي تحويل بين العملات.'**
  String get exportsMainCurrencyNote;

  /// S · T-432 (CSV is transactions only)
  ///
  /// In ar, this message translates to:
  /// **'الأهداف وحركاتها في ملف الإكسل، مش في الـCSV.'**
  String get exportsMainCsvGoalsNote;

  /// S · FR-EXP-05, FR-SEC-06
  ///
  /// In ar, this message translates to:
  /// **'الملف اللي بتصدّره مش متشفّر. احفظه في مكان بتثق فيه.'**
  String get exportsMainUnencrypted;

  /// L · C-27
  ///
  /// In ar, this message translates to:
  /// **'بجهّز الملف…'**
  String get exportsMainPreparing;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'الملف جاهز ✓'**
  String get exportsMainReady;

  /// B · system file picker
  ///
  /// In ar, this message translates to:
  /// **'احفظ الملف'**
  String get exportsMainSave;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أجهّز الملف. جرّب تاني.'**
  String get exportsMainFailed;

  /// L · + common_gold_badge
  ///
  /// In ar, this message translates to:
  /// **'استيراد'**
  String get exportsImportSection;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ملف زغلول CSV'**
  String get exportsImportZaghlolCsv;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب PDF'**
  String get exportsImportPdfTitle;

  /// L · banks = supported PDF banks (FR-EXP-04), joined with the locale list format
  ///
  /// In ar, this message translates to:
  /// **'{banks}'**
  String exportsImportPdfBanks(String banks);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كشف بنك أونلاين'**
  String get exportsImportOnlineTitle;

  /// L · banks = Wise, Revolut, Monzo, bunq, N26, Payoneer (FR-EXP-06), Latin
  ///
  /// In ar, this message translates to:
  /// **'{banks}'**
  String exportsImportOnlineBanks(String banks);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اختار الملف'**
  String get exportsImportPick;

  /// L · Rive scanning, C-27. The file is read on the phone
  ///
  /// In ar, this message translates to:
  /// **'بقرا الملف…'**
  String get exportsImportParsing;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الكشف محمي بكلمة سر'**
  String get exportsImportPasswordTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة السر. بتتستخدم على موبايلك بس ومش بتتحفظ.'**
  String get exportsImportPasswordBody;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر الكشف'**
  String get exportsImportPasswordLabel;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر دي غلط'**
  String get exportsImportPasswordWrong;

  /// L · count:int, n · summary line; the empty file has its own state
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{لقيت حركة واحدة} =2{لقيت حركتين} few{لقيت {n} حركات} many{لقيت {n} حركة} other{لقيت {n} حركة}}'**
  String exportsImportFound(int count, String n);

  /// S · count:int, n · row hidden when 0
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حركة واحدة موجودة عندك (هتتخطى)} =2{حركتين موجودين عندك (هيتخطوا)} few{{n} حركات موجودة عندك (هتتخطى)} many{{n} حركة موجودة عندك (هتتخطى)} other{{n} حركة موجودة عندك (هتتخطى)}}'**
  String exportsImportDuplicates(int count, String n);

  /// L · count:int, n · expandable; row hidden when 0 (FR-CAP-06)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{كارت واحد مش متتبع (هيتخطى)} =2{كارتين مش متتبعين (هيتخطوا)} few{{n} كروت مش متتبعة (هتتخطى)} many{{n} كارت مش متتبعين (هيتخطوا)} other{{n} كارت مش متتبعين (هيتخطوا)}}'**
  String exportsImportUntracked(int count, String n);

  /// B · count:int, n · shown only when at least one is new
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{استورد حركة} =2{استورد حركتين} few{استورد {n} حركات} many{استورد {n} حركة} other{استورد {n} حركة}}'**
  String exportsImportImportButton(int count, String n);

  /// S · replaces the button
  ///
  /// In ar, this message translates to:
  /// **'كل الحركات دي موجودة عندك قبل كده'**
  String get exportsImportNothingNew;

  /// L · C-27
  ///
  /// In ar, this message translates to:
  /// **'بضيف الحركات…'**
  String get exportsImportImporting;

  /// N · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{اتضافت حركة ✓} =2{اتضافت حركتين ✓} few{اتضافت {n} حركات ✓} many{اتضافت {n} حركة ✓} other{اتضافت {n} حركة ✓}}'**
  String exportsImportDone(int count, String n);

  /// T · C-28
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات في الملف ده'**
  String get exportsImportEmptyTitle;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'الملف ده مش كشف مدعوم'**
  String get exportsImportUnsupportedTitle;

  /// S · banks = both lists, joined
  ///
  /// In ar, this message translates to:
  /// **'دي الجهات المدعومة: {banks}'**
  String exportsImportUnsupportedBody(String banks);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'نوع الملف مش اللي اخترته'**
  String get exportsImportWrongType;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أقرا الملف. جرّب ملف تاني.'**
  String get exportsImportFailed;

  /// S · locked state + common_gold_unlock
  ///
  /// In ar, this message translates to:
  /// **'ضيف شهور فاتت وكشوف البنوك مع جولد'**
  String get exportsImportLockedBody;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'زغلول جولد'**
  String get goldPaywallTitle;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'اقفل'**
  String get goldPaywallCloseA11y;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'كل أدواتك في مكان واحد'**
  String get goldPaywallHeadline;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تحليل أعمق للشارتات: قارن بالشهر اللي فات واعرف هتخلص فين'**
  String get goldPaywallBenefitCharts;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'تسجيل بالصوت من غير حدود'**
  String get goldPaywallBenefitVoice;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تصدير واستيراد وكشوف البنوك'**
  String get goldPaywallBenefitExport;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'نسخ تلقائي بخمس نسخ محفوظة'**
  String get goldPaywallBenefitBackup;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'دهب وشهادات وأصول'**
  String get goldPaywallBenefitAssets;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تصنيفات وقوالب رسايل خاصة بيك'**
  String get goldPaywallBenefitCustom;

  /// C · C-31 plan card title
  ///
  /// In ar, this message translates to:
  /// **'{plan, select, monthly{شهري} yearly{سنوي} other{جولد}}'**
  String goldPaywallPlanName(String plan);

  /// L · storePrice = the store's own formatted price
  ///
  /// In ar, this message translates to:
  /// **'{plan, select, monthly{{storePrice} في الشهر} yearly{{storePrice} في السنة} other{{storePrice}}}'**
  String goldPaywallPlanPrice(String plan, String storePrice);

  /// C · yearly card
  ///
  /// In ar, this message translates to:
  /// **'الأوفر'**
  String get goldPaywallBestValue;

  /// B · Gold button, glossary. No emoji (payment)
  ///
  /// In ar, this message translates to:
  /// **'يلا نشترك'**
  String get goldPaywallContinue;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اختار باقة الأول'**
  String get goldPaywallPlanRequired;

  /// L · text button
  ///
  /// In ar, this message translates to:
  /// **'استرجع مشترياتي'**
  String get goldPaywallRestore;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الشروط'**
  String get goldPaywallTerms;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get goldPaywallPrivacy;

  /// S · simple standard Arabic (store legal line), for monthly and yearly
  ///
  /// In ar, this message translates to:
  /// **'{platform, select, ios{يتجدد الاشتراك تلقائياً ما لم يُلغَ قبل نهاية الفترة من إعدادات حساب Apple.} other{يتجدد الاشتراك تلقائياً ما لم يُلغَ قبل نهاية الفترة من Google Play.}}'**
  String goldPaywallRenewal(String platform);

  /// S · Egyptian summary above gold_paywall_renewal
  ///
  /// In ar, this message translates to:
  /// **'بيتجدد لوحده وتقدر تلغيه من المتجر في أي وقت.'**
  String get goldPaywallRenewalSummary;

  /// L · skeleton caption
  ///
  /// In ar, this message translates to:
  /// **'بحمّل الأسعار…'**
  String get goldPaywallPricesLoading;

  /// S · + common_action_tryAgain
  ///
  /// In ar, this message translates to:
  /// **'مش قادر أحمّل الأسعار. اتأكد من النت وجرّب تاني.'**
  String get goldPaywallPricesFailed;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بفتح المتجر…'**
  String get goldPaywallPurchasing;

  /// S · BR-GOLD-05
  ///
  /// In ar, this message translates to:
  /// **'الدفع لسه معلّق. جولد هيشتغل أول ما يتم.'**
  String get goldPaywallPending;

  /// L · no Gold until verified
  ///
  /// In ar, this message translates to:
  /// **'بتأكد من الدفع…'**
  String get goldPaywallVerifying;

  /// S · BR-GOLD-06, EC-44
  ///
  /// In ar, this message translates to:
  /// **'هكمّل التأكد أول ما النت يرجع.'**
  String get goldPaywallVerifyOffline;

  /// N · returns to the origin screen (N-05)
  ///
  /// In ar, this message translates to:
  /// **'جولد اشتغل ✓'**
  String get goldPaywallSuccess;

  /// M · Rive proud · purchase verified. No joke, no emoji (tone gate 1)
  ///
  /// In ar, this message translates to:
  /// **'ألف مبروك. جولد اشتغل وكل حاجة اتفتحت.'**
  String get goldPaywallSuccessMascot;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'الشراء اتلغى. مفيش حاجة اتخصمت.'**
  String get goldPaywallCancelled;

  /// S · PURCHASE_TOKEN_INVALID, PURCHASE_NOT_OWNED, PURCHASE_WRONG_APP; no Gold
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نتأكد من الشراء. جرّب «استرجع مشترياتي»، ولو لسه كلّم الدعم.'**
  String get goldPaywallInvalid;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'المتجر رجّع مشكلة. جرّب تاني كمان شوية.'**
  String get goldPaywallStoreError;

  /// L · plan = monthly / yearly / other; + common_action_manage
  ///
  /// In ar, this message translates to:
  /// **'{plan, select, monthly{إنت جولد: شهري} yearly{إنت جولد: سنوي} other{إنت جولد}}'**
  String goldPaywallAlreadyGold(String plan);

  /// S · D-54, shown on the buying phone after success; opens gold_seat_protectTitle
  ///
  /// In ar, this message translates to:
  /// **'بعد الشراء، سجّل دخول على الموبايل ده عشان تحمي الجولد.'**
  String get goldPaywallProtectNote;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'جولد وحسابك'**
  String get goldAccountTitle;

  /// L · plan = monthly / yearly / other
  ///
  /// In ar, this message translates to:
  /// **'{plan, select, monthly{جولد · شهري · بيتجدد {date}} yearly{جولد · سنوي · بيتجدد {date}} other{الباقة المجانية}}'**
  String goldAccountPlan(String plan, String date);

  /// B · Free, opens S-68
  ///
  /// In ar, this message translates to:
  /// **'شوف جولد'**
  String get goldAccountSeeGold;

  /// L · opens the store
  ///
  /// In ar, this message translates to:
  /// **'إدارة الاشتراك'**
  String get goldAccountManage;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'استرجع مشترياتي'**
  String get goldAccountRestore;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بدوّر على مشترياتك…'**
  String get goldAccountRestoring;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'الجولد رجع ✓'**
  String get goldAccountRestoreDone;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش مشتريات أقدر أرجّعها على الحساب ده'**
  String get goldAccountRestoreNone;

  /// T · expired or refunded (FR-GOLD-06)
  ///
  /// In ar, this message translates to:
  /// **'الجولد خلص'**
  String get goldAccountEndedTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'بياناتك كلها لسه موجودة، وتقدر ترجع جولد في أي وقت.'**
  String get goldAccountEndedBody;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'استخدم جولد على موبايل تاني (اختياري)'**
  String get goldAccountOtherPhone;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'كمّل بحساب Google'**
  String get goldAccountGoogle;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'كمّل بحساب Apple'**
  String get goldAccountApple;

  /// S · FR-ACCT-02
  ///
  /// In ar, this message translates to:
  /// **'بنربط باقة جولد بس. بيانات فلوسك عمرها ما بتتبعت.'**
  String get goldAccountPrivacy;

  /// L · button loading
  ///
  /// In ar, this message translates to:
  /// **'بدخل…'**
  String get goldAccountSigningIn;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'الدخول اتلغى.'**
  String get goldAccountSignInCancelled;

  /// S · ID_TOKEN_INVALID
  ///
  /// In ar, this message translates to:
  /// **'الدخول ما كملش. جرّب تاني.'**
  String get goldAccountSignInFailed;

  /// S · ACCOUNT_TOKEN_EXPIRED, shown in Settings only
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول تاني عشان تكمّل'**
  String get goldAccountSignInAgain;

  /// L · email = masked address from the ID token
  ///
  /// In ar, this message translates to:
  /// **'داخل بـ {email}'**
  String goldAccountSignedInAs(String email);

  /// L · stored nextMoveAt (EC-68)
  ///
  /// In ar, this message translates to:
  /// **'تقدر تنقل الجولد تاني يوم {date}'**
  String goldAccountNextMove(String date);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تخرج من الحساب؟'**
  String get goldAccountSignOutTitle;

  /// S · state = linked (Gold bought under the account) / other. FR-ACCT-03
  ///
  /// In ar, this message translates to:
  /// **'{state, select, linked{بياناتك كلها هتفضل على الموبايل. الجولد هيقف على الموبايل ده لحد ما تسجّل دخول تاني بنفس الحساب.} other{بياناتك كلها هتفضل على الموبايل، والجولد هيفضل شغال.}}'**
  String goldAccountSignOutBody(String state);

  /// T · INSTALL_LINKED_TO_OTHER_ACCOUNT (EC-46)
  ///
  /// In ar, this message translates to:
  /// **'الموبايل ده مربوط بحساب تاني'**
  String get goldAccountReplaceTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تربطه بالحساب ده بدله؟ باقة الجولد بس هي اللي بتتربط.'**
  String get goldAccountReplaceBody;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اربطه بالحساب ده'**
  String get goldAccountReplaceConfirm;

  /// S · FR-ACCT-05, no self-service relink
  ///
  /// In ar, this message translates to:
  /// **'موبايلك القديم ضاع أو اتباع؟ كلّم الدعم وهنساعدك.'**
  String get goldAccountLostPhone;

  /// L · destructive
  ///
  /// In ar, this message translates to:
  /// **'امسح الحساب'**
  String get goldAccountDeleteRow;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تمسح حسابك؟'**
  String get goldAccountDeleteTitle;

  /// S · FR-ACCT-04
  ///
  /// In ar, this message translates to:
  /// **'هنمسح حسابك والربط بالجولد من عندنا. مشترياتك هتفضل على حساب المتجر بتاعك.'**
  String get goldAccountDeleteBody;

  /// B · destructive
  ///
  /// In ar, this message translates to:
  /// **'امسح الحساب'**
  String get goldAccountDeleteConfirm;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'الحساب اتمسح'**
  String get goldAccountDeleted;

  /// T · MOVE_COOLDOWN (409, restore) and sign-in moveRefused (200)
  ///
  /// In ar, this message translates to:
  /// **'نقلت الجولد من قريب'**
  String get goldSeatCooldownTitle;

  /// S · date = nextMoveAt for the locale; with support. Not a move (EC-66), no retry before the date
  ///
  /// In ar, this message translates to:
  /// **'تقدر تنقله تاني يوم {date}، أو كلّم الدعم.'**
  String goldSeatCooldownBody(String date);

  /// T · DEVICE_ATTESTATION_FAILED after the one retry (EC-66)
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نتأكد من الموبايل ده'**
  String get goldSeatAttestTitle;

  /// S · actions common_action_tryAgain, common_action_signIn; with support. Existing Gold untouched
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني بعد شوية. لو لسه، سجّل دخول بالحساب اللي اشتريت بيه، أو كلّم الدعم.'**
  String get goldSeatAttestBody;

  /// S · ATTEST_PLAY_SERVICES_OUTDATED (Android)
  ///
  /// In ar, this message translates to:
  /// **'حدّث خدمات Google Play من المتجر وجرّب تاني.'**
  String get goldSeatAttestPlayServices;

  /// S · ATTEST_UNAVAILABLE, ATTEST_TRANSIENT after retries; with support
  ///
  /// In ar, this message translates to:
  /// **'التأكد من الموبايل مش متاح دلوقتي. سجّل دخول بالحساب اللي اشتريت بيه، أو كلّم الدعم.'**
  String get goldSeatAttestUnavailable;

  /// T · restore item account_required (EC-65)
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول الأول'**
  String get goldSeatAccountRequiredTitle;

  /// S · reveals nothing about the account; action common_action_signIn
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول بالحساب اللي اشتريت بيه.'**
  String get goldSeatAccountRequiredBody;

  /// T · entitlement moved, movedBy: user
  ///
  /// In ar, this message translates to:
  /// **'الجولد اتنقل لموبايل تاني'**
  String get goldSeatMovedUserTitle;

  /// S · actions gold_seat_restoreAction, common_action_signIn
  ///
  /// In ar, this message translates to:
  /// **'لو عايزه على الموبايل ده، استرجع مشترياتك أو سجّل دخول.'**
  String get goldSeatMovedUserBody;

  /// T · FU-165a: purchase verified, but Gold is not on this phone (re-verify from a phone without the seat)
  ///
  /// In ar, this message translates to:
  /// **'دفعتك اتأكدت، بس الجولد مش على الموبايل ده'**
  String get goldSeatVerifiedNoSeatTitle;

  /// S · action gold_seat_restoreAction
  ///
  /// In ar, this message translates to:
  /// **'لو عايزه هنا، دوس استرجع مشترياتك.'**
  String get goldSeatVerifiedNoSeatBody;

  /// T · movedBy: support (D-57(f))
  ///
  /// In ar, this message translates to:
  /// **'الدعم نقل الجولد لموبايل تاني'**
  String get goldSeatMovedSupportTitle;

  /// S · with support
  ///
  /// In ar, this message translates to:
  /// **'لو ده مش اللي طلبته، كلّم الدعم وادّيهم كود الدعم.'**
  String get goldSeatMovedSupportBody;

  /// T · entitlement paused (D-61(c))
  ///
  /// In ar, this message translates to:
  /// **'الجولد واقف مؤقتاً'**
  String get goldSeatPausedTitle;

  /// S · action common_action_signIn
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول عشان تستخدم الجولد على الموبايل ده. مكانك محفوظ ومش هيتحسب نقلة.'**
  String get goldSeatPausedBody;

  /// T · tampered (D-60, EC-70)
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالنت عشان نتأكد من الجولد'**
  String get goldSeatTamperedTitle;

  /// S · local data stays readable
  ///
  /// In ar, this message translates to:
  /// **'ساعة الموبايل اتغيّرت. أول ما النت يشتغل هنتأكد، وبياناتك كلها لسه موجودة.'**
  String get goldSeatTamperedBody;

  /// S · verify seatHeldElsewhere (D-61(a), EC-71)
  ///
  /// In ar, this message translates to:
  /// **'الدفع تم. الجولد لسه على الموبايل التاني، وتقدر تنقله يوم {date}.'**
  String goldSeatHeldElsewhere(String date);

  /// S · seatHeldElsewhere + accountRequired (R4-4); action common_action_signIn
  ///
  /// In ar, this message translates to:
  /// **'الدفع تم. عشان الجولد ييجي هنا، سجّل دخول بالحساب اللي عليه الجولد.'**
  String get goldSeatHeldElsewhereAccount;

  /// T · supportNotice: gold_linked_by_support
  ///
  /// In ar, this message translates to:
  /// **'الدعم ربط الجولد بحساب'**
  String get goldSeatSupportNoticeTitle;

  /// S · shown once, on the buying phone; with support (R4-7(2), R5-7)
  ///
  /// In ar, this message translates to:
  /// **'الدعم ربط الجولد بتاعك بحساب. لو ده مش إنت، كلّم الدعم.'**
  String get goldSeatSupportNoticeBody;

  /// S · sign-in moveRefused; followed by the cooldown copy or one of the two branches below
  ///
  /// In ar, this message translates to:
  /// **'الحساب اتربط، بس الجولد لسه مجاش على الموبايل ده.'**
  String get goldSeatSignInLinked;

  /// S · branch (a): restoreSuggested: true, an App Store purchase exists on this iPhone (D-65(a)); action gold_seat_restoreAction
  ///
  /// In ar, this message translates to:
  /// **'جرّب «استرجع مشترياتي»، والجولد هيرجع على الموبايل ده.'**
  String get goldSeatRestoreSuggested;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'استرجع مشترياتي'**
  String get goldSeatRestoreAction;

  /// S · branch (b): bought on Android or under another Apple ID, no Restore offered (D-66(c)); with support
  ///
  /// In ar, this message translates to:
  /// **'الجولد مش هينفع ينتقل للموبايل ده قبل يوم {date}. كلّم الدعم وهنساعدك.'**
  String goldSeatSupportPath(String date);

  /// T · D-54, FR-ACCT-01. After purchase and in gold_account_*
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول هنا عشان تحمي الجولد'**
  String get goldSeatProtectTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الربط بيتعمل من الموبايل اللي اشتريت عليه بس. بعدها تقدر تنقل الجولد لموبايل جديد بحسابك.'**
  String get goldSeatProtectBody;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'الجولد اتربط بحسابك ✓'**
  String get goldSeatProtectDone;

  /// S · Android, in the "Delete everything" dialog (D-55, EC-69). state = cooldown (a cooldown is running, date shown) / other
  ///
  /// In ar, this message translates to:
  /// **'{state, select, cooldown{لو مسحت كل حاجة، هيتحسب إن الجولد اتنقل، ومش هتقدر ترجّعه على الموبايل ده قبل يوم {date}.} other{لو مسحت كل حاجة ورجعت الجولد، ده هيتحسب نقلة الشهر ده.}}'**
  String goldSeatDeleteWarning(String state, String date);

  /// T · Q-17
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات'**
  String get notificationsSettingsTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات الميزانية'**
  String get notificationsSettingsBudget;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'لما الصرف يزيد'**
  String get notificationsSettingsSpikes;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الأقساط والفواتير'**
  String get notificationsSettingsDues;

  /// L · count:int, n · FR-SUB-04, 0 to 30
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{يوم الميعاد نفسه} =1{قبلها بيوم} =2{قبلها بيومين} few{قبلها بـ {n} أيام} many{قبلها بـ {n} يوم} other{قبلها بـ {n} يوم}}'**
  String notificationsSettingsDueDays(int count, String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'حركة اتسجلت مرتين'**
  String get notificationsSettingsDuplicates;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'فواتير اتضافت لوحدها'**
  String get notificationsSettingsRenewals;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مشاكل النسخة الاحتياطية'**
  String get notificationsSettingsBackup;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ملخص الأسبوع'**
  String get notificationsSettingsWeekly;

  /// L · UX-A-07
  ///
  /// In ar, this message translates to:
  /// **'كل جمعة الصبح'**
  String get notificationsSettingsWeeklySub;

  /// L · A-27
  ///
  /// In ar, this message translates to:
  /// **'ساعات الهدوء'**
  String get notificationsSettingsQuiet;

  /// L · start, end = times, default 23:00 to 08:00
  ///
  /// In ar, this message translates to:
  /// **'من {start} لحد {end}'**
  String notificationsSettingsQuietRange(String start, String end);

  /// L · FR-NTF-03
  ///
  /// In ar, this message translates to:
  /// **'اخفي المبالغ على شاشة القفل'**
  String get notificationsSettingsHideAmounts;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'التنبيه بيوصل من غير مبلغ ولا اسم تاجر.'**
  String get notificationsSettingsHideAmountsHint;

  /// S · validation, 0 to 30
  ///
  /// In ar, this message translates to:
  /// **'اختار من يوم الميعاد لحد تلاتين يوم قبله'**
  String get notificationsSettingsDaysRange;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'بداية ونهاية ساعات الهدوء لازم يختلفوا'**
  String get notificationsSettingsQuietSame;

  /// T · banner
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات مقفولة لزغلول'**
  String get notificationsSettingsOsOffTitle;

  /// S · + common_action_openSettings
  ///
  /// In ar, this message translates to:
  /// **'شغّلها من إعدادات الموبايل عشان توصلك.'**
  String get notificationsSettingsOsOffBody;

  /// T · BR-BUD-02, default 80%
  ///
  /// In ar, this message translates to:
  /// **'قربت توصل لحد الميزانية'**
  String get notificationsAlertBudgetNearTitle;

  /// N · amount variant
  ///
  /// In ar, this message translates to:
  /// **'صرفت {percent} من ميزانية {category}، وفاضلك {left}.'**
  String notificationsAlertBudgetNear(
    String percent,
    String category,
    String left,
  );

  /// N · hidden variant; category name kept (Q-33)
  ///
  /// In ar, this message translates to:
  /// **'ميزانية {category} قربت تخلص.'**
  String notificationsAlertBudgetNearHidden(String category);

  /// T · 100%
  ///
  /// In ar, this message translates to:
  /// **'وصلت لحد الميزانية'**
  String get notificationsAlertBudgetReachedTitle;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'ميزانية {category} خلصت: صرفت {spent} من {budget}.'**
  String notificationsAlertBudgetReached(
    String category,
    String spent,
    String budget,
  );

  /// N
  ///
  /// In ar, this message translates to:
  /// **'ميزانية {category} خلصت.'**
  String notificationsAlertBudgetReachedHidden(String category);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'صرفك النهارده أكتر من المعتاد'**
  String get notificationsAlertSpikeTitle;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'صرفت النهارده {spent}، أكتر من المعتاد بـ {delta}.'**
  String notificationsAlertSpike(String spent, String delta);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'صرفك النهارده أكتر من المعتاد. افتح زغلول وراجع.'**
  String get notificationsAlertSpikeHidden;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'قسط أو فاتورة قربت'**
  String get notificationsAlertDueTitle;

  /// N · count:int, n, item, amount · days until the due date
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{{item} بيستحق النهارده: {amount}} =1{{item} بيستحق بكرة: {amount}} =2{{item} بيستحق بعد يومين: {amount}} few{{item} بيستحق بعد {n} أيام: {amount}} many{{item} بيستحق بعد {n} يوم: {amount}} other{{item} بيستحق بعد {n} يوم: {amount}}}'**
  String notificationsAlertDue(int count, String item, String amount, String n);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'عندك قسط أو فاتورة بتستحق قريب.'**
  String get notificationsAlertDueHidden;

  /// T · name
  ///
  /// In ar, this message translates to:
  /// **'{name} عدّى ميعاده'**
  String notificationsAlertOverdueTitle(String name);

  /// N · count:int, n, amount · PO OVERDUE-REMINDERS, day 1 and 3
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{كان المفروض يتدفع من يوم بـ {amount}. دفعته؟} =2{كان المفروض يتدفع من يومين بـ {amount}. دفعته؟} few{كان المفروض يتدفع من {n} أيام بـ {amount}. دفعته؟} many{كان المفروض يتدفع من {n} يوم بـ {amount}. دفعته؟} other{كان المفروض يتدفع من {n} يوم بـ {amount}. دفعته؟}}'**
  String notificationsAlertOverdue(int count, String n, String amount);

  /// N · count:int, n · hidden-amount variant
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{كان المفروض يتدفع من يوم. دفعته؟} =2{كان المفروض يتدفع من يومين. دفعته؟} few{كان المفروض يتدفع من {n} أيام. دفعته؟} many{كان المفروض يتدفع من {n} يوم. دفعته؟} other{كان المفروض يتدفع من {n} يوم. دفعته؟}}'**
  String notificationsAlertOverdueHidden(int count, String n);

  /// B · notification action, marks the item paid
  ///
  /// In ar, this message translates to:
  /// **'أيوه دفعته'**
  String get notificationsAlertOverdueActionPaid;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'ممكن حركة تكون اتسجلت مرتين'**
  String get notificationsAlertDuplicateTitle;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'{merchant}: {amount} ظهرت مرتين تقريباً في نفس الوقت. بص عليها.'**
  String notificationsAlertDuplicate(String merchant, String amount);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'في حركة ممكن تكون مكررة. افتح زغلول وراجعها.'**
  String get notificationsAlertDuplicateHidden;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'اشتراك هيتجدد'**
  String get notificationsAlertRenewalTitle;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'{merchant} هيتجدد يوم {date} بـ {amount}.'**
  String notificationsAlertRenewal(String merchant, String date, String amount);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'في اشتراك هيتجدد قريب.'**
  String get notificationsAlertRenewalHidden;

  /// T · FR-NTF-01. No amounts, so no hidden variant
  ///
  /// In ar, this message translates to:
  /// **'النسخة الاحتياطية ماتعملتش'**
  String get notificationsAlertBackupTitle;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني من الإعدادات. بياناتك لسه على الموبايل.'**
  String get notificationsAlertBackupBody;

  /// T · Friday morning
  ///
  /// In ar, this message translates to:
  /// **'ملخص أسبوعك جاهز'**
  String get notificationsAlertWeeklyTitle;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'صرفت {spent} الأسبوع ده، وأكتر حاجة كانت {category}.'**
  String notificationsAlertWeekly(String spent, String category);

  /// N
  ///
  /// In ar, this message translates to:
  /// **'ملخص أسبوعك جاهز. افتح زغلول تشوفه.'**
  String get notificationsAlertWeeklyHidden;

  /// T · glossary
  ///
  /// In ar, this message translates to:
  /// **'خصوصيتك'**
  String get privacyMainTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'اللي بيفضل على موبايلك'**
  String get privacyMainStaysTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'رسايلك وحركاتك وأرصدتك وميزانياتك وأصولك وقواعدك. كله متشفّر.'**
  String get privacyMainStaysBody;

  /// L · opens S-72
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get privacyMainAppLock;

  /// L · opens the list below
  ///
  /// In ar, this message translates to:
  /// **'اللي سيرفر زغلول يعرفه عنك'**
  String get privacyMainServerRow;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'اللي سيرفر زغلول يعرفه عنك'**
  String get privacyServerTitle;

  /// S · Egyptian summary of the whole screen
  ///
  /// In ar, this message translates to:
  /// **'فلوسك وحركاتك عمرها ما بتسيب موبايلك. السيرفر بيعرف الحاجات دي بس:'**
  String get privacyServerSummary;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'رقم عشوائي للتطبيق، مش اسمك ولا رقم موبايلك'**
  String get privacyServerItemId;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'شراء الجولد بتاعك، عشان نتأكد منه'**
  String get privacyServerItemPurchase;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دخولك، لو استخدمته بس'**
  String get privacyServerItemSignIn;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'أسماء التجار، لو سمحت بس'**
  String get privacyServerItemMerchants;

  /// S · BR-SYNC-03
  ///
  /// In ar, this message translates to:
  /// **'نوع الموبايل وإصدار التطبيق وإصدار قايمة التجار'**
  String get privacyServerItemVersion;

  /// S · BR-SYNC-03, D-45 (carries no other device data); "sometimes on purchase" because purchase verify needs it only where ADR-012 requires
  ///
  /// In ar, this message translates to:
  /// **'إثبات إن الموبايل حقيقي (Play Integrity أو App Attest) وقت الاسترجاع، وأحياناً وقت الشراء'**
  String get privacyServerItemAttest;

  /// S · FR-PAR-14; same fields as ingestion_requestBank_privacy
  ///
  /// In ar, this message translates to:
  /// **'طلب دعم بنك، لو طلبته بس: اسم البنك وبلده ونوع التنبيه'**
  String get privacyServerItemBankRequest;

  /// S · Egyptian summary · disclosure 1 (D-62); shown on iOS
  ///
  /// In ar, this message translates to:
  /// **'على الآيفون بس: زغلول بيعرف إن التثبيتات القديمة كانت على نفس الموبايل.'**
  String get privacyServerSeatKeysSummary;

  /// E · simple standard Arabic · disclosure 1
  ///
  /// In ar, this message translates to:
  /// **'على الآيفون، يرسل التطبيق عند الاسترجاع أو تسجيل الدخول إثباتاً من هذا التثبيت ومن حتى أربعة تثبيتات سابقة، ليعرف الخادم أنها على الجهاز نفسه. يحفظ الخادم صورة مشفّرة فقط، ولا يسجّل المفاتيح.'**
  String get privacyServerSeatKeys;

  /// S · Egyptian summary · disclosure 2 (R4-8); shown on iOS
  ///
  /// In ar, this message translates to:
  /// **'لو مسحت كل حاجة من الآيفون، الجولد يقدر يرجع عليه من غير نقلة.'**
  String get privacyServerDeleteKeepsSummary;

  /// E · simple standard Arabic · disclosure 2
  ///
  /// In ar, this message translates to:
  /// **'يُبقي «امسح كل حاجة» على الآيفون مفاتيح التعريف على الجهاز، ليعود الجولد إليه دون احتساب نقلة. ويحتفظ الخادم بتجزئة مفتاحية للمفتاح مع الشراء حتى يُحذف الشراء. مسح الآيفون بالكامل يزيلها.'**
  String get privacyServerDeleteKeeps;

  /// S · Egyptian summary · disclosure 3 (R4-2)
  ///
  /// In ar, this message translates to:
  /// **'رقم عشوائي بيتأكد بيه السيرفر من الوقت، ومفيهوش أي حاجة عنك.'**
  String get privacyServerTimeNonceSummary;

  /// E · simple standard Arabic · disclosure 3
  ///
  /// In ar, this message translates to:
  /// **'تحمل بعض الطلبات رقماً عشوائياً يُستخدم مرة واحدة للتحقق من الوقت. لا يتضمن أي معلومة عن الجهاز أو المستخدم، ولا يُخزَّن.'**
  String get privacyServerTimeNonce;

  /// S · Egyptian summary · disclosure 4 (R4-7(2), R5-7)
  ///
  /// In ar, this message translates to:
  /// **'لو الدعم ربط الجولد بحساب، موبايلك اللي اشتريت عليه بيتبلّغ.'**
  String get privacyServerSupportNoticeSummary;

  /// E · simple standard Arabic · disclosure 4
  ///
  /// In ar, this message translates to:
  /// **'إذا ربط الدعم الجولد بحساب، يُبلَّغ الهاتف الذي اشتُري عليه عند اتصاله التالي. يكرّر الخادم الإشعار حتى تؤكد مزامنة ذلك الهاتف استلامه، حتى لا يضيع إن فُقدت الاستجابة.'**
  String get privacyServerSupportNotice;

  /// S · Egyptian summary · D-47, FR-ACCT-04
  ///
  /// In ar, this message translates to:
  /// **'لما تمسح حسابك، بنمسح كل حاجة، وأثر الدعم بيتمسح بعد سنة.'**
  String get privacyServerSupportRowsSummary;

  /// E · simple standard Arabic
  ///
  /// In ar, this message translates to:
  /// **'عند حذف الحساب تُحذف بياناته من الخادم، عدا سجلات تدقيق الدعم التي تحمل بصمة مشفّرة للبريد ومعرّف الحساب، وتُحذف تلقائياً بعد سنة من إنشائها.'**
  String get privacyServerSupportRows;

  /// L · toggle, off by default
  ///
  /// In ar, this message translates to:
  /// **'ساعد في تحسين قايمة التجار'**
  String get privacyContributeLabel;

  /// S · one-sentence explanation (FR-CAT-09)
  ///
  /// In ar, this message translates to:
  /// **'لو شغّلتها، بنبعت اسم التاجر والتصنيف اللي اخترته بس.'**
  String get privacyContributeSentence;

  /// L · toggle in Privacy, off until allowed (D-42)
  ///
  /// In ar, this message translates to:
  /// **'التعرّف على الصوت أونلاين'**
  String get voiceOnlineConsentLabel;

  /// S · one-sentence explanation (D-42, INT-07)
  ///
  /// In ar, this message translates to:
  /// **'بس لو تليفونك مش بيعرف يسمعك من غير نت. الصوت بيروح جوجل أو أبل، مش زغلول.'**
  String get voiceOnlineConsentSentence;

  /// T · ⓘ sheet
  ///
  /// In ar, this message translates to:
  /// **'بالظبط إيه اللي بيتبعت؟'**
  String get privacyContributeInfoTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'بنبعت: اسم التاجر بعد تنضيفه، وكود البنك، والتصنيف اللي اخترته.'**
  String get privacyContributeSends;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'مبنبعتش: مبالغ، ولا تواريخ، ولا أرقام كروت، ولا أرقام تليفونات، ولا حسابات إنستاباي، ولا أسماء ناس.'**
  String get privacyContributeNeverSends;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'بنستبعد أي اسم شكله اسم شخص، والتصنيفات الخاصة بيك عمرها ما بتتبعت.'**
  String get privacyContributeFilters;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تقدر تقفلها في أي وقت.'**
  String get privacyContributeOffHint;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'شكراً. هنبعت اسم التاجر والتصنيف بس.'**
  String get privacyContributeTurnedOn;

  /// S · platform = ios / other. Same wording as home_banner_rooted
  ///
  /// In ar, this message translates to:
  /// **'{platform, select, ios{الآيفون ده متعمله جيلبريك، فحماية بياناتك أضعف.} other{الموبايل ده متعمله روت، فحماية بياناتك أضعف.}}'**
  String privacyRootedRow(String platform);

  /// T · opened from common_action_learnMore
  ///
  /// In ar, this message translates to:
  /// **'يعني إيه حماية أضعف؟'**
  String get privacyRootedTitle;

  /// E · not blocking, a warning only
  ///
  /// In ar, this message translates to:
  /// **'على موبايل متعدّل، تطبيق تاني ممكن يوصل لملفات زغلول بسهولة أكتر. بياناتك لسه متشفّرة، بس الأمان مش كامل.'**
  String get privacyRootedBody;

  /// L · destructive
  ///
  /// In ar, this message translates to:
  /// **'امسح كل حاجة'**
  String get privacyDeleteRow;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تمسح كل حاجة من على الموبايل ده؟'**
  String get privacyDeleteTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'هنمسح كل حركاتك وإعداداتك من على الموبايل ده. مفيش رجوع.'**
  String get privacyDeleteBody;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'آخر نسخة احتياطية: {date}'**
  String privacyDeleteLastBackup(String date);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش نسخة احتياطية. اللي هتمسحه مش هيرجع.'**
  String get privacyDeleteNoBackup;

  /// E · FR-ONB-08 iOS exception (D-62); iOS only
  ///
  /// In ar, this message translates to:
  /// **'على الآيفون، مفاتيح تعريف الموبايل بتفضل عليه عشان الجولد يرجع من غير نقلة، ومفيهاش أي بيانات مالية. مسح الآيفون كله بيشيلها.'**
  String get privacyDeleteIosKeys;

  /// S · iOS only, R4-8
  ///
  /// In ar, this message translates to:
  /// **'والسيرفر بيحتفظ بصورة مشفّرة من المفتاح مع الشراء لحد ما الشراء يتمسح.'**
  String get privacyDeleteIosServer;

  /// S · both words are accepted in either language
  ///
  /// In ar, this message translates to:
  /// **'اكتب «احذف» أو DELETE عشان تأكد'**
  String get privacyDeleteTypePrompt;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كلمة التأكيد'**
  String get privacyDeleteTypeLabel;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الكلمة مش مطابقة'**
  String get privacyDeleteTypeMismatch;

  /// B · destructive, enabled on an exact match
  ///
  /// In ar, this message translates to:
  /// **'امسح كل حاجة'**
  String get privacyDeleteConfirm;

  /// L · progress
  ///
  /// In ar, this message translates to:
  /// **'بمسح…'**
  String get privacyDeleteWorking;

  /// N · shown if the server delete failed; the local wipe is never blocked (NFR-PRIV-06)
  ///
  /// In ar, this message translates to:
  /// **'النسخة اللي على السيرفر هتنتهي لوحدها.'**
  String get privacyDeleteServerCopy;

  /// W · home-screen widget line when there is no data yet
  ///
  /// In ar, this message translates to:
  /// **'افتح زغلول'**
  String get widgetOpenZaghlol;

  /// N · delete-everything confirm: backups in the user's own cloud are not touched
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطية اللي على Google Drive أو iCloud هتفضل زي ما هي. لو عايز تمسحها، امسحها من هناك.'**
  String get privacyDeleteBackupsKept;

  /// N · delete-everything confirm: the store purchase and the account are not affected
  ///
  /// In ar, this message translates to:
  /// **'شراءك من المتجر وحسابك مش هيتأثروا.'**
  String get privacyDeleteStoreAccountKept;

  /// N · shown when the local wipe did not finish; the next launch resumes it
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نمسح كل حاجة. افتح زغلول تاني وهنكمّل.'**
  String get privacyDeleteFailed;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'التفضيلات'**
  String get settingsPrefsTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settingsPrefsLanguage;

  /// C · always in its own script
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get settingsPrefsLanguageAr;

  /// C · always in its own script
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get settingsPrefsLanguageEn;

  /// L · shown only when the language is Arabic
  ///
  /// In ar, this message translates to:
  /// **'الأرقام'**
  String get settingsPrefsDigits;

  /// C · the UI draws the sample glyphs
  ///
  /// In ar, this message translates to:
  /// **'عربي'**
  String get settingsPrefsDigitsArabic;

  /// C · the UI draws the sample glyphs
  ///
  /// In ar, this message translates to:
  /// **'إنجليزي'**
  String get settingsPrefsDigitsWestern;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الشكل'**
  String get settingsPrefsTheme;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'زي الموبايل'**
  String get settingsPrefsThemeSystem;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get settingsPrefsThemeLight;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'غامق'**
  String get settingsPrefsThemeDark;

  /// T-194 · Captain Zaghlol snackbar when the user picks Dark theme
  ///
  /// In ar, this message translates to:
  /// **'يعني تبقى فلوسك والمود؟'**
  String get settingsPrefsThemeDarkQuip;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'العملة الأساسية'**
  String get settingsPrefsCurrency;

  /// L · FR-CUR-04, off by default
  ///
  /// In ar, this message translates to:
  /// **'اعرض مجموع تقريبي (≈)'**
  String get settingsPrefsApprox;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'بيتحسب بسعر تقريبي ومكتوب عليه كده. مفيش حاجة بتتحوّل فعلاً.'**
  String get settingsPrefsApproxHint;

  /// L · FR-CUR-05, visible when the total is on
  ///
  /// In ar, this message translates to:
  /// **'حوّل المجموع لـ'**
  String get settingsPrefsCombineInto;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'يوم القبض'**
  String get settingsPrefsPayday;

  /// C · stepper value, 1 to 28
  ///
  /// In ar, this message translates to:
  /// **'يوم {day}'**
  String settingsPrefsPaydayDay(String day);

  /// C · calendar month option
  ///
  /// In ar, this message translates to:
  /// **'أول الشهر'**
  String get settingsPrefsPaydayMonth;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'اختار يوم من أول الشهر لحد تمانية وعشرين'**
  String get settingsPrefsPaydayRange;

  /// T · EC-21
  ///
  /// In ar, this message translates to:
  /// **'تغيّر يوم القبض في نص الشهر؟'**
  String get settingsPrefsPaydayChangeTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الشهر الحالي هيخلص بدري، وهيبدأ شهر جديد من يوم القبض الجديد.'**
  String get settingsPrefsPaydayChangeBody;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'هدف الدخل الشهري'**
  String get settingsPrefsIncome;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get settingsPrefsIncomeOptional;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'المبلغ ميكونش بالسالب'**
  String get settingsPrefsIncomeNegative;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get settingsPrefsAppLock;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'اقفل بعد'**
  String get settingsPrefsLockAfter;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'على طول'**
  String get settingsPrefsLockImmediately;

  /// C · count:int, n · menu choices 1, 5, 15 minutes
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دقيقة} =2{دقيقتين} few{{n} دقايق} many{{n} دقيقة} other{{n} دقيقة}}'**
  String settingsPrefsLockAfterMinutes(int count, String n);

  /// S · platform = ios / other (A-08)
  ///
  /// In ar, this message translates to:
  /// **'{platform, select, ios{البصمة مش متاحة. هنستخدم كود الآيفون بدلها.} other{البصمة مش متاحة. هنستخدم قفل الموبايل بدلها.}}'**
  String settingsPrefsBiometricsUnavailable(String platform);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'شارك إنجازك'**
  String get shareStudioTitle;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'اقفل'**
  String get shareStudioCloseA11y;

  /// C · shown only if the data exists
  ///
  /// In ar, this message translates to:
  /// **'التحويش'**
  String get shareStudioTemplateSavings;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تقليل الدليفري'**
  String get shareStudioTemplateDelivery;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'تحت الميزانية'**
  String get shareStudioTemplateBudget;

  /// L · off by default
  ///
  /// In ar, this message translates to:
  /// **'اعرض المبالغ'**
  String get shareStudioShowAmounts;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'وإنت مقفلها بتظهر النسب بس.'**
  String get shareStudioShowAmountsHint;

  /// T · card header
  ///
  /// In ar, this message translates to:
  /// **'شهادة تقدير من الكابتن زغلول'**
  String get shareStudioCertificate;

  /// T · card, percentage version
  ///
  /// In ar, this message translates to:
  /// **'وفرت {percent} من مرتبي الشهر ده!'**
  String shareStudioCardSavings(String percent);

  /// T · card, amount version
  ///
  /// In ar, this message translates to:
  /// **'وفرت {amount} الشهر ده!'**
  String shareStudioCardSavingsAmount(String amount);

  /// T · card, percentage version
  ///
  /// In ar, this message translates to:
  /// **'قللت الدليفري {percent} الشهر ده!'**
  String shareStudioCardDelivery(String percent);

  /// T · card, amount version
  ///
  /// In ar, this message translates to:
  /// **'قللت الدليفري {amount} الشهر ده!'**
  String shareStudioCardDeliveryAmount(String amount);

  /// T · card, percentage version
  ///
  /// In ar, this message translates to:
  /// **'خلصت الشهر تحت الميزانية بـ {percent}!'**
  String shareStudioCardBudget(String percent);

  /// T · card, amount version
  ///
  /// In ar, this message translates to:
  /// **'خلصت الشهر تحت الميزانية بـ {amount}!'**
  String shareStudioCardBudgetAmount(String amount);

  /// L · FR-SHR-03. One hashtag per card
  ///
  /// In ar, this message translates to:
  /// **'#زغلول_ضبط_الميزانية'**
  String get shareStudioHashtag;

  /// B · opens the system share sheet
  ///
  /// In ar, this message translates to:
  /// **'شارك'**
  String get shareStudioShare;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'معاينة الكارت: {text}'**
  String shareStudioPreviewA11y(String text);

  /// S · FR-SEC-06
  ///
  /// In ar, this message translates to:
  /// **'الصورة مش متشفّرة، ولما تشاركها بتبقى بره زغلول.'**
  String get shareStudioUnencrypted;

  /// T · C-28
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش إنجاز تشاركه'**
  String get shareStudioEmptyTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'كمّل تسجيل وهتلاقي إنجازات هنا.'**
  String get shareStudioEmptyBody;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بجهّز الكارت…'**
  String get shareStudioRendering;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أجهّز الصورة. جرّب تاني.'**
  String get shareStudioRenderFailed;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'عن زغلول'**
  String get aboutMainTitle;

  /// L · Western digits always
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {appVersion} (رقم {build})'**
  String aboutMainVersion(String appVersion, String build);

  /// L · FR-SYNC-06
  ///
  /// In ar, this message translates to:
  /// **'قايمة التجار اتحدّثت {date}'**
  String aboutMainCatalog(String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الأسعار اتحدّثت {date}'**
  String aboutMainPrices(String date);

  /// S · FR-SYNC-06 · BUG-017
  ///
  /// In ar, this message translates to:
  /// **'قايمة التجار: لسه ما اتحدّثتش (شغال من غير نت)'**
  String get aboutMainCatalogNever;

  /// S · BUG-017
  ///
  /// In ar, this message translates to:
  /// **'الأسعار: لسه ما اتحدّثتش'**
  String get aboutMainPricesNever;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الشروط'**
  String get aboutMainTerms;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get aboutMainPrivacy;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'تراخيص المصدر المفتوح'**
  String get aboutMainLicenses;

  /// L · opens the disclaimers list
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات مهمة'**
  String get aboutMainDisclaimers;

  /// L · opens mail (UX-A-06)
  ///
  /// In ar, this message translates to:
  /// **'كلّم الدعم'**
  String get aboutMainSupport;

  /// L · mail subject; the body holds only common_support_codeValue
  ///
  /// In ar, this message translates to:
  /// **'مساعدة في زغلول'**
  String get aboutMainSupportSubject;

  /// T · error-handling-and-observability.md §3.1
  ///
  /// In ar, this message translates to:
  /// **'بيانات تشخيص'**
  String get aboutDiagTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'ملف فيه أكواد أعطال بس، من غير رسايل ولا مبالغ ولا أسماء. تبعته للدعم لو احتجت.'**
  String get aboutDiagBody;

  /// B · system share sheet, user-initiated (NFR-PRIV-02b)
  ///
  /// In ar, this message translates to:
  /// **'ابعت الملف'**
  String get aboutDiagShare;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش أعطال مسجلة.'**
  String get aboutDiagEmpty;

  /// S · Egyptian summary above the hosted Terms of Use. Wording is a draft for legal (Q-37)
  ///
  /// In ar, this message translates to:
  /// **'الشروط باختصار: بتستخدم زغلول لإدارة فلوسك بنفسك، وقرارك المالي مسؤوليتك.'**
  String get legalTermsSummary;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اقرا الشروط كاملة'**
  String get legalTermsOpen;

  /// S · Egyptian summary above the hosted Privacy Policy. Draft for legal (Q-37)
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية باختصار: بيانات فلوسك بتفضل على موبايلك، والسيرفر مبيعرفش غير اللي مكتوب في «خصوصيتك».'**
  String get legalPrivacySummary;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اقرا السياسة كاملة'**
  String get legalPrivacyOpen;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيستخدم برامج مفتوحة المصدر، وده ترخيص كل واحد منها.'**
  String get legalLicensesSummary;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تراخيص المصدر المفتوح'**
  String get legalLicensesTitle;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات مهمة'**
  String get legalDisclaimerTitle;

  /// S · Egyptian summary
  ///
  /// In ar, this message translates to:
  /// **'نصايح زغلول أفكار عامة، مش نصيحة مالية.'**
  String get legalDisclaimerCoachingSummary;

  /// E · simple standard Arabic · NFR-LEGAL-03
  ///
  /// In ar, this message translates to:
  /// **'توجيهات الكابتن زغلول وتفسيرات الرسوم البيانية واقتراحاته أفكار عامة للتوعية، وليست نصيحة مالية أو استثمارية أو قانونية. القرار النهائي لك.'**
  String get legalDisclaimerCoaching;

  /// S · Egyptian summary
  ///
  /// In ar, this message translates to:
  /// **'الأرقام تقريبية، وكشف البنك هو المرجع.'**
  String get legalDisclaimerEstimatesSummary;

  /// E · simple standard Arabic
  ///
  /// In ar, this message translates to:
  /// **'الأرقام المعروضة تقديرية، ومبنية على الرسائل التي يقرؤها التطبيق وعلى ما تدخله بنفسك، وقد تختلف عن كشوف حساباتك الرسمية.'**
  String get legalDisclaimerEstimates;

  /// S · Egyptian summary
  ///
  /// In ar, this message translates to:
  /// **'أسعار الدهب والعملات إرشادية، وممكن تتأخر عن السوق.'**
  String get legalDisclaimerPricesSummary;

  /// E · simple standard Arabic
  ///
  /// In ar, this message translates to:
  /// **'أسعار الذهب والعملات المعروضة إرشادية فقط، وقد تتأخر أو تختلف عن سعر السوق وقت التنفيذ.'**
  String get legalDisclaimerPrices;

  /// S · pointer only; the disclaimer itself is zakah_main_disclaimer (Part 2)
  ///
  /// In ar, this message translates to:
  /// **'حساب الزكاة تقدير مش فتوى. التفاصيل في شاشة الزكاة.'**
  String get legalDisclaimerZakahRef;

  /// S · pointer only; the disclaimer itself is roi_tips_disclaimer (Part 2)
  ///
  /// In ar, this message translates to:
  /// **'نصايح الاستثمار أفكار عامة مش نصيحة مالية. التفاصيل في شاشة النصايح.'**
  String get legalDisclaimerRoiRef;

  /// N · short footer for chat answers and chart tips, if the PO wants one (Q-20, Q-37)
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيدّي أفكار عامة، مش نصيحة مالية.'**
  String get legalDisclaimerFooter;

  /// T · unexpected exception (FlutterError.onError), full-screen fallback, Rive oops
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة صغيرة'**
  String get errorsGenericUnexpectedTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مش بسببك، وبياناتك في أمان على موبايلك. ارجع للرئيسية وجرّب تاني.'**
  String get errorsGenericUnexpectedBody;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'ارجع للرئيسية'**
  String get errorsGenericGoHome;

  /// S · bug-class backend codes when a user action was waiting
  ///
  /// In ar, this message translates to:
  /// **'الحاجة دي ماتمتش. جرّب تاني كمان شوية.'**
  String get errorsGenericActionFailed;

  /// S · NetworkFailure.offline
  ///
  /// In ar, this message translates to:
  /// **'مفيش نت دلوقتي. اللي بتشوفه محفوظ على موبايلك.'**
  String get errorsNetworkOffline;

  /// S · NetworkFailure.timeout
  ///
  /// In ar, this message translates to:
  /// **'الاتصال أخد وقت طويل. جرّب تاني.'**
  String get errorsNetworkTimeout;

  /// S · NetworkFailure.server(5xx), STORE_UNAVAILABLE, UPSTREAM_UNAVAILABLE, INTERNAL
  ///
  /// In ar, this message translates to:
  /// **'السيرفر مشغول دلوقتي. هنجرّب تاني لوحدنا.'**
  String get errorsNetworkServer;

  /// S · RATE_LIMITED (respect Retry-After)
  ///
  /// In ar, this message translates to:
  /// **'الطلبات كتير شوية. استنى شوية وجرّب تاني.'**
  String get errorsNetworkRateLimited;

  /// T · DbFailure open, KEY_INVALIDATED on the DB key, CryptoFailure; full screen, Rive oops
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نفتح بياناتك'**
  String get errorsStorageOpenTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'ممكن ترجّعها من نسخة احتياطية أو تبدأ من جديد. الملف القديم هيفضل لحد ما تختار.'**
  String get errorsStorageOpenBody;

  /// B · opens S-04
  ///
  /// In ar, this message translates to:
  /// **'استرجع من نسخة'**
  String get errorsStorageRestore;

  /// S · confirm for backup_restore_startFresh
  ///
  /// In ar, this message translates to:
  /// **'هنمسح الملف القديم اللي مش بيتفتح. مفيش رجوع.'**
  String get errorsStorageStartFreshWarn;

  /// S · DbFailure write (EC-28); banner
  ///
  /// In ar, this message translates to:
  /// **'المساحة على الموبايل خلصت. فضّي مساحة وجرّب تاني. الرسايل اللي وصلت متحفظة.'**
  String get errorsStorageFull;

  /// T · migration failed; Rive oops
  ///
  /// In ar, this message translates to:
  /// **'التحديث ماكملش'**
  String get errorsStorageMigrationTitle;

  /// S · + common_action_tryAgain
  ///
  /// In ar, this message translates to:
  /// **'رجّعنا بياناتك زي ما كانت. جرّب تاني.'**
  String get errorsStorageMigrationBody;

  /// S · IO_ERROR
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة في قراية أو حفظ ملف. جرّب تاني.'**
  String get errorsStorageIo;

  /// S · PERMISSION_DENIED; + common_action_openSettings
  ///
  /// In ar, this message translates to:
  /// **'الإذن ده مقفول. شغّله من إعدادات الموبايل.'**
  String get errorsCapturePermission;

  /// S · NOT_AVAILABLE
  ///
  /// In ar, this message translates to:
  /// **'الحاجة دي مش متاحة على الموبايل ده.'**
  String get errorsCaptureUnavailable;

  /// S · SPOOL_DECRYPT_FAILED after three tries; Settings, Capture; action capture_settings_rescan
  ///
  /// In ar, this message translates to:
  /// **'في رسايل مقدرتش أقراها. دوّر في الرسايل القديمة تاني.'**
  String get errorsCaptureSpool;

  /// S · KEY_INVALIDATED for the spool key (Android)
  ///
  /// In ar, this message translates to:
  /// **'الحماية على الموبايل اتجدّدت بعد تغيير القفل، ورسايل مستنية ممكن تكون ضاعت. دوّر في الرسايل القديمة تاني.'**
  String get errorsCaptureKeyChanged;

  /// S · CONFIG_INVALID; normally silent, shown only on the Capture screen
  ///
  /// In ar, this message translates to:
  /// **'بظبّط إعدادات اللقط لوحدي. مفيش حاجة مطلوبة منك.'**
  String get errorsCaptureConfig;

  /// S · OCR_FAILED; same advice as capture_scan_emptyBody
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أقرا الصورة. جرّب صورة أوضح أو اكتب الحركة بإيدك.'**
  String get errorsCaptureOcr;

  /// S · domain CurrencyMismatch; amounts are never converted
  ///
  /// In ar, this message translates to:
  /// **'العملتين مختلفتين، مينفعش نجمعهم.'**
  String get errorsMoneyCurrency;

  /// S · domain OffsetExceedsAmount
  ///
  /// In ar, this message translates to:
  /// **'المبلغ الراجع أكبر من الحركة نفسها.'**
  String get errorsMoneyOffset;

  /// S · same text as gold_account_signInAgain; Settings only
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول تاني عشان تكمّل.'**
  String get errorsAccountTokenExpired;

  /// S · INSTALL_EXISTS and INSTALL_TOKEN_INVALID when a user action was waiting (the app re-registers silently first)
  ///
  /// In ar, this message translates to:
  /// **'العملية ماتمتش. جرّب تاني كمان شوية.'**
  String get errorsAccountFailed;

  /// S · FU-134 note under the ≈ line
  ///
  /// In ar, this message translates to:
  /// **'مش محسوبة في التقريبي: {currencies}'**
  String accountsOverviewApproxNotIncluded(String currencies);

  /// L · visible label for the ≈ line
  ///
  /// In ar, this message translates to:
  /// **'تقريبي'**
  String get accountsOverviewApproxLabel;

  /// S · tampered clock persists after a fresh server echo (FU-138)
  ///
  /// In ar, this message translates to:
  /// **'ظبّط التاريخ والوقت في موبايلك على تلقائي، وبعدها افتح زغلول تاني.'**
  String get goldSeatTamperedClockBody;

  /// N · EC-40 after an amount edit
  ///
  /// In ar, this message translates to:
  /// **'المبلغ اتغيّر، فالروابط اتشالت: الفلوس الراجعة والتقسيم المرتبطين بالحركة دي اتفكّوا.'**
  String get transactionsEditLinksRemoved;

  /// L · account row, no e-mail shown
  ///
  /// In ar, this message translates to:
  /// **'مسجّل دخول'**
  String get goldAccountSignedIn;

  /// L · chart 5 peak-hour line
  ///
  /// In ar, this message translates to:
  /// **'أكتر ساعة بتصرف فيها حوالين {time}'**
  String insightsChartsPeakHour(String time);

  /// L · muted feed-row label
  ///
  /// In ar, this message translates to:
  /// **'مش محسوبة في المصاريف'**
  String get homeFeedExcludedFromSpending;

  /// T · FR-NTF-01 backup reminder
  ///
  /// In ar, this message translates to:
  /// **'وقت النسخة الاحتياطية'**
  String get notificationsAlertBackupReminderTitle;

  /// N · backup reminder
  ///
  /// In ar, this message translates to:
  /// **'خد نسخة احتياطية من الإعدادات عشان بياناتك تفضل في أمان.'**
  String get notificationsAlertBackupReminderBody;

  /// N · EC-40 (T-091)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مبلغ واحد اتفكّ لأن المصروف قلّ} =2{مبلغين اتفكّوا لأن المصروف قلّ} few{{count} مبالغ اتفكّت لأن المصروف قلّ} many{{count} مبلغ اتفكّ لأن المصروف قلّ} other{{count} مبلغ اتفكّ لأن المصروف قلّ}}'**
  String transactionsReimbUnassigned(int count);

  /// L · count:int, n:String · T-066 EC-14, iOS only, Home and Settings nudge after 7+ days of silence
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بقالي يوم ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.} =2{بقالي يومين ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.} few{بقالي {n} أيام ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.} many{بقالي {n} يوم ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.} other{بقالي {n} يوم ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.}}'**
  String iosSetupNudgeSilent(int count, String n);

  /// B · opens the Capture screen
  ///
  /// In ar, this message translates to:
  /// **'راجع الاختصارات'**
  String get iosSetupNudgeCheck;

  /// A · dismiss button of the nudge; hides it for 7 days
  ///
  /// In ar, this message translates to:
  /// **'فكّرني بعد ٧ أيام'**
  String get iosSetupNudgeSnoozeA11y;

  /// S-50 design pass
  ///
  /// In ar, this message translates to:
  /// **'اسأل زغلول'**
  String get chatMainTitle;

  /// S-50 design pass
  ///
  /// In ar, this message translates to:
  /// **'قصف جبهة'**
  String get chatMainRoastTag;

  /// S-20 cash-flow footnote
  ///
  /// In ar, this message translates to:
  /// **'وفرت {amount} في {now} ({percent})'**
  String insightsChartsSavedFootnote(String amount, String percent, String now);

  /// S-20 cash-flow card caption: number of months shown
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{شهر} two{شهرين} few{{countText} شهور} other{{countText} شهر}}'**
  String insightsChartsMonthsCount(int count, String countText);

  /// S-20/21 donut centre label
  ///
  /// In ar, this message translates to:
  /// **'المصروف'**
  String get insightsChartsSpendLabel;

  /// S-22 Zaghlol banner on the hottest category (mockup 09)
  ///
  /// In ar, this message translates to:
  /// **'حاسب يا كبير! {category} وصل {percent} وإحنا لسه فاضل {daysCount, plural, one{يوم} two{يومين} few{{days} أيام} other{{days} يوم}} على القبض.'**
  String budgetOverviewZaghlolWarn(
    String category,
    String percent,
    int daysCount,
    String days,
  );

  /// S-22 hero: muted tail after the spent figure
  ///
  /// In ar, this message translates to:
  /// **'من {limit}'**
  String budgetOverviewOfLimit(String limit);

  /// S-24 header: add a bill (compact text button)
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get recurringBillsAddShort;

  /// S-24 KPI card label (mockup 10)
  ///
  /// In ar, this message translates to:
  /// **'أقساط عليك الشهر ده'**
  String get recurringBillsKpiDue;

  /// S-24 KPI card label
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات بتاكل في السنة'**
  String get recurringBillsKpiSubs;

  /// S-24 row sub-line
  ///
  /// In ar, this message translates to:
  /// **'قسط {index} من {total}'**
  String recurringBillsInstallmentOf(String index, String total);

  /// S-24 row sub-line for a gameya
  ///
  /// In ar, this message translates to:
  /// **'الشهر {index} من {total}'**
  String recurringBillsGameyaMonth(String index, String total);

  /// S-67 import source screen title
  ///
  /// In ar, this message translates to:
  /// **'ضيف كشف حساب'**
  String get importFlowTitle;

  /// S-67 import source screen intro
  ///
  /// In ar, this message translates to:
  /// **'ضيف شهور فاتت مرة واحدة. الملف بيتقرا على موبايلك بس، ومش بيتبعت لأي حد.'**
  String get importFlowSub;

  /// S-67 group title
  ///
  /// In ar, this message translates to:
  /// **'بنوك مصر'**
  String get importFlowGroupEgypt;

  /// S-67 group title
  ///
  /// In ar, this message translates to:
  /// **'بنوك أونلاين'**
  String get importFlowGroupOnline;

  /// S-67 link next to a group title
  ///
  /// In ar, this message translates to:
  /// **'إزاي أنزّل الكشف؟'**
  String get importFlowHowTo;

  /// S-67 how-to sheet body (generic until bank guides ship)
  ///
  /// In ar, this message translates to:
  /// **'افتح تطبيق البنك أو موقعه، دوّر على صفحة الكشوف، اختار الشهور اللي عايزها ونزّل الملف. وبعدين ارجع هنا واختاره.'**
  String get importFlowHowToBody;

  /// S-67 source name
  ///
  /// In ar, this message translates to:
  /// **'CIB'**
  String get importFlowBankCib;

  /// S-67 source name
  ///
  /// In ar, this message translates to:
  /// **'البنك الأهلي'**
  String get importFlowBankNbe;

  /// S-67 source name
  ///
  /// In ar, this message translates to:
  /// **'بنك مصر'**
  String get importFlowBankMisr;

  /// S-67 source name
  ///
  /// In ar, this message translates to:
  /// **'QNB'**
  String get importFlowBankQnb;

  /// S-67 source name
  ///
  /// In ar, this message translates to:
  /// **'Wise'**
  String get importFlowBankWise;

  /// S-67 source name
  ///
  /// In ar, this message translates to:
  /// **'Revolut'**
  String get importFlowBankRevolut;

  /// S-67 source name
  ///
  /// In ar, this message translates to:
  /// **'Payoneer'**
  String get importFlowBankPayoneer;

  /// S-67 logo tile text
  ///
  /// In ar, this message translates to:
  /// **'NBE'**
  String get importFlowBadgeNbe;

  /// S-67 logo tile text
  ///
  /// In ar, this message translates to:
  /// **'BM'**
  String get importFlowBadgeMisr;

  /// S-67 source sub-line
  ///
  /// In ar, this message translates to:
  /// **'PDF من الموبايل أو الإيميل'**
  String get importFlowSubCib;

  /// S-67 file type
  ///
  /// In ar, this message translates to:
  /// **'PDF'**
  String get importFlowFmtPdf;

  /// S-67 file type
  ///
  /// In ar, this message translates to:
  /// **'CSV'**
  String get importFlowFmtCsv;

  /// S-67 file type for a multi-currency source
  ///
  /// In ar, this message translates to:
  /// **'كل العملات · CSV'**
  String get importFlowFmtCsvAllCurrencies;

  /// S-67 Zaghlol CSV sub-line
  ///
  /// In ar, this message translates to:
  /// **'نسخة إنت صدرتها قبل كده'**
  String get importFlowZaghlolSub;

  /// S-67 badge on a source that is not available yet
  ///
  /// In ar, this message translates to:
  /// **'قريب'**
  String get importFlowSoon;

  /// S-67 summary sheet date range
  ///
  /// In ar, this message translates to:
  /// **'{start} – {end}'**
  String importFlowSummaryRange(String start, String end);

  /// S-67 summary row
  ///
  /// In ar, this message translates to:
  /// **'حركات في الكشف'**
  String get importFlowRowFound;

  /// S-67 summary row
  ///
  /// In ar, this message translates to:
  /// **'موجودة قبل كده من الرسايل'**
  String get importFlowRowDup;

  /// S-67 summary row
  ///
  /// In ar, this message translates to:
  /// **'كروت مش بتتابعها'**
  String get importFlowRowUntracked;

  /// S-67 summary row
  ///
  /// In ar, this message translates to:
  /// **'صفوف معرفتش أقراها'**
  String get importFlowRowUnreadable;

  /// S-67 summary highlighted row
  ///
  /// In ar, this message translates to:
  /// **'حركات جديدة هتتضاف'**
  String get importFlowRowNew;

  /// S-67 summary row value
  ///
  /// In ar, this message translates to:
  /// **'{n} — هنتخطاها'**
  String importFlowSkipped(String n);

  /// S-67 target card row
  ///
  /// In ar, this message translates to:
  /// **'على {card}'**
  String importFlowTarget(String card);

  /// S-67 target card action
  ///
  /// In ar, this message translates to:
  /// **'غيّر'**
  String get importFlowTargetChange;

  /// S-67 confirm button
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ضيف حركة} =2{ضيف حركتين} few{ضيف {n} حركات} many{ضيف {n} حركة} other{ضيف {n} حركة}}'**
  String importFlowConfirm(int count, String n);

  /// S-67 done headline
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ضفت حركة 🎉} =2{ضفت حركتين 🎉} few{ضفت {n} حركات 🎉} many{ضفت {n} حركة 🎉} other{ضفت {n} حركة 🎉}}'**
  String importFlowDoneTitle(int count, String n);

  /// S-67 done sub-line when no card is known
  ///
  /// In ar, this message translates to:
  /// **'من ملف زغلول بتاعك'**
  String get importFlowDoneFromFile;

  /// S-67 done stat
  ///
  /// In ar, this message translates to:
  /// **'اتصنفوا لوحدهم'**
  String get importFlowDoneAuto;

  /// S-67 done stat
  ///
  /// In ar, this message translates to:
  /// **'مستنيين رأيك'**
  String get importFlowDoneReview;

  /// S-67 done section title
  ///
  /// In ar, this message translates to:
  /// **'أكتر حاجات صرفت عليها'**
  String get importFlowDoneTop;

  /// S-67 done mascot line
  ///
  /// In ar, this message translates to:
  /// **'الشارتات والميزانية اتحدثوا بالشهور دي. دلوقتي أقدر أقارنلك بينهم.'**
  String get importFlowDoneBubble;

  /// S-67 done primary button
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{راجع الحركة} =2{راجع الحركتين} few{راجع الـ {n}} many{راجع الـ {n}} other{راجع الـ {n}}}'**
  String importFlowDoneReviewButton(int count, String n);

  /// S-67 done secondary button
  ///
  /// In ar, this message translates to:
  /// **'افتح الكارت'**
  String get importFlowDoneOpenCard;

  /// S-67 hint for a coming-soon source
  ///
  /// In ar, this message translates to:
  /// **'المصدر ده لسه مش جاهز'**
  String get importFlowUnavailable;

  /// T-269 screen title
  ///
  /// In ar, this message translates to:
  /// **'كشف {bank}'**
  String stmtImportTitle(String bank);

  /// T-269 intro
  ///
  /// In ar, this message translates to:
  /// **'اختار الكشف PDF أو صور صفحاته. بيتقرا على موبايلك بس، ومفيش حاجة بتتحفظ غير لما تأكّد.'**
  String get stmtImportSub;

  /// T-269 button
  ///
  /// In ar, this message translates to:
  /// **'اختار ملف PDF'**
  String get stmtImportPickPdf;

  /// T-269 button
  ///
  /// In ar, this message translates to:
  /// **'اختار صور الصفحات'**
  String get stmtImportPickImages;

  /// T-269 failure: no table
  ///
  /// In ar, this message translates to:
  /// **'ملقيتش جدول حركات في الملف ده. جرّب PDF من تطبيق البنك، أو صور أوضح.'**
  String get stmtImportErrNoRows;

  /// T-269 failure: no text
  ///
  /// In ar, this message translates to:
  /// **'مفيش كلام أقدر أقراه في الملف ده. لو ده سكان، جرّب صور أوضح.'**
  String get stmtImportErrNoText;

  /// T-269 failure: OCR not available on this phone
  ///
  /// In ar, this message translates to:
  /// **'الموبايل ده مش بيقرا الكلام من الصور، فالكشوف المصوّرة مش هتشتغل هنا. جرّب PDF نازل من تطبيق البنك.'**
  String get stmtImportErrNoOcr;

  /// T-269 failure: password not given
  ///
  /// In ar, this message translates to:
  /// **'الـ PDF ده عليه كلمة سر ومعرفتش أفتحه. اختار الملف تاني واكتب كلمة السر.'**
  String get stmtImportErrPassword;

  /// T-269 failure: save failed
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أحفظ، فمفيش حاجة اتضافت. جرّب تاني.'**
  String get stmtImportErrSave;

  /// T-269 failure: year missing
  ///
  /// In ar, this message translates to:
  /// **'اختار السنة الأول.'**
  String get stmtImportErrYear;

  /// T-269 mapping step title
  ///
  /// In ar, this message translates to:
  /// **'أنهي عمود إيه؟'**
  String get stmtMapTitle;

  /// T-269 mapping step hint
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أميّز الأعمدة من عناوينها. قولّي مرة واحدة وهفتكرها للبنك ده.'**
  String get stmtMapHint;

  /// T-269 mapping column fallback title
  ///
  /// In ar, this message translates to:
  /// **'عمود {n}'**
  String stmtMapColumn(String n);

  /// T-269 column role
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get stmtMapRoleDate;

  /// T-269 column role
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get stmtMapRoleDescription;

  /// T-269 column role
  ///
  /// In ar, this message translates to:
  /// **'فلوس خارجة'**
  String get stmtMapRoleDebit;

  /// T-269 column role
  ///
  /// In ar, this message translates to:
  /// **'فلوس داخلة'**
  String get stmtMapRoleCredit;

  /// T-269 column role
  ///
  /// In ar, this message translates to:
  /// **'المبلغ (بعلامته)'**
  String get stmtMapRoleAmount;

  /// T-269 column role
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get stmtMapRoleBalance;

  /// T-269 column role
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get stmtMapRoleIgnore;

  /// T-269 date order switch
  ///
  /// In ar, this message translates to:
  /// **'اليوم قبل الشهر'**
  String get stmtMapDayFirst;

  /// T-269 currency picker label
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get stmtMapCurrency;

  /// T-269 mapping invalid hint
  ///
  /// In ar, this message translates to:
  /// **'اختار عمود تاريخ، وعمود وصف، وأعمدة الفلوس.'**
  String get stmtMapInvalid;

  /// T-269 review title
  ///
  /// In ar, this message translates to:
  /// **'راجع الصفوف'**
  String get stmtImportReviewTitle;

  /// T-269 review reassurance
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة بتتحفظ غير لما تدوس الزرار اللي تحت.'**
  String get stmtImportNothingSaved;

  /// T-269 account section
  ///
  /// In ar, this message translates to:
  /// **'الكشف ده لأنهي حساب؟'**
  String get stmtImportAccountTitle;

  /// T-269 currency label
  ///
  /// In ar, this message translates to:
  /// **'عملة الكشف'**
  String get stmtImportCurrencyLabel;

  /// T-269 account choice
  ///
  /// In ar, this message translates to:
  /// **'حساب جديد'**
  String get stmtImportAccountNew;

  /// T-269 new account field
  ///
  /// In ar, this message translates to:
  /// **'اسم الحساب'**
  String get stmtImportAccountName;

  /// T-269 new account field
  ///
  /// In ar, this message translates to:
  /// **'آخر ٤ أرقام (اختياري)'**
  String get stmtImportAccountLast4;

  /// T-269 no matching account
  ///
  /// In ar, this message translates to:
  /// **'معندكش حساب بـ{currency} لسه. اعمل واحد للكشف ده.'**
  String stmtImportAccountNoneYet(String currency);

  /// T-269 year prompt
  ///
  /// In ar, this message translates to:
  /// **'الكشف ده من سنة كام؟'**
  String get stmtImportYearTitle;

  /// T-269 year prompt body
  ///
  /// In ar, this message translates to:
  /// **'التواريخ اللي فيه من غير سنة. اختار سنة آخر تاريخ.'**
  String get stmtImportYearBody;

  /// T-269 review section
  ///
  /// In ar, this message translates to:
  /// **'محتاجين رأيك ({n})'**
  String stmtImportSectionAnswer(String n);

  /// T-269 review section
  ///
  /// In ar, this message translates to:
  /// **'صفوف هتتضاف ({n})'**
  String stmtImportSectionRows(String n);

  /// T-269 review section
  ///
  /// In ar, this message translates to:
  /// **'موجودة عندك أصلًا ({n})'**
  String stmtImportSectionDup(String n);

  /// T-269 flagged row reason
  ///
  /// In ar, this message translates to:
  /// **'مش عارف دي فلوس داخلة ولا خارجة.'**
  String get stmtImportReasonDirection;

  /// T-269 flagged row reason
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المكتوب بعد الصف ده مش مظبوط مع اللي قبله.'**
  String get stmtImportReasonBalance;

  /// T-269 row choice
  ///
  /// In ar, this message translates to:
  /// **'سيبه زي ما اتقرأ'**
  String get stmtImportChoiceKeep;

  /// T-269 row choice
  ///
  /// In ar, this message translates to:
  /// **'فلوس خارجة'**
  String get stmtImportChoiceOut;

  /// T-269 row choice
  ///
  /// In ar, this message translates to:
  /// **'فلوس داخلة'**
  String get stmtImportChoiceIn;

  /// T-269 row choice
  ///
  /// In ar, this message translates to:
  /// **'تخطّى'**
  String get stmtImportChoiceSkip;

  /// T-269 row state
  ///
  /// In ar, this message translates to:
  /// **'اتخطّى'**
  String get stmtImportRowSkipped;

  /// T-269 row action
  ///
  /// In ar, this message translates to:
  /// **'رجّعه'**
  String get stmtImportRowUndo;

  /// T-269 row menu a11y label
  ///
  /// In ar, this message translates to:
  /// **'غيّر الصف ده'**
  String get stmtImportRowEdit;

  /// T-269 duplicate row note
  ///
  /// In ar, this message translates to:
  /// **'شبه حركة عندك فعلًا، فهيتخطّى.'**
  String get stmtImportDupNote;

  /// T-269 duplicate row action
  ///
  /// In ar, this message translates to:
  /// **'ضيفه برضو'**
  String get stmtImportDupAddAnyway;

  /// T-269 confirm hint
  ///
  /// In ar, this message translates to:
  /// **'جاوب على الصفوف اللي فوق الأول.'**
  String get stmtImportBlockedAnswers;

  /// T-269 confirm hint
  ///
  /// In ar, this message translates to:
  /// **'اختار السنة الأول.'**
  String get stmtImportBlockedYear;

  /// T-269 confirm hint
  ///
  /// In ar, this message translates to:
  /// **'اختار الحساب أو اعمل واحد جديد الأول.'**
  String get stmtImportBlockedAccount;

  /// T-269 confirm hint when every row is skipped or a duplicate
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة تتضاف.'**
  String get stmtImportNothingToAdd;

  /// T-269 row a11y label
  ///
  /// In ar, this message translates to:
  /// **'{date}، {description}، {amount}، {direction}'**
  String stmtImportRowSemantics(
    String date,
    String description,
    String amount,
    String direction,
  );

  /// D-67 eye button label and tooltip: hide every amount in the app
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المبالغ'**
  String get commonAmountsHide;

  /// D-67 eye button label and tooltip: show the amounts again
  ///
  /// In ar, this message translates to:
  /// **'إظهار المبالغ'**
  String get commonAmountsShow;

  /// D-67 screen-reader text for an amount that is hidden (replaces the masked glyphs)
  ///
  /// In ar, this message translates to:
  /// **'المبلغ مخفي'**
  String get commonAmountHidden;

  /// D-67 Preferences switch: hide every amount in the app
  ///
  /// In ar, this message translates to:
  /// **'اخفي المبالغ في التطبيق'**
  String get settingsPrefsHideAmounts;

  /// T-298 Preferences switch: haptic ticks on or off
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز'**
  String get settingsPrefsHaptics;

  /// D-67 hint under the hide-amounts switch
  ///
  /// In ar, this message translates to:
  /// **'كل مبلغ بيظهر ****. والإشعارات والويدجت والكروت اللي بتشاركها بتخفي المبالغ كمان.'**
  String get settingsPrefsHideAmountsHint;

  /// D-67 hint under the disabled Show amounts switch while hiding is on in the whole app
  ///
  /// In ar, this message translates to:
  /// **'المبالغ مخفية في التطبيق كله، فالكارت هيطلع بالنسب بس. اظهرها من الأيقونة اللي جنب المبالغ.'**
  String get shareStudioShowAmountsLocked;

  /// Home row title
  ///
  /// In ar, this message translates to:
  /// **'المرتب — متوقع'**
  String get salaryExpectedTitle;

  /// Home row subtitle · day
  ///
  /// In ar, this message translates to:
  /// **'ميعاده يوم {day} · مش محسوب لحد ما يتأكد'**
  String salaryExpectedSub(String day);

  /// Home row button
  ///
  /// In ar, this message translates to:
  /// **'نزل'**
  String get salaryActionArrived;

  /// Home row button
  ///
  /// In ar, this message translates to:
  /// **'لسه'**
  String get salaryActionNotYet;

  /// Home row button
  ///
  /// In ar, this message translates to:
  /// **'تخطي الشهر ده'**
  String get salaryActionSkip;

  /// Snackbar
  ///
  /// In ar, this message translates to:
  /// **'اتسجل المرتب'**
  String get salaryRecorded;

  /// Snackbar error
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أسجل المرتب. جرب تاني.'**
  String get salaryErrorGeneric;

  /// Dialog title
  ///
  /// In ar, this message translates to:
  /// **'في مبلغ نزل قبل كده'**
  String get salaryFoundTitle;

  /// Dialog body · amount
  ///
  /// In ar, this message translates to:
  /// **'في دخل بـ {amount} نزل في ميعاد المرتب. هو ده المرتب؟'**
  String salaryFoundBody(String amount);

  /// Dialog button
  ///
  /// In ar, this message translates to:
  /// **'أيوه، هو ده'**
  String get salaryFoundYes;

  /// Dialog button
  ///
  /// In ar, this message translates to:
  /// **'لأ، دخل تاني'**
  String get salaryFoundNo;

  /// Add-income switch
  ///
  /// In ar, this message translates to:
  /// **'ده مرتب؟'**
  String get salaryAddSwitch;

  /// Add-income switch hint
  ///
  /// In ar, this message translates to:
  /// **'لو رسالة البنك وصلت بعد كده، هتتحسب مرة واحدة بس'**
  String get salaryAddSwitchHint;

  /// Transaction detail line
  ///
  /// In ar, this message translates to:
  /// **'المرتب ده اتدمج مع اللي سجلته'**
  String get salaryMergedTitle;

  /// Transaction detail button
  ///
  /// In ar, this message translates to:
  /// **'رجّع اللي سجلته'**
  String get salaryMergedUndo;

  /// Snackbar
  ///
  /// In ar, this message translates to:
  /// **'رجعنا اللي سجلته'**
  String get salaryMergedUndone;

  /// Snackbar
  ///
  /// In ar, this message translates to:
  /// **'اللي سجلته اتمسح ومينفعش يرجع'**
  String get salaryMergedGone;

  /// Settings row and sheet title
  ///
  /// In ar, this message translates to:
  /// **'مرتبي'**
  String get settingsSalaryTitle;

  /// Settings row subtitle
  ///
  /// In ar, this message translates to:
  /// **'ضيفه وزغلول يتابعه معاك'**
  String get settingsSalaryUnset;

  /// Settings row subtitle · amount, day
  ///
  /// In ar, this message translates to:
  /// **'{amount} · يوم {day}'**
  String settingsSalarySummary(String amount, String day);

  /// Sheet field
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get settingsSalaryAmount;

  /// Sheet field
  ///
  /// In ar, this message translates to:
  /// **'يوم القبض (١–٢٨)'**
  String get settingsSalaryDay;

  /// Sheet field
  ///
  /// In ar, this message translates to:
  /// **'بينزل فين'**
  String get settingsSalaryAccount;

  /// Sheet account choice (default cash account)
  ///
  /// In ar, this message translates to:
  /// **'الكاش'**
  String get settingsSalaryAccountDefault;

  /// Sheet button
  ///
  /// In ar, this message translates to:
  /// **'شيل المرتب'**
  String get settingsSalaryRemove;

  /// Sheet error
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ صح ويوم من ١ لـ ٢٨'**
  String get settingsSalaryInvalid;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'المرتب نزل؟'**
  String get notificationsSalaryNudgeTitle;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'لسه مجاليش رسالة بالمرتب. لو نزل، سجّله من الرئيسية بضغطة.'**
  String get notificationsSalaryNudgeBody;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get commonPeriodLastMonth;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'السنة دي'**
  String get commonPeriodThisYear;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'اختار الفترة'**
  String get insightsChartsPeriodSheetTitle;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الفترة اللي قبلها'**
  String get insightsChartsPeriodPrev;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الفترة اللي بعدها'**
  String get insightsChartsPeriodNext;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'فترة الرسومات: {name}، {range}. دوس مرتين عشان تغيّرها'**
  String insightsChartsPeriodA11y(String name, String range);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الرسم ده بيشتغل بشهر المرتب. اختار الشهر ده أو الشهر اللي فات عشان تشوفه.'**
  String get insightsChartsPeriodNeedsCycle;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'تقدّم الميزانية بيعرض الشهر الحالي دايماً.'**
  String get insightsChartsPeriodBudgetNote;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{يوم} two{يومين} few{{countText} أيام} other{{countText} يوم}}'**
  String insightsChartsDaysCount(int count, String countText);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{أسبوع} two{أسبوعين} few{{countText} أسابيع} other{{countText} أسبوع}}'**
  String insightsChartsWeeksCount(int count, String countText);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get insightsChartsPeriodNowThisCycle;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get insightsChartsPeriodNowLastCycle;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get insightsChartsPeriodNowThisMonth;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get insightsChartsPeriodNowLastMonth;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آخر شهر} =2{آخر شهرين} few{آخر {n} شهور} many{آخر {n} شهر} other{آخر {n} شهر}}'**
  String insightsChartsPeriodNowMonths(int count, String n);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'السنة دي'**
  String get insightsChartsPeriodNowThisYear;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'السنة اللي فاتت'**
  String get insightsChartsPeriodNowLastYear;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الفترة من {start} لـ {end}'**
  String insightsChartsPeriodNowRange(String start, String end);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get insightsChartsPeriodPrevCycleNow;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get insightsChartsPeriodPrevMonthNow;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'السنة اللي فاتت'**
  String get insightsChartsPeriodPrevYearNow;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي قبله'**
  String get insightsChartsPeriodPrevCycle;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي قبله'**
  String get insightsChartsPeriodPrevMonth;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{الشهر اللي قبله} =2{الشهرين اللي قبلهم} few{الـ{n} شهور اللي قبلهم} many{الـ{n} شهر اللي قبلهم} other{الـ{n} شهر اللي قبلهم}}'**
  String insightsChartsPeriodPrevMonths(int count, String n);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'السنة اللي قبلها'**
  String get insightsChartsPeriodPrevYear;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'الفترة اللي قبلها'**
  String get insightsChartsPeriodPrevRange;

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'آخر {n} شهور مرتب'**
  String commonPeriodLastCycles(String n);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{شهر} two{شهرين} few{{countText} شهور} other{{countText} شهر}}'**
  String insightsChartsCyclesCount(int count, String countText);

  /// S-20 chart period (T-188)
  ///
  /// In ar, this message translates to:
  /// **'نفس الأيام من {prev}'**
  String insightsChartsPeriodPrevSameDays(String prev);

  /// S · breakdown screen title
  ///
  /// In ar, this message translates to:
  /// **'صافي ثروتك جه منين؟'**
  String get networthTitle;

  /// A · hero tap target
  ///
  /// In ar, this message translates to:
  /// **'افتح تفاصيل صافي الثروة'**
  String get networthOpenA11y;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'حساباتك'**
  String get networthGroupAccounts;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'أصولك'**
  String get networthGroupAssets;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عليك'**
  String get networthGroupLiabilities;

  /// L · lines with no known balance
  ///
  /// In ar, this message translates to:
  /// **'مش داخلة في الحساب'**
  String get networthGroupExcluded;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الصافي'**
  String get networthNet;

  /// L · source of a line
  ///
  /// In ar, this message translates to:
  /// **'من رسالة البنك · {date}'**
  String networthSrcReported(String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المتاح من رسالة البنك · {date}'**
  String networthSrcAvailable(String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'محسوب من الحد والمتاح · {date}'**
  String networthSrcLimitMinusAvailable(String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'أدخلته بإيدك · {date}'**
  String networthSrcUser(String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'محسوب من الحركات بعد رصيد {date}'**
  String networthSrcComputed(String date);

  /// L · excluded line
  ///
  /// In ar, this message translates to:
  /// **'مش معروف — حط الرصيد'**
  String get networthSrcUnknown;

  /// L · asset line
  ///
  /// In ar, this message translates to:
  /// **'قيمة أنت حطيتها'**
  String get networthSrcAsset;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'أقساط لسه متبقية'**
  String get networthSrcInstallments;

  /// C · stale tag
  ///
  /// In ar, this message translates to:
  /// **'قديم'**
  String get networthStale;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'حط الرصيد'**
  String get networthSetBalance;

  /// S · set balance sheet
  ///
  /// In ar, this message translates to:
  /// **'رصيد {name}'**
  String networthSheetTitle(String name);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الرصيد دلوقتي'**
  String get networthSheetAmount;

  /// L · card
  ///
  /// In ar, this message translates to:
  /// **'المستحق عليك دلوقتي'**
  String get networthSheetAmountOwed;

  /// H
  ///
  /// In ar, this message translates to:
  /// **'هنحسب من الرقم ده على الحركات الجاية.'**
  String get networthSheetHint;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get networthSheetSave;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ صحيح'**
  String get networthSheetInvalid;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نحفظ الرصيد'**
  String get networthSheetFailed;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'الأصول والأقساط ضمن دهب'**
  String get networthFreeNote;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش أرصدة تتحسب'**
  String get networthEmpty;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'افتح حركات {name}'**
  String networthOpenBankA11y(String name);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'{name}، {source}'**
  String networthLineA11y(String name, String source);

  /// L · card with no limit
  ///
  /// In ar, this message translates to:
  /// **'مش معروف — حط الحد أو الرصيد'**
  String get networthSrcUnknownCard;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'عدّل الرصيد'**
  String get networthEdit;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'امسح الرصيد اللي حطيته'**
  String get networthClear;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'مش شامل كل الحسابات'**
  String get networthBankPartial;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'المستحق عليك'**
  String get networthCardOwed;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'صرفت'**
  String get insightsSummarySpent;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'دخلك'**
  String get insightsSummaryIncome;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'وفّرت'**
  String get insightsSummarySaved;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'نسبة التوفير'**
  String get insightsSummaryRate;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'▲ {pct}'**
  String insightsChangeUpPct(String pct);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'▼ {pct}'**
  String insightsChangeDownPct(String pct);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'▲ {n} نقط'**
  String insightsChangeUpPts(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'▼ {n} نقط'**
  String insightsChangeDownPts(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'= نفسه'**
  String get insightsChangeSame;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'= {pct}'**
  String insightsChangeSamePct(String pct);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get insightsChangeNew;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'زاد {pct}'**
  String insightsChangeA11yUp(String pct);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'نزل {pct}'**
  String insightsChangeA11yDown(String pct);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'زاد {n} نقط'**
  String insightsChangeA11yUpPts(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'نزل {n} نقط'**
  String insightsChangeA11yDownPts(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'زي ما هو'**
  String get insightsChangeA11ySame;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'جديد، مفيش مقارنة'**
  String get insightsChangeA11yNew;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{label}: {value}. {change}، قصاد {baseline}'**
  String insightsSummaryTileA11y(
    String label,
    String value,
    String change,
    String baseline,
  );

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'قصاد {prev}'**
  String insightsSummaryBaseline(String prev);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'مقارنة بنفس الـ {days} يوم من {prev}'**
  String insightsSummaryBaselineDays(String days, String prev);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حركات في الفترة دي. أول ما تسجّل صرف أو دخل هحسبلك الملخص.'**
  String get insightsSummaryEmpty;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'صرفك على {category} زاد {pct} بس إجمالي صرفك أقل من {prev}. كمل كده يا كبير'**
  String insightsOneLinerDownRiser(String category, String pct, String prev);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'صرفك أقل من {prev}. كمل كده يا كبير'**
  String insightsOneLinerDown(String prev);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'صرفك زاد عن {prev}، وأكتر حاجة زادت {category} بـ {pct}. خد بالك شوية'**
  String insightsOneLinerUpRiser(String category, String pct, String prev);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'صرفك زاد عن {prev}. خد بالك شوية'**
  String insightsOneLinerUp(String prev);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'صرفك زي {prev} تقريباً. ثبات حلو'**
  String insightsOneLinerSame(String prev);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش فترة قبل دي أقارنك بيها. كمّل وأنا هحسبها معاك.'**
  String get insightsOneLinerNoBaseline;

  /// FU-269 N2: the bars are several months, the totals are one
  ///
  /// In ar, this message translates to:
  /// **'الإجماليات عن {now}'**
  String insightsChartsCashFlowTotalsNote(String now);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{span} · {note}'**
  String insightsChartsCashFlowSub(String span, String note);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'آخر {n} شهور'**
  String insightsChartsLastNMonths(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{now} لسه ماخلصش'**
  String insightsChartsPeriodOpenNote(String now);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'أكبر {n} تصنيفات والباقي في «تانية»'**
  String insightsChartsCategoriesSub(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أي مكان تشوف حركاته'**
  String get insightsChartsMerchantsSub;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'شوف الـ {count} حركة'**
  String insightsChartsSeeTransactions(String count);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'افتح الحركات'**
  String get insightsChartsSeeTransactionsA11y;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'وفّرت {amount}'**
  String insightsChartsBubbleSaved(String amount);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'دخلك {amount}'**
  String insightsChartsBubbleIncome(String amount);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'صرفت {amount}'**
  String insightsChartsBubbleSpent(String amount);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{name} · {amount} · {percent}'**
  String insightsChartsSliceBubble(String name, String amount, String percent);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'دوس على عمود تشوف تفاصيله'**
  String get insightsChartsBarHint;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطوّل واسحب على الخط عشان تشوف كل نقطة'**
  String get insightsChartsScrubHint;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{name} (لسه ماخلصش)'**
  String insightsChartsPartialLegend(String name);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{name}، لسه ماخلصش'**
  String insightsChartsPartialBarA11y(String name);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{مرة} two{مرتين} few{{n} مرات} other{{n} مرة}}'**
  String insightsChartsPlaceCount(int count, String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{name}: {count}، {amount}. افتح حركاته'**
  String insightsChartsPlaceRowA11y(String name, String count, String amount);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{name}: {amount}، {percent}. {change}'**
  String insightsChartsSliceRowA11y(
    String name,
    String amount,
    String percent,
    String change,
  );

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{name}: {change}'**
  String insightsChartsChipA11y(String name, String change);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'كل الرسوم ({n})'**
  String insightsChartsAllCharts(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'رسوم أقل'**
  String get insightsChartsFewerCharts;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'المبالغ مخفية · الرسوم باينة شكلها بس'**
  String get insightsChartsHiddenNote;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{n} ألف'**
  String insightsAxisThousands(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{n} مليون'**
  String insightsAxisMillions(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get insightsChartsPresetThisCycle;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get insightsChartsPresetLastCycle;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'آخر {n} شهور'**
  String insightsChartsPresetLastCycles(String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'محتاج {months} كمان عشان الرسم ده يبان.'**
  String insightsThinNeedMonths(String months);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{محتاج حركة كمان} two{محتاج حركتين كمان} few{محتاج {n} حركات كمان} other{محتاج {n} حركة كمان}} عشان الرسم ده يبان.'**
  String insightsThinNeedTxns(int count, String n);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'ضيف دخلك الأول وأنا أقسمهولك.'**
  String get insightsThinNeedIncome;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حاجة هنا. أول ما تتسجّل حركات هتلاقي الرسم ده جاهز.'**
  String get insightsThinNoData;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'شوف التفاصيل'**
  String get insightsThinSeeDetails;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'{count} حركة'**
  String insightsChartsDrillTotal(String count);

  /// FU-284: count and the dates the change is measured against
  ///
  /// In ar, this message translates to:
  /// **'{count} حركة · مقارنة بـ {range}'**
  String insightsChartsDrillTotalVs(String count, String range);

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي {amount}، {count} حركة. {change}'**
  String insightsChartsDrillTotalA11y(
    String amount,
    String count,
    String change,
  );

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'قصاد الفترة اللي قبلها'**
  String get insightsChartsDrillVs;

  /// T-189 charts redesign
  ///
  /// In ar, this message translates to:
  /// **'حاول تاني'**
  String get insightsChartsRetry;

  /// T-209 Charts v2 · tab 1
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get insightsV2TabOverview;

  /// T-209 Charts v2 · tab 2
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات'**
  String get insightsV2TabCategories;

  /// T-209 Charts v2 · tab 3
  ///
  /// In ar, this message translates to:
  /// **'الاتجاهات'**
  String get insightsV2TabTrends;

  /// T-209 Charts v2 · hero label, open period
  ///
  /// In ar, this message translates to:
  /// **'صرفت لحد النهارده'**
  String get insightsV2HeroLabel;

  /// T-209 Charts v2 · hero label, closed period
  ///
  /// In ar, this message translates to:
  /// **'إجمالي صرفك في الشهر'**
  String get insightsV2HeroLabelClosed;

  /// T-209 Charts v2 · hero, open period
  ///
  /// In ar, this message translates to:
  /// **'اليوم {day} من {total}'**
  String insightsV2HeroDay(String day, String total);

  /// T-209 Charts v2 · trend:select(up/down/other). Open period against the same days of the previous one
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{أكتر بـ {delta} من نفس اليوم الشهر اللي فات} down{أقل بـ {delta} من نفس اليوم الشهر اللي فات} other{زي نفس اليوم الشهر اللي فات بالظبط}}'**
  String insightsV2HeroVs(String trend, String delta);

  /// T-209 Charts v2 · trend:select(up/down/other). Closed period against the whole previous one
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{أكتر بـ {delta} من الشهر اللي فات} down{أقل بـ {delta} من الشهر اللي فات} other{زي الشهر اللي فات بالظبط}}'**
  String insightsV2HeroVsClosed(String trend, String delta);

  /// T-209 Charts v2 · thin data: under 3 days or no previous period
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش بيانات كفاية نقارن بيها بالشهر اللي فات'**
  String get insightsV2HeroThin;

  /// T-209 Charts v2 · state:select(under/over/other); other = no budget
  ///
  /// In ar, this message translates to:
  /// **'{state, select, under{لو كملت كده هتقفل {period} على حوالي {projected}، تحت ميزانيتك ({budget})} over{لو كملت كده هتقفل {period} على حوالي {projected}، فوق ميزانيتك ({budget})} other{لو كملت كده هتقفل {period} على حوالي {projected}}}'**
  String insightsV2HeroProjection(
    String period,
    String state,
    String projected,
    String budget,
  );

  /// T-209 Charts v2 · state:select(under/over/other); other is never shown
  ///
  /// In ar, this message translates to:
  /// **'{state, select, under{قفلت الشهر تحت ميزانيتك ({budget})} over{قفلت الشهر فوق ميزانيتك ({budget})} other{}}'**
  String insightsV2HeroClosedBudget(String state, String budget);

  /// T-209 Charts v2 · legend
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get insightsV2LegendThis;

  /// T-209 Charts v2 · legend
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get insightsV2LegendLast;

  /// T-209 Charts v2 · legend and line label
  ///
  /// In ar, this message translates to:
  /// **'الميزانية'**
  String get insightsV2LegendBudget;

  /// T-209 Charts v2 · legend
  ///
  /// In ar, this message translates to:
  /// **'المتوقع'**
  String get insightsV2LegendProjected;

  /// T-209 Charts v2 · x axis, first label
  ///
  /// In ar, this message translates to:
  /// **'يوم {day}'**
  String insightsV2PaceDay(String day);

  /// T-209 Charts v2 · stat under the hero
  ///
  /// In ar, this message translates to:
  /// **'دخلك'**
  String get insightsV2StatIncome;

  /// T-209 Charts v2 · stat under the hero; hidden without a budget
  ///
  /// In ar, this message translates to:
  /// **'فاضل في الميزانية'**
  String get insightsV2StatLeft;

  /// T-209 Charts v2 · stat under the hero: due from today to the end of the period
  ///
  /// In ar, this message translates to:
  /// **'فواتير جاية'**
  String get insightsV2StatBills;

  /// T-209 Charts v2 · another currency, in its own currency, never summed
  ///
  /// In ar, this message translates to:
  /// **'وكمان صرفت {amount}'**
  String insightsV2OtherCurrency(String amount);

  /// T-209 Charts v2 · semantics label
  ///
  /// In ar, this message translates to:
  /// **'رسم سرعة الصرف: لحد اليوم {day} من {total} صرفت {spent}'**
  String insightsV2PaceA11y(String day, String total, String spent);

  /// T-209 Charts v2 · semantics label, second sentence
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات لحد نفس اليوم: {previous}'**
  String insightsV2PaceA11yPrev(String previous);

  /// T-209 Charts v2 · semantics label, third sentence
  ///
  /// In ar, this message translates to:
  /// **'المتوقع في آخر الشهر: {projected}'**
  String insightsV2PaceA11yProjected(String projected);

  /// T-209 Charts v2 · semantics hint
  ///
  /// In ar, this message translates to:
  /// **'اسحب صباعك على الرسم علشان تشوف كل يوم'**
  String get insightsV2ScrubHint;

  /// T-209 Charts v2 · scrub tooltip, line 1
  ///
  /// In ar, this message translates to:
  /// **'يوم {day} · صرفت لحد يومها {spent}'**
  String insightsV2ScrubSpent(String day, String spent);

  /// T-209 Charts v2 · scrub tooltip, line 2
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات: {previous}'**
  String insightsV2ScrubLast(String previous);

  /// T-209 Charts v2 · card title
  ///
  /// In ar, this message translates to:
  /// **'صرفت فين'**
  String get insightsV2CatTitle;

  /// T-209 Charts v2 · card subtitle
  ///
  /// In ar, this message translates to:
  /// **'الشرطة الرمادي = نفس الأيام الشهر اللي فات'**
  String get insightsV2CatSub;

  /// T-209 Charts v2 · opens the Categories tab
  ///
  /// In ar, this message translates to:
  /// **'شوف كل التصنيفات'**
  String get insightsV2CatSeeAll;

  /// T-209 Charts v2 · semantics label of a category row; status = the change text
  ///
  /// In ar, this message translates to:
  /// **'{category}: {amount}. {status}'**
  String insightsV2CatRowA11y(String category, String amount, String status);

  /// T-209 Charts v2 · card title
  ///
  /// In ar, this message translates to:
  /// **'وفّرت كام كل شهر'**
  String get insightsV2SavedTitle;

  /// T-209 Charts v2 · card subtitle
  ///
  /// In ar, this message translates to:
  /// **'الدخل ناقص الصرف · الشهر ده متوقع'**
  String get insightsV2SavedSub;

  /// T-209 Charts v2 · average line label
  ///
  /// In ar, this message translates to:
  /// **'متوسطك {average}'**
  String insightsV2SavedAverage(String average);

  /// T-209 Charts v2 · semantics label of one bar
  ///
  /// In ar, this message translates to:
  /// **'{month}: {amount}'**
  String insightsV2SavedBarA11y(String month, String amount);

  /// T-209 Charts v2 · semantics label of the projected bar
  ///
  /// In ar, this message translates to:
  /// **'{month} (متوقع): {amount}'**
  String insightsV2SavedBarProjectedA11y(String month, String amount);

  /// T-209 Charts v2 · semantics label; list = the bars
  ///
  /// In ar, this message translates to:
  /// **'رسم اللي وفّرته كل شهر. {list}'**
  String insightsV2SavedA11y(String list);

  /// T-209 Charts v2 · card title; hidden when nothing is due
  ///
  /// In ar, this message translates to:
  /// **'جاي قريب'**
  String get insightsV2UpTitle;

  /// T-209 Charts v2 · count:int, n = digits
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{النهارده} =1{بكرة} =2{بعد يومين} few{بعد {n} أيام} many{بعد {n} يوم} other{بعد {n} يوم}}'**
  String insightsV2UpIn(int count, String n);

  /// T-209 Charts v2 · semantics label of one row
  ///
  /// In ar, this message translates to:
  /// **'{item}، {when}، {amount}'**
  String insightsV2UpA11y(String item, String when, String amount);

  /// T-210 Categories tab · card title
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات'**
  String get insightsV2CatsTitle;

  /// T-210 · card subtitle: the total and how many categories
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{{total} من غير تصنيفات} =1{{total} على تصنيف واحد} =2{{total} على تصنيفين} few{{total} على {n} تصنيفات} many{{total} على {n} تصنيف} other{{total} على {n} تصنيف}}'**
  String insightsV2CatsSub(int count, String n, String total);

  /// T-210 · sort option
  ///
  /// In ar, this message translates to:
  /// **'الأكبر الأول'**
  String get insightsV2CatsSortAmount;

  /// T-210 · sort option
  ///
  /// In ar, this message translates to:
  /// **'أكتر تغيير'**
  String get insightsV2CatsSortChange;

  /// T-210 · semantics label of the sort control
  ///
  /// In ar, this message translates to:
  /// **'الترتيب: {label}. دوس علشان تغيّره.'**
  String insightsV2CatsSortA11y(String label);

  /// T-210 · semantics label of the share strip; list = segments
  ///
  /// In ar, this message translates to:
  /// **'نسبة كل تصنيف. {list}'**
  String insightsV2CatsStripA11y(String list);

  /// T-210 · one segment of the strip in the semantics label
  ///
  /// In ar, this message translates to:
  /// **'{name} {percent}'**
  String insightsV2CatsStripSeg(String name, String percent);

  /// T-210 · the selected category line
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{{name} · {amount}} =1{{name} · {amount} · حركة} =2{{name} · {amount} · حركتين} few{{name} · {amount} · {n} حركات} many{{name} · {amount} · {n} حركة} other{{name} · {amount} · {n} حركة}}'**
  String insightsV2CatsTip(int count, String n, String name, String amount);

  /// T-210 · opens the drill-down of the selected category
  ///
  /// In ar, this message translates to:
  /// **'افتح الحركات'**
  String get insightsV2CatsOpenTxns;

  /// T-210 · trend card title
  ///
  /// In ar, this message translates to:
  /// **'{name} على آخر ست شهور'**
  String insightsV2CatsTrendTitle(String name);

  /// T-210 · note while the current period is open
  ///
  /// In ar, this message translates to:
  /// **'آخر عمود لسه مفتوح، فهو لسه بيكبر.'**
  String get insightsV2CatsTrendOpen;

  /// T-210 · semantics label of the trend; list = the bars
  ///
  /// In ar, this message translates to:
  /// **'{name} في آخر ست فترات. {list}'**
  String insightsV2CatsTrendA11y(String name, String list);

  /// T-210 · one closed bar in the semantics label
  ///
  /// In ar, this message translates to:
  /// **'{period}: {amount}'**
  String insightsV2CatsTrendItem(String period, String amount);

  /// T-210 · the open bar in the semantics label
  ///
  /// In ar, this message translates to:
  /// **'{period}: {amount} لحد دلوقتي'**
  String insightsV2CatsTrendItemOpen(String period, String amount);

  /// T-211 Charts v2 · card title
  ///
  /// In ar, this message translates to:
  /// **'الداخل والخارج'**
  String get insightsV2TrendsInOutTitle;

  /// T-211 Charts v2 · card subtitle
  ///
  /// In ar, this message translates to:
  /// **'آخر ست شهور'**
  String get insightsV2TrendsInOutSub;

  /// T-211 Charts v2 · legend
  ///
  /// In ar, this message translates to:
  /// **'صرفت'**
  String get insightsV2TrendsLegendSpent;

  /// T-211 Charts v2 · legend
  ///
  /// In ar, this message translates to:
  /// **'دخلك'**
  String get insightsV2TrendsLegendIncome;

  /// T-211 Charts v2 · legend
  ///
  /// In ar, this message translates to:
  /// **'متوقع'**
  String get insightsV2TrendsLegendProjected;

  /// T-211 Charts v2 · semantics label; list = the months
  ///
  /// In ar, this message translates to:
  /// **'رسم الداخل والخارج. {list}'**
  String insightsV2TrendsInOutA11y(String list);

  /// T-283 legend
  ///
  /// In ar, this message translates to:
  /// **'غيّرت عملة: دخل'**
  String get insightsV2TrendsLegendExchangeIn;

  /// T-283 legend
  ///
  /// In ar, this message translates to:
  /// **'غيّرت عملة: خرج'**
  String get insightsV2TrendsLegendExchangeOut;

  /// T-283
  ///
  /// In ar, this message translates to:
  /// **'{month}، غيّرت عملة: دخل {inAmount}، خرج {outAmount}'**
  String insightsV2TrendsInOutExchangeA11y(
    String month,
    String inAmount,
    String outAmount,
  );

  /// T-211 Charts v2 · one month
  ///
  /// In ar, this message translates to:
  /// **'{month}: دخلك {income}، صرفت {spend}'**
  String insightsV2TrendsInOutBarA11y(
    String month,
    String income,
    String spend,
  );

  /// T-211 Charts v2 · projected month
  ///
  /// In ar, this message translates to:
  /// **'{month} (متوقع): دخلك {income}، صرفت {spend}'**
  String insightsV2TrendsInOutBarProjectedA11y(
    String month,
    String income,
    String spend,
  );

  /// T-211 Charts v2 · month without data
  ///
  /// In ar, this message translates to:
  /// **'{month}: مفيش بيانات'**
  String insightsV2TrendsInOutEmptyA11y(String month);

  /// T-211 Charts v2 · heatmap title
  ///
  /// In ar, this message translates to:
  /// **'صرفك يوم بيوم'**
  String get insightsV2TrendsDayTitle;

  /// T-211 Charts v2 · heatmap subtitle
  ///
  /// In ar, this message translates to:
  /// **'كل ما المربع يغمق صرفت أكتر'**
  String get insightsV2TrendsDaySub;

  /// T-211 Charts v2 · caption under the heatmap
  ///
  /// In ar, this message translates to:
  /// **'{weekday} أغلى يوم عندك'**
  String insightsV2TrendsDayPriciest(String weekday);

  /// T-211 Charts v2 · heatmap legend, light end
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get insightsV2TrendsDayLess;

  /// T-211 Charts v2 · heatmap legend, dark end
  ///
  /// In ar, this message translates to:
  /// **'أكتر'**
  String get insightsV2TrendsDayMore;

  /// T-211 Charts v2 · semantics label of a day cell
  ///
  /// In ar, this message translates to:
  /// **'{date}: صرفت {amount}. اضغط تشوف المعاملات'**
  String insightsV2TrendsDayCellA11y(String date, String amount);

  /// T-211 Charts v2 · day without spending
  ///
  /// In ar, this message translates to:
  /// **'{date}: مصرفتش حاجة'**
  String insightsV2TrendsDayCellNoSpendA11y(String date);

  /// T-211 Charts v2 · future day
  ///
  /// In ar, this message translates to:
  /// **'{date}: لسه ماجاش'**
  String insightsV2TrendsDayCellFutureA11y(String date);

  /// T-211 Charts v2 · heatmap semantics label
  ///
  /// In ar, this message translates to:
  /// **'رسم صرفك يوم بيوم. {days} يوم، الأغمق هو الأكتر صرفًا'**
  String insightsV2TrendsDayA11y(String days);

  /// Dev only: settings About row and screen title
  ///
  /// In ar, this message translates to:
  /// **'حالات زغلول'**
  String get devMoodsRowTitle;

  /// Dev only: row subtitle
  ///
  /// In ar, this message translates to:
  /// **'شوف كل حركات زغلول (نسخ التجربة)'**
  String get devMoodsRowSubtitle;

  /// Dev only: hint under the bird
  ///
  /// In ar, this message translates to:
  /// **'دوس على أي حالة تشوفها. اللي بيتكرر هيفضل شغال لحد ما تختار غيره.'**
  String get devMoodsHint;

  /// Dev only: talk switch
  ///
  /// In ar, this message translates to:
  /// **'بيتكلم'**
  String get devMoodsTalk;

  /// Dev only: shown when the OS or app reduce-motion setting is on
  ///
  /// In ar, this message translates to:
  /// **'تقليل الحركة شغال، فزغلول واقف ثابت. اقفله علشان تشوف الحالات.'**
  String get devMoodsReduceNote;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'معاينة يوم القبض'**
  String get devTryPaydayTitle;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'قبض بالجنيه'**
  String get devTryPaydayEgp;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'قبض بالدولار'**
  String get devTryPaydayUsd;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'معاينة بس: مفيش قبض بيتعلّم ولا معاملة بتتسجل.'**
  String get devTryPaydayNote;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'رسالة اتحفظ'**
  String get devTryToastTitle;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'اتحفظ عادي'**
  String get devTryToastPlain;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'اتحفظ مع سطر الميزانية'**
  String get devTryToastBudget;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'فاضل ٢٠٠ ج.م في الأكل'**
  String get devTryToastBudgetLine;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز'**
  String get devTryVibTitle;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'اهتزاز القبض'**
  String get devTryVibPayday;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'اهتزاز اتحفظ'**
  String get devTryVibSaved;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'اهتزاز أوبس'**
  String get devTryVibOops;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'اهتزاز لمسة الطير'**
  String get devTryVibBirdTap;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز مقفول من الإعدادات، فمش هتحس بحاجة.'**
  String get devTryVibOff;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'تقليل الحركة شغال، فهتحس بنقرة واحدة خفيفة بس.'**
  String get devTryVibReduce;

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'الطير: {kind}'**
  String devTryAvatarKind(String kind);

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'Rive'**
  String get devTryRive;

  /// Dev only: T-301/T-303 Rive load counters
  ///
  /// In ar, this message translates to:
  /// **'Rive اتحمّل {loaded} · فشل {failed} · أخطاء رسم {paint}'**
  String devTryRiveProbe(int loaded, int failed, int paint);

  /// Dev only: T-303 try screen
  ///
  /// In ar, this message translates to:
  /// **'صورة ثابتة'**
  String get devTryStill;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'أهلاً'**
  String get devMoodTourGuide;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'فخور'**
  String get devMoodProud;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'مصدوم'**
  String get devMoodShocked;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'مخبر'**
  String get devMoodDetective;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'أستاذ'**
  String get devMoodProfessor;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'سامعك'**
  String get devMoodListening;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'بيفكر'**
  String get devMoodThinking;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'بيقرا الرسايل'**
  String get devMoodScanning;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'بيعدّ الفلوس'**
  String get devMoodCounting;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'اتسجلت'**
  String get devMoodSaved;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'المرتب نزل'**
  String get devMoodPayday;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'أوبس'**
  String get devMoodOops;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حاجة'**
  String get devMoodSleep;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'اسحب للتحديث'**
  String get devMoodPull;

  /// Dev only: mood button
  ///
  /// In ar, this message translates to:
  /// **'دوس على زغلول'**
  String get devMoodTap;

  /// Home banner after the payday followed the salary (T-246, D-81)
  ///
  /// In ar, this message translates to:
  /// **'خلّيت يوم القبض {day} لأن مرتبك بينزل يوم {day}'**
  String paydayAutoBanner(String day);

  /// Home banner when a salary on day 29-31 set the payday to 28 (T-247, FU-296 m-6)
  ///
  /// In ar, this message translates to:
  /// **'خلّيت يوم القبض {day} لأن مرتبك بينزل يوم {salaryDay}'**
  String paydayAutoBannerCapped(String day, String salaryDay);

  /// Undo button on the payday-auto banner
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get paydayAutoUndo;

  /// Screen-reader label of the banner close button
  ///
  /// In ar, this message translates to:
  /// **'اقفل الرسالة'**
  String get paydayAutoDismissA11y;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عليك {amount} (الأدنى {min}) لحد {date}'**
  String accountsDetailDueAmountMin(String amount, String min, String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عليك {amount} لحد {date}'**
  String accountsDetailDueAmount(String amount, String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى {min} لحد {date}'**
  String accountsDetailDueMin(String min, String date);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'لسه باقي من الحد الأدنى {amount}'**
  String accountsDetailDueRemaining(String amount);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'سددت المطلوب للكشف ده'**
  String get accountsDetailDuePaid;

  /// L · replaces chat_main_inputHint while ask_llm is on
  ///
  /// In ar, this message translates to:
  /// **'اسألني بكلامك عن فلوسك…'**
  String get chatLlmInputHint;

  /// C · shown from 250 typed characters; max = 300 (FR-LLM-17)
  ///
  /// In ar, this message translates to:
  /// **'{n} من {max}'**
  String chatLlmInputCounter(int max, int n);

  /// B · replaces Send while a question is out (FR-LLM-52)
  ///
  /// In ar, this message translates to:
  /// **'وقّف'**
  String get chatLlmInputStop;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'وقّف السؤال'**
  String get chatLlmInputStopA11y;

  /// L · count:int, n · beside the input, value from the last backend reply (FR-LLM-12); hidden when paused
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت أسئلة الشهر} =1{فاضل سؤال واحد} =2{فاضل سؤالين} few{فاضل {n} أسئلة} many{فاضل {n} سؤال} other{فاضل {n} سؤال}}'**
  String chatQuotaRemaining(int count, int n);

  /// A · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت الأسئلة الأونلاين الشهر ده} =1{فاضل سؤال أونلاين واحد الشهر ده} =2{فاضل سؤالين أونلاين الشهر ده} few{فاضل {n} أسئلة أونلاين الشهر ده} many{فاضل {n} سؤال أونلاين الشهر ده} other{فاضل {n} سؤال أونلاين الشهر ده}}'**
  String chatQuotaRemainingA11y(int count, int n);

  /// C · before the first backend reply (FR-LLM-12)
  ///
  /// In ar, this message translates to:
  /// **'—'**
  String get chatQuotaUnknown;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'عدد الأسئلة هيظهر بعد أول سؤال أونلاين'**
  String get chatQuotaUnknownA11y;

  /// T · sheet opened by tapping the counter
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة الأونلاين'**
  String get chatQuotaInfoTitle;

  /// E
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة اللي بجاوبها من موبايلك ببلاش ومن غير حد. الأسئلة اللي محتاجة المساعد الأونلاين ليها عدد في الشهر، وبيرجع أول كل شهر.'**
  String get chatQuotaInfoBody;

  /// N · under the input when 1 is left
  ///
  /// In ar, this message translates to:
  /// **'ده آخر سؤال أونلاين الشهر ده'**
  String get chatQuotaLastOne;

  /// E · Free at the limit (FR-LLM-13), Rive tourGuide still; followed by chat_quota_goldHint and chat_llmStatus_notQueued
  ///
  /// In ar, this message translates to:
  /// **'خلّصت أسئلتك الأونلاين ببلاش الشهر ده. لسه بجاوبك على الأسئلة العادية من موبايلك، والعداد بيرجع يوم {date}.'**
  String chatQuotaFreeOut(String date);

  /// S · count:int = ask.quota_gold, n · Free only, plus chat_quota_seeGold
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مع جولد بيبقى عندك سؤال واحد في الشهر.} =2{مع جولد بيبقى عندك سؤالين في الشهر.} few{مع جولد بيبقى عندك {n} أسئلة في الشهر.} many{مع جولد بيبقى عندك {n} سؤال في الشهر.} other{مع جولد بيبقى عندك {n} سؤال في الشهر.}}'**
  String chatQuotaGoldHint(int count, int n);

  /// L · text button, opens S-68 (counts toward FR-GOLD-05 only when the paywall opens)
  ///
  /// In ar, this message translates to:
  /// **'شوف جولد'**
  String get chatQuotaSeeGold;

  /// E · Gold at the limit; date = 1st of next month, locale format
  ///
  /// In ar, this message translates to:
  /// **'خلّصت أسئلتك الأونلاين الشهر ده، وبترجع يوم {date}. لحد ساعتها بجاوبك على الأسئلة العادية من موبايلك.'**
  String chatQuotaGoldOut(String date);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'السؤال ده محتاج المساعد الأونلاين'**
  String get chatConsentTitle;

  /// E · never says "no server" (tone gate 4)
  ///
  /// In ar, this message translates to:
  /// **'مقدرش أجاوبه من موبايلك لوحدي. لو وافقت، هبعت نص سؤالك لسيرفر زغلول ولـ {aiProvider} علشان يفهموه، والحساب كله بيحصل على موبايلك.'**
  String chatConsentIntro(String aiProvider);

  /// L · above the masked preview (same rendering as §4.4)
  ///
  /// In ar, this message translates to:
  /// **'ده اللي هيتبعت بالظبط'**
  String get chatConsentPreviewTitle;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بيتبعت'**
  String get chatConsentSendsTitle;

  /// E · FR-LLM-09 wording
  ///
  /// In ar, this message translates to:
  /// **'سؤالك بيتبعت من غير أسماء حساباتك وكروتك وبنوكك، ومن غير أسماء الأماكن اللي بتشتري منها واللي زغلول عارفها. أي حاجة تانية تكتبها، زي مبلغ، بتتبعت زي ما هي.'**
  String get chatConsentSends;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عمره ما بيتبعت'**
  String get chatConsentNeverTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'حركاتك وأرصدتك وميزانياتك ورسايل البنوك. ولا حاجة فيهم بتسيب موبايلك.'**
  String get chatConsentNever;

  /// S · FR-LLM-32/33; wording to legal with the policy section
  ///
  /// In ar, this message translates to:
  /// **'سيرفر زغلول مبيحفظش سؤالك، و{aiProvider} مبيتعلمش منه. التفاصيل في سياسة الخصوصية.'**
  String chatConsentStorage(String aiProvider);

  /// S · count:int = the tier quota (5 Free, 50 Gold), n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عندك سؤال أونلاين واحد في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.} =2{عندك سؤالين أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.} few{عندك {n} أسئلة أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.} many{عندك {n} سؤال أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.} other{عندك {n} سؤال أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.}}'**
  String chatConsentQuota(int count, int n);

  /// B · stores ask.llm_consent, then sends
  ///
  /// In ar, this message translates to:
  /// **'تمام، ابعت'**
  String get chatConsentAllow;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تقدر تقفلها في أي وقت من «خصوصيتك».'**
  String get chatConsentSettingsHint;

  /// M · Rive tourGuide; three chips follow (FR-CHAT-05)
  ///
  /// In ar, this message translates to:
  /// **'ولا يهمك، سؤالك ماتبعتش. جرّب واحد من دول:'**
  String get chatConsentDeclined;

  /// L · Rive thinking (D-35), from 300 ms
  ///
  /// In ar, this message translates to:
  /// **'ببعت سؤالك من غير بياناتك…'**
  String get chatLlmStatusSending;

  /// L · after the plan arrives, while the phone computes
  ///
  /// In ar, this message translates to:
  /// **'بحسبها على موبايلك…'**
  String get chatLlmStatusComputing;

  /// A · live region
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيفكر. سؤالك بس اللي اتبعت'**
  String get chatLlmStatusThinkingA11y;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'وقّفت السؤال.'**
  String get chatLlmStatusStopped;

  /// S · caption under offline and at-limit bubbles (FR-LLM-13/50)
  ///
  /// In ar, this message translates to:
  /// **'سؤالك ماتبعتش، ومش هيتبعت بعدين.'**
  String get chatLlmStatusNotQueued;

  /// M · Rive oops still; three chips (FR-LLM-50)
  ///
  /// In ar, this message translates to:
  /// **'السؤال ده محتاج نت. ابعته تاني لما النت يرجع، ولحد ساعتها جرّب دول:'**
  String get chatLlmStatusOffline;

  /// S · 12 s or 5xx, plus common_action_tryAgain once (FR-LLM-51)
  ///
  /// In ar, this message translates to:
  /// **'المساعد الأونلاين اتأخر في الرد، ومتحسبش من أسئلتك.'**
  String get chatLlmStatusTimeout;

  /// S · plus common_action_tryAgain
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة وأنا بفهم سؤالك، ومتحسبش من أسئلتك.'**
  String get chatLlmStatusError;

  /// S · HTTP 429, not counted (FR-LLM-15)
  ///
  /// In ar, this message translates to:
  /// **'أسئلة كتير ورا بعض. استنى دقيقة وجرّب تاني.'**
  String get chatLlmStatusSlowDown;

  /// S · attestation failed, not counted (FR-LLM-14)
  ///
  /// In ar, this message translates to:
  /// **'مقدرتش أتأكد إن نسخة زغلول دي سليمة. حدّثها من المتجر أو جرّب تاني.'**
  String get chatLlmStatusIntegrity;

  /// M · Rive sleep; service_paused, counter hidden (FR-LLM-16/61)
  ///
  /// In ar, this message translates to:
  /// **'المساعد الأونلاين واخد راحة الشهر ده. لسه بجاوبك على الأسئلة العادية من موبايلك.'**
  String get chatLlmStatusPaused;

  /// C · small label on every answer that used the LLM
  ///
  /// In ar, this message translates to:
  /// **'أونلاين'**
  String get chatSentBadge;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الإجابة دي اتفهمت بالمساعد الأونلاين'**
  String get chatSentBadgeA11y;

  /// L · disclosure row, collapsed by default (D-92)
  ///
  /// In ar, this message translates to:
  /// **'اللي بعته'**
  String get chatSentToggle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'ده سؤالك زي ما خرج من موبايلك:'**
  String get chatSentTitle;

  /// C · state:select(account/card/bank/merchant/other); n = placeholder number, digits per locale
  ///
  /// In ar, this message translates to:
  /// **'{state, select, account{حساب {n}} card{كارت {n}} bank{بنك {n}} merchant{مكان {n}} other{اسم {n}}}'**
  String chatSentChip(int n, String state);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'{state, select, account{حساب رقم {n}، اسمه فضل على موبايلك} card{كارت رقم {n}، رقمه فضل على موبايلك} bank{بنك رقم {n}، اسمه فضل على موبايلك} merchant{مكان رقم {n}، اسمه فضل على موبايلك} other{اسم رقم {n}، فضل على موبايلك}}'**
  String chatSentChipA11y(int n, String state);

  /// C · FR-LLM-03 scrub chips · state:select(phone/email/instapay/number/other)
  ///
  /// In ar, this message translates to:
  /// **'{state, select, phone{رقم موبايل} email{إيميل} instapay{عنوان إنستاباي} number{رقم طويل} other{متشال}}'**
  String chatSentHidden(String state);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'المربعات دي مكان الأسامي. معناها فضل على موبايلك ومتبعتش.'**
  String get chatSentChipsNote;

  /// E · FR-LLM-02/34
  ///
  /// In ar, this message translates to:
  /// **'ومعاه بس: لغة التطبيق وإصداره، ورقم عشوائي للتطبيق، وإثبات إن الموبايل حقيقي. {aiProvider} بيوصله السؤال واللغة بس.'**
  String chatSentAlsoSent(String aiProvider);

  /// A · text = the sent question with chips read via chat_sent_chipA11y
  ///
  /// In ar, this message translates to:
  /// **'اللي اتبعت: {text}'**
  String chatSentTextA11y(String text);

  /// L · optional caption on local answers (open question UX-ASK-03)
  ///
  /// In ar, this message translates to:
  /// **'اتجاوب على موبايلك'**
  String get chatSentLocal;

  /// M · Rive detective still
  ///
  /// In ar, this message translates to:
  /// **'مش لاقي كارت آخره {last4}. تقصد أنهي كارت؟'**
  String chatClarifyNoCard(String last4);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'عندك أكتر من كارت آخره {last4}. تقصد أنهي واحد؟'**
  String chatClarifySameLast4(String last4);

  /// M · registry bank, no account
  ///
  /// In ar, this message translates to:
  /// **'مش لاقي حساب ليك في {bank}. تقصد أنهي حساب؟'**
  String chatClarifyNoBankAccount(String bank);

  /// M · bank = the user's typed word
  ///
  /// In ar, this message translates to:
  /// **'مش عارف بنك اسمه {bank}. تقصد أنهي حساب؟'**
  String chatClarifyUnknownBank(String bank);

  /// M
  ///
  /// In ar, this message translates to:
  /// **'مش لاقي الحساب ده. تقصد أنهي واحد؟'**
  String get chatClarifyNoAccount;

  /// S · caption under every clarification
  ///
  /// In ar, this message translates to:
  /// **'سؤالك ماتبعتش ومتحسبش من أسئلتك.'**
  String get chatClarifyNotSent;

  /// M · FR-LLM-07 mention with no match (after a reply, so counted)
  ///
  /// In ar, this message translates to:
  /// **'ملقتش «{query}» في حركاتك. تقصد واحد من دول؟'**
  String chatClarifyNotFound(String query);

  /// E · PL-AVERAGE · state:select(day/week/other)
  ///
  /// In ar, this message translates to:
  /// **'متوسط صرفك على {subject} {span}: {average} {state, select, day{في اليوم} week{في الأسبوع} other{في الشهر}}.'**
  String chatLlmAnswerAverage(
    String average,
    String span,
    String state,
    String subject,
  );

  /// S · state:select(day/week/other)
  ///
  /// In ar, this message translates to:
  /// **'{state, select, day{حسبت الأيام الكاملة بس، من غير النهارده.} week{حسبت الأسابيع الكاملة بس، من غير الأسبوع ده.} other{حسبت الشهور الكاملة بس، من غير الشهر ده.}}'**
  String chatLlmAnswerFullUnits(String state);

  /// E · PL-INCOME
  ///
  /// In ar, this message translates to:
  /// **'دخلك {span}: {income}.'**
  String chatLlmAnswerIncome(String income, String span);

  /// E · PL-BREAKDOWN; list = top N plus chat_llmAnswer_otherBucket
  ///
  /// In ar, this message translates to:
  /// **'فلوسك راحت فين {span}: {list}.'**
  String chatLlmAnswerBreakdown(String list, String span);

  /// E · PL-TOPN of category
  ///
  /// In ar, this message translates to:
  /// **'أكتر التصنيفات صرفًا {span}: {list}.'**
  String chatLlmAnswerTopCategories(String list, String span);

  /// C
  ///
  /// In ar, this message translates to:
  /// **'حاجات تانية'**
  String get chatLlmAnswerOtherBucket;

  /// S · after chat_answer_compare (PL-COMPARE)
  ///
  /// In ar, this message translates to:
  /// **'يعني فرق {percent}.'**
  String chatLlmAnswerChangePct(String percent);

  /// E · PL-SAFE-SPEND
  ///
  /// In ar, this message translates to:
  /// **'تقدر تصرف {perDay} في اليوم لحد القبض.'**
  String chatLlmAnswerSafeSpend(String perDay);

  /// E · EC-24, plus budget_overview_emptyAction
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش ميزانية، فمقدرش أحسب تصرف كام في اليوم. حط ميزانية وأنا أحسبهالك.'**
  String get chatLlmAnswerSafeSpendNone;

  /// C · count:int, n · 1–60, inserted as {months}
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{شهر} =2{شهرين} few{{n} شهور} many{{n} شهر} other{{n} شهر}}'**
  String chatUnitMonths(int count, int n);

  /// E · PL-WHATIF-CUT percent
  ///
  /// In ar, this message translates to:
  /// **'لو قللت {subject} {percent}، هتوفر حوالي {monthly} في الشهر، يعني {amount} في {months}.'**
  String chatWhatIfCutPercent(
    String amount,
    String monthly,
    String months,
    String percent,
    String subject,
  );

  /// E · PL-WHATIF-CUT amount
  ///
  /// In ar, this message translates to:
  /// **'لو قللت {subject} بـ {monthly} في الشهر، هتوفر {amount} في {months}.'**
  String chatWhatIfCutAmount(
    String amount,
    String monthly,
    String months,
    String subject,
  );

  /// S · amount > B
  ///
  /// In ar, this message translates to:
  /// **'متوسط صرفك على {subject} {average} بس، فده أقصى توفير في الشهر.'**
  String chatWhatIfCapped(String average, String subject);

  /// E · PL-WHATIF-SAVE
  ///
  /// In ar, this message translates to:
  /// **'لو حوشت {monthly} كل شهر، هيبقى معاك {amount} بعد {months}، من غير أي عائد.'**
  String chatWhatIfSave(String amount, String monthly, String months);

  /// S · count:int, n · 1–3 full periods; caption under what-if and suggestions
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{على أساس آخر شهر كامل} =2{على أساس متوسط آخر شهرين كاملين} few{على أساس متوسط آخر {n} شهور كاملة} many{على أساس متوسط آخر {n} شهر كامل} other{على أساس متوسط آخر {n} شهر كامل}}'**
  String chatWhatIfBasis(int count, int n);

  /// M · Rive sleep, EC-23, no figure
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش شهر كامل أحسب عليه. استناني لآخر الشهر وأنا أحسبهالك.'**
  String get chatWhatIfNotEnough;

  /// M · Rive tourGuide; top 3 rows follow, then chat_whatIf_basis
  ///
  /// In ar, this message translates to:
  /// **'دي أكتر حاجات ممكن توفر منها الشهر الجاي:'**
  String get chatSuggestIntro;

  /// E · S1
  ///
  /// In ar, this message translates to:
  /// **'{category} الشهر اللي فات {amount}، يعني {gap} فوق متوسطك. لو رجعته للمتوسط هتوفر {gap}.'**
  String chatSuggestAboveAverage(String amount, String category, String gap);

  /// E · S2; the user cancels, Zaghlol never does
  ///
  /// In ar, this message translates to:
  /// **'اشتراك {item} بـ {monthly} في الشهر. لو مش بتستخدمه، وقفه ووفر {monthly}.'**
  String chatSuggestSubscription(String item, String monthly);

  /// E · S3
  ///
  /// In ar, this message translates to:
  /// **'{category} بيزيد كل شهر، من {startAmount} لـ {endAmount}. لو رجعته لأوله هتوفر {gap}.'**
  String chatSuggestCreep(
    String category,
    String endAmount,
    String gap,
    String startAmount,
  );

  /// E · S4, plus chat_suggest_cashTip
  ///
  /// In ar, this message translates to:
  /// **'{amount} كاش سحبته ومش متسجل راح فين. لو سجلته، ممكن توفر حوالي {target}.'**
  String chatSuggestCash(String amount, String target);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'سجّل الكاش وإنت بتصرفه، حتى بصوتك.'**
  String get chatSuggestCashTip;

  /// L · trailing line of each row
  ///
  /// In ar, this message translates to:
  /// **'توفير متوقع: {monthly} في الشهر'**
  String chatSuggestSaveLabel(String monthly);

  /// M · Rive proud
  ///
  /// In ar, this message translates to:
  /// **'مش لاقي حاجة واضحة توفر منها. صرفك ماشي على متوسطه، كمّل كده!'**
  String get chatSuggestNone;

  /// S · OOS-04
  ///
  /// In ar, this message translates to:
  /// **'دي اقتراحات بس، ومفيش حاجة اتغيرت.'**
  String get chatSuggestFooter;

  /// E · state:select(saved/whatIf/other) = source
  ///
  /// In ar, this message translates to:
  /// **'{state, select, saved{الشهر اللي فات فضل معاك {amount}.} whatIf{لو كنت وفرت {amount}:} other{لو معاك {amount}:}}'**
  String chatInvestLead(String amount, String state);

  /// E · S ≥ G; stale adds common_badge_stale
  ///
  /// In ar, this message translates to:
  /// **'كان ممكن يجيب حوالي {grams} دهب عيار {karat}، بسعر {price} للجرام يوم {date}.'**
  String chatInvestGold(String date, String grams, String karat, String price);

  /// E · EGP source only, plus common_currency_approxCaption
  ///
  /// In ar, this message translates to:
  /// **'كان ممكن يساوي ≈ {amount2}، بسعر {rate} للدولار يوم {date}.'**
  String chatInvestUsd(String amount2, String date, String rate);

  /// E · EGP only; rate from ask.cd_example_rate_bp
  ///
  /// In ar, this message translates to:
  /// **'في شهادة بعائد مثال {exampleRate} لمدة {months}، كان ممكن يطلع عائد حوالي {payout}، قبل الضرايب والمصاريف. ده معدل للتوضيح، مش عرض.'**
  String chatInvestCertificate(
    String exampleRate,
    String months,
    String payout,
  );

  /// E · D-93 band 100 < S < G; nothing named
  ///
  /// In ar, this message translates to:
  /// **'مبلغ زي ده ممكن يبقى بداية صغيرة في الأسهم عمومًا. اتعلم الأول، واتعامل مع جهة مرخصة.'**
  String get chatInvestStocks;

  /// M · Rive proud; band 0 < S ≤ 100, plus chat_invest_suggestChip; no disclaimer needed (no instrument)
  ///
  /// In ar, this message translates to:
  /// **'كل جنيه بيفرق، كمّل كده والشهر الجاي هيبقى أحسن.'**
  String get chatInvestSmall;

  /// M · S ≤ 0, plus chat_invest_suggestChip; no emoji
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات مفضلش حاجة. تعالى نشوف نوفر منين الشهر الجاي.'**
  String get chatInvestNothingSaved;

  /// S · never converted
  ///
  /// In ar, this message translates to:
  /// **'{currency} مش داخل هنا، علشان مفيش سعر ليه.'**
  String chatInvestNoPrice(String currency);

  /// A · hide-amounts on (FR-LLM-54)
  ///
  /// In ar, this message translates to:
  /// **'الوزن مخفي'**
  String get chatInvestGramsHiddenA11y;

  /// C · runs PL-SUGGEST on the phone directly: no request, no quota
  ///
  /// In ar, this message translates to:
  /// **'أوفر منين؟'**
  String get chatInvestSuggestChip;

  /// C · after chat_refuse_specificPick; runs PL-INVEST{savedLastPeriod} on the phone directly: no request, no quota
  ///
  /// In ar, this message translates to:
  /// **'لو كنت حوشت؟'**
  String get chatInvestChip;

  /// S · Egyptian summary, above the disclaimer
  ///
  /// In ar, this message translates to:
  /// **'ده توضيح بس، مش نصيحة استثمار.'**
  String get chatInvestDisclaimerSummary;

  /// E · **simple standard Arabic** (BR-LLM-03). Legal sign-off: OQ-ASK-01
  ///
  /// In ar, this message translates to:
  /// **'هذه الأرقام للتوضيح فقط وليست نصيحة استثمارية. الأسعار والعوائد تتغير، والقيم السابقة لا تدل على القيم المستقبلية. القرار النهائي لك.'**
  String get chatInvestDisclaimer;

  /// M · Rive tourGuide; three chips
  ///
  /// In ar, this message translates to:
  /// **'أنا شاطر في الفلوس بس 😄 اسألني عن صرفك أو تحويشك:'**
  String get chatRefuseOffTopic;

  /// M · calm, still pose, no emoji
  ///
  /// In ar, this message translates to:
  /// **'ده مش حاجة أقدر أساعد فيها. لو عندك سؤال عن فلوسك، أنا موجود.'**
  String get chatRefuseUnsafe;

  /// S · self-harm cues only; no number until legal supplies one (OQ-ASK-08)
  ///
  /// In ar, this message translates to:
  /// **'لو الدنيا تقيلة عليك، كلم حد بتثق فيه. إنت مش لوحدك.'**
  String get chatRefuseSupport;

  /// M · plus chat_invest_chip (hidden when ask_llm_invest is off)
  ///
  /// In ar, this message translates to:
  /// **'مقدرش أرشحلك سهم أو صندوق بعينه. أقدر أوريك فلوسك كانت ممكن تساوي كام، كتوضيح بس.'**
  String get chatRefuseSpecificPick;

  /// L · switch (FR-LLM-31); on = consent stored
  ///
  /// In ar, this message translates to:
  /// **'اسأل المساعد الأونلاين'**
  String get privacyAskLlmLabel;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'بيبعت نص سؤالك بس، من غير أسماء حساباتك وكروتك وبنوكك. حركاتك وأرصدتك عمرها ما بتسيب موبايلك.'**
  String get privacyAskLlmSentence;

  /// S · count:int, n, date · under the switch while on
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت أسئلة الشهر، وبترجع يوم {date}.} =1{فاضل سؤال واحد الشهر ده، والعداد بيرجع يوم {date}.} =2{فاضل سؤالين الشهر ده، والعداد بيرجع يوم {date}.} few{فاضل {n} أسئلة الشهر ده، والعداد بيرجع يوم {date}.} many{فاضل {n} سؤال الشهر ده، والعداد بيرجع يوم {date}.} other{فاضل {n} سؤال الشهر ده، والعداد بيرجع يوم {date}.}}'**
  String privacyAskLlmQuota(int count, String date, int n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'عدد الأسئلة هيظهر بعد أول سؤال أونلاين.'**
  String get privacyAskLlmQuotaUnknown;

  /// L · text button, opens the consent sheet read-only
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي بيتبعت؟'**
  String get privacyAskLlmDetails;

  /// N
  ///
  /// In ar, this message translates to:
  /// **'اتقفل. مش هبعت أي سؤال غير لما توافق تاني.'**
  String get privacyAskLlmTurnedOff;

  /// S · BR-SYNC-03 amendment (D-90); added to the §3.10 list while ask_llm is on
  ///
  /// In ar, this message translates to:
  /// **'نص سؤالك للمساعد الأونلاين لو وافقت، من غير ما يتحفظ، وعدّاد أسئلتك في الشهر'**
  String get privacyServerItemAskLlm;

  /// C · icon + text, never colour alone (FR-LCAT-21)
  ///
  /// In ar, this message translates to:
  /// **'اقتراح زغلول'**
  String get categorizationAiChipLabel;

  /// A · verbatim from the a11y row (§8)
  ///
  /// In ar, this message translates to:
  /// **'اقتراح من زغلول، لسه متأكدتش'**
  String get categorizationAiChipLabelA11y;

  /// S · text of the chip's info tooltip or sheet on tap
  ///
  /// In ar, this message translates to:
  /// **'زغلول خمّن التصنيف ده من اسم المحل. قولّه لو صح.'**
  String get categorizationAiChipHint;

  /// B · ✓ button, 48 dp, separate target ≥ 8 dp from Wrong
  ///
  /// In ar, this message translates to:
  /// **'صح'**
  String get categorizationAiChipRightLabel;

  /// B · ✗ button
  ///
  /// In ar, this message translates to:
  /// **'مش صح'**
  String get categorizationAiChipWrongLabel;

  /// A · verbatim from §8
  ///
  /// In ar, this message translates to:
  /// **'التصنيف ده صح'**
  String get categorizationAiChipRightA11y;

  /// A · verbatim from §8
  ///
  /// In ar, this message translates to:
  /// **'التصنيف ده غلط'**
  String get categorizationAiChipWrongA11y;

  /// N · merchant, category · snackbar and polite live-region announcement after Right; both buttons disappear for that shop
  ///
  /// In ar, this message translates to:
  /// **'تمام، هفتكر إن {merchant} يعني {category}.'**
  String categorizationAiChipRightDone(String merchant, String category);

  /// N · merchant, category · after a pick in the picker; announced
  ///
  /// In ar, this message translates to:
  /// **'تمام، {merchant} بقى {category} في كل حركاته.'**
  String categorizationAiChipWrongDone(String merchant, String category);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'التصنيف الصح إيه؟'**
  String get categorizationAiPickerTitle;

  /// S · merchant
  ///
  /// In ar, this message translates to:
  /// **'اختار تصنيف {merchant}، وهيتطبق على كل حركاته.'**
  String categorizationAiPickerHint(String merchant);

  /// N · category · snackbar, 5 s
  ///
  /// In ar, this message translates to:
  /// **'اتغيّر لـ {category}.'**
  String categorizationAiUndoMessage(String category);

  /// B · snackbar action, 48 dp
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get categorizationAiUndoAction;

  /// T · count:int, n · shown from 3, so no zero
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عندك محل واحد مش عارف أصنفه} =2{عندك محلين مش عارف أصنفهم} few{عندك {n} محلات مش عارف أصنفهم} many{عندك {n} محل مش عارف أصنفهم} other{عندك {n} محل مش عارف أصنفهم}}'**
  String categorizationAiCardTitle(int count, String n);

  /// E
  ///
  /// In ar, this message translates to:
  /// **'تحب زغلول يخمّن تصنيفهم من اسم المحل؟ بيتبعت اسم المحل بس، والكلمة الأخيرة ليك.'**
  String get categorizationAiCardBody;

  /// B · opens the consent sheet (§4.12.4), sends nothing yet
  ///
  /// In ar, this message translates to:
  /// **'يلا يخمّن'**
  String get categorizationAiCardAllow;

  /// B · same words as `common_action_notNow`; kept apart so the card can be restyled
  ///
  /// In ar, this message translates to:
  /// **'مش دلوقتي'**
  String get categorizationAiCardNotNow;

  /// B · text button; stops the card for good
  ///
  /// In ar, this message translates to:
  /// **'بلاش تسألني تاني'**
  String get categorizationAiCardNever;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تحب زغلول يخمّن التصنيفات؟'**
  String get categorizationAiConsentTitle;

  /// E · aiProvider · names the server and the provider; never "no server"
  ///
  /// In ar, this message translates to:
  /// **'للمحلات اللي مش عارفها، هبعت اسم المحل لسيرفر زغلول ولـ {aiProvider} علشان يخمّنوا تصنيفه. وأنت اللي بتقرر لو التخمين صح.'**
  String categorizationAiConsentIntro(String aiProvider);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'بيتبعت'**
  String get categorizationAiConsentSendsTitle;

  /// S · FR-LCAT-02/44
  ///
  /// In ar, this message translates to:
  /// **'اسم المحل بس، ولغة التطبيق.'**
  String get categorizationAiConsentSends;

  /// E · aiProvider · FR-LCAT-02, technical fields for the monthly count
  ///
  /// In ar, this message translates to:
  /// **'ومعاه: إصدار التطبيق ونوع الموبايل، ورقم عشوائي للتطبيق، وإثبات إن الموبايل حقيقي. {aiProvider} بيوصله اسم المحل واللغة بس.'**
  String categorizationAiConsentSendsMore(String aiProvider);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'عمره ما بيتبعت'**
  String get categorizationAiConsentNeverTitle;

  /// S · FR-LCAT-02/05; the PO's rule: amounts, balances and messages are not sent
  ///
  /// In ar, this message translates to:
  /// **'المبلغ ولا الرصيد ولا التاريخ ولا البنك ولا الكارت ولا نص الرسالة. والتحويلات وأسامي الناس مش بتتبعت خالص.'**
  String get categorizationAiConsentNever;

  /// S · FR-LCAT-12/31; wording to legal with the policy section
  ///
  /// In ar, this message translates to:
  /// **'سيرفر زغلول بيحتفظ باسم المحل وتصنيفه علشان نحسّن قايمة المحلات، من غير أي حاجة تدل عليك.'**
  String get categorizationAiConsentStorage;

  /// E · FR-LCAT-24/30/31; custom names never leave (sent as "custom")
  ///
  /// In ar, this message translates to:
  /// **'لما تقول «صح» أو «مش صح»، بنبعت اسم المحل والتصنيف بس، وحد من فريقنا بيراجع الغلط. لو اخترت تصنيف من عندك، مبنبعتش اسمه.'**
  String get categorizationAiConsentFeedback;

  /// S · count:int = the tier quota (15 Free, 150 Gold, remote), n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عندك تخمين واحد في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.} =2{عندك تخمينين في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.} few{عندك {n} تخمينات في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.} many{عندك {n} تخمين في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.} other{عندك {n} تخمين في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.}}'**
  String categorizationAiConsentQuota(int count, String n);

  /// B · stores `cat.llm_consent`; from Settings it keeps this label
  ///
  /// In ar, this message translates to:
  /// **'موافق، خمّن'**
  String get categorizationAiConsentAllow;

  /// B · stores nothing; drag or back = Not now
  ///
  /// In ar, this message translates to:
  /// **'مش دلوقتي'**
  String get categorizationAiConsentNotNow;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'تقدر تقفله في أي وقت من «خصوصيتك».'**
  String get categorizationAiConsentSettingsHint;

  /// N · snackbar after Not now
  ///
  /// In ar, this message translates to:
  /// **'ولا يهمك، مبعتّش حاجة.'**
  String get categorizationAiConsentDeclined;

  /// L · always available while off; opens the consent sheet
  ///
  /// In ar, this message translates to:
  /// **'خلّي زغلول يخمّن التصنيفات'**
  String get categorizationAiQueuePassiveRow;

  /// L · count:int, n, max · last backend reply (FR-LCAT-41)
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت تخمينات الشهر} =1{فاضل تخمين واحد من {max}} =2{فاضل تخمينين من {max}} few{فاضل {n} تخمينات من {max}} many{فاضل {n} تخمين من {max}} other{فاضل {n} تخمين من {max}}}'**
  String categorizationAiQueueCounter(int count, String max, String n);

  /// C · before the first backend reply
  ///
  /// In ar, this message translates to:
  /// **'—'**
  String get categorizationAiQueueCounterUnknown;

  /// A · count:int, n
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت تخمينات التصنيف الشهر ده} =1{فاضل تخمين تصنيف واحد الشهر ده} =2{فاضل تخمينين تصنيف الشهر ده} few{فاضل {n} تخمينات تصنيف الشهر ده} many{فاضل {n} تخمين تصنيف الشهر ده} other{فاضل {n} تخمين تصنيف الشهر ده}}'**
  String categorizationAiQueueCounterA11y(int count, String n);

  /// N · at 0, the 1st of next month (Cairo), locale date
  ///
  /// In ar, this message translates to:
  /// **'زغلول هيخمّن تاني يوم {date}.'**
  String categorizationAiQueueResetOn(String date);

  /// S · count:int = `cat.quota_gold`, n · Free at 0 only, one text line plus `chat_quota_seeGold`, never a modal
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مع جولد بيبقى عندك تخمين واحد في الشهر.} =2{مع جولد بيبقى عندك تخمينين في الشهر.} few{مع جولد بيبقى عندك {n} تخمينات في الشهر.} many{مع جولد بيبقى عندك {n} تخمين في الشهر.} other{مع جولد بيبقى عندك {n} تخمين في الشهر.}}'**
  String categorizationAiQueueGoldHint(int count, String n);

  /// S · offline or paused (FR-LCAT-04)
  ///
  /// In ar, this message translates to:
  /// **'المحلات دي مستنية النت، وهتتخمّن أول ما يرجع.'**
  String get categorizationAiQueueOffline;

  /// S · low confidence or `unknown` (FR-LCAT-13); not counted
  ///
  /// In ar, this message translates to:
  /// **'زغلول مقدرش يخمّن ده. اختار التصنيف بإيدك.'**
  String get categorizationAiQueueNoGuess;

  /// L · switch; on = consent stored
  ///
  /// In ar, this message translates to:
  /// **'زغلول يخمّن التصنيف'**
  String get privacyLlmCatLabel;

  /// S · aiProvider
  ///
  /// In ar, this message translates to:
  /// **'بيبعت اسم المحل بس لسيرفر زغلول ولـ {aiProvider}، من غير المبلغ ولا الرصيد ولا الرسايل.'**
  String privacyLlmCatSentence(String aiProvider);

  /// S · count:int, n, date · under the switch while on
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت تخمينات الشهر، وبترجع يوم {date}.} =1{فاضل تخمين واحد الشهر ده، والعداد بيرجع يوم {date}.} =2{فاضل تخمينين الشهر ده، والعداد بيرجع يوم {date}.} few{فاضل {n} تخمينات الشهر ده، والعداد بيرجع يوم {date}.} many{فاضل {n} تخمين الشهر ده، والعداد بيرجع يوم {date}.} other{فاضل {n} تخمين الشهر ده، والعداد بيرجع يوم {date}.}}'**
  String privacyLlmCatQuota(int count, String date, String n);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'عدد التخمينات هيظهر بعد أول مرة زغلول يخمّن.'**
  String get privacyLlmCatQuotaUnknown;

  /// L · text button, opens the consent sheet read-only (Close only)
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي بيتبعت؟'**
  String get privacyLlmCatDetails;

  /// N · snackbar
  ///
  /// In ar, this message translates to:
  /// **'اتقفل. مش هبعت أي اسم محل غير لما توافق تاني، والتصنيفات اللي اتحطت قبل كده فاضلة.'**
  String get privacyLlmCatTurnedOff;

  /// S · BR-SYNC-03 amendment (D-96); added to the §3.10 list while `llm_categorise` is on
  ///
  /// In ar, this message translates to:
  /// **'اسم المحل لتخمين التصنيف لو وافقت، وإجابتك «صح» أو «مش صح» على التخمين، من غير أي حاجة تدل عليك، وعدّاد التخمينات في الشهر'**
  String get privacyServerItemLlmCat;

  /// S · payday = home_hero_daysToPayday · replaces the hero support line only while goals set money aside (FR-GOAL-05)
  ///
  /// In ar, this message translates to:
  /// **'بعد الفواتير والحصّالة · {payday}'**
  String homeHeroAfterGoals(String payday);

  /// T · count:int, n · C-39, BR-STK-01; a streak of 0 shows home_streak_zero
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم واحد تحت المسموح} =2{يومين ورا بعض تحت المسموح} few{{n} أيام ورا بعض تحت المسموح} many{{n} يوم ورا بعض تحت المسموح} other{{n} يوم ورا بعض تحت المسموح}}'**
  String homeStreakTitle(int count, String n);

  /// C · n = best run in days
  ///
  /// In ar, this message translates to:
  /// **'رقمك القياسي {n}'**
  String homeStreakBest(String n);

  /// L · neutral, no warning colour (BR-STK-02)
  ///
  /// In ar, this message translates to:
  /// **'سلسلة جديدة بتبدأ النهارده'**
  String get homeStreakZero;

  /// S · screen-reader hint on the streak card
  ///
  /// In ar, this message translates to:
  /// **'دوس مرتين تشوف الستريك بيتحسب إزاي'**
  String get homeStreakTapHint;

  /// S · info sheet on the card
  ///
  /// In ar, this message translates to:
  /// **'اليوم بيتحسب لما مصاريفك تبقى قد المسموح أو أقل.'**
  String get homeStreakExplain;

  /// A · one per dot
  ///
  /// In ar, this message translates to:
  /// **'{weekday}: تحت المسموح'**
  String homeStreakDayKeptA11y(String weekday);

  /// A · neutral wording, no alarm
  ///
  /// In ar, this message translates to:
  /// **'{weekday}: فوق المسموح'**
  String homeStreakDayMissedA11y(String weekday);

  /// A
  ///
  /// In ar, this message translates to:
  /// **'{weekday}: اليوم لسه شغال'**
  String homeStreakDayOpenA11y(String weekday);

  /// L · count:int, n, item · FR-HOME-08, due in 0 to 7 days; opens S-26; the amount is drawn beside it by the UI
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{جاي عليك: {item} النهارده} =1{جاي عليك: {item} بكرة} =2{جاي عليك: {item} بعد يومين} few{جاي عليك: {item} بعد {n} أيام} many{جاي عليك: {item} بعد {n} يوم} other{جاي عليك: {item} بعد {n} يوم}}'**
  String homeNextDueLabel(int count, String item, String n);

  /// L · item, date · T-427, an unpaid bill past its date on the Home strip; opens S-26
  ///
  /// In ar, this message translates to:
  /// **'متأخر عليك: {item} من {date}'**
  String homeNextDueOverdue(String item, String date);

  /// C · done, total · C-41 and the Settings row (FR-ONB-13)
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total}'**
  String homeSetupProgress(String done, String total);

  /// L · Android step
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيقرا رسايل البنك'**
  String get homeSetupSms;

  /// L · Android step
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيقرا إشعارات البنوك'**
  String get homeSetupNotifications;

  /// L · iPhone step
  ///
  /// In ar, this message translates to:
  /// **'اختصارات زغلول شغّالة'**
  String get homeSetupShortcuts;

  /// L · both platforms
  ///
  /// In ar, this message translates to:
  /// **'كروتك اتراجعت'**
  String get homeSetupCards;

  /// L · both platforms; the biometric wording stays in home_prompt_appLockTitle
  ///
  /// In ar, this message translates to:
  /// **'اقفل التطبيق'**
  String get homeSetupLock;

  /// B · row button for SMS, notifications, shortcuts and app lock
  ///
  /// In ar, this message translates to:
  /// **'شغّل'**
  String get homeSetupTurnOn;

  /// B · row button for the cards step, opens the account review
  ///
  /// In ar, this message translates to:
  /// **'راجعها'**
  String get homeSetupReview;

  /// A · × button, 48 dp
  ///
  /// In ar, this message translates to:
  /// **'اقفل كارت الإعداد'**
  String get homeSetupDismissA11y;

  /// N · snackbar after ×, plus common_action_undo (UX-A-13); the card never returns
  ///
  /// In ar, this message translates to:
  /// **'تقدر تكمّل من الإعدادات'**
  String get homeSetupDismissed;

  /// N · shown once, then the card disappears
  ///
  /// In ar, this message translates to:
  /// **'الإعداد خلص ✓'**
  String get homeSetupDone;

  /// T · FR-ONB-14, shown once and only after the first transactions
  ///
  /// In ar, this message translates to:
  /// **'بتحوّش لحاجة؟'**
  String get homeGoalQTitle;

  /// C · chip; opens S-49 with this name and icon filled in
  ///
  /// In ar, this message translates to:
  /// **'عمرة'**
  String get homeGoalQUmrah;

  /// C · chip
  ///
  /// In ar, this message translates to:
  /// **'موبايل'**
  String get homeGoalQPhone;

  /// C · chip
  ///
  /// In ar, this message translates to:
  /// **'جواز'**
  String get homeGoalQWedding;

  /// C · chip
  ///
  /// In ar, this message translates to:
  /// **'طوارئ'**
  String get homeGoalQEmergency;

  /// C · chip; opens S-49 with an empty name
  ///
  /// In ar, this message translates to:
  /// **'حاجة تانية'**
  String get homeGoalQOther;

  /// A · × button; dismissing is for good
  ///
  /// In ar, this message translates to:
  /// **'اقفل السؤال'**
  String get homeGoalQDismissA11y;

  /// M · count:int, n · Rive proud; BR-STK-01 milestones at 7, 14 and 30 days (UX-A-10), once each; no mascot line for a broken streak
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم نضيف! عاش يا كبير 👏} =2{يومين نضاف ورا بعض! عاش يا كبير 👏} few{{n} أيام نضاف ورا بعض! عاش يا كبير 👏} many{{n} يوم نضاف ورا بعض! عاش يا كبير 👏} other{{n} يوم نضاف ورا بعض! عاش يا كبير 👏}}'**
  String homeMascotProudStreak(int count, String n);

  /// T · also the block title on S-40
  ///
  /// In ar, this message translates to:
  /// **'الحصّالة'**
  String get moneyGoalsTitle;

  /// L · one figure per currency or unit, never summed (FR-GOAL-06)
  ///
  /// In ar, this message translates to:
  /// **'محوّش لحد دلوقتي'**
  String get moneyGoalsTotal;

  /// L · planned set-aside per payday
  ///
  /// In ar, this message translates to:
  /// **'{amount} كل قبض'**
  String moneyGoalsPerPayday(String amount);

  /// L · C-37
  ///
  /// In ar, this message translates to:
  /// **'{saved} من {target}'**
  String moneyGoalsItemOf(String saved, String target);

  /// L · count:int, n, monthly · BR-GOAL-02, needed per month
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فاضل شهر · {monthly} في الشهر} =2{فاضل شهرين · {monthly} في الشهر} few{فاضل {n} شهور · {monthly} في الشهر} many{فاضل {n} شهر · {monthly} في الشهر} other{فاضل {n} شهر · {monthly} في الشهر}}'**
  String moneyGoalsItemLeft(int count, String monthly, String n);

  /// S · the one catch-up suggestion (FR-GOAL-04)
  ///
  /// In ar, this message translates to:
  /// **'زوّد {monthly} في الشهر وتلحق ميعادك'**
  String moneyGoalsItemCatchUp(String monthly);

  /// C · mint chip
  ///
  /// In ar, this message translates to:
  /// **'ماشي تمام'**
  String get moneyGoalsStatusOnTrack;

  /// C · warning chip, never red
  ///
  /// In ar, this message translates to:
  /// **'متأخر شوية'**
  String get moneyGoalsStatusBehind;

  /// C
  ///
  /// In ar, this message translates to:
  /// **'اتقفل'**
  String get moneyGoalsStatusReached;

  /// C · neutral chip (EC-76)
  ///
  /// In ar, this message translates to:
  /// **'الميعاد عدّى'**
  String get moneyGoalsStatusDatePassed;

  /// S · gold-gram goals
  ///
  /// In ar, this message translates to:
  /// **'الهدف بالجرام، مش بالجنيه'**
  String get moneyGoalsGoldNote;

  /// S · a goal linked to a hidden account (D-101)
  ///
  /// In ar, this message translates to:
  /// **'مش محسوب: الحساب المربوط مخفي'**
  String get moneyGoalNotCounted;

  /// S · shown while any goal sets money aside (FR-GOAL-05)
  ///
  /// In ar, this message translates to:
  /// **'اللي بتحوّشه بيتخصم من «مسموحلك تصرف النهارده» قبل ما تشوفه.'**
  String get moneyGoalsFooter;

  /// T · C-28 empty state
  ///
  /// In ar, this message translates to:
  /// **'بتحوّش لإيه؟'**
  String get moneyGoalsEmptyTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'اعمل هدف وزغلول يحسبلك تحط كام كل قبض.'**
  String get moneyGoalsEmptyBody;

  /// B · also the S-49 sheet title in add mode
  ///
  /// In ar, this message translates to:
  /// **'هدف جديد'**
  String get moneyGoalsNew;

  /// L · BR-GOAL-02
  ///
  /// In ar, this message translates to:
  /// **'محتاج كل قبض'**
  String get moneyGoalDetailNeeded;

  /// L · the planned contribution
  ///
  /// In ar, this message translates to:
  /// **'إنت مخطط'**
  String get moneyGoalDetailPlanned;

  /// L · switch (FR-GOAL-05); same label on S-49
  ///
  /// In ar, this message translates to:
  /// **'اخصمه من المسموح اليومي'**
  String get moneyGoalDetailReserve;

  /// B · opens the put-aside sheet (C-17)
  ///
  /// In ar, this message translates to:
  /// **'حط في الحصّالة'**
  String get moneyGoalDetailAdd;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اسحب'**
  String get moneyGoalDetailTakeOut;

  /// B · inside the put-aside sheet (FR-GOAL-02b)
  ///
  /// In ar, this message translates to:
  /// **'اختار حركة'**
  String get moneyGoalDetailPickTxn;

  /// N · goal · snackbar plus common_action_undo
  ///
  /// In ar, this message translates to:
  /// **'اتضاف على {goal}'**
  String moneyGoalDetailAdded(String goal);

  /// S · take-out validation (BR-GOAL-04)
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكبر من اللي في الهدف.'**
  String get moneyGoalDetailTooMuch;

  /// S · empty history
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حاجة. حط أول مبلغ.'**
  String get moneyGoalDetailHistoryEmpty;

  /// L · account · goal linked to an account (FR-GOAL-03); manual add and take-out are hidden
  ///
  /// In ar, this message translates to:
  /// **'ماشي مع رصيد {account}'**
  String moneyGoalDetailLinked(String account);

  /// B · when the date has passed (EC-76); no alarm
  ///
  /// In ar, this message translates to:
  /// **'غيّر الميعاد'**
  String get moneyGoalDetailMoveDate;

  /// L · 1–30 characters
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get moneyGoalFormName;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get moneyGoalFormTarget;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'لحد إمتى؟ (اختياري)'**
  String get moneyGoalFormBy;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'كل قبض (اختياري)'**
  String get moneyGoalFormPerPayday;

  /// C · segment (C-35)
  ///
  /// In ar, this message translates to:
  /// **'مبلغ'**
  String get moneyGoalFormTypeAmount;

  /// C · segment plus common_gold_badge
  ///
  /// In ar, this message translates to:
  /// **'جرامات دهب'**
  String get moneyGoalFormTypeGold;

  /// L · suggestion chip, fills the planned amount
  ///
  /// In ar, this message translates to:
  /// **'{amount} توصّلك في ميعادك'**
  String moneyGoalFormSuggest(String amount);

  /// S · currency · blocks a currency change once entries exist
  ///
  /// In ar, this message translates to:
  /// **'الهدف ده فيه فلوس بـ {currency} بالفعل.'**
  String moneyGoalFormCurrencyLocked(String currency);

  /// T · C-18
  ///
  /// In ar, this message translates to:
  /// **'تمسح الهدف؟'**
  String get moneyGoalFormDeleteTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'هتتمسح الإضافات اللي سجلتها. الحركات نفسها هتفضل.'**
  String get moneyGoalFormDeleteBody;

  /// M · count:int, n, goal · Rive proud
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ماشي بالمسطرة! {goal} فاضلها قبض واحد بس وتتقفل.} =2{ماشي بالمسطرة! {goal} فاضلها قبضين بس وتتقفل.} few{ماشي بالمسطرة! {goal} فاضلها {n} قبضات بس وتتقفل.} many{ماشي بالمسطرة! {goal} فاضلها {n} قبض بس وتتقفل.} other{ماشي بالمسطرة! {goal} فاضلها {n} قبض بس وتتقفل.}}'**
  String mascotGoalOnTrack(int count, String goal, String n);

  /// M · Rive proud · 25, 50 and 75 %, once per milestone
  ///
  /// In ar, this message translates to:
  /// **'وصلت {percent} من {goal}! كمّل يا بطل 👏'**
  String mascotGoalMilestone(String percent, String goal);

  /// M · Rive saved · 100 %, once per goal
  ///
  /// In ar, this message translates to:
  /// **'{goal} اتقفل! مبروك يا كبير 🎉'**
  String mascotGoalReached(String goal);

  /// M · Rive tourGuide · BR-GOAL-02 turns "behind", at most once per month per goal; calm, no emoji
  ///
  /// In ar, this message translates to:
  /// **'{goal} محتاج زقة صغيرة: {amount} زيادة كل قبض.'**
  String mascotGoalBehind(String goal, String amount);

  /// T · also the title of the "tight day" notification
  ///
  /// In ar, this message translates to:
  /// **'الأيام الجاية'**
  String get insightsForecastTitle;

  /// L · C-38
  ///
  /// In ar, this message translates to:
  /// **'فلوسك المتوقعة كل يوم'**
  String get insightsForecastChartTitle;

  /// C · badge on the chart and every figure
  ///
  /// In ar, this message translates to:
  /// **'≈ تقدير'**
  String get insightsForecastEstimate;

  /// S · date, amount · FR-FCST-03; also bold on the bar, not colour alone
  ///
  /// In ar, this message translates to:
  /// **'أقل يوم: {date} · هيفضل معاك ≈ {amount}'**
  String insightsForecastLow(String date, String amount);

  /// L · list of dues (FR-FCST-04)
  ///
  /// In ar, this message translates to:
  /// **'اللي جاي'**
  String get insightsForecastUpcoming;

  /// L · months = chat_unit_months · the everyday-spending row (BR-FCST-02)
  ///
  /// In ar, this message translates to:
  /// **'متوسط آخر {months}'**
  String insightsForecastItemAverage(String months);

  /// S · when · FR-FCST-05
  ///
  /// In ar, this message translates to:
  /// **'الحسبة بادئة من رصيدك المعروف ({when}).'**
  String insightsForecastStartBalance(String when);

  /// S · FR-FCST-05 fallback
  ///
  /// In ar, this message translates to:
  /// **'الحسبة بادئة من اللي فاضل في ميزانيتك.'**
  String get insightsForecastStartBudget;

  /// S · **simple standard Arabic** · FR-FCST-06
  ///
  /// In ar, this message translates to:
  /// **'هذه أرقام تقديرية وليست رصيدًا فعليًا.'**
  String get insightsForecastDisclaimer;

  /// S · C-28 empty state, button common_action_continue
  ///
  /// In ar, this message translates to:
  /// **'قولي ميعاد القبض وأوريك الأيام الجاية.'**
  String get insightsForecastEmpty;

  /// S · EC-77/A-75
  ///
  /// In ar, this message translates to:
  /// **'الحسبة هتبقى أدق بعد أسبوعين.'**
  String get insightsForecastEarly;

  /// A · one per bar; hidden amounts read common_* hidden text
  ///
  /// In ar, this message translates to:
  /// **'{date}: ≈ {amount}'**
  String insightsForecastBarA11y(String date, String amount);

  /// A · the low bar
  ///
  /// In ar, this message translates to:
  /// **'{date}: ≈ {amount}، أضيق يوم'**
  String insightsForecastBarLowA11y(String date, String amount);

  /// M · Rive shocked with calm copy · FR-FCST-03; one warning per month per low day; no emoji
  ///
  /// In ar, this message translates to:
  /// **'يوم {date} عليه {item} و{item2} مع بعض. خليك خفيف يومين قبلها.'**
  String mascotForecastLow(String date, String item, String item2);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'رادار الرسوم'**
  String get insightsFeesTitle;

  /// L · per currency (BR-FEE-03)
  ///
  /// In ar, this message translates to:
  /// **'رسوم دفعتها الشهر ده'**
  String get insightsFeesTotal;

  /// L · amount, month · against the previous month, named per D-82
  ///
  /// In ar, this message translates to:
  /// **'{amount} أكتر من {month}'**
  String insightsFeesDeltaMore(String amount, String month);

  /// L · amount, month
  ///
  /// In ar, this message translates to:
  /// **'{amount} أقل من {month}'**
  String insightsFeesDeltaLess(String amount, String month);

  /// C · count:int, n · per fee type
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حركة واحدة} =2{حركتين} few{{n} حركات} many{{n} حركة} other{{n} حركة}}'**
  String insightsFeesCount(int count, String n);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'راحوا فين؟'**
  String get insightsFeesSection;

  /// L · FR-FEE-01
  ///
  /// In ar, this message translates to:
  /// **'فرق عملة على مشتريات بره'**
  String get insightsFeesTypeFx;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'سحب من ATM بنك تاني'**
  String get insightsFeesTypeAtm;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'رسوم تحويل'**
  String get insightsFeesTypeTransfer;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'سحب كاش من المحفظة'**
  String get insightsFeesTypeWallet;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'مصاريف كارت أو حساب'**
  String get insightsFeesTypeCard;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'غرامة تأخير'**
  String get insightsFeesTypeLate;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'رسوم تانية'**
  String get insightsFeesTypeOther;

  /// S · limited to financial data (tone gate 4)
  ///
  /// In ar, this message translates to:
  /// **'زغلول بيلقط الرسوم من نفس رسايل البنك اللي بيقراها. بيانات الرسوم بتفضل على موبايلك.'**
  String get insightsFeesFooter;

  /// S · FR-FEE-05
  ///
  /// In ar, this message translates to:
  /// **'بنحسب بس الرسوم المكتوبة في الرسالة أو اللي إنت علّمتها.'**
  String get insightsFeesCounted;

  /// S · C-28 empty state
  ///
  /// In ar, this message translates to:
  /// **'مفيش رسوم الشهر ده. عاش!'**
  String get insightsFeesEmpty;

  /// L · amount, feeType · S-12
  ///
  /// In ar, this message translates to:
  /// **'رسوم: {amount} · {feeType}'**
  String transactionsDetailFeeLine(String amount, String feeType);

  /// L · BR-FEE-02
  ///
  /// In ar, this message translates to:
  /// **'محسوبة جوه المبلغ'**
  String get transactionsDetailFeeIncluded;

  /// L · BR-FEE-02
  ///
  /// In ar, this message translates to:
  /// **'اتخصمت لوحدها'**
  String get transactionsDetailFeeSeparate;

  /// L · text button (FR-FEE-04)
  ///
  /// In ar, this message translates to:
  /// **'دي رسوم'**
  String get transactionsDetailFeeMark;

  /// L · text button
  ///
  /// In ar, this message translates to:
  /// **'مش رسوم'**
  String get transactionsDetailFeeUnmark;

  /// L · sheet title (FR-FEE-04)
  ///
  /// In ar, this message translates to:
  /// **'اختار نوع الرسوم'**
  String get transactionsDetailFeeTypePick;

  /// L · text button (FR-FEE-04)
  ///
  /// In ar, this message translates to:
  /// **'غيّر نوع الرسوم'**
  String get transactionsDetailFeeChangeType;

  /// S · snackbar after Mark as a fee
  ///
  /// In ar, this message translates to:
  /// **'علّمناها رسوم.'**
  String get transactionsDetailFeeMarked;

  /// S · snackbar after Not a fee
  ///
  /// In ar, this message translates to:
  /// **'مبقتش بتتحسب رسوم.'**
  String get transactionsDetailFeeUnmarked;

  /// A · screen reader, one fee type row
  ///
  /// In ar, this message translates to:
  /// **'{type}، {count}، {amount}'**
  String insightsFeesRowA11y(String type, String count, String amount);

  /// A · screen reader, the Overview card
  ///
  /// In ar, this message translates to:
  /// **'رادار الرسوم، {amount}'**
  String insightsFeesCardA11y(String amount);

  /// M · count:int, n, amount · Rive detective · FR-FEE-03; no emoji
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سحبة واحدة من ماكينة بنك تاني كلّفتك {amount}. اسحب من ماكينة بنكك وتوفّرها.} =2{سحبتين من ماكينة بنك تاني كلّفوك {amount}. اسحب من ماكينة بنكك وتوفّرهم.} few{{n} سحبات من ماكينة بنك تاني كلّفوك {amount}. اسحب من ماكينة بنكك وتوفّرهم.} many{{n} سحبة من ماكينة بنك تاني كلّفوك {amount}. اسحب من ماكينة بنكك وتوفّرهم.} other{{n} سحبة من ماكينة بنك تاني كلّفوك {amount}. اسحب من ماكينة بنكك وتوفّرهم.}}'**
  String mascotFeesAtm(int count, String amount, String n);

  /// M · amount · Rive detective · FR-FEE-03
  ///
  /// In ar, this message translates to:
  /// **'مشترياتك بره كلّفتك {amount} فرق عملة الشهر ده.'**
  String mascotFeesFx(String amount);

  /// T · month
  ///
  /// In ar, this message translates to:
  /// **'حصاد {month}'**
  String insightsRecapTitle(String month);

  /// C · n, total · story progress
  ///
  /// In ar, this message translates to:
  /// **'{n} من {total}'**
  String insightsRecapProgress(String n, String total);

  /// L · under the big percent
  ///
  /// In ar, this message translates to:
  /// **'وفّرت من دخلك'**
  String get insightsRecapSavedLabel;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'أحسن شهر ليك من ساعة ما بدأنا.'**
  String get insightsRecapSavedBest;

  /// L · visits = common_unit_visits
  ///
  /// In ar, this message translates to:
  /// **'أكتر مكان روحته · {visits}'**
  String insightsRecapMerchant(String visits);

  /// S
  ///
  /// In ar, this message translates to:
  /// **'أهدى يوم في الأسبوع · ولا جنيه'**
  String get insightsRecapQuietDay;

  /// L · category, percent, month
  ///
  /// In ar, this message translates to:
  /// **'{category} نزل {percent} عن {month}'**
  String insightsRecapCategoryDown(
    String category,
    String percent,
    String month,
  );

  /// L · neutral tone, no warning
  ///
  /// In ar, this message translates to:
  /// **'{category} زاد {percent} عن {month}'**
  String insightsRecapCategoryUp(String category, String percent, String month);

  /// L · amount
  ///
  /// In ar, this message translates to:
  /// **'حطيت {amount} في الحصّالة'**
  String insightsRecapGoals(String amount);

  /// B · opens S-73
  ///
  /// In ar, this message translates to:
  /// **'شارك الحصاد'**
  String get insightsRecapShare;

  /// S · FR-RCP-03
  ///
  /// In ar, this message translates to:
  /// **'المبالغ مستخبية في الصورة. النِسب بس اللي بتظهر.'**
  String get insightsRecapShareNote;

  /// A · 48 dp
  ///
  /// In ar, this message translates to:
  /// **'اقفل الحصاد'**
  String get insightsRecapCloseA11y;

  /// A · right tap zone in LTR, left in RTL (follows the reading direction)
  ///
  /// In ar, this message translates to:
  /// **'الكارت اللي بعده'**
  String get insightsRecapNextA11y;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'الكارت اللي قبله'**
  String get insightsRecapPrevA11y;

  /// L · Overview row and screen title
  ///
  /// In ar, this message translates to:
  /// **'ملخص الأسبوع'**
  String get insightsWeekTitle;

  /// L · total card title
  ///
  /// In ar, this message translates to:
  /// **'صرفت في الأسبوع'**
  String get insightsWeekSpent;

  /// L · amount · beside the change chip
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع اللي قبله: {amount}'**
  String insightsWeekVs(String amount);

  /// A · day = weekday name, amount · one bar
  ///
  /// In ar, this message translates to:
  /// **'{day}: {amount}'**
  String insightsWeekDayA11y(String day, String amount);

  /// S · empty week
  ///
  /// In ar, this message translates to:
  /// **'مفيش مصاريف في الأسبوع ده.'**
  String get insightsWeekEmpty;

  /// A · 48 dp
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع اللي قبله'**
  String get insightsWeekPrevA11y;

  /// A · 48 dp
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع اللي بعده'**
  String get insightsWeekNextA11y;

  /// L · Trends row and list title, S-20 / S-28 list
  ///
  /// In ar, this message translates to:
  /// **'حصاد الشهور'**
  String get insightsRecapsRow;

  /// S · empty list
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حصاد. أول واحد هيظهر بعد ما تسجّل شهر.'**
  String get insightsRecapsEmpty;

  /// C · chip on a recap not opened yet
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get insightsRecapsNew;

  /// L · count:int, n · card 1
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم واحد متسجّل} =2{يومين متسجّلين} few{{n} أيام متسجّلين} many{{n} يوم متسجّلين} other{{n} يوم متسجّلين}}'**
  String insightsRecapOpening(int count, String n);

  /// L · under the big percent in a hard month (neutral)
  ///
  /// In ar, this message translates to:
  /// **'اتصرف من دخلك'**
  String get insightsRecapSpentLabel;

  /// L · weekday name
  ///
  /// In ar, this message translates to:
  /// **'أهدى يوم: {weekday}'**
  String insightsRecapQuietWeekday(String weekday);

  /// S · last card
  ///
  /// In ar, this message translates to:
  /// **'أشوفك الشهر الجاي.'**
  String get insightsRecapSeeYou;

  /// B · Home banner
  ///
  /// In ar, this message translates to:
  /// **'شوفه'**
  String get insightsRecapBannerAction;

  /// A · 48 dp
  ///
  /// In ar, this message translates to:
  /// **'اقفل تنبيه الحصاد'**
  String get insightsRecapBannerDismissA11y;

  /// S · line under the share preview
  ///
  /// In ar, this message translates to:
  /// **'نِسب بس من غير مبالغ.'**
  String get insightsRecapShareNoAmount;

  /// M · Rive proud · FR-RCP-05, good month; no emoji
  ///
  /// In ar, this message translates to:
  /// **'شهر نضيف يا كبير. الشهر الجاي نكسر رقم التوفير؟'**
  String get mascotRecapGood;

  /// M · Rive tourGuide · FR-RCP-05, hard month; encouraging, never shaming
  ///
  /// In ar, this message translates to:
  /// **'شهر تقيل وعدّى. نبدأ الجديد على نضافة؟'**
  String get mascotRecapHard;

  /// L · switch, S-70 · milestone and falling behind
  ///
  /// In ar, this message translates to:
  /// **'الحصّالة'**
  String get notificationsSettingsGoals;

  /// L · switch
  ///
  /// In ar, this message translates to:
  /// **'الأيام الضيقة'**
  String get notificationsSettingsTightDays;

  /// L · amount field beside the switch, default 0 (FR-FCST-03)
  ///
  /// In ar, this message translates to:
  /// **'نبّهني لو نزلت عن'**
  String get notificationsSettingsTightBelow;

  /// L · switch
  ///
  /// In ar, this message translates to:
  /// **'حصاد الشهر'**
  String get notificationsSettingsRecap;

  /// N · percent, goal
  ///
  /// In ar, this message translates to:
  /// **'وصلت {percent} من {goal}'**
  String notificationsAlertGoalMilestone(String percent, String goal);

  /// N · hidden variant, no goal name
  ///
  /// In ar, this message translates to:
  /// **'وصلت لنسبة جديدة في هدف من الحصّالة.'**
  String get notificationsAlertGoalMilestoneHidden;

  /// N · goal · FR-NTF-04 "falling behind"; new line, not in the draft
  ///
  /// In ar, this message translates to:
  /// **'{goal} محتاج زقة صغيرة. افتح الحصّالة.'**
  String notificationsAlertGoalBehind(String goal);

  /// N · hidden variant
  ///
  /// In ar, this message translates to:
  /// **'في هدف محتاج زقة صغيرة. افتح الحصّالة.'**
  String get notificationsAlertGoalBehindHidden;

  /// N · evening before, outside quiet hours (UX-A-11); no amount, so no hidden variant
  ///
  /// In ar, this message translates to:
  /// **'بكرة يوم ضيق شوية. افتح «الأيام الجاية».'**
  String get notificationsAlertTightDay;

  /// N · month · first morning of the new month
  ///
  /// In ar, this message translates to:
  /// **'حصاد {month} جاهز'**
  String notificationsAlertRecapReady(String month);

  /// L · switch, S-72 (FR-HOME-07)
  ///
  /// In ar, this message translates to:
  /// **'ورّيني السلسلة في الرئيسية'**
  String get settingsPrefsShowStreak;

  /// L · goal · S-50 suggestion chip (FR-CHAT-06); shown only when a goal exists
  ///
  /// In ar, this message translates to:
  /// **'فاضلي كام على {goal}؟'**
  String chatChipsGoal(String goal);

  /// S · chip
  ///
  /// In ar, this message translates to:
  /// **'دفعت رسوم كام الشهر ده؟'**
  String get chatChipsFees;

  /// S · chip; the answer is marked "≈"
  ///
  /// In ar, this message translates to:
  /// **'أنهي يوم أضيق قبل القبض؟'**
  String get chatChipsTight;

  /// S · S-40 block when there are no goals
  ///
  /// In ar, this message translates to:
  /// **'بتحوّش لحاجة؟ ابدأ هدف'**
  String get moneyGoalsBlockStart;

  /// B · S-40 block
  ///
  /// In ar, this message translates to:
  /// **'شوف الكل'**
  String get moneyGoalsSeeAll;

  /// L · S-47 overflow
  ///
  /// In ar, this message translates to:
  /// **'الأهداف اللي اتأرشفت'**
  String get moneyGoalsArchived;

  /// A · goal,saved,target,percent
  ///
  /// In ar, this message translates to:
  /// **'{goal}: {saved} من {target}، {percent}'**
  String moneyGoalsItemA11y(
    String goal,
    String saved,
    String target,
    String percent,
  );

  /// B · reached goal action
  ///
  /// In ar, this message translates to:
  /// **'كمّل حوّش'**
  String get moneyGoalsKeepSaving;

  /// L · amount
  ///
  /// In ar, this message translates to:
  /// **'فاضل {amount}'**
  String moneyGoalDetailToGo(String amount);

  /// L · date
  ///
  /// In ar, this message translates to:
  /// **'الميعاد {date}'**
  String moneyGoalDetailTargetDate(String date);

  /// T
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get moneyGoalDetailHistoryTitle;

  /// L · history row
  ///
  /// In ar, this message translates to:
  /// **'حطّيت'**
  String get moneyGoalDetailEntryManual;

  /// L · history row
  ///
  /// In ar, this message translates to:
  /// **'سحبت'**
  String get moneyGoalDetailEntryWithdraw;

  /// L · history row
  ///
  /// In ar, this message translates to:
  /// **'من حركة'**
  String get moneyGoalDetailEntryTxn;

  /// L · put-aside and take-out sheet
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get moneyGoalDetailAmount;

  /// L · gold goal sheet
  ///
  /// In ar, this message translates to:
  /// **'الجرامات'**
  String get moneyGoalDetailGrams;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get moneyGoalDetailDate;

  /// L
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get moneyGoalDetailNote;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'التاريخ مينفعش يبقى في المستقبل.'**
  String get moneyGoalDetailDateFuture;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ أكبر من صفر.'**
  String get moneyGoalDetailAmountInvalid;

  /// S · typed repository error, calm
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة ومفيش حاجة اتغيرت. جرّب تاني.'**
  String get moneyGoalDetailFailed;

  /// N · snackbar plus undo
  ///
  /// In ar, this message translates to:
  /// **'الإضافة اتمسحت'**
  String get moneyGoalDetailEntryRemoved;

  /// B · archived goal
  ///
  /// In ar, this message translates to:
  /// **'رجّع الهدف'**
  String get moneyGoalDetailRestore;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'الهدف ده في الأرشيف.'**
  String get moneyGoalDetailArchivedNote;

  /// S · pick a transaction
  ///
  /// In ar, this message translates to:
  /// **'مفيش حركات بنفس العملة تنفع.'**
  String get moneyGoalDetailNoTxns;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'تعديل الهدف'**
  String get moneyGoalFormEditTitle;

  /// A
  ///
  /// In ar, this message translates to:
  /// **'اختار أيقونة'**
  String get moneyGoalFormIconA11y;

  /// C · karat
  ///
  /// In ar, this message translates to:
  /// **'عيار {karat}'**
  String moneyGoalFormKarat(String karat);

  /// T-428 · gold goal line: karat and grams, one sentence (the metal, not the Gold tier)
  ///
  /// In ar, this message translates to:
  /// **'دهب عيار {karat}، {grams}'**
  String moneyGoalGoldLine(String karat, String grams);

  /// L
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get moneyGoalFormCurrency;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'الاسم لازم يكون من حرف واحد لحد تلاتين حرف.'**
  String get moneyGoalFormNameInvalid;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'عندك هدف بنفس الاسم.'**
  String get moneyGoalFormNameTaken;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'اكتب هدف أكبر من صفر.'**
  String get moneyGoalFormTargetInvalid;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'اختار شهر جاي.'**
  String get moneyGoalFormDateInvalid;

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'المبلغ مينفعش يبقى بالسالب.'**
  String get moneyGoalFormAmountInvalid;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'اختار الشهر'**
  String get moneyGoalFormDatePick;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'من غير ميعاد'**
  String get moneyGoalFormDateClear;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'أرشف الهدف'**
  String get moneyGoalFormArchive;

  /// B · destructive
  ///
  /// In ar, this message translates to:
  /// **'امسح الهدف'**
  String get moneyGoalFormDelete;

  /// T · N-03
  ///
  /// In ar, this message translates to:
  /// **'تسيب التعديلات؟'**
  String get moneyGoalFormDiscardTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'التعديلات اللي عملتها مش هتتحفظ.'**
  String get moneyGoalFormDiscardBody;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'كمّل تعديل'**
  String get moneyGoalFormDiscardKeep;

  /// B
  ///
  /// In ar, this message translates to:
  /// **'سيبها'**
  String get moneyGoalFormDiscardLeave;

  /// B · S-12 action (FR-GOAL-02b)
  ///
  /// In ar, this message translates to:
  /// **'حطها في هدف'**
  String get transactionsDetailGoalPut;

  /// T
  ///
  /// In ar, this message translates to:
  /// **'اختار الهدف'**
  String get transactionsDetailGoalSheetTitle;

  /// S
  ///
  /// In ar, this message translates to:
  /// **'مفيش هدف بنفس العملة. اعمل هدف الأول.'**
  String get transactionsDetailGoalNone;

  /// A · goal
  ///
  /// In ar, this message translates to:
  /// **'اتحطت في {goal}. افتح الهدف'**
  String transactionsDetailGoalChipA11y(String goal);

  /// B
  ///
  /// In ar, this message translates to:
  /// **'شيلها من الهدف'**
  String get transactionsDetailGoalRemove;

  /// S · calm
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحطها في الهدف ومفيش حاجة اتغيرت.'**
  String get transactionsDetailGoalFailed;

  /// B · opens the sheet
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي بيتحسب؟'**
  String get insightsForecastWhatCounted;

  /// S · sheet line
  ///
  /// In ar, this message translates to:
  /// **'نقطة البداية: رصيدك المعروف، أو اللي فاضل في ميزانية الشهر.'**
  String get insightsForecastCountedStart;

  /// S · sheet line
  ///
  /// In ar, this message translates to:
  /// **'الفواتير والاشتراكات والأقساط اللي معاد دفعها قبل آخر الشهر، وأقساط الكروت.'**
  String get insightsForecastCountedDues;

  /// S · sheet line
  ///
  /// In ar, this message translates to:
  /// **'مرتبك المتوقع وعوائد الشهادات.'**
  String get insightsForecastCountedIncome;

  /// S · sheet line
  ///
  /// In ar, this message translates to:
  /// **'مصروفك اليومي: متوسط آخر ٣ شهور، أو سرعة الشهر ده لحد ما الحسبة تتجمع.'**
  String get insightsForecastCountedEveryday;

  /// S · sheet line
  ///
  /// In ar, this message translates to:
  /// **'اللي بتحطه على جنب للأهداف بيتخصم من أول يوم.'**
  String get insightsForecastCountedSetAside;

  /// S · sheet line
  ///
  /// In ar, this message translates to:
  /// **'توقع الصرف في نظرة عامة هو إجمالي الصرف. هنا فلوسك اللي فاضلة كل يوم، فالرقمين ممكن يختلفوا شوية.'**
  String get insightsForecastCountedHero;

  /// B · overflow action
  ///
  /// In ar, this message translates to:
  /// **'نبهني لو نزلت عن'**
  String get insightsForecastWarnBelow;

  /// L · dialog field
  ///
  /// In ar, this message translates to:
  /// **'المبلغ ({currency})'**
  String insightsForecastWarnBelowField(String currency);

  /// S · validation
  ///
  /// In ar, this message translates to:
  /// **'اكتب صفر أو رقم أكبر.'**
  String get insightsForecastWarnBelowInvalid;

  /// S · date
  ///
  /// In ar, this message translates to:
  /// **'متأخر من {date}'**
  String insightsForecastOverdue(String date);

  /// S · calm, not red
  ///
  /// In ar, this message translates to:
  /// **'لسه عليك؟ افتحه وعلّمه مدفوع أو وقّفه.'**
  String get insightsForecastOverdueHint;

  /// L · income row
  ///
  /// In ar, this message translates to:
  /// **'المرتب'**
  String get insightsForecastSalary;

  /// L · income row
  ///
  /// In ar, this message translates to:
  /// **'عائد شهادة'**
  String get insightsForecastPayout;

  /// L · row
  ///
  /// In ar, this message translates to:
  /// **'المصروف اليومي'**
  String get insightsForecastEveryday;

  /// L · row detail
  ///
  /// In ar, this message translates to:
  /// **'سرعة الشهر ده'**
  String get insightsForecastEverydayPace;

  /// S · empty
  ///
  /// In ar, this message translates to:
  /// **'محتاج رصيد كارت أو ميزانية الأول عشان أحسب الأيام الجاية.'**
  String get insightsForecastEmptyNoStart;

  /// S · empty
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة جاية لآخر الشهر.'**
  String get insightsForecastEmptyNothing;

  /// L · link row, Coming up card
  ///
  /// In ar, this message translates to:
  /// **'شوف فلوسك يوم بيوم'**
  String get insightsForecastLinkRow;

  /// CHARTS-PLUS UX §7 #1
  ///
  /// In ar, this message translates to:
  /// **'قارن بـ'**
  String get insightsCompareWith;

  /// CHARTS-PLUS UX §7 #2
  ///
  /// In ar, this message translates to:
  /// **'متوسط {months}'**
  String insightsCompareAverage(String months);

  /// CHARTS-PLUS UX §7 #3
  ///
  /// In ar, this message translates to:
  /// **'{kind, select, month{نفس الشهر من سنة} other{نفس الفترة من سنة}}'**
  String insightsCompareSameLastYear(String kind);

  /// CHARTS-PLUS UX §7 #4
  ///
  /// In ar, this message translates to:
  /// **'{now} لسه ماخلصش، فبقارن بنفس عدد الأيام.'**
  String insightsCompareOpenNote(String now);

  /// CHARTS-PLUS UX §7 #5
  ///
  /// In ar, this message translates to:
  /// **'{item} · {amount}'**
  String insightsCompareTipNow(String item, String amount);

  /// CHARTS-PLUS UX §7 #7. trend: up | down | newItem | gone | other (= no change). 'new' is a Dart keyword, so the case is newItem.
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{زادت {pct}} down{قلّت {pct}} newItem{جديدة} gone{قلّت {pct}، مفيش في {now}} other{زي ما هي}}'**
  String insightsCompareChange(String trend, String pct, String now);

  /// CHARTS-PLUS UX §7 #10. trend: up | other (= down).
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{أكبر فرق كان في {item}: زاد {delta} عن {compared}.} other{أكبر فرق كان في {item}: قلّ {delta} عن {compared}.}}'**
  String insightsCompareLineMain(
    String trend,
    String item,
    String delta,
    String compared,
  );

  /// CHARTS-PLUS UX §7 #6
  ///
  /// In ar, this message translates to:
  /// **'{name} {amount} · {change}'**
  String insightsCompareTipThen(String name, String amount, String change);

  /// CHARTS-PLUS UX §7 #8
  ///
  /// In ar, this message translates to:
  /// **'رسم بيقارن {now} بـ{compared}. دوس على أي عمود تسمع الفرق.'**
  String insightsCompareChartA11y(String now, String compared);

  /// CHARTS-PLUS UX §7 #9
  ///
  /// In ar, this message translates to:
  /// **'{item}: {now} {amount}، {compared} {amount2}، {change}'**
  String insightsCompareGroupA11y(
    String item,
    String now,
    String amount,
    String compared,
    String amount2,
    String change,
  );

  /// CHARTS-PLUS UX §7 #11
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{والباقي زاد شوية كمان.} down{والباقي قلّ عن {compared}.} other{الباقي قريب من {compared}.}}'**
  String insightsCompareLineRest(String trend, String compared);

  /// CHARTS-PLUS UX §7 #12
  ///
  /// In ar, this message translates to:
  /// **'صرفك في {now} قريب من {compared}، مفيش حاجة اتغيرت أوي.'**
  String insightsCompareLineFlat(String now, String compared);

  /// T-425: this period has spend, the compared one has none. Calm, no verdict.
  ///
  /// In ar, this message translates to:
  /// **'مفيش صرف في {compared}، فمفيش حاجة أقارن بيها لسه.'**
  String insightsCompareLineNothingThen(String compared);

  /// T-425: the shown period has no spend yet, the compared one has.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حاجة في {now}. أول ما تصرف هقارنها بـ{compared}.'**
  String insightsCompareLineNothingNow(String now, String compared);

  /// CHARTS-PLUS UX §7 #13
  ///
  /// In ar, this message translates to:
  /// **'شوف {item} في {period}'**
  String insightsCompareOpenCategory(String item, String period);

  /// CHARTS-PLUS UX §7 #14
  ///
  /// In ar, this message translates to:
  /// **'شوف حركات {place}'**
  String insightsCompareOpenPlace(String place);

  /// CHARTS-PLUS UX §7 #15
  ///
  /// In ar, this message translates to:
  /// **'افتح {card}'**
  String insightsCompareOpenCard(String card);

  /// CHARTS-PLUS UX §7 #16
  ///
  /// In ar, this message translates to:
  /// **'{period} · {share} من صرفك'**
  String insightsCatPageSubtitle(String period, String share);

  /// CHARTS-PLUS UX §7 #17
  ///
  /// In ar, this message translates to:
  /// **'كمان {amount} في نفس التصنيف'**
  String insightsCatPageOtherCurrency(String amount);

  /// CHARTS-PLUS UX §7 #18
  ///
  /// In ar, this message translates to:
  /// **'متوسط الحركة'**
  String get insightsCatPageAvg;

  /// CHARTS-PLUS UX §7 #19
  ///
  /// In ar, this message translates to:
  /// **'عدد الحركات'**
  String get insightsCatPageCount;

  /// CHARTS-PLUS UX §7 #20
  ///
  /// In ar, this message translates to:
  /// **'عدّيت الميزانية بـ'**
  String get insightsCatPageOver;

  /// CHARTS-PLUS UX §7 #21
  ///
  /// In ar, this message translates to:
  /// **'الخط المتقطّع هو ميزانية {name} النهارده، مرسوم على كل الشهور.'**
  String insightsCatPageBudgetNote(String name);

  /// CHARTS-PLUS UX §7 #22
  ///
  /// In ar, this message translates to:
  /// **'الميزانية النهارده {amount}'**
  String insightsCatPageTrendBudgetA11y(String amount);

  /// CHARTS-PLUS UX §7 #23
  ///
  /// In ar, this message translates to:
  /// **'بتتصرف فين'**
  String get insightsCatPagePlacesTitle;

  /// CHARTS-PLUS UX §7 #24
  ///
  /// In ar, this message translates to:
  /// **'من غير اسم مكان'**
  String get insightsCatPageNoPlace;

  /// CHARTS-PLUS UX §7 #25
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{شوف حركة {category}} other{شوف كل حركات {category} ({n})}}'**
  String insightsCatPageAllTxns(String category, int count, String n);

  /// CHARTS-PLUS UX §7 #26
  ///
  /// In ar, this message translates to:
  /// **'{place} لوحده {amount}، يعني {share} من {category}.'**
  String insightsCatPageTipBigPlace(
    String place,
    String amount,
    String share,
    String category,
  );

  /// CHARTS-PLUS UX §7 #27
  ///
  /// In ar, this message translates to:
  /// **'دفعت لـ{place} {times} في {period}.'**
  String insightsCatPageTipPlaceCount(
    String place,
    String times,
    String period,
  );

  /// CHARTS-PLUS UX §7 #28
  ///
  /// In ar, this message translates to:
  /// **'لو قلّلت مرتين في الأسبوع، توفّر ≈ {saving} في الشهر.'**
  String insightsCatPageTipSaving(String saving);

  /// CHARTS-PLUS UX §7 #29
  ///
  /// In ar, this message translates to:
  /// **'الحركات دي من غير تصنيف. صنّفها وأنا أقدر أساعدك أكتر.'**
  String get insightsCatPageTipUncategorised;

  /// CHARTS-PLUS UX §7 #30
  ///
  /// In ar, this message translates to:
  /// **'مفيش صرف على {category} في {period}.'**
  String insightsCatPageEmpty(String category, String period);

  /// CHARTS-PLUS UX §7 #31
  ///
  /// In ar, this message translates to:
  /// **'بيفتح صفحة التصنيف'**
  String get insightsCatPageOpenHint;

  /// CHARTS-PLUS UX §7 #32
  ///
  /// In ar, this message translates to:
  /// **'{category}: {amount}، {percent}. اضغط تفتح صفحته'**
  String insightsChartDetailLegendRowPageA11y(
    String category,
    String amount,
    String percent,
  );

  /// CHARTS-PLUS UX §7 #33
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{محتاج أسعار من مكان كمان عشان الرسم ده يبان.} two{محتاج أسعار من مكانين كمان عشان الرسم ده يبان.} few{محتاج أسعار من {n} أماكن كمان عشان الرسم ده يبان.} other{محتاج أسعار من {n} مكان كمان عشان الرسم ده يبان.}}'**
  String insightsThinNeedPlaces(int count, String n);

  /// CHARTS-PLUS UX §7 #34
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, two{{have} من حركتين} few{{have} من {need} حركات} other{{have} من {need} حركة}}'**
  String insightsThinProgressTxns(int count, String have, String need);

  /// CHARTS-PLUS UX §7 #35
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, two{{have} من شهرين} few{{have} من {need} شهور} other{{have} من {need} شهر}}'**
  String insightsThinProgressMonths(int count, String have, String need);

  /// CHARTS-PLUS UX §7 #36
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, two{{have} من مكانين} few{{have} من {need} أماكن} other{{have} من {need} مكان}}'**
  String insightsThinProgressPlaces(int count, String have, String need);

  /// CHARTS-PLUS UX §7 #37
  ///
  /// In ar, this message translates to:
  /// **'فاضل {what}'**
  String insightsThinLeft(String what);

  /// CHARTS-PLUS UX §7 #38
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{حركة} two{حركتين} few{{n} حركات} other{{n} حركة}}'**
  String insightsChartsTxnsCount(int count, String n);

  /// CHARTS-PLUS UX §7 #39
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{مكان} two{مكانين} few{{n} أماكن} other{{n} مكان}}'**
  String insightsChartsPlacesCount(int count, String n);

  /// CHARTS-PLUS UX §7 #40
  ///
  /// In ar, this message translates to:
  /// **'{progress}، {left}'**
  String insightsThinProgressA11y(String progress, String left);

  /// E · goal,left,target,percent · FR-CHAT-06; amounts per the goal's own unit (money or grams)
  ///
  /// In ar, this message translates to:
  /// **'{goal}: فاضلك {left} عشان توصل لـ{target} (حوّشت {percent}).'**
  String chatAnswerGoalLeft(
    String goal,
    String left,
    String target,
    String percent,
  );

  /// E · goal,saved · reached goal
  ///
  /// In ar, this message translates to:
  /// **'{goal}: وصلت للهدف! معاك {saved}.'**
  String chatAnswerGoalReached(String goal, String saved);

  /// E · goal,saved · goal without a target
  ///
  /// In ar, this message translates to:
  /// **'{goal}: حوّشت {saved} لحد دلوقتي. لسه ملهوش مبلغ مطلوب.'**
  String chatAnswerGoalSaved(String goal, String saved);

  /// E · count:int,n,span,total · fees paid, one line per currency; fees stated inside a purchase count
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دفعت رسم واحد {span}، {total}.} =2{دفعت رسمين {span}، المجموع {total}.} few{دفعت {n} رسوم {span}، المجموع {total}.} many{دفعت {n} رسم {span}، المجموع {total}.} other{دفعت {n} رسم {span}، المجموع {total}.}}'**
  String chatAnswerFees(int count, String n, String span, String total);

  /// E · date,amount · forecast answer, always an estimate (≈)
  ///
  /// In ar, this message translates to:
  /// **'أضيق يوم متوقع {date}، فاضلك فيه ≈ {amount}.'**
  String chatAnswerTightest(String date, String amount);

  /// E · date,amount · tightest day below zero (≈)
  ///
  /// In ar, this message translates to:
  /// **'أضيق يوم متوقع {date}، ممكن يبقى ناقصك ≈ {amount}.'**
  String chatAnswerTightestShort(String date, String amount);

  /// E · no goals
  ///
  /// In ar, this message translates to:
  /// **'لسه معندكش هدف في الحصّالة. ابدأ واحد من «الحصّالة».'**
  String get chatAnswerNoGoals;

  /// E · no fees in the period
  ///
  /// In ar, this message translates to:
  /// **'ملقتش رسوم في الفترة دي.'**
  String get chatAnswerNoFees;

  /// E · the named goal does not exist
  ///
  /// In ar, this message translates to:
  /// **'مش لاقي هدف بالاسم ده.'**
  String get chatAnswerGoalNotFound;

  /// CHARTS-PLUS UX §7 #41
  ///
  /// In ar, this message translates to:
  /// **'اسأل زغلول عن الرسم ده'**
  String get chatChartChipsLabel;

  /// CHARTS-PLUS UX §7 #42
  ///
  /// In ar, this message translates to:
  /// **'ليه ماشي أسرع الشهر ده؟'**
  String get chatChartChipPaceFaster;

  /// CHARTS-PLUS UX §7 #43
  ///
  /// In ar, this message translates to:
  /// **'ماشي إزاي الشهر ده؟'**
  String get chatChartChipPaceHow;

  /// CHARTS-PLUS UX §7 #44
  ///
  /// In ar, this message translates to:
  /// **'هيفضل معايا كام آخر الشهر؟'**
  String get chatChartChipMonthEnd;

  /// CHARTS-PLUS UX §7 #45
  ///
  /// In ar, this message translates to:
  /// **'إيه أكتر يوم صرفت فيه؟'**
  String get chatChartChipTopDay;

  /// CHARTS-PLUS UX §7 #46
  ///
  /// In ar, this message translates to:
  /// **'قارن {period} باللي قبله'**
  String chatChartChipCompare(String period);

  /// CHARTS-PLUS UX §7 #47
  ///
  /// In ar, this message translates to:
  /// **'حوشت كام في {period}؟'**
  String chatChartChipSavings(String period);

  /// CHARTS-PLUS UX §7 #48
  ///
  /// In ar, this message translates to:
  /// **'بيفتح اسأل زغلول ويجاوب من على موبايلك'**
  String get chatChartChipHint;

  /// CHARTS-PLUS UX §7 #49
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{لحد يوم {day} صرفت {spent}، أسرع من الميزانية بحوالي {pct} (المفروض {ideal}).} down{لحد يوم {day} صرفت {spent}، أبطأ من الميزانية بحوالي {pct}. ماشي كويس.} other{لحد يوم {day} صرفت {spent}، ماشي على قد الميزانية تقريباً.}}'**
  String chatAnswerPace(
    String trend,
    String day,
    String spent,
    String pct,
    String ideal,
  );

  /// CHARTS-PLUS UX §7 #50
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, up{مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات ({range}): صرفت {spent}، أكتر بـ {delta}.} down{مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات ({range}): صرفت {spent}، أقل بـ {delta}.} other{مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات ({range}): صرفت {spent}، زيه تقريباً.}}'**
  String chatAnswerPaceNoBudget(
    String trend,
    String spent,
    String delta,
    String range,
  );

  /// CHARTS-PLUS UX §7 #51
  ///
  /// In ar, this message translates to:
  /// **'أكتر حاجات زادت عن نفس الأيام من الشهر اللي فات: {list}.'**
  String chatAnswerPaceDrivers(String list);

  /// CHARTS-PLUS UX §7 #52
  ///
  /// In ar, this message translates to:
  /// **'{category} (+{delta})'**
  String chatAnswerPaceDriverItem(String category, String delta);

  /// CHARTS-PLUS UX §7 #53
  ///
  /// In ar, this message translates to:
  /// **'مفيش تصنيف واحد زاد أوي، الزيادة متوزعة.'**
  String get chatAnswerPaceNoDrivers;

  /// CHARTS-PLUS UX §7 #54. trend: left | other (= short).
  ///
  /// In ar, this message translates to:
  /// **'{trend, select, left{آخر الشهر ({date}) هيفضل معاك ≈ {amount}.} other{آخر الشهر ({date}) ممكن تبقى ناقص ≈ {amount}.}}'**
  String chatAnswerMonthEnd(String trend, String date, String amount);

  /// CHARTS-PLUS UX §7 #55
  ///
  /// In ar, this message translates to:
  /// **'أكتر يوم صرفت فيه {span} كان {day}: {amount}، وأكبر جزء منه على {category}.'**
  String chatAnswerTopSpendDay(
    String span,
    String day,
    String amount,
    String category,
  );
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
