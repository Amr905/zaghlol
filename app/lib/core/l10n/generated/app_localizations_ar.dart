// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'زغلول';

  @override
  String get commonNavHome => 'الرئيسية';

  @override
  String get commonNavInsights => 'الحسبة';

  @override
  String get commonNavMoney => 'فلوسي';

  @override
  String get commonNavZaghlol => 'زغلول';

  @override
  String get commonNavAddA11y => 'سجّل بسرعة';

  @override
  String get commonNavAddLabel => 'سجّل';

  @override
  String commonNavBadgeCount(int count) {
    return '$count';
  }

  @override
  String get commonNavBadgeMax => '٩+';

  @override
  String get appLockTitle => 'زغلول مقفول';

  @override
  String get appLockUnlock => 'افتح';

  @override
  String get appLockReason => 'اتأكد إنك إنت عشان تفتح زغلول';

  @override
  String get appLockFailed => 'مظبطتش. جرّب تاني.';

  @override
  String get appLockUnavailable =>
      'فعّل قفل الشاشة (PIN أو نمط أو باسورد) في تليفونك وبعدين جرّب تاني.';

  @override
  String get appLockLockedOut => 'حاولت كتير. استنى شوية وجرّب تاني.';

  @override
  String get appLockRootedTitle => 'حماية تليفونك أضعف';

  @override
  String get appLockRootedBody =>
      'التليفون ده شكله معمول له روت أو جيلبريك، فحماية بياناتك عليه أضعف. التطبيق شغال عادي، بس خد بالك.';

  @override
  String get appLockRootedOk => 'تمام';

  @override
  String get homeQuickAddTitle => 'تحب تسجل إيه؟';

  @override
  String get homeQuickAddSay => 'قولها';

  @override
  String get homeQuickAddType => 'اكتبها';

  @override
  String get homeQuickAddScan => 'صوّرها';

  @override
  String get homeQuickAddAsset => 'أصل';

  @override
  String get homeQuickAddSayA11y => 'قول لزغلول';

  @override
  String get homeQuickAddTypeA11y => 'اكتب حركة';

  @override
  String get homeQuickAddScanA11y => 'اقرا سكرين شوت';

  @override
  String get homeQuickAddAssetA11y => 'ضيف أصل';

  @override
  String get homeQuickAddSayHint => 'بصوتك في ثانيتين';

  @override
  String get homeQuickAddTypeHint => 'مصروف أو دخل';

  @override
  String get homeQuickAddScanHint => 'سكرين شوت أو إيصال';

  @override
  String get homeQuickAddAssetHint => 'دهب، شهادة، عملة';

  @override
  String get ingestionReviewTitle => 'مستني رأيك 👀';

  @override
  String get notificationsChannelName => 'التنبيهات';

  @override
  String get commonActionSave => 'احفظ';

  @override
  String get commonActionCancel => 'إلغاء';

  @override
  String get commonActionDone => 'تمام';

  @override
  String get commonActionConfirm => 'تمام';

  @override
  String get commonActionDismiss => 'سيبها';

  @override
  String get commonActionUndo => 'تراجع';

  @override
  String get commonActionTryAgain => 'جرّب تاني';

  @override
  String get commonActionSkip => 'تخطي';

  @override
  String get commonActionContinue => 'كمّل';

  @override
  String get commonActionNotNow => 'مش دلوقتي';

  @override
  String get commonActionLater => 'بعدين';

  @override
  String get commonActionEdit => 'عدّل';

  @override
  String get commonActionDelete => 'امسح';

  @override
  String get commonActionClose => 'اقفل';

  @override
  String get commonActionBackA11y => 'رجوع';

  @override
  String get commonActionMoreA11y => 'اختيارات تانية';

  @override
  String get commonActionSeeAll => 'شوف الكل';

  @override
  String get commonActionClearFilter => 'شيل الفلتر';

  @override
  String get commonActionOpenSettings => 'افتح الإعدادات';

  @override
  String get commonActionFix => 'صلّحها';

  @override
  String get commonActionYes => 'أيوه';

  @override
  String get commonActionNo => 'لأ';

  @override
  String get commonActionSelect => 'اختار';

  @override
  String get commonActionSelectAll => 'اختار الكل';

  @override
  String get commonActionSend => 'ابعت';

  @override
  String get commonActionLink => 'اربط';

  @override
  String get commonActionUnlink => 'فك الربط';

  @override
  String get commonActionMore => 'أكتر';

  @override
  String get commonActionShow => 'اعرض';

  @override
  String get commonActionHide => 'اخفي';

  @override
  String get commonActionLearnMore => 'اعرف أكتر';

  @override
  String get commonActionSearchA11y => 'دوّر';

  @override
  String get commonDiscardTitle => 'تسيب اللي كتبته؟';

  @override
  String get commonDiscardBody => 'اللي ما اتحفظش هيروح.';

  @override
  String get commonDiscardConfirm => 'متحفظش';

  @override
  String get commonDiscardKeep => 'كمّل تعديل';

  @override
  String get commonNavSettingsA11y => 'الإعدادات';

  @override
  String get commonCardFilterAll => 'كل الكروت';

  @override
  String commonCardFilterCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n كارت',
      many: '$n كارت',
      few: '$n كروت',
      two: 'كارتين',
      one: 'كارت واحد',
    );
    return '$_temp0';
  }

  @override
  String get commonCardFilterSheetTitle => 'تشوف أنهي كروت؟';

  @override
  String get commonCardFilterClearA11y => 'شيل فلتر الكروت';

  @override
  String commonCardFilterActiveA11y(String cards) {
    return 'الفلتر شغال: $cards';
  }

  @override
  String commonCurrencyApproxChip(String currency) {
    return '≈ $currency';
  }

  @override
  String commonCurrencyApproxCaption(String date) {
    return 'تقريبي بسعر $date';
  }

  @override
  String get commonCurrencyApproxA11y => 'تقريباً';

  @override
  String get commonBadgeStale => 'سعر قديم';

  @override
  String get commonBadgeStaleA11y => 'السعر ده عدى عليه أكتر من يوم';

  @override
  String get commonMoneyMaskedA11y => 'المبلغ مخفي';

  @override
  String commonMoneyCurrencyPagerA11y(
    String currency,
    String index,
    String total,
  ) {
    return 'صفحة $index من $total: $currency';
  }

  @override
  String get commonSourceSms => 'رسالة SMS';

  @override
  String get commonSourceNotification => 'إشعار';

  @override
  String get commonSourceApplePay => 'Apple Pay';

  @override
  String get commonSourceShortcut => 'اختصار';

  @override
  String get commonSourceScan => 'صورة';

  @override
  String get commonSourceStatement => 'كشف حساب';

  @override
  String get commonSourceCsv => 'ملف CSV';

  @override
  String get commonSourceVoice => 'صوت';

  @override
  String get commonSourceManual => 'بإيدك';

  @override
  String get commonSourceShared => 'رسالة اتبعتت';

  @override
  String get commonTxnTypeExpense => 'مصروف';

  @override
  String get commonTxnTypeIncome => 'دخل';

  @override
  String get commonTxnTypeTransfer => 'تحويل';

  @override
  String get commonTxnTypeInternal => 'تحويلة لنفسك';

  @override
  String get commonTxnTypeRefund => 'مرتجع';

  @override
  String get commonTxnTypeReimbursement => 'فلوس راجعة';

  @override
  String get commonTxnTypeDeclined => 'اترفضت';

  @override
  String get commonAccountTypeDebit => 'ديبت';

  @override
  String get commonAccountTypeCredit => 'كريدت';

  @override
  String get commonAccountTypeAccount => 'حساب بنك';

  @override
  String get commonAccountTypeWallet => 'محفظة';

  @override
  String get commonAccountTypeBnpl => 'تقسيط';

  @override
  String get commonAccountTypeCash => 'كاش';

  @override
  String get commonAccountTypeMultiCurrency => 'أكتر من عملة';

  @override
  String get commonChannelSms => 'رسايل البنك';

  @override
  String get commonChannelSmsShort => 'الرسايل';

  @override
  String get commonChannelNotifications => 'إشعارات التطبيقات';

  @override
  String get commonChannelNotificationsShort => 'الإشعارات';

  @override
  String get commonChannelApplePay => 'Apple Pay';

  @override
  String get commonChannelOnA11y => 'شغال';

  @override
  String get commonChannelOffA11y => 'مقفول';

  @override
  String get commonDateToday => 'النهارده';

  @override
  String get commonDateYesterday => 'امبارح';

  @override
  String get commonDateJustNow => 'دلوقتي';

  @override
  String commonDateMinutesAgo(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $n دقيقة',
      many: 'من $n دقيقة',
      few: 'من $n دقايق',
      two: 'من دقيقتين',
      one: 'من دقيقة',
      zero: 'دلوقتي',
    );
    return '$_temp0';
  }

  @override
  String commonDateHoursAgo(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $n ساعة',
      many: 'من $n ساعة',
      few: 'من $n ساعات',
      two: 'من ساعتين',
      one: 'من ساعة',
    );
    return '$_temp0';
  }

  @override
  String commonDateDateTime(String date, String time) {
    return '$date، $time';
  }

  @override
  String commonDateRange(String end, String start) {
    return '$start – $end';
  }

  @override
  String get commonPeriodThisCycle => 'شهر المرتب ده';

  @override
  String get commonPeriodLastCycle => 'شهر المرتب اللي فات';

  @override
  String get commonPeriodThisMonth => 'الشهر ده';

  @override
  String get commonPeriodPickMonth => 'شهر معين';

  @override
  String get commonPeriodCustom => 'من تاريخ لتاريخ';

  @override
  String commonPeriodLastMonths(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $n شهر',
      many: 'آخر $n شهر',
      few: 'آخر $n شهور',
      two: 'آخر شهرين',
      one: 'آخر شهر',
    );
    return '$_temp0';
  }

  @override
  String commonPeriodInLastMonths(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في آخر $n شهر',
      many: 'في آخر $n شهر',
      few: 'في آخر $n شهور',
      two: 'في آخر شهرين',
      one: 'في آخر شهر',
    );
    return '$_temp0';
  }

  @override
  String commonProgressPercent(String n) {
    return '$n';
  }

  @override
  String commonFileSizeMb(String n) {
    return '$n ميجا';
  }

  @override
  String commonFileSizeKb(String n) {
    return '$n كيلو';
  }

  @override
  String get commonPlatformAndroid => 'أندرويد';

  @override
  String get commonPlatformIos => 'آيفون';

  @override
  String get commonValidationAmountRequired => 'اكتب مبلغ أكبر من صفر';

  @override
  String get commonValidationAmountTooLarge => 'المبلغ ده كبير أوي، راجعه';

  @override
  String commonValidationAmountDecimals(int count, String currency, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$currency بيقبل $n رقم بعد العلامة',
      many: '$currency بيقبل $n رقم بعد العلامة',
      few: '$currency بيقبل $n أرقام بس بعد العلامة',
      two: '$currency بيقبل رقمين بس بعد العلامة',
      one: '$currency بيقبل رقم واحد بعد العلامة',
      zero: '$currency مفيهوش كسور',
    );
    return '$_temp0';
  }

  @override
  String get commonValidationCurrencyRequired => 'اختار العملة';

  @override
  String get commonValidationDateFuture => 'التاريخ ميكونش في المستقبل';

  @override
  String get commonValidationDateRange => 'تاريخ البداية لازم يبقى قبل النهاية';

  @override
  String get commonValidationLast4 => 'اكتب آخر أربع أرقام';

  @override
  String commonValidationNameTooLong(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلّي الاسم $n حرف بس',
      many: 'خلّي الاسم $n حرف بس',
      few: 'خلّي الاسم $n حروف بس',
      two: 'خلّي الاسم حرفين بس',
      one: 'خلّي الاسم حرف واحد بس',
    );
    return '$_temp0';
  }

  @override
  String get commonValidationNameRequired => 'اكتب اسم';

  @override
  String commonValidationNameLength(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الاسم ميزيدش عن $n حرف',
      many: 'الاسم ميزيدش عن $n حرف',
      few: 'الاسم ميزيدش عن $n حروف',
      two: 'الاسم ميزيدش عن حرفين',
      one: 'الاسم ميزيدش عن حرف واحد',
    );
    return '$_temp0';
  }

  @override
  String get commonValidationNameTaken => 'الاسم ده مستخدم قبل كده';

  @override
  String commonValidationNoteLength(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الملاحظة ميزيدش عن $n حرف',
      many: 'الملاحظة ميزيدش عن $n حرف',
      few: 'الملاحظة ميزيدش عن $n حروف',
      two: 'الملاحظة ميزيدش عن حرفين',
      one: 'الملاحظة ميزيدش عن حرف واحد',
    );
    return '$_temp0';
  }

  @override
  String get commonValidationCategoryRequired => 'اختار التصنيف';

  @override
  String get commonValidationAccountRequired => 'اختار الحساب';

  @override
  String get commonValidationChoiceRequired => 'اختار واحدة';

  @override
  String get commonErrorLoadFailed =>
      'مقدرتش أفتح ده دلوقتي. بياناتك في أمان على موبايلك.';

  @override
  String get commonErrorSaveFailed =>
      'مقدرتش أحفظ. جرّب تاني، واللي كتبته لسه موجود.';

  @override
  String get reviewErrorSaveFailed =>
      'مقدرتش أحفظ الحركة دي. جرّب تاني، وهتفضل في المراجعة.';

  @override
  String get commonErrorNetwork =>
      'مش قادر أوصل للسيرفر دلوقتي. فلوسك في أمان على موبايلك، جرّب تاني كمان شوية.';

  @override
  String get commonGoldBadge => 'جولد';

  @override
  String get commonGoldUnlock => 'افتحها مع جولد';

  @override
  String get commonGoldLockedA11y => 'متاحة في زغلول جولد';

  @override
  String get mascotAvatarLabelA11y => 'الكابتن زغلول';

  @override
  String get mascotPullRefreshingA11y => 'بحدّث…';

  @override
  String get mascotSavedLine1 => 'اتسجلت ✓';

  @override
  String get mascotSavedLine2 => 'تمام، حطيتها في الحسبة ✓';

  @override
  String get mascotSavedLine3 => 'اتقيدت يا كبير ✓';

  @override
  String get mascotTapLine1 => 'إيه يا عم، بتزغزغني؟ 😄';

  @override
  String get mascotTapLine2 => 'أنا هنا يا كبير، وفلوسك في عينيّا';

  @override
  String get mascotTapLine3 => 'كل قرش بتحوشه بيطلّعلي ريشة جديدة 🪶';

  @override
  String get mascotTapLine4 => 'الكابتن جاهز، وإنت القائد';

  @override
  String get mascotTapLine5 => 'اللي يحوش النهارده يتفسح بكره';

  @override
  String get mascotTapLine6 => 'أنا بقرا رسايل البنوك بس، الباقي مش شغلي';

  @override
  String get mascotTapLine7 => 'حمامة ولا محاسب؟ الاتنين!';

  @override
  String get mascotTapLine8 => 'جناحي سريع وحساباتي مظبوطة';

  @override
  String get onboardingWelcomeLanguageToggle => 'English';

  @override
  String get onboardingWelcomeLanguageToggleA11y => 'غيّر اللغة للإنجليزي';

  @override
  String get onboardingWelcomeTitle => 'أهلاً بيك! أنا الكابتن زغلول';

  @override
  String get onboardingWelcomeSubtitle =>
      'هعرفك فلوسك بتروح فين من رسايل البنك، من غير ما تكتب حاجة.';

  @override
  String get onboardingWelcomePointOnPhone => 'بيانات فلوسك بتفضل على موبايلك';

  @override
  String get onboardingWelcomePointNoPassword => 'مش هنطلب باسورد البنك أبداً';

  @override
  String get onboardingWelcomePointNoAds => 'من غير إعلانات';

  @override
  String get onboardingWelcomeStart => 'يلا نبدأ';

  @override
  String get onboardingWelcomeRestore => 'استخدمت زغلول قبل كده';

  @override
  String get onboardingWelcomePrivacyLink => 'تفاصيل الخصوصية';

  @override
  String onboardingAndroidSetupStep(String step, String total) {
    return 'خطوة $step من $total';
  }

  @override
  String get onboardingAndroidSetupSmsTitle => 'خليني أقرا رسايل البنك';

  @override
  String get onboardingAndroidSetupSmsSubtitle => 'وهرتبلك كل مصاريفك لوحدي.';

  @override
  String get onboardingAndroidSetupSmsPointSenders =>
      'بقرا رسايل البنوك والمحافظ وإنستاباي بس';

  @override
  String get onboardingAndroidSetupSmsPointPersonal =>
      'رسايلك الشخصية عمرها ما بتتقري ولا بتتحفظ';

  @override
  String get onboardingAndroidSetupSmsPointOnPhone =>
      'بيانات فلوسك بتفضل على الموبايل ده';

  @override
  String get onboardingAndroidSetupSmsAllow => 'اسمح بقراية الرسايل';

  @override
  String get onboardingAndroidSetupSmsGranted => 'الرسايل اتسمحت ✓';

  @override
  String get onboardingAndroidSetupScanTitle => 'بقرا رسايلك القديمة…';

  @override
  String onboardingAndroidSetupScanDepth(String period) {
    return '$period · كمّل وأنا شغال';
  }

  @override
  String onboardingAndroidSetupScanCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لقيت $n حركة',
      many: 'لقيت $n حركة',
      few: 'لقيت $n حركات',
      two: 'لقيت حركتين',
      one: 'لقيت حركة واحدة',
      zero: 'لسه بدوّر…',
    );
    return '$_temp0';
  }

  @override
  String get onboardingAndroidSetupScanBanks => 'البنوك اللي لقيتها:';

  @override
  String get onboardingAndroidSetupNotifTitle =>
      'وكمان إشعارات تطبيقات البنوك؟';

  @override
  String get onboardingAndroidSetupNotifBody =>
      'في بنوك ومحافظ بتبعت إشعار في التطبيق بس من غير SMS، زي Wise وRevolut وPayoneer.';

  @override
  String get onboardingAndroidSetupNotifPrivacy =>
      'بقرا إشعارات تطبيقات البنوك والمحافظ بس، مش الواتساب ولا أي حاجة تانية.';

  @override
  String get onboardingAndroidSetupNotifTurnOn => 'شغّل الإشعارات';

  @override
  String get onboardingAndroidSetupNotifOsHint =>
      'في الشاشة الجاية، دوّر على «زغلول» وشغّله.';

  @override
  String get onboardingAndroidSetupNotifGranted => 'الإشعارات اشتغلت ✓';

  @override
  String get onboardingAndroidSetupNotifStillOff =>
      'لسه مقفولة. تقدر تشغلها بعدين من الإعدادات.';

  @override
  String get onboardingAndroidSetupDegradedTitle => 'قراية الرسايل مقفولة';

  @override
  String get onboardingAndroidSetupDegradedBody =>
      'لسه تقدر تتابع مصاريفك بطرق تانية:';

  @override
  String get onboardingAndroidSetupDegradedNotif => 'إشعارات تطبيقات البنوك';

  @override
  String get onboardingAndroidSetupDegradedNotifOn => 'شغّلها';

  @override
  String get onboardingAndroidSetupDegradedShare =>
      'ابعت أو الزق رسالة البنك لزغلول';

  @override
  String get onboardingAndroidSetupDegradedShareHow => 'إزاي؟';

  @override
  String get onboardingAndroidSetupDegradedManual =>
      'سجّل الكاش بصوتك أو بإيدك';

  @override
  String get onboardingAndroidSetupDegradedRetry => 'اسمح تاني';

  @override
  String get onboardingAndroidSetupDegradedSettingsHint =>
      'علشان تشغلها، افتح الإعدادات واسمح لزغلول بالرسايل.';

  @override
  String get onboardingAndroidSetupPlayUnavailable =>
      'النسخة دي من زغلول مش بتقرا SMS، بس الإشعارات والمشاركة شغالين تمام.';

  @override
  String onboardingIosSetupStep(String step, String total) {
    return 'خطوة $step من $total';
  }

  @override
  String get onboardingIosSetupShortcutTitle => 'هنستخدم الاختصارات';

  @override
  String get onboardingIosSetupShortcutWhy =>
      'الآيفون مش بيسمح للتطبيقات تقرا الرسايل، فالاختصارات هي اللي هتبعتهالي.';

  @override
  String get onboardingIosSetupShortcutLead => 'ضغطة واحدة بتضيف:';

  @override
  String get onboardingIosSetupShortcutSmsTitle => 'رسايل البنك';

  @override
  String get onboardingIosSetupShortcutSmsSub =>
      'بيلقط رسايل البنوك وإنستاباي، عربي وإنجليزي';

  @override
  String get onboardingIosSetupShortcutApplePayTitle => 'مدفوعات Apple Pay';

  @override
  String get onboardingIosSetupShortcutApplePaySub =>
      'بيسجل أي دفع بالموبايل في ساعتها';

  @override
  String get onboardingIosSetupShortcutOnce =>
      'مرة واحدة بس، وبعدها كل حاجة بتتسجل لوحدها.';

  @override
  String get onboardingIosSetupShortcutAdd => 'ضيف اختصار زغلول';

  @override
  String get onboardingIosSetupHowItWorks => 'إزاي بيشتغل؟ (نص دقيقة)';

  @override
  String get onboardingIosSetupHowStep1 =>
      'لما توصلك رسالة من بنك، الآيفون بيشغّل الاختصار لوحده.';

  @override
  String get onboardingIosSetupHowStep2 =>
      'الاختصار بيدّي نص الرسالة لزغلول على نفس الموبايل، مش بيبعته لأي حد.';

  @override
  String get onboardingIosSetupHowStep3 =>
      'زغلول يقرا المبلغ والتاجر ويسجلها. خلاص كده.';

  @override
  String get onboardingIosSetupChecking =>
      'ثانية، بشوف الاختصارات اتضافت ولا لأ…';

  @override
  String get onboardingIosSetupShortcutsMissing =>
      'مقدرتش أفتح تطبيق الاختصارات. نزّله من الـ App Store وجرّب تاني.';

  @override
  String get onboardingIosSetupCheckTitle => 'تعالى نتأكد إن كله تمام';

  @override
  String get onboardingIosSetupCheckSubtitle =>
      'زغلول بيبص على الاختصارات اللي اتضافت.';

  @override
  String get onboardingIosSetupCheckSmsAr => 'رسايل البنوك (عربي)';

  @override
  String get onboardingIosSetupCheckSmsEn => 'رسايل البنوك (إنجليزي)';

  @override
  String get onboardingIosSetupCheckApplePay => 'مدفوعات Apple Pay';

  @override
  String onboardingIosSetupCheckCount(int count, String done, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$done من $n أوتوميشن',
      many: '$done من $n أوتوميشن',
      few: '$done من $n أوتوميشن',
      two: '$done من $n أوتوميشن',
      one: '$done من $n أوتوميشن',
    );
    return '$_temp0';
  }

  @override
  String get onboardingIosSetupCheckNeedsRun => 'محتاجة «Run Immediately»';

  @override
  String get onboardingIosSetupCheckOkA11y => 'شغال';

  @override
  String get onboardingIosSetupCheckMissingA11y => 'ناقص';

  @override
  String get onboardingIosSetupFixTitle => 'إزاي تصلحها؟';

  @override
  String get onboardingIosSetupFixStep1 => 'افتح Shortcuts وبعدين Automation';

  @override
  String onboardingIosSetupFixStep2(String automationName) {
    return 'اختار «$automationName»';
  }

  @override
  String get onboardingIosSetupFixStep3 => 'شغّل «Run Immediately»';

  @override
  String get onboardingIosSetupCheckUnknown =>
      'مش متأكدين لسه؟ هنعرف أول ما توصلك رسالة بنك.';

  @override
  String get onboardingIosSetupCheckAgain => 'اتأكد تاني';

  @override
  String get onboardingIosSetupCheckAllGood => 'كله تمام ✓ زغلول جاهز';

  @override
  String get onboardingIosSetupFirstTitle => 'يلا نسجل أول مصروف!';

  @override
  String get onboardingIosSetupFirstBody =>
      'لحد ما توصل أول رسالة بنك، قولي صرفت إيه النهارده.';

  @override
  String get onboardingIosSetupFirstSay => 'قولها';

  @override
  String get onboardingIosSetupFirstSayHint => '«دفعت خمسة وأربعين قهوة»';

  @override
  String get onboardingIosSetupFirstType => 'اكتبها';

  @override
  String get onboardingIosSetupFirstTypeHint => 'المبلغ والتصنيف';

  @override
  String get onboardingIosSetupFirstOnlineBanks =>
      'بتستخدم Wise أو Revolut أو Payoneer؟';

  @override
  String get onboardingIosSetupFirstOnlineBanksSub =>
      'شوف إزاي تتابعهم على الآيفون';

  @override
  String get onboardingIosSetupFirstStatement => 'عندك كشف حساب؟';

  @override
  String get onboardingIosSetupFirstStatementSub =>
      'ضيف شهور فاتت مرة واحدة مع جولد';

  @override
  String get backupRestoreTitle => 'استرجاع نسخة';

  @override
  String get backupRestoreReplaceConfirm =>
      'كده كل اللي على التليفون ده هيتمسح وينزل مكانه اللي في النسخة. نكمّل؟';

  @override
  String get backupRestoreReplaceAction => 'استبدل';

  @override
  String get backupRestoreWhereTitle => 'النسخة بتاعتك فين؟';

  @override
  String get backupRestoreOptionDrive => 'Google Drive';

  @override
  String get backupRestoreOptionICloud => 'iCloud';

  @override
  String backupRestoreSigningIn(String provider) {
    return 'بدخل على $provider…';
  }

  @override
  String get backupRestoreSearching => 'بدوّر على نسخة زغلول…';

  @override
  String get backupRestoreFoundTitle => 'لقيت نسخة';

  @override
  String backupRestoreFoundMeta(String date, String size) {
    return '$date · $size';
  }

  @override
  String backupRestoreFoundFrom(String appVersion, String platform) {
    return 'من: $platform · إصدار $appVersion';
  }

  @override
  String get backupRestoreVersionsTitle => 'النسخ اللي عندك';

  @override
  String get backupRestoreVersionNewest => 'الأحدث';

  @override
  String get backupRestorePassphraseLabel => 'كلمة سر النسخة';

  @override
  String get backupRestoreRestore => 'استرجع';

  @override
  String get backupRestorePassphraseRequired => 'اكتب كلمة السر';

  @override
  String get backupRestorePassphraseWrong => 'كلمة السر دي مش بتفتح النسخة دي';

  @override
  String get backupRestoreForgotLink => 'نسيت كلمة السر؟';

  @override
  String get backupRestoreForgotBody =>
      'للأسف مش هينفع نرجّعها. النسخة مبتتفتحش غير بكلمة السر دي، ومحدش يقدر يفتحها من غيرها، ولا حتى إحنا. تقدر تبدأ من جديد.';

  @override
  String get backupRestoreRestoring => 'بسترجع بياناتك…';

  @override
  String get backupRestoreKeepOpen => 'سيب زغلول مفتوح لحد ما يخلص';

  @override
  String get backupRestoreEmptyTitle => 'مفيش نسخة زغلول على الحساب ده';

  @override
  String get backupRestoreTryAnotherAccount => 'جرّب حساب تاني';

  @override
  String get backupRestoreStartFresh => 'ابدأ من جديد';

  @override
  String backupRestoreErrorNetwork(String provider) {
    return 'مش قادر أوصل لـ $provider دلوقتي. اتأكد من النت وجرّب تاني.';
  }

  @override
  String backupRestoreErrorSignIn(String provider) {
    return 'الدخول على $provider ما كملش. جرّب تاني.';
  }

  @override
  String get backupRestoreErrorNewer =>
      'النسخة دي معمولة بإصدار أحدث من زغلول. حدّث التطبيق الأول.';

  @override
  String get backupRestoreUpdate => 'حدّث زغلول';

  @override
  String get backupRestoreErrorCorrupted => 'النسخة دي مش بتتقري.';

  @override
  String get backupRestoreTryOlder => 'جرّب نسخة أقدم';

  @override
  String get backupRestoreDoneBanner =>
      'بياناتك رجعت ✓ دلوقتي اسمح لزغلول يقرا على الموبايل ده.';

  @override
  String get backupRestoreDoneAction => 'يلا نظبطها';

  @override
  String get securityLockTitle => 'زغلول مقفول';

  @override
  String securityLockUnlock(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'افتح بالـ Face ID',
      'touchId': 'افتح بالـ Touch ID',
      'fingerprint': 'افتح ببصمتك',
      'face': 'افتح ببصمة الوش',
      'other': 'افتح القفل',
    });
    return '$_temp0';
  }

  @override
  String securityLockUsePasscode(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'استخدم كود الآيفون',
      'other': 'استخدم قفل الموبايل',
    });
    return '$_temp0';
  }

  @override
  String get securityLockPromptReason => 'افتح زغلول';

  @override
  String get securityLockPromptSubtitle => 'علشان محدش يشوف فلوسك غيرك';

  @override
  String get securityLockFailed => 'مفتحش. جرّب تاني.';

  @override
  String get securityLockBiometricsGone =>
      'البصمة مش متاحة دلوقتي، افتح بقفل الموبايل.';

  @override
  String get onboardingScanResultsTitle => 'خلصت! 🎉';

  @override
  String onboardingScanResultsFound(int count, String n, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لقيت $n حركة $period',
      many: 'لقيت $n حركة $period',
      few: 'لقيت $n حركات $period',
      two: 'لقيت حركتين $period',
      one: 'لقيت حركة واحدة $period',
    );
    return '$_temp0';
  }

  @override
  String get onboardingScanResultsStatAuto => 'اتصنفوا لوحدهم';

  @override
  String get onboardingScanResultsStatReview => 'مستنيين رأيك';

  @override
  String get onboardingScanResultsStatCards => 'كروت وحسابات';

  @override
  String get onboardingScanResultsCardsTitle => 'دي كروتك؟';

  @override
  String onboardingScanResultsCardSubtitle(int count, String n, String type) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$type · $n حركة',
      many: '$type · $n حركة',
      few: '$type · $n حركات',
      two: '$type · حركتين',
      one: '$type · حركة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get onboardingScanResultsGuessCredit => 'شكله كريدت كارد';

  @override
  String get onboardingScanResultsCreditBadge => 'كريدت؟';

  @override
  String onboardingScanResultsCreditPrompt(String card) {
    return '$card شكله كريدت كارد. قولي الليميت وميعاد السداد عشان أفكرك قبلها.';
  }

  @override
  String get onboardingScanResultsCreditYes => 'أيوه، ظبطه';

  @override
  String get onboardingScanResultsNotMineHint =>
      'كارت مش بتاعك أو كارت شغل؟ دوس عليه واقفل قرايته.';

  @override
  String get onboardingScanResultsShowMe => 'ورّيني فلوسي';

  @override
  String onboardingScanResultsRescanToast(String card, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ضفت $n حركة لـ $card',
      many: 'ضفت $n حركة لـ $card',
      few: 'ضفت $n حركات لـ $card',
      two: 'ضفت حركتين لـ $card',
      one: 'ضفت حركة واحدة لـ $card',
      zero: 'ملقيتش حركات جديدة لـ $card',
    );
    return '$_temp0';
  }

  @override
  String homeGreetingByTime(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'صباح الفل يا كبير ☀️',
      'afternoon': 'مساء الفل يا كبير ☀️',
      'evening': 'مساء الفل يا كبير 🌙',
      'other': 'أهلاً يا كبير 👋',
    });
    return '$_temp0';
  }

  @override
  String get homeGreetingFirstVisit => 'أهلاً يا كبير 👋';

  @override
  String get homeHeroSafeToSpend => 'مسموحلك تصرف النهارده';

  @override
  String get homeHeroPerDay => 'في اليوم';

  @override
  String homeHeroDaysToPayday(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n يوم على القبض',
      many: 'فاضل $n يوم على القبض',
      few: 'فاضل $n أيام على القبض',
      two: 'فاضل يومين على القبض',
      one: 'فاضل يوم على القبض',
      zero: 'القبض النهارده',
    );
    return '$_temp0';
  }

  @override
  String get homeHeroCalendarMonth => 'لحد ما تقولي ميعاد قبضك';

  @override
  String get homeHeroSpentThisMonth => 'صرفت الشهر ده';

  @override
  String get homeHeroSpentThisCycle => 'صرفت الشهر ده';

  @override
  String homeHeroSpentInCycleMonth(String month) {
    return 'صرفت في $month';
  }

  @override
  String get homeHeroSetBudgetHint => 'حط ميزانية عشان تعرف تصرف كام في اليوم';

  @override
  String get homeHeroSetBudget => 'حط ميزانية';

  @override
  String get homeHeroBudgetUsedUp => 'ميزانية الشهر ده خلصت، حاسب على الباقي';

  @override
  String get homeHeroKpiIncome => 'دخلك';

  @override
  String get homeHeroKpiSpent => 'صرفت';

  @override
  String get homeHeroKpiLeft => 'فاضلك';

  @override
  String homeHeroKpiIncomeFromExchange(String amount) {
    return 'منهم $amount من تغيير عملة';
  }

  @override
  String homeHeroKpiExchangedOut(String amount) {
    return 'وغيّرت $amount';
  }

  @override
  String currencyViewTitle(String currency) {
    return 'الشهر ده بالـ$currency';
  }

  @override
  String get currencyViewEmptyTitle => 'مفيش حاجة بالعملة دي الشهر ده';

  @override
  String get currencyViewEmptyBody => 'أول ما تدخل أو تصرف بيها هتلاقيها هنا.';

  @override
  String currencyViewBudgetOffer(String currency) {
    return 'تعمل ميزانية بالـ$currency؟';
  }

  @override
  String get homeCurrencyCardsTitle => 'فلوسك بعملات تانية';

  @override
  String homeCurrencyCardLeft(String amount) {
    return 'فاضل $amount';
  }

  @override
  String homeCurrencyCardInOut(String income, String out) {
    return 'دخل $income · خرج $out';
  }

  @override
  String homeCurrencyCardMore(String count) {
    return '+$count';
  }

  @override
  String homeCurrencyCardMoreA11y(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n عملة كمان',
      few: '$n عملات كمان',
      two: 'عملتين كمان',
      one: 'عملة كمان',
    );
    return '$_temp0';
  }

  @override
  String homeCurrencyCardA11y(
    String currency,
    String left,
    String income,
    String out,
  ) {
    return '$currency: فاضل $left. دخل $income، وخرج $out. اضغط تفتح الشهر بالعملة دي';
  }

  @override
  String get exchangeEntryTitle => 'تغيير عملة';

  @override
  String get exchangeEntryIntro =>
      'تغيير العملة مش مصروف ولا دخل. كل ناحية بتتحسب بعملتها في الشهر.';

  @override
  String get exchangeEntrySent => 'دفعت';

  @override
  String get exchangeEntryReceived => 'وصلني';

  @override
  String get exchangeEntryAccount => 'الحساب';

  @override
  String get exchangeEntryCurrency => 'العملة';

  @override
  String get exchangeEntryDate => 'التاريخ';

  @override
  String exchangeEntryRate(String from, String rate, String to) {
    return 'السعر: ١ $from = $rate $to';
  }

  @override
  String get exchangeEntrySameCurrency => 'اختار عملتين مختلفتين';

  @override
  String get exchangeEntrySave => 'احفظ التغيير';

  @override
  String get exchangeEntrySaved => 'اتسجل التغيير';

  @override
  String get exchangeEntryFailed => 'معرفناش نحفظ التغيير. جرب تاني.';

  @override
  String homeHeroApproxTitle(String currency) {
    return 'كله تقريباً بالـ $currency';
  }

  @override
  String homeHeroSummaryA11y(
    String amount,
    String income,
    String left,
    String payday,
    String spent,
  ) {
    return 'مسموحلك تصرف $amount النهارده. $payday. دخلك $income، صرفت $spent، فاضلك $left.';
  }

  @override
  String homeMascotShockedCategory(String category, String percent) {
    return 'حاسب يا كبير! $category وصل $percent من ميزانيته ولسه بدري في الشهر.';
  }

  @override
  String homeMascotShockedCategoryAlt(String category, String percent) {
    return '$category قرّب يخلص يا كبير، $percent راحوا ولسه بدري. نهدّي شوية؟';
  }

  @override
  String homeMascotShockedDining(String percent) {
    return 'الأكل بره والدليفري زايدين $percent عن العادي بتاعك. المطبخ وحشك؟ 🍳';
  }

  @override
  String homeMascotDetectiveDuplicate(String amount, String merchant) {
    return 'اتخصم منك $amount مرتين من $merchant في دقايق. بص عليها كده.';
  }

  @override
  String get homeMascotDetectiveDuplicateAction => 'بص عليها';

  @override
  String homeMascotDetectiveSubscription(String amount, String merchant) {
    return 'شكلها اشتراك شهري: $merchant بـ $amount. أتابعهولك؟';
  }

  @override
  String get homeMascotDetectiveSubscriptionTrack => 'تابعه';

  @override
  String get homeMascotDetectiveSubscriptionNot => 'مش اشتراك';

  @override
  String homeMascotDetectiveSelfTransfer(
    String amount,
    String fromCard,
    String toCard,
  ) {
    return '$amount راحوا من $fromCard لـ $toCard. دي تحويلة لنفسك، فمش هحسبها مصروف 👌';
  }

  @override
  String get homeMascotProudOnTrack =>
      'عاش يا وحش! صارف أقل من خطتك لحد دلوقتي 👏';

  @override
  String homeMascotProudSavedMore(String amount) {
    return 'عاش يا وحش! وفرت $amount زيادة عن الشهر اللي فات 👏';
  }

  @override
  String get homeMascotProudGoal => 'هدف الشهر اتحقق! 🎯 إنت قدها';

  @override
  String homeApproxLine(String amount) {
    return '≈ $amount دخلك كله تقريباً';
  }

  @override
  String homeApproxLineA11y(String amount) {
    return 'تقريبي: $amount دخلك كله، بكل العملات';
  }

  @override
  String homeApproxRateNoteBoth(String date) {
    return 'سعر البنك + سعر $date';
  }

  @override
  String homeApproxRateNoteDaily(String date) {
    return 'سعر $date';
  }

  @override
  String get homeApproxRateNoteBank => 'سعر البنك';

  @override
  String get homeApproxStale => 'سعر قديم';

  @override
  String get homeApproxSheetTitle => 'الحسبة دي تقريبية';

  @override
  String get homeApproxSheetBody =>
      'بنحسبها بسعر البنك للي غيّرته، وبسعر النهارده للباقي. فلوسك متسجلة بعملتها زي ما هي.';

  @override
  String get homeApproxSheetOwn => 'اللي دخلك بالعملة دي (بما فيه اللي غيّرته)';

  @override
  String homeApproxSheetHeld(String amount) {
    return '$amount لسه معاك';
  }

  @override
  String homeApproxSheetExchanged(String amount) {
    return '$amount غيّرتها، واتحسبت مرة واحدة بالفعل';
  }

  @override
  String homeApproxSheetExchangedBank(String amount, String rate) {
    return '$amount غيّرتها بسعر البنك $rate، واتحسبت مرة واحدة بالفعل';
  }

  @override
  String homeApproxSheetDailyRate(String date, String from, String rate) {
    return 'سعر $date: $from الواحد بـ $rate';
  }

  @override
  String get homeMascotFirstForeign =>
      'عندك فلوس بعملة تانية! سايبهالك في كارت لوحدها، ولما تغيّرها هزوّد شهر الجنيه باللي وصلك بالظبط.';

  @override
  String get homeApproxNoticeOff => 'اقفلها';

  @override
  String get homeApproxNoticeOk => 'تمام';

  @override
  String get homeMascotDismissA11y => 'اقفل الرسالة';

  @override
  String homePromptPayday(String amount, String day) {
    return 'لقيت مرتب $amount بينزل يوم $day كل شهر. ده ميعاد قبضك؟';
  }

  @override
  String homePromptPaydayYes(String day) {
    return 'أيوه، يوم $day';
  }

  @override
  String homePromptPaydayMonthStart(String amount) {
    return 'لقيت مرتب $amount بينزل آخر الشهر. نحسب شهرك من أول الشهر لآخره؟';
  }

  @override
  String get homePromptPaydayMonthStartYes => 'أيوه، من أول الشهر';

  @override
  String get homePromptBudget =>
      'خلصت أول شهر معايا! تحب نحط ميزانية للشهر الجاي؟';

  @override
  String get homePromptBudgetYes => 'يلا';

  @override
  String get homePromptBackup =>
      'بقالك أسبوع بتسجل معايا. اعمل نسخة احتياطية ببلاش عشان بياناتك تفضل في أمان لو حصل حاجة للموبايل.';

  @override
  String get homePromptBackupYes => 'اعمل نسخة';

  @override
  String homePromptAppLockTitle(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'اقفل زغلول بالـ Face ID؟',
      'touchId': 'اقفل زغلول بالـ Touch ID؟',
      'fingerprint': 'اقفل زغلول ببصمتك؟',
      'face': 'اقفل زغلول ببصمة الوش؟',
      'other': 'اقفل زغلول بقفل الموبايل؟',
    });
    return '$_temp0';
  }

  @override
  String get homePromptAppLockSub => 'محدش يشوف فلوسك غيرك';

  @override
  String get homePromptAppLockOn => 'القفل اشتغل ✓';

  @override
  String get homePromptFinishSetup => 'كمّل الإعداد';

  @override
  String homePromptFinishSetupSteps(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n خطوة',
      many: 'فاضل $n خطوة',
      few: 'فاضل $n خطوات',
      two: 'فاضل خطوتين',
      one: 'فاضل خطوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String homeBannerReview(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حركة مستنية رأيك 👀',
      many: '$n حركة مستنية رأيك 👀',
      few: '$n حركات مستنية رأيك 👀',
      two: 'حركتين مستنيين رأيك 👀',
      one: 'حركة واحدة مستنية رأيك 👀',
    );
    return '$_temp0';
  }

  @override
  String homeBannerScanning(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقرا رسايلك… لقيت $n حركة لحد دلوقتي',
      many: 'بقرا رسايلك… لقيت $n حركة لحد دلوقتي',
      few: 'بقرا رسايلك… لقيت $n حركات لحد دلوقتي',
      two: 'بقرا رسايلك… لقيت حركتين لحد دلوقتي',
      one: 'بقرا رسايلك… لقيت حركة واحدة لحد دلوقتي',
      zero: 'بقرا رسايلك…',
    );
    return '$_temp0';
  }

  @override
  String get homeBannerScanFailed => 'مقدرتش أقرا رسايلك';

  @override
  String get homeBannerSmsOff =>
      'قراية رسايل البنك مقفولة، فممكن حركات تفوتني.';

  @override
  String get homeBannerNotifOff =>
      'إشعارات تطبيقات البنوك اتقفلت، فممكن حركات تفوتني.';

  @override
  String get homeBannerShortcutsBroken =>
      'الاختصارات محتاجة تتظبط عشان ميفوتنيش حاجة.';

  @override
  String homeBannerShortcutsQuiet(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مفيش رسايل بنك اتسجلت من $n يوم. الاختصارات لسه شغالة؟',
      many: 'مفيش رسايل بنك اتسجلت من $n يوم. الاختصارات لسه شغالة؟',
      few: 'مفيش رسايل بنك اتسجلت من $n أيام. الاختصارات لسه شغالة؟',
      two: 'مفيش رسايل بنك اتسجلت من يومين. الاختصارات لسه شغالة؟',
      one: 'مفيش رسايل بنك اتسجلت من امبارح. الاختصارات لسه شغالة؟',
    );
    return '$_temp0';
  }

  @override
  String get homeBannerShortcutsCheck => 'اتأكد';

  @override
  String homeBannerRooted(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'الآيفون ده متعمله جيلبريك، فحماية بياناتك أضعف.',
      'other': 'الموبايل ده متعمله روت، فحماية بياناتك أضعف.',
    });
    return '$_temp0';
  }

  @override
  String get homeFeedTitle => 'اللي اتصرف قريب';

  @override
  String get homeEmptyTitle => 'لسه مفيش حركات';

  @override
  String get homeEmptyBodyWaiting => 'أول ما توصلك رسالة بنك هتظهر هنا لوحدها.';

  @override
  String get homeEmptyBodyAdd => 'سجّل أول مصروف وأنا أكمّل معاك.';

  @override
  String get homeEmptyAdd => 'ضيف أول مصروف';

  @override
  String homeEmptyFilter(String cards) {
    return 'مفيش حركات لـ $cards في الشهر ده';
  }

  @override
  String transactionsRowSubtitle(String card, String source, String time) {
    return '$card · $time · $source';
  }

  @override
  String get transactionsRowInternalTitle => 'تحويلة لنفسك';

  @override
  String transactionsExchangeTitle(String from, String to) {
    return 'غيّرت $from ← $to';
  }

  @override
  String transactionsExchangeRate(String rate) {
    return 'سعر البنك $rate · مش مصروف';
  }

  @override
  String get transactionsExchangeNotSpending => 'مش مصروف';

  @override
  String transactionsExchangeRowA11y(
    String from,
    String to,
    String rate,
    String time,
  ) {
    return 'تغيير عملة: دفعت $from ووصلك $to، $rate، $time';
  }

  @override
  String get transactionsInstapayTitle => 'إنستاباي';

  @override
  String transactionsInstapayTo(String name) {
    return 'إلى $name';
  }

  @override
  String transactionsInstapayFrom(String name) {
    return 'من $name';
  }

  @override
  String transactionsRowInternalSubtitle(String fromCard, String toCard) {
    return '$fromCard لـ $toCard · مش محسوبة في المصاريف';
  }

  @override
  String get transactionsRowDeclined => 'اترفضت · مش محسوبة';

  @override
  String transactionsRowReimbursed(String back, String paid) {
    return 'دفعت $paid · رجعلك $back';
  }

  @override
  String transactionsRowRefund(String merchant) {
    return 'مرتجع من $merchant';
  }

  @override
  String get transactionsRowNeedsReviewA11y => 'مستنية رأيك';

  @override
  String transactionsRowLabelA11y(
    String amount,
    String card,
    String category,
    String merchant,
    String time,
  ) {
    return '$merchant، $amount، $category، $card، $time';
  }

  @override
  String get transactionsRowSwipeCategory => 'غيّر التصنيف';

  @override
  String get transactionsRowSwipeSplit => 'تقسيم / فلوس راجعة';

  @override
  String get transactionsListTitle => 'الحركات';

  @override
  String get transactionsListSearchHint => 'تاجر، ملاحظة أو مبلغ…';

  @override
  String get transactionsListFilterPeriod => 'المدة';

  @override
  String get transactionsListFilterUncategorized => 'من غير تصنيف';

  @override
  String get transactionsListFilterCategory => 'التصنيف';

  @override
  String get transactionsListFilterType => 'النوع';

  @override
  String get transactionsListFilterSource => 'جت منين';

  @override
  String transactionsListFilterCount(String label, String n) {
    return '$label · $n';
  }

  @override
  String get transactionsListRangeTitle => 'اختار المدة';

  @override
  String get transactionsListRangeFrom => 'من';

  @override
  String get transactionsListRangeTo => 'لحد';

  @override
  String transactionsListDayTotalA11y(String amount) {
    return 'إجمالي اليوم $amount';
  }

  @override
  String get transactionsListEmptyTitle => 'حركاتك هتظهر هنا';

  @override
  String get transactionsListEmptyBody => 'من رسايل البنك، أو سجّلها بإيدك.';

  @override
  String get transactionsListEmptyAdd => 'ضيف مصروف';

  @override
  String transactionsListNoResults(String query) {
    return 'مفيش حاجة شبه «$query»';
  }

  @override
  String get transactionsListNoResultsFilters => 'مفيش حركات بالفلاتر دي';

  @override
  String get transactionsListClearAll => 'امسح البحث والفلاتر';

  @override
  String transactionsListSelectedTitle(String n) {
    return 'اخترت $n';
  }

  @override
  String get transactionsListBulkCategory => 'التصنيف';

  @override
  String get transactionsListBulkAccount => 'الكارت';

  @override
  String get transactionsListBulkExchangeLocked =>
      'تغيير العملة ملوش تصنيف ومينفعش يتنقل لكارت تاني لوحده. تقدر تمسحه عادي.';

  @override
  String get transactionsListBulkRule => 'استخدم ده دايماً للتجار دول';

  @override
  String transactionsListBulkChanged(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اتغيرت $n حركة',
      many: 'اتغيرت $n حركة',
      few: 'اتغيرت $n حركات',
      two: 'اتغيرت حركتين',
      one: 'اتغيرت حركة واحدة',
    );
    return '$_temp0';
  }

  @override
  String transactionsListBulkDeleteTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمسح $n حركة؟',
      many: 'تمسح $n حركة؟',
      few: 'تمسح $n حركات؟',
      two: 'تمسح الحركتين؟',
      one: 'تمسح حركة واحدة؟',
    );
    return '$_temp0';
  }

  @override
  String get transactionsListBulkDeleteBody => 'مش هتقدر ترجعها بعد كده.';

  @override
  String transactionsListBulkDeleted(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اتمسحت $n حركة',
      many: 'اتمسحت $n حركة',
      few: 'اتمسحت $n حركات',
      two: 'اتمسحت حركتين',
      one: 'اتمسحت حركة واحدة',
    );
    return '$_temp0';
  }

  @override
  String transactionsListSelectRowA11y(String merchant) {
    return 'اختار $merchant';
  }

  @override
  String transactionsDetailOriginal(String amount) {
    return 'الأصلي: $amount';
  }

  @override
  String transactionsFxApproxAmount(String amount) {
    return '≈ $amount';
  }

  @override
  String transactionsFxRateLine(String original, String rate) {
    return '$original × $rate';
  }

  @override
  String get transactionsFxEstimateChip => 'تقريبي لحد ما البنك يأكد';

  @override
  String get transactionsDetailFieldOriginal => 'الأصلي';

  @override
  String get transactionsDetailFieldRate => 'السعر';

  @override
  String transactionsFxRateValue(String rate, String source, String date) {
    return '$rate · $source · $date';
  }

  @override
  String get transactionsFxSourceBank => 'سعر البنك';

  @override
  String get transactionsFxSourceDaily => 'سعر النهارده';

  @override
  String get transactionsFxSourceUser => 'سعرك';

  @override
  String get transactionsDetailFieldFee => 'الرسوم';

  @override
  String get transactionsFxRateMissing =>
      'ما عرفناش السعر، اكتب المبلغ بالجنيه';

  @override
  String get transactionsFxActionBilled => 'عندي المبلغ بالجنيه';

  @override
  String transactionsFxActionBilledOther(String currency) {
    return 'عندي المبلغ بالـ$currency';
  }

  @override
  String get transactionsFxActionRate => 'غيّر السعر';

  @override
  String get transactionsFxBilledTitle => 'البنك خصم كام؟';

  @override
  String transactionsFxRateTitle(String from, String to) {
    return '١ $from بكام $to؟';
  }

  @override
  String get transactionsFxRateInvalid => 'اكتب السعر صح، زي ٥٠٫٢٥';

  @override
  String get transactionsFxSaved => 'تمام، المبلغ بقى مظبوط';

  @override
  String get transactionsListDayApproxA11y => 'فيه مبالغ تقريبية';

  @override
  String get transactionsDetailFieldCard => 'الكارت';

  @override
  String get transactionsDetailFieldDate => 'إمتى';

  @override
  String get transactionsDetailFieldBalance => 'فاضل في الحساب';

  @override
  String get transactionsDetailFieldSource => 'جت منين';

  @override
  String get transactionsDetailFieldReference => 'رقم العملية';

  @override
  String get transactionsDetailFieldNote => 'ملاحظة';

  @override
  String get transactionsDetailNoteAdd => 'ضيف ملاحظة';

  @override
  String get transactionsDetailNoteHint => 'اكتب ملاحظة…';

  @override
  String get transactionsDetailSplit => 'تقسيم / فلوس راجعة من صحابك';

  @override
  String get transactionsDetailLinkTransfer => 'دي تحويلة لنفسي';

  @override
  String get transactionsDetailMoneyBackFor => 'دي فلوس راجعة عن…';

  @override
  String transactionsDetailLinkedWith(String amount, String card) {
    return 'مربوطة مع $amount في $card';
  }

  @override
  String get transactionsDetailInternalBanner =>
      'تحويلة لنفسك، مش محسوبة لا مصروف ولا دخل';

  @override
  String get transactionsDetailDeclinedBanner => 'العملية اترفضت، مش محسوبة';

  @override
  String transactionsDetailRefundCard(
    String date,
    String merchant,
    String net,
  ) {
    return 'مرتجع من $merchant عن مشتريات $date · الصافي $net';
  }

  @override
  String get transactionsDetailRefundView => 'شوف الأصلية';

  @override
  String get transactionsDetailRefundNotRelated => 'مش مرتبطة';

  @override
  String transactionsDetailReimbSuggest(String merchant) {
    return 'دي من فاتورة $merchant؟';
  }

  @override
  String transactionsDetailDuplicate(String date) {
    return 'شكلها مكررة مع حركة $date بنفس المبلغ';
  }

  @override
  String get transactionsDetailDuplicateKeep => 'سيب الاتنين';

  @override
  String get transactionsDetailDuplicateDelete => 'امسح دي';

  @override
  String transactionsDetailReimbSummary(
    String back,
    String paid,
    String share,
  ) {
    return 'دفعت $paid · رجعلك $back · نصيبك $share';
  }

  @override
  String get transactionsDetailHowTitle => 'إزاي زغلول قرا الرسالة';

  @override
  String get transactionsDetailHowRawA11y => 'نص الرسالة الأصلي';

  @override
  String transactionsDetailHowAmount(String amount) {
    return 'المبلغ $amount';
  }

  @override
  String transactionsDetailHowMerchant(String merchant) {
    return 'التاجر $merchant';
  }

  @override
  String transactionsDetailHowConfidence(String percent) {
    return 'ثقة $percent';
  }

  @override
  String transactionsDetailHowTemplate(String templateId) {
    return 'القالب $templateId';
  }

  @override
  String get transactionsDetailHowNone => 'مفيش رسالة للحركة دي.';

  @override
  String get transactionsDetailCategoryChanged => 'اتغير التصنيف';

  @override
  String get transactionsDetailDeleteTitle => 'تمسح الحركة دي؟';

  @override
  String transactionsDetailDeleteBodyAuto(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'مش هتقدر ترجعها بعد كده.',
      'other': 'جت من رسالة، ومش هترجع غير لو دوّرت في الرسايل من جديد.',
    });
    return '$_temp0';
  }

  @override
  String get transactionsDetailDeleteBodyManual => 'مش هتقدر ترجعها بعد كده.';

  @override
  String get transactionsDetailDeleted => 'اتمسحت';

  @override
  String get transactionsDetailGone => 'الحركة دي مبقتش موجودة';

  @override
  String get transactionsExchangeBanner =>
      'تغيير عملة، مش محسوب لا مصروف ولا دخل';

  @override
  String get transactionsExchangeFieldSent => 'دفعت';

  @override
  String get transactionsExchangeFieldReceived => 'وصلني';

  @override
  String get transactionsExchangeFieldFrom => 'من حساب';

  @override
  String get transactionsExchangeFieldTo => 'لحساب';

  @override
  String get transactionsExchangeFieldRate => 'سعر البنك';

  @override
  String transactionsExchangeRateValue(
    String one,
    String from,
    String rate,
    String to,
  ) {
    return '$one $from = $rate $to';
  }

  @override
  String get transactionsExchangeDeleteTitle => 'تمسح تغيير العملة ده؟';

  @override
  String get transactionsExchangeDeleteBody => 'الناحيتين هيتمسحوا مع بعض.';

  @override
  String get transactionsExchangeDeleted => 'اتمسح تغيير العملة';

  @override
  String categorizationRuleTitle(String category, String merchant) {
    return 'أستخدم $category دايماً لـ $merchant؟';
  }

  @override
  String get categorizationRuleAlways => 'دايماً';

  @override
  String get categorizationRuleOnce => 'المرة دي بس';

  @override
  String categorizationRuleApplyPast(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وكمان غيّر الـ $n حركة القديمة',
      many: 'وكمان غيّر الـ $n حركة القديمة',
      few: 'وكمان غيّر الـ $n حركات القديمة',
      two: 'وكمان غيّر الحركتين القدام',
      one: 'وكمان غيّر الحركة القديمة',
    );
    return '$_temp0';
  }

  @override
  String get categorizationRuleSaved => 'تمام، هفتكر ده ✓';

  @override
  String transactionsEditTitleAdd(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'income': 'دخل جديد',
      'transfer': 'تحويل جديد',
      'other': 'مصروف جديد',
    });
    return '$_temp0';
  }

  @override
  String get transactionsEditTitleEdit => 'عدّل الحركة';

  @override
  String get transactionsEditTypeA11y => 'نوع الحركة';

  @override
  String get transactionsEditAmountA11y => 'المبلغ';

  @override
  String get transactionsEditCurrency => 'العملة';

  @override
  String get transactionsEditCurrencySearch => 'دوّر على عملة';

  @override
  String get transactionsEditCurrencyFeatured => 'الأكتر استخدام';

  @override
  String get transactionsEditCurrencyAll => 'كل العملات';

  @override
  String get transactionsEditCategory => 'التصنيف';

  @override
  String get transactionsEditChoose => 'اختار';

  @override
  String get transactionsEditMerchant => 'التاجر أو الشخص';

  @override
  String get transactionsEditAccount => 'الحساب';

  @override
  String get transactionsEditFrom => 'من حساب';

  @override
  String get transactionsEditTo => 'لحساب';

  @override
  String get transactionsEditWhichBalance => 'من أنهي رصيد؟';

  @override
  String get transactionsEditDate => 'إمتى';

  @override
  String get transactionsEditNote => 'ملاحظة';

  @override
  String get transactionsEditSameAccount => 'اختار حسابين مختلفين';

  @override
  String get transactionsEditFromShared =>
      'ده اللي فهمته من الرسالة اللي بعتها. راجعه واحفظ.';

  @override
  String get transactionsEditRawTitle => 'نص الرسالة';

  @override
  String ingestionReviewFilterAll(String n) {
    return 'الكل $n';
  }

  @override
  String get ingestionReviewFilterCategory => 'تصنيف';

  @override
  String get ingestionReviewFilterMessages => 'رسايل جديدة';

  @override
  String get ingestionReviewFilterTransfers => 'تحويلات';

  @override
  String ingestionReviewCatOut(String amount, String counterparty) {
    return '$amount لـ $counterparty';
  }

  @override
  String ingestionReviewCatIn(String amount, String counterparty) {
    return '$amount من $counterparty';
  }

  @override
  String ingestionReviewCatAt(String amount, String merchant) {
    return '$amount عند $merchant';
  }

  @override
  String get ingestionReviewCatQuestion => 'كانت إيه دي؟';

  @override
  String ingestionReviewRememberCounterparty(String counterparty) {
    return 'افتكر ده لأي تحويلة لـ $counterparty';
  }

  @override
  String ingestionReviewRememberMerchant(String merchant) {
    return 'افتكر ده لـ $merchant على طول';
  }

  @override
  String ingestionReviewCategorized(String category) {
    return 'اتحطت في $category';
  }

  @override
  String get ingestionReviewNewBank => 'بنك جديد';

  @override
  String ingestionReviewGenFrom(String sender) {
    return 'من $sender';
  }

  @override
  String ingestionReviewGenGuessOut(String amount, String merchant) {
    return 'توقعنا: $amount عند $merchant';
  }

  @override
  String ingestionReviewGenGuessNoMerchant(String amount) {
    return 'توقعنا: $amount';
  }

  @override
  String ingestionReviewGenGuessIn(String amount) {
    return 'توقعنا: $amount دخلوا';
  }

  @override
  String get ingestionReviewGenLowConfidence =>
      'مش متأكد أوي، بص عليها قبل ما أسجلها';

  @override
  String get ingestionReviewRequestBank => 'اطلب دعم البنك ده';

  @override
  String ingestionReviewUnreadTitle(String sender) {
    return 'رسالة من $sender مقدرتش أفهمها';
  }

  @override
  String get ingestionReviewUnreadShow => 'شوف الرسالة';

  @override
  String get ingestionReviewShowOriginal => 'شوف الرسالة الأصلية';

  @override
  String get ingestionReviewHideOriginal => 'اخفي الرسالة الأصلية';

  @override
  String get ingestionReviewKeep => 'احفظها';

  @override
  String get ingestionReviewKeepNoAmount => 'مش هينفع أحفظها: مفيش مبلغ';

  @override
  String get ingestionReviewKeepMissing =>
      'مش هينفع أحفظها: البنك أو النوع مش واضح';

  @override
  String get ingestionReviewUnreadEnter => 'اكتب التفاصيل';

  @override
  String ingestionReviewXferTitle(String amount, String card) {
    return '$amount في $card، تبع أنهي تحويلة؟';
  }

  @override
  String ingestionReviewXferOption(String amount, String card, String time) {
    return '$amount من $card · $time';
  }

  @override
  String get ingestionReviewXferNotMine => 'مش تحويلة مني';

  @override
  String get ingestionReviewSwipeAcceptA11y => 'وافق على الاقتراح';

  @override
  String get ingestionReviewSwipeDismissA11y => 'سيبها';

  @override
  String get ingestionReviewDismissed => 'اتشالت من المراجعة';

  @override
  String get ingestionReviewOldDueQuestion =>
      'ده كان تذكير بميعاد سداد، مش مصروف — نشيله؟';

  @override
  String get ingestionReviewOldDueRemove => 'شيله';

  @override
  String get ingestionReviewOldDueKeep => 'خليه';

  @override
  String get ingestionReviewOldDueRemoved => 'شلناه من مصاريفك';

  @override
  String get ingestionReviewOldDueAlreadyHandled =>
      'اتعامل معاها قبل كده، مفيش حاجة تتعمل هنا';

  @override
  String get ingestionReviewOldDueKept => 'تمام، هيفضل زي ما هو';

  @override
  String ingestionReviewExchangeJumpQuestion(String currency, String amount) {
    return 'غيّرت عملة؟ رصيدك بالـ$currency زاد حوالي $amount ومشفناش فلوس داخلة.';
  }

  @override
  String get ingestionReviewExchangeJumpYes => 'أيوه، سجلها';

  @override
  String get ingestionReviewExchangeJumpNo => 'لأ';

  @override
  String get ingestionReviewEmptyTitle => 'كله تمام! مفيش حاجة مستنية رأيك ✨';

  @override
  String ingestionReviewHeaderTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n رسالة محتاجين نظرة',
      many: '$n رسالة محتاجين نظرة',
      few: '$n رسايل محتاجين نظرة',
      two: 'رسالتين محتاجين نظرة',
      one: 'رسالة واحدة محتاجة نظرة',
    );
    return '$_temp0';
  }

  @override
  String get ingestionReviewHeaderHelper =>
      'اسحب عشان تقبل أو تشيل، أو دوس على الكارت وظبّطه.';

  @override
  String ingestionAlwaysSenderTitle(String sender) {
    return 'أقرا رسايل $sender على طول؟';
  }

  @override
  String ingestionAlwaysSenderBody(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'هتفضل توصلك هنا للمراجعة لحد ما تأكد $n رسالة منه، وبعد كده هسجلها لوحدي.',
      many:
          'هتفضل توصلك هنا للمراجعة لحد ما تأكد $n رسالة منه، وبعد كده هسجلها لوحدي.',
      few:
          'هتفضل توصلك هنا للمراجعة لحد ما تأكد $n رسايل منه، وبعد كده هسجلها لوحدي.',
      two: 'هتفضل توصلك هنا للمراجعة لحد ما تأكد رسالتين منه، وبعد كده هسجلها لوحدي.',
      one: 'هتفضل توصلك هنا للمراجعة لحد ما تأكد رسالة واحدة منه، وبعد كده هسجلها لوحدي.',
      zero: 'من هنا ورايح هسجل رسايله لوحدي.',
    );
    return '$_temp0';
  }

  @override
  String get ingestionAlwaysSenderYes => 'أيوه، على طول';

  @override
  String get ingestionRequestBankTitle => 'اطلب دعم بنكك';

  @override
  String get ingestionRequestBankName => 'اسم البنك';

  @override
  String get ingestionRequestBankCountry => 'البلد';

  @override
  String get ingestionRequestBankChannel => 'تنبيهاته بتوصل إزاي؟';

  @override
  String get ingestionRequestBankPrivacy =>
      'هنبعت اسم البنك وبلده ونوع التنبيه بس. عمرنا ما هنبعت الرسالة نفسها.';

  @override
  String get ingestionRequestBankSent => 'وصل طلبك ✓ شكراً!';

  @override
  String get ingestionRequestBankFailed =>
      'مقدرتش أبعته دلوقتي. حفظته، وتقدر تبعته تاني بعدين.';

  @override
  String ingestionRequestBankNameLength(String max, String min) {
    return 'اسم البنك لازم يكون من $min لـ $max حرف';
  }

  @override
  String get ingestionRequestBankCountryRequired => 'اختار البلد';

  @override
  String get transfersSplitTitle => 'تقسيم العزومة';

  @override
  String transfersSplitHeader(String amount, String merchant) {
    return '$merchant · $amount';
  }

  @override
  String get transfersSplitPeople => 'الناس';

  @override
  String get transfersSplitAddPerson => 'ضيف حد';

  @override
  String get transfersSplitPersonHint => 'الاسم';

  @override
  String transfersSplitShareA11y(String name) {
    return 'نصيب $name';
  }

  @override
  String transfersSplitRemovePerson(String name) {
    return 'شيل $name';
  }

  @override
  String get transfersSplitEqual => 'قسّم بالتساوي';

  @override
  String get transfersSplitPaidBack => 'رجع';

  @override
  String get transfersSplitWaiting => 'مستني';

  @override
  String transfersSplitPaidDetail(String amount, String date, String source) {
    return '$amount · $source · $date';
  }

  @override
  String get transfersSplitYourShare => 'دفعت إنت فعلاً';

  @override
  String get transfersSplitSuggestions => 'اقتراحات';

  @override
  String transfersSplitSuggestion(String amount, String date, String person) {
    return '$amount من $person · $date، من العزومة دي؟';
  }

  @override
  String get transfersSplitUnassign => 'شيلها من العزومة دي';

  @override
  String get transfersSplitUnassigned => 'اتشالت، ورجعت تتحسب دخل عادي';

  @override
  String get transfersSplitSaved => 'اتحفظ التقسيم ✓';

  @override
  String transfersAssignHeader(String amount, String person) {
    return '$amount من $person';
  }

  @override
  String get transfersAssignTitle => 'وزّعها على مصاريف';

  @override
  String get transfersAssignSearch => 'دوّر في المصاريف الأخيرة';

  @override
  String transfersAssignUnassigned(String amount) {
    return 'مش متوزع: $amount، هيفضل دخل';
  }

  @override
  String transfersAssignEmpty(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مفيش مصاريف في آخر $n يوم',
      many: 'مفيش مصاريف في آخر $n يوم',
      few: 'مفيش مصاريف في آخر $n أيام',
      two: 'مفيش مصاريف في آخر يومين',
      one: 'مفيش مصاريف من امبارح',
    );
    return '$_temp0';
  }

  @override
  String get transfersAssignSearchAll => 'دوّر في كل المصاريف';

  @override
  String get transfersAssignSaved => 'اتوزعت ✓';

  @override
  String get transfersSplitErrorShareZero => 'كل نصيب لازم يكون أكبر من صفر';

  @override
  String get transfersSplitErrorSharesExceed => 'مجموع الأنصبة أكبر من المصروف';

  @override
  String get transfersAssignErrorExceedsIncoming =>
      'وزعت أكتر من المبلغ اللي جالك';

  @override
  String get transfersAssignErrorExceedsExpense =>
      'الفلوس الراجعة أكتر من المصروف نفسه';

  @override
  String get transfersSplitErrorCurrency => 'عملة مختلفة، مينفعش تربطهم';

  @override
  String get transfersLinkTitle => 'ربط تحويلة لنفسي';

  @override
  String transfersLinkSource(String amount, String card, String date) {
    return '$amount · $card · $date';
  }

  @override
  String get transfersLinkPick => 'اختار الحركة اللي تقابلها';

  @override
  String transfersLinkAfterMinutes(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعدها بـ $n دقيقة',
      many: 'بعدها بـ $n دقيقة',
      few: 'بعدها بـ $n دقايق',
      two: 'بعدها بدقيقتين',
      one: 'بعدها بدقيقة',
      zero: 'في نفس الدقيقة',
    );
    return '$_temp0';
  }

  @override
  String transfersLinkBeforeMinutes(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبلها بـ $n دقيقة',
      many: 'قبلها بـ $n دقيقة',
      few: 'قبلها بـ $n دقايق',
      two: 'قبلها بدقيقتين',
      one: 'قبلها بدقيقة',
      zero: 'في نفس الدقيقة',
    );
    return '$_temp0';
  }

  @override
  String transfersLinkAfterHours(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعدها بـ $n ساعة',
      many: 'بعدها بـ $n ساعة',
      few: 'بعدها بـ $n ساعات',
      two: 'بعدها بساعتين',
      one: 'بعدها بساعة',
    );
    return '$_temp0';
  }

  @override
  String transfersLinkBeforeHours(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبلها بـ $n ساعة',
      many: 'قبلها بـ $n ساعة',
      few: 'قبلها بـ $n ساعات',
      two: 'قبلها بساعتين',
      one: 'قبلها بساعة',
    );
    return '$_temp0';
  }

  @override
  String transfersLinkAfterDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعدها بـ $n يوم',
      many: 'بعدها بـ $n يوم',
      few: 'بعدها بـ $n أيام',
      two: 'بعدها بيومين',
      one: 'بعدها بيوم',
      zero: 'في نفس اليوم',
    );
    return '$_temp0';
  }

  @override
  String transfersLinkBeforeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبلها بـ $n يوم',
      many: 'قبلها بـ $n يوم',
      few: 'قبلها بـ $n أيام',
      two: 'قبلها بيومين',
      one: 'قبلها بيوم',
      zero: 'في نفس اليوم',
    );
    return '$_temp0';
  }

  @override
  String transfersLinkImpliedRate(String fromCurrency, String rate) {
    return 'سعر التحويل ≈ $rate لكل $fromCurrency';
  }

  @override
  String get transfersLinkLinked => 'اتربطوا ✓ ومش هيتحسبوا مصروف';

  @override
  String get transfersLinkEmptyTitle => 'ملقيتش حركة تقابلها';

  @override
  String get transfersLinkEmptyBody =>
      'ممكن البنك التاني مش بيبعت رسايل. تقدر تعلّمها تحويلة لنفسك برضه، ومش هتتحسب مصروف.';

  @override
  String get transfersLinkMarkAnyway => 'علّمها تحويلة لنفسي';

  @override
  String get transfersLinkErrorAmounts => 'المبلغين لازم يكونوا زي بعض';

  @override
  String get transfersLinkErrorAccount => 'اختار حساب تاني';

  @override
  String get transfersLinkErrorDirection => 'لازم واحدة خارجة وواحدة داخلة';

  @override
  String get accountsOverviewTitle => 'فلوسي';

  @override
  String get accountsOverviewAdd => 'ضيف';

  @override
  String get accountsOverviewAddAccount => 'كارت أو حساب';

  @override
  String get accountsOverviewAddAsset => 'أصل (دهب، شهادة…)';

  @override
  String get accountsOverviewNetWorth => 'اللي حيلتك كله';

  @override
  String get accountsOverviewOtherCurrenciesA11y => 'عملات تانية';

  @override
  String get accountsOverviewAccountsTitle => 'كروتك وحساباتك';

  @override
  String get accountsGroupBank => 'حسابات وكروت ديبت';

  @override
  String get accountsGroupCredit => 'كروت كريدت وتقسيط';

  @override
  String get accountsGroupWallets => 'محافظ وكروت مسبقة الدفع';

  @override
  String get accountsGroupCash => 'كاش';

  @override
  String get accountsGroupToggle => 'رتّب حسب النوع';

  @override
  String accountsOverviewUsedOf(String used, String limit) {
    return 'مستخدم $used من $limit';
  }

  @override
  String accountsOverviewUsedBarA11y(String percent) {
    return 'مستخدم $percent من الليميت';
  }

  @override
  String accountsOverviewDueOn(String date) {
    return 'السداد $date';
  }

  @override
  String accountsTypeCurrency(String type, String currency) {
    return '$type · $currency';
  }

  @override
  String get accountsOverviewCompare => 'قارن';

  @override
  String accountsOverviewAsOf(String when) {
    return 'آخر تحديث $when';
  }

  @override
  String accountsOverviewCreditAvailable(String limit) {
    return 'متاح من $limit';
  }

  @override
  String accountsOverviewMoreCurrencies(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وكمان $n عملة',
      many: 'وكمان $n عملة',
      few: 'وكمان $n عملات',
      two: 'وكمان عملتين',
      one: 'وكمان عملة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get accountsOverviewCashSub => 'بإيدك وبصوتك';

  @override
  String get accountsOverviewNotTracked => 'مش متتبع';

  @override
  String get accountsOverviewHiddenEntry => 'الحسابات المخفية';

  @override
  String get accountsOverviewAssetsTitle => 'دهبك وشهاداتك';

  @override
  String get accountsOverviewPrices => 'الأسعار';

  @override
  String get accountsOverviewAssetsLocked =>
      'تابع دهبك وشهاداتك وكل أصولك في مكان واحد';

  @override
  String get accountsOverviewZakah => 'الزكاة';

  @override
  String get accountsOverviewEmptyTitle =>
      'الحسابات بتظهر لوحدها من رسايل البنك';

  @override
  String get accountsOverviewEmptyAdd => 'ضيف حساب بإيدك';

  @override
  String get accountsAddTypeTitle => 'تضيف إيه؟';

  @override
  String get accountsAddTypeInfo =>
      'الكروت بتتضاف لوحدها أول ما توصل رسالة. ضيف بإيدك لو لسه مفيش رسايل.';

  @override
  String get accountsAddTypeCredit => 'كريدت كارد';

  @override
  String get accountsAddTypeCreditSub => 'الليميت وميعاد السداد';

  @override
  String get accountsAddTypeDebit => 'كارت ديبت / حساب بنك';

  @override
  String get accountsAddTypeDebitSub => 'مرتب ومصاريف';

  @override
  String get accountsAddTypeWallet => 'محفظة';

  @override
  String get accountsAddTypeWalletSub => 'فودافون كاش، أورانج كاش، إي آند كاش';

  @override
  String get accountsAddTypeMulti => 'حساب بأكتر من عملة';

  @override
  String get accountsAddTypeMultiSub => 'Wise، Revolut، Payoneer';

  @override
  String get accountsAddTypeBnpl => 'تقسيط';

  @override
  String get accountsAddTypeBnplSub => 'فاليو، سيمبل، كونتكت';

  @override
  String get accountsAddBankTitle => 'من أنهي بنك؟';

  @override
  String get accountsAddBankSearch => 'دوّر على بنك…';

  @override
  String get accountsAddBankEgypt => 'بنوك مصر';

  @override
  String get accountsAddBankAbroad => 'بنوك برّه وأونلاين';

  @override
  String get accountsAddBankNotListed => 'بنكي مش موجود';

  @override
  String get accountsAddBankNotListedSub =>
      'ضيفه باسمه، وزغلول هيحاول يفهم رسايله';

  @override
  String get accountsAddBankNoResults => 'مفيش بنك بالاسم ده';

  @override
  String get accountsAddBankRequired => 'اختار بنك';

  @override
  String get accountsAddedTitle => 'الكارت اتضاف! ✨';

  @override
  String accountsAddedDueDay(String day) {
    return 'السداد يوم $day كل شهر';
  }

  @override
  String get accountsAddedWaitingBalance =>
      'هيتحدث مع أول رسالة فيها الرصيد المتاح';

  @override
  String accountsAddedEmptyBody(String bank, String last4) {
    return 'أول ما توصلك رسالة من $bank على $last4 هتظهر هنا لوحدها.';
  }

  @override
  String get accountsAddedImport => 'ضيف كشف حساب الكارت';

  @override
  String get accountsAddedImportSub => 'PDF من تطبيق البنك';

  @override
  String get accountsAddedManual => 'سجّل حركة بإيدك';

  @override
  String get accountsAddedManualSub => 'على الكارت ده';

  @override
  String get accountsDetailAvailable => 'فاضل في الكارت';

  @override
  String accountsDetailAvailableOf(String available, String limit) {
    return '$available من $limit';
  }

  @override
  String accountsDetailLimitUsed(String percent) {
    return 'مستخدم $percent من الليميت';
  }

  @override
  String get accountsDetailBalance => 'الرصيد';

  @override
  String accountsDetailAsOf(String when) {
    return 'آخر تحديث $when';
  }

  @override
  String get accountsDetailBalanceUnknown => 'هيظهر مع أول رسالة فيها رصيد';

  @override
  String get accountsLinkTitle => 'الحساب المربوط';

  @override
  String get accountsLinkNone => 'الكارت ده مش مربوط بحساب';

  @override
  String get accountsLinkPick => 'اربطه بحساب';

  @override
  String get accountsLinkChange => 'غيّر';

  @override
  String get accountsLinkUnlink => 'فك الربط';

  @override
  String accountsLinkSuggest(String account) {
    return 'الكارت ده على حسابك في $account؟';
  }

  @override
  String get accountsLinkSuggestYes => 'أيوه، اربطه';

  @override
  String get accountsLinkSheetTitle => 'الكارت ده بيصرف من أنهي حساب؟';

  @override
  String get accountsLinkSheetHint =>
      'صرف الكارت والرصيد اللي في رسايله هيتحسبوا على الحساب ده. مش هنربط حاجة من غير ما تختار.';

  @override
  String get accountsLinkNoTargets =>
      'ضيف حساب البنك الأول، وبعدين اربط الكارت بيه.';

  @override
  String accountsLinkBalanceOn(String account) {
    return 'الرصيد على حساب $account';
  }

  @override
  String get accountsLinkUnlinkTitle => 'تفك ربط الكارت؟';

  @override
  String get accountsLinkUnlinkBody =>
      'اللي فات هيفضل زي ما هو. من دلوقتي صرف الكارت هيتحسب على الكارت لوحده، ورصيد الحساب مش هيتغير.';

  @override
  String get accountsLinkFailed => 'معرفناش نحفظ الربط، جرّب تاني.';

  @override
  String get accountsLinkBlocked =>
      'الكارت ده مربوط بحساب، والتغيير ده هيفك الربط. فك ربط الكارت الأول وبعدين جرّب تاني.';

  @override
  String get accountsCardsOnAccount => 'الكروت على الحساب ده';

  @override
  String get accountsMonthTitle => 'الشهر ده';

  @override
  String get accountsMonthIn => 'داخل';

  @override
  String get accountsMonthOut => 'خارج';

  @override
  String get accountsMonthLeft => 'فاضل';

  @override
  String get accountsCardsDrawFrom => 'بتسحب من الحساب ده';

  @override
  String accountsCurrencyGroup(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'EGP': 'بالجنيه',
      'USD': 'بالدولار',
      'EUR': 'باليورو',
      'other': 'بـ$code',
    });
    return '$_temp0';
  }

  @override
  String accountsCurrencyIs(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'EGP': 'بالجنيه',
      'USD': 'بالدولار',
      'EUR': 'باليورو',
      'other': 'بـ$code',
    });
    return '$_temp0';
  }

  @override
  String accountsLinkCurrencyMismatch(String card, String account) {
    return 'الكارت ده $card والحساب $account';
  }

  @override
  String get accountsOverviewAddOtherCurrency => 'ضيف حساب أو كارت بعملة تانية';

  @override
  String get accountsSetCurrentAmount => 'حط المبلغ اللي في الحساب دلوقتي';

  @override
  String accountsOverviewLinkedTo(String account) {
    return 'كارت على $account';
  }

  @override
  String accountsDetailDue(String date) {
    return 'ميعاد السداد $date';
  }

  @override
  String get accountsDetailSpent => 'صرفت';

  @override
  String get accountsDetailDonutA11y => 'توزيع الصرف على التصنيفات';

  @override
  String get accountsDetailTopMerchants => 'أكتر أماكن صرفت فيها';

  @override
  String get accountsDetailTrend => 'الصرف شهر بشهر';

  @override
  String get accountsDetailIncomeRefunds => 'دخل ومرتجعات';

  @override
  String get accountsDetailRecent => 'آخر الحركات';

  @override
  String get accountsDetailAllTransactions => 'كل حركات الكارت';

  @override
  String get accountsDetailCapture => 'زغلول بيقرا إيه';

  @override
  String get accountsDetailMenuCapture => 'زغلول يقرا إيه من الكارت';

  @override
  String get accountsDetailMenuMerge => 'ادمجه مع كارت تاني';

  @override
  String get accountsDetailMenuHide => 'اخفي الحساب';

  @override
  String get accountsDetailEmpty => 'مفيش صرف على الكارت ده في الفترة دي';

  @override
  String accountsDetailIgnoredBanner(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'مش متتبع: الرسايل وApple Pay مقفولين للكارت ده',
      'other': 'مش متتبع: الرسايل والإشعارات مقفولة للكارت ده',
    });
    return '$_temp0';
  }

  @override
  String get accountsDetailTrackAgain => 'تابعه تاني';

  @override
  String get accountsDetailExcludedBanner =>
      'الحساب ده مش بيتحسب: حركاته مش داخلة في أرقامك ولا ميزانيتك ولا شارتاتك.';

  @override
  String get accountsDetailInclude => 'ده بتاعي';

  @override
  String get accountsCompareTitle => 'مقارنة الكروت';

  @override
  String get accountsCompareTotal => 'الإجمالي';

  @override
  String get accountsCompareChoose => 'اختار الكروت';

  @override
  String accountsCompareMax(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تقدر تختار لحد $n كارت',
      many: 'تقدر تختار لحد $n كارت',
      few: 'تقدر تختار لحد $n كروت',
      two: 'تقدر تختار لحد كارتين',
      one: 'تقدر تختار كارت واحد',
    );
    return '$_temp0';
  }

  @override
  String get accountsCompareOtherCurrency =>
      'الكروت اللي بعملة تانية بتظهر لما تختار عملتها';

  @override
  String get accountsCompareEmpty =>
      'المقارنة محتاجة كارتين على الأقل فيهم صرف';

  @override
  String accountsCompareCellA11y(String amount, String card, String category) {
    return '$category، $card: $amount';
  }

  @override
  String get accountsEditTitleEdit => 'تفاصيل الكارت';

  @override
  String get accountsEditTitleNew => 'كارت جديد';

  @override
  String get accountsEditName => 'اسم الكارت';

  @override
  String get accountsEditBank => 'البنك';

  @override
  String get accountsEditBankAuto => 'اتعرف من الرسايل';

  @override
  String get accountsEditLast4 => 'آخر أربع أرقام';

  @override
  String accountsEditLast4Hint(String sample) {
    return 'في الرسالة بيبان كده: «$sample»، عشان زغلول يعرف الكارت.';
  }

  @override
  String get accountsEditType => 'النوع';

  @override
  String get accountsEditCurrency => 'العملة';

  @override
  String get accountsEditBalances => 'الأرصدة';

  @override
  String get accountsEditAddCurrency => 'ضيف عملة';

  @override
  String get accountsEditLimit => 'الليميت';

  @override
  String get accountsEditDueDay => 'يوم السداد';

  @override
  String accountsEditDueReminder(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'هفكرك قبل ميعاد السداد بـ $n يوم.',
      many: 'هفكرك قبل ميعاد السداد بـ $n يوم.',
      few: 'هفكرك قبل ميعاد السداد بـ $n أيام.',
      two: 'هفكرك قبل ميعاد السداد بيومين.',
      one: 'هفكرك قبل ميعاد السداد بيوم.',
      zero: 'هفكرك يوم السداد نفسه.',
    );
    return '$_temp0';
  }

  @override
  String get accountsEditCaptureTitle => 'زغلول يقرا إيه من الكارت ده؟';

  @override
  String get accountsEditCaptureLink => 'زغلول بيقرا إيه';

  @override
  String get accountsEditMerge => 'ادمجه مع كارت تاني';

  @override
  String get accountsEditHide => 'اخفي الحساب ده';

  @override
  String get accountsEditHideHint =>
      'مش هيظهر في القوايم، وحركاته مش هتتحسب في الأرقام والميزانية والشارتات. اقفل الزرار ده وهترجع تتحسب.';

  @override
  String get accountsEditHidden => 'الحساب اتخفى. حركاته مش بتتحسب دلوقتي.';

  @override
  String get accountReviewTitle => 'راجع حساباتك وكروتك';

  @override
  String accountReviewProgress(String current, String total) {
    return '$current من $total';
  }

  @override
  String get accountReviewIntro =>
      'ده اللي لقيته في رسايلك. راجعه معايا في ثواني.';

  @override
  String accountReviewActivity(int count, String n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حركة · آخر واحدة $date',
      many: '$n حركة · آخر واحدة $date',
      few: '$n حركات · آخر واحدة $date',
      two: 'حركتين · آخر واحدة $date',
      one: 'حركة واحدة · آخر واحدة $date',
      zero: 'لسه مفيش حركات',
    );
    return '$_temp0';
  }

  @override
  String get accountReviewTypeLabel => 'النوع';

  @override
  String get accountReviewCurrencyLabel => 'العملة';

  @override
  String get accountReviewCurrencyEgp => 'جنيه';

  @override
  String get accountReviewCurrencyUsd => 'دولار';

  @override
  String get accountReviewCurrencyOther => 'عملة تانية';

  @override
  String get accountReviewCurrencyPickTitle => 'اختار العملة';

  @override
  String get accountReviewCurrencyLocked =>
      'العملة مقفولة هنا لأن الحساب ليه حد ائتماني أو مربوط بكارت.';

  @override
  String accountReviewForeignNote(String cur) {
    String _temp0 = intl.Intl.selectLogic(cur, {
      'USD': 'بالدولار',
      'EUR': 'باليورو',
      'other': 'بعملة تانية',
    });
    return 'مشترياته $_temp0 هتتحسب بالجنيه لأن الكارت جنيه.';
  }

  @override
  String get accountReviewLinkTitle => 'الكارت ده بيصرف من أنهي حساب؟';

  @override
  String get accountReviewLinkNone => 'مش مربوط';

  @override
  String get accountReviewLinkSuggested => 'مقترح';

  @override
  String get accountReviewLinkHint =>
      'مش هنربطه غير لما تختار وتدوس «تمام، اللي بعده».';

  @override
  String get accountReviewNameLabel => 'الاسم';

  @override
  String get accountReviewNameError => 'اكتب اسم للحساب.';

  @override
  String get accountReviewNext => 'تمام، اللي بعده';

  @override
  String get accountReviewFinish => 'تمام، خلصت';

  @override
  String get accountReviewNotMine => 'ده مش بتاعي';

  @override
  String get accountReviewNotMineDone =>
      'تمام، مش هنحسب معاملات الكارت ده في مصاريفك. تقدر ترجعه من الحسابات.';

  @override
  String get accountReviewSaveFailed =>
      'مقدرتش أحفظ. جرّب تاني، واللي كتبته لسه موجود.';

  @override
  String get accountReviewCurrencyBlocked =>
      'مينفعش تغيّر عملة الحساب ده لأنه ليه حد ائتمان أو متربط بكارت.';

  @override
  String get accountReviewCurrencyMismatch =>
      'الكارت والحساب اللي بيصرف منه لازم يكونوا بنفس العملة.';

  @override
  String get accountReviewGone =>
      'الحساب ده مبقاش موجود (اتدمج أو اتشال). كمّل على اللي بعده.';

  @override
  String get accountReviewLinkedBlocked =>
      'الحساب ده مربوط بكارت. فك الربط الأول وبعدين غيّر النوع.';

  @override
  String get accountReviewCurrencyConfirmTitle => 'نغيّر العملة؟';

  @override
  String accountReviewCurrencyConfirmBody(String from, String to) {
    return 'حركاته القديمة هتفضل بـ$from زي ما هي، ومفيش حاجة هتتحوّل. من دلوقتي الحساب ده بيتحسب بـ$to.';
  }

  @override
  String get accountReviewCurrencyConfirmYes => 'أيوه، غيّر';

  @override
  String get accountReviewDoneTitle => 'خلصنا!';

  @override
  String get accountReviewDoneBody => 'كل حساباتك وكروتك اتراجعت.';

  @override
  String accountReviewBanner(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فيه $n حساب وكارت محتاجين مراجعة',
      many: 'فيه $n حساب وكارت محتاجين مراجعة',
      few: 'فيه $n حسابات وكروت محتاجة مراجعة',
      two: 'فيه حسابين أو كروتين محتاجين مراجعة',
      one: 'فيه حساب أو كارت محتاج مراجعة',
    );
    return '$_temp0';
  }

  @override
  String get accountReviewBannerAction => 'راجعهم';

  @override
  String get accountReviewHomeTip =>
      'لقيت حسابات وكروت جديدة. تراجعهم معايا واحد واحد؟';

  @override
  String get accountReviewScanButton => 'راجع حساباتك واحد واحد';

  @override
  String get accountsEditDuplicate => 'الكارت ده موجود، افتحه؟';

  @override
  String get accountsEditOpenExisting => 'افتحه';

  @override
  String get accountsEditErrorLimit => 'الليميت ميكونش بالسالب';

  @override
  String accountsEditErrorDueDay(String max, String min) {
    return 'اختار يوم من $min لـ $max';
  }

  @override
  String get accountsEditSaved => 'اتحفظ ✓';

  @override
  String get savedToastTitle => 'اتسجلت!';

  @override
  String savedToastBudgetLeft(String category, String amount) {
    return 'فاضلك في $category $amount';
  }

  @override
  String get accountsMergePickTitle => 'تدمجه مع أنهي كارت؟';

  @override
  String accountsMergeConfirmTitle(
    int count,
    String fromCard,
    String n,
    String toCard,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تنقل $n حركة من $fromCard لـ $toCard؟',
      many: 'تنقل $n حركة من $fromCard لـ $toCard؟',
      few: 'تنقل $n حركات من $fromCard لـ $toCard؟',
      two: 'تنقل حركتين من $fromCard لـ $toCard؟',
      one: 'تنقل حركة واحدة من $fromCard لـ $toCard؟',
      zero: 'تدمج $fromCard في $toCard؟',
    );
    return '$_temp0';
  }

  @override
  String get accountsMergeConfirmBody => 'الكارتين هيبقوا كارت واحد.';

  @override
  String get accountsMergeCopyCapture => 'انقل إعدادات القراية كمان';

  @override
  String get accountsMergeConfirm => 'ادمج';

  @override
  String get accountsMergeDifferentBank =>
      'الكارتين من بنكين مختلفين. متأكد إنهم نفس الكارت؟';

  @override
  String get accountsMergeDifferentBankConfirm => 'أيوه، ادمج';

  @override
  String get accountsMergeErrorSelf => 'مينفعش تدمج الكارت في نفسه';

  @override
  String get accountsMergeDone => 'اتدمجوا ✓';

  @override
  String get captureSettingsTitle => 'زغلول بيقرا منين';

  @override
  String get captureSettingsSources => 'المصادر';

  @override
  String get captureSettingsOn => 'شغال';

  @override
  String get captureSettingsOff => 'مقفول';

  @override
  String get captureSettingsActive => 'شغال';

  @override
  String get captureSettingsUnknown => 'لسه مش متأكدين';

  @override
  String get captureSettingsSmsIos => 'عن طريق الاختصارات';

  @override
  String get captureSettingsCheckSetup => 'اتأكد من الإعداد';

  @override
  String get captureSettingsShare => 'ابعت أو الزق رسالة';

  @override
  String get captureSettingsNotTracked => 'مش متتبعين';

  @override
  String get captureSettingsNotTrackedEmpty => 'كل كروتك متتبعة';

  @override
  String captureSettingsIgnoredChannels(String channels) {
    return '$channels مقفولة';
  }

  @override
  String get captureSettingsAddIgnore => 'متتابعش كارت أو بنك';

  @override
  String get captureSettingsTools => 'أدوات';

  @override
  String get captureSettingsRescan => 'دوّر في الرسايل القديمة تاني';

  @override
  String get captureSettingsBanks => 'البنوك اللي زغلول بيفهمها';

  @override
  String get captureSettingsRequestBank => 'اطلب دعم بنكك';

  @override
  String get captureSettingsTemplates => 'قوالب رسايل خاصة بيك';

  @override
  String get captureSettingsUnreadable =>
      'في رسايل مقدرتش أقراها. دوّر في الرسايل تاني عشان ميفوتكش حاجة.';

  @override
  String get captureIgnoreTitle => 'متتابعش كارت أو بنك';

  @override
  String get captureIgnoreBank => 'البنك';

  @override
  String get captureIgnoreLast4 => 'آخر أربع أرقام (اختياري)';

  @override
  String get captureIgnoreLast4Hint => 'سيبه فاضي عشان تبطّل تتابع البنك كله';

  @override
  String get captureIgnoreChannels => 'متقراش من:';

  @override
  String get captureIgnorePrivacy =>
      'اللي تقفله، زغلول هيتجاهل رسايله ومش هيحفظ منها حاجة.';

  @override
  String get captureIgnoreErrorBank => 'اختار البنك';

  @override
  String get captureIgnoreErrorChannel => 'اختار مصدر واحد على الأقل';

  @override
  String get captureIgnoreErrorLast4 => 'سيبه فاضي أو اكتب أربع أرقام';

  @override
  String get captureIgnoreSaved => 'تمام، مش هتابعه';

  @override
  String get captureRescanTitle => 'دوّر في الرسايل القديمة';

  @override
  String get captureRescanDepth => 'لحد إمتى؟';

  @override
  String get captureRescanStart => 'ابدأ';

  @override
  String captureRescanRunning(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بدوّر… لقيت $n حركة جديدة',
      many: 'بدوّر… لقيت $n حركة جديدة',
      few: 'بدوّر… لقيت $n حركات جديدة',
      two: 'بدوّر… لقيت حركتين جداد',
      one: 'بدوّر… لقيت حركة جديدة',
      zero: 'بدوّر…',
    );
    return '$_temp0';
  }

  @override
  String get workingBirdA11y => 'زغلول شغال على الموضوع';

  @override
  String get workingBirdFailedA11y => 'زغلول بيقولك حصلت مشكلة';

  @override
  String captureRescanDone(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ضفت $n حركة جديدة ✓',
      many: 'ضفت $n حركة جديدة ✓',
      few: 'ضفت $n حركات جديدة ✓',
      two: 'ضفت حركتين جداد ✓',
      one: 'ضفت حركة جديدة ✓',
      zero: 'ملقيتش حركات جديدة ✓',
    );
    return '$_temp0';
  }

  @override
  String get captureRescanNoDuplicates => 'اللي اتسجل قبل كده مش هيتكرر';

  @override
  String captureRescanOfferTitle(String card) {
    return 'أدوّر في الرسايل القديمة على حركات $card؟';
  }

  @override
  String get captureRescanOfferBody =>
      'الرسايل اللي اتقفلت قبل كده متحفظتش، بس ممكن ألاقيها لسه في صندوق الرسايل.';

  @override
  String get captureRescanOfferYes => 'دوّر';

  @override
  String get captureBanksTitle => 'البنوك اللي زغلول بيفهمها';

  @override
  String get captureBanksSearch => 'دوّر على بنك…';

  @override
  String get captureBanksNoResults => 'مفيش بنك بالاسم ده';

  @override
  String captureBanksChannels(String channels) {
    return 'بيتسجل من: $channels';
  }

  @override
  String captureBanksIosNote(String bank) {
    return 'على الآيفون، $bank بيتسجل من Apple Pay والسكرين شوت، وكشوف الحساب مع جولد. الآيفون مش بيسمح لزغلول يقرا إشعارات التطبيقات التانية.';
  }

  @override
  String get captureShareHowTitle => 'إزاي تبعت رسالة لزغلول';

  @override
  String get captureShareHowStep1 => 'افتح رسالة البنك في تطبيق الرسايل';

  @override
  String get captureShareHowStep2 => 'دوس عليها شوية واختار «مشاركة» أو «نسخ»';

  @override
  String get captureShareHowStep3 => 'اختار زغلول، أو افتح زغلول والزقها';

  @override
  String get captureShareHowNote => 'هتشوفها قبل ما تتسجل.';

  @override
  String captureCardControlsTitle(String card) {
    return 'زغلول يقرا إيه من $card؟';
  }

  @override
  String get captureCardControlsSubtitle =>
      'اختار براحتك، وتقدر تغير في أي وقت';

  @override
  String get captureCardControlsSmsIos => 'عن طريق اختصارات الآيفون';

  @override
  String get captureCardControlsApplePaySub => 'الدفع بالموبايل';

  @override
  String get captureCardControlsInfo =>
      'لما تقفل حاجة هنا، رسايل الكارت ده هتتجاهل ومش هتتحفظ.';

  @override
  String captureStopTrackingTitle(String card) {
    return 'تبطّل تتابع $card؟';
  }

  @override
  String get captureStopTrackingExisting => 'الحركات اللي اتسجلت قبل كده:';

  @override
  String get captureStopTrackingKeep => 'سيبهم زي ما هم';

  @override
  String captureStopTrackingDelete(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'امسح الـ $n حركة',
      many: 'امسح الـ $n حركة',
      few: 'امسح الـ $n حركات',
      two: 'امسح الحركتين',
      one: 'امسح حركة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get captureStopTrackingConfirm => 'بطّل المتابعة';

  @override
  String captureStopTrackingDeleteTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمسح $n حركة نهائي؟',
      many: 'تمسح $n حركة نهائي؟',
      few: 'تمسح $n حركات نهائي؟',
      two: 'تمسح الحركتين نهائي؟',
      one: 'تمسح حركة واحدة نهائي؟',
    );
    return '$_temp0';
  }

  @override
  String get captureStopTrackingDeleteBody =>
      'مفيش رجوع. الحركات دي هتتمسح من الموبايل وكل الأرقام هتتحدث.';

  @override
  String get captureStopTrackingDeleteConfirm => 'امسح نهائي';

  @override
  String captureStopTrackingDone(String card) {
    return 'مش هتابع $card تاني';
  }

  @override
  String get commonActionTypeInstead => 'اكتبها بإيدك';

  @override
  String commonUnitGrams(String n) {
    return '$n جرام';
  }

  @override
  String commonUnitPerMonth(String amount) {
    return '$amount في الشهر';
  }

  @override
  String commonUnitPerYear(String amount) {
    return '$amount في السنة';
  }

  @override
  String commonUnitPerDay(String amount) {
    return '$amount في اليوم';
  }

  @override
  String commonUnitVisits(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n زيارة',
      many: '$n زيارة',
      few: '$n زيارات',
      two: 'زيارتين',
      one: 'زيارة واحدة',
    );
    return '$_temp0';
  }

  @override
  String commonUnitOrders(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n أوردر',
      many: '$n أوردر',
      few: '$n أوردرات',
      two: 'أوردرين',
      one: 'أوردر واحد',
    );
    return '$_temp0';
  }

  @override
  String get commonCadenceWeekly => 'كل أسبوع';

  @override
  String get commonCadenceMonthly => 'كل شهر';

  @override
  String get commonCadenceQuarterly => 'كل تلات شهور';

  @override
  String get commonCadenceSemiannual => 'كل ستة شهور';

  @override
  String get commonCadenceYearly => 'كل سنة';

  @override
  String get commonAssetTypeGold => 'دهب';

  @override
  String get commonAssetTypeCertificate => 'شهادة بنك';

  @override
  String get commonAssetTypeForeignCash => 'كاش بعملة';

  @override
  String get commonAssetTypeStocks => 'أسهم وصناديق';

  @override
  String get commonAssetTypeProperty => 'عقار';

  @override
  String get commonAssetTypeCar => 'عربية';

  @override
  String commonKaratLabel(String karat) {
    return 'عيار $karat';
  }

  @override
  String get commonKaratCoin => 'جنيه دهب';

  @override
  String get mascotTapLine9 => 'عايز تعرف فلوسك راحت فين؟ افتح الحسبة';

  @override
  String get mascotTapLine10 => 'أنا بحسب والدهب بيلمع، وإنت بتحوّش';

  @override
  String get paydaySheetTitle => 'وصل المرتب!';

  @override
  String paydaySheetAmount(String amount) {
    return '+$amount';
  }

  @override
  String paydaySheetPerDay(String perDay) {
    return 'زغلول حسبها: تقدر تصرف حوالي $perDay في اليوم لحد المرتب الجاي.';
  }

  @override
  String get paydaySheetPlan => 'خطّط الشهر';

  @override
  String get paydaySheetDone => 'تمام';

  @override
  String paydaySheetA11y(String amount) {
    return 'وصل المرتب، $amount';
  }

  @override
  String get mascotTipUseScan =>
      'عندك فاتورة ورق؟ صوّرها من زرار الإضافة وأنا أقرا المبلغ والمحل 📸';

  @override
  String get mascotTipUseShare =>
      'شفت إيصال أو سكرين شوت؟ شاركه لزغلول من قايمة المشاركة وأنا أكمّل';

  @override
  String get mascotTipUseSay =>
      'زهقت من الكتابة؟ دوس إضافة واختار «قول» واحكيلي صرفت إيه 🎤';

  @override
  String get mascotTipUseLinkCard =>
      'اربط كارت الخصم بحسابه، ومشترياتك بالكارت تتخصم من رصيد الحساب مرة واحدة';

  @override
  String get mascotTipUsePayday =>
      'قبضك مش أول الشهر؟ حدد يوم القبض وأنا أظبطلك الشهر على المرتب';

  @override
  String get mascotTipUseStatement =>
      'عندك كشف حساب من البنك؟ ضيفه وأنا أقراه وأرجّع الشهور اللي فاتت (CIB وNBE ومصر وQNB)';

  @override
  String get mascotTipUseReview =>
      'فيه حركات مستنية رأيك؟ في المراجعة تختار: سيبها، عدّل، أو تجاهل 👀';

  @override
  String get mascotTipUseSearchPerson =>
      'بتدوّر على تحويل إنستاباي؟ اكتب اسم الشخص في البحث وهتلاقيه';

  @override
  String get mascotTipUseHide =>
      'فيه حد جنبك؟ دوس على العين فوق وأخبّي الأرقام في ثانية 🙈';

  @override
  String get mascotTipUseBudget =>
      'حط ميزانية لكل تصنيف، وأنا أقولك فاضل منها كام';

  @override
  String get mascotTipUseSalary =>
      'سجّل مرتبك مرة، وأنا أعرف إمتى نزل وأحسب الشهر من يوم القبض';

  @override
  String get mascotTipUseAsk =>
      'اسألني من تبويب زغلول: «صرفت كام على الأكل الشهر ده؟» وأنا أجاوب';

  @override
  String get mascotTipUseDue =>
      'كارت ائتمان؟ قولي الحد وميعاد السداد وأنا أفكّرك قبلها بكام يوم';

  @override
  String get mascotTipUseInsights =>
      'عايز تعرف فلوسك بتروح فين؟ افتح «الحسبة» وشوف الشارتات 📊';

  @override
  String get mascotTipSmartAsk =>
      'اسألني بالمصري: «صرفت كام على الأكل الشهر ده؟» وهجاوبك من حركاتك على موبايلك';

  @override
  String get mascotTipSmartVoice =>
      'بفهم المصري! قول «دفعت مية وخمسين خضار وخمسة وأربعين قهوة» وأسجّلهم اتنين 🎤';

  @override
  String get mascotTipSmartSms =>
      'لما رسالة البنك توصلني بقراها وأسجل الحركة لوحدي، وبياناتك مابتطلعش من موبايلك';

  @override
  String get mascotTipSmartCategory =>
      'كل مرة بتغيّر تصنيف محل، أحفظها وأعملها لوحدي المرة الجاية';

  @override
  String get mascotTipSmartDue =>
      'لو رسالة الكارت فيها ميعاد سداد، أفكّرك قبله من غير ما تكتب حاجة';

  @override
  String get mascotTipSmartPayday =>
      'لما المرتب ينزل أعرفه وأظبط شهرك عليه، وأقولك مبروك 🎉';

  @override
  String get mascotTipSmartDuplicate =>
      'لو نفس الخصم جه مرتين في دقايق، أنبهك قبل ما يتحسب مرتين';

  @override
  String get mascotTipSmartReceipt =>
      'بقرا الفاتورة المصورة: المحل والمبلغ والتاريخ، وانت بس تتأكد 👌';

  @override
  String get mascotTipSmartInstapay =>
      'تحويلات إنستاباي بتظهر باسم الشخص، فتعرف مين خد وجاب من مين بسهولة';

  @override
  String get mascotTipSmartTransfer =>
      'لو نقلت فلوس من حساب لحساب تاني بتوعك، ببقى عارف إنها مش صرف 👌';

  @override
  String get mascotTipHabitCoffee =>
      'القهوة الصغيرة بتكبر في آخر الشهر. مش بقول حاجة، بس بحسب ☕';

  @override
  String get mascotTipHabitPigeon =>
      'أنا حمامة بحب الحبوب، وإنت بتحب الدليفري. كل واحد فينا له نقطة ضعف 😄';

  @override
  String get mascotTipHabitCheck =>
      'دقيقة في اليوم تبص فيها على صرفك، أحسن من ساعة في آخر الشهر';

  @override
  String get mascotTipHabitSale =>
      'الخصم الكبير مش توفير لو ماكنتش ناوي تشتري أصلاً 😉';

  @override
  String get mascotTipHabitSmall =>
      'القرش بيجيب القرش، والجنيه بيجيب ريشة جديدة لزغلول 🪶';

  @override
  String get mascotTipHabitWait =>
      'استنى يوم قبل أي حاجة نفسك فيها. لو لسه عايزها، ألف هنا 🛍️';

  @override
  String get mascotTipHabitTreat =>
      'مسموح تدلع نفسك، المهم يبقى بحساب وماحدش يزعل 😄';

  @override
  String get mascotTipHabitSubs =>
      'اشتراكات كتير في الشهر؟ بص عليها كل فترة، يمكن فيه واحد نسيته 👀';

  @override
  String get mascotTipShowMe => 'وريني';

  @override
  String get insightsTabsCharts => 'الشارتات';

  @override
  String get insightsTabsBudget => 'الميزانية';

  @override
  String get insightsTabsBills => 'الفواتير';

  @override
  String get insightsPeriodTitle => 'الفترة';

  @override
  String get insightsPeriodStart => 'من';

  @override
  String get insightsPeriodEnd => 'لحد';

  @override
  String insightsChartsContext(String cards, String currency, String period) {
    return '$cards · $currency · $period';
  }

  @override
  String get insightsChartsExplain => 'اشرحلي';

  @override
  String get insightsChartsLockedSub => 'شوف الشارت كله مع جولد';

  @override
  String get insightsChartsEmptyCycle => 'هيشتغل بعد أول شهر كامل';

  @override
  String get insightsChartsEmptyNetWorth =>
      'ضيف حسابات أو أصول علشان الشارت ده يشتغل';

  @override
  String get insightsChartsEmptyNetWorthAction => 'افتح فلوسي';

  @override
  String get insightsChartsEmptyFilter => 'مفيش بيانات للفلتر ده في الفترة دي';

  @override
  String get insightsChartsCardError => 'الشارت ده مفتحش. باقي الشارتات تمام.';

  @override
  String get insightsChartsLoadingA11y => 'بحمّل الشارتات';

  @override
  String insightsChartsNetWorthNow(String amount) {
    return 'صافي ثروتك النهارده: $amount';
  }

  @override
  String get insightsChartsOtherSlice => 'تانية';

  @override
  String insightsCoveredEarlier(String amount) {
    return 'اتدفع من كاش اتسحب قبل كده: $amount';
  }

  @override
  String get insightsChartTitleCashFlow => 'الداخل والخارج';

  @override
  String get insightsChartTitleCategories => 'صرفت فين';

  @override
  String get insightsChartTitleBurnRate => 'سرعة الصرف لحد القبض';

  @override
  String get insightsChartTitleRule503020 => 'ميزان خمسين تلاتين عشرين';

  @override
  String get insightsChartTitleWeekPattern => 'إمتى بتصرف؟';

  @override
  String get insightsChartTitleMerchants => 'أكتر أماكن صرفت فيها';

  @override
  String get insightsChartTitleVsAverage => 'الشهر ده قصاد متوسط تلات شهور';

  @override
  String get insightsChartTitleInstallments => 'أقساطك في الستة شهور الجايين';

  @override
  String get insightsChartTitleSubscriptions => 'الاشتراكات في السنة كلها';

  @override
  String get insightsChartTitleCards => 'الصرف على كروتك ومحافظك';

  @override
  String get insightsChartTitleNetWorth => 'نمو اللي حيلتك كله';

  @override
  String get insightsChartTitleInflation => 'الغلاء على سلتك إنت';

  @override
  String get insightsLegendIncome => 'دخلك';

  @override
  String get insightsLegendSpent => 'صرفت';

  @override
  String get insightsLegendSaved => 'اللي اتحوش';

  @override
  String get insightsLegendActual => 'فعلي';

  @override
  String get insightsLegendIdeal => 'الخط المثالي';

  @override
  String get insightsLegendToday => 'النهارده';

  @override
  String get insightsLegendPayday => 'القبض';

  @override
  String get insightsLegendNeeds => 'أساسيات';

  @override
  String get insightsLegendWants => 'رفاهيات';

  @override
  String get insightsLegendSavings => 'تحويش';

  @override
  String get insightsLegendTarget => 'المثالي';

  @override
  String get insightsLegendAverage => 'متوسطك';

  @override
  String get insightsLegendThisCycle => 'الشهر ده';

  @override
  String get insightsLegendInstallments => 'أقساط';

  @override
  String get insightsLegendCardDues => 'كروت وجمعية';

  @override
  String get insightsLegendMonthly => 'في الشهر';

  @override
  String get insightsLegendYearly => 'في السنة';

  @override
  String get insightsLegendSupermarket => 'متوسط فاتورة السوبرماركت';

  @override
  String get insightsLegendDelivery => 'متوسط أوردر الدليفري';

  @override
  String insightsChartA11yCashFlow(String income, String spent, String saved) {
    return 'الداخل والخارج: دخلك $income، صرفت $spent، وحوشت $saved';
  }

  @override
  String insightsChartA11yCategories(
    String category,
    String amount,
    String percent,
  ) {
    return 'فلوسك راحت فين: $category الأكبر بـ $amount، يعني $percent';
  }

  @override
  String insightsChartA11yBurnRate(
    String spent,
    String budget,
    String cycleDay,
  ) {
    return 'سرعة الصرف: صرفت $spent من $budget في اليوم $cycleDay';
  }

  @override
  String insightsChartA11yRule503020(
    String needsPct,
    String wantsPct,
    String savingsPct,
  ) {
    return 'ميزان خمسين تلاتين عشرين: $needsPct أساسيات، $wantsPct رفاهيات، $savingsPct تحويش';
  }

  @override
  String insightsChartA11yWeekPattern(String peakDay, String amount) {
    return 'إمتى بتصرف: أعلى يوم $peakDay بمتوسط $amount';
  }

  @override
  String insightsChartA11yMerchants(String merchant, String amount) {
    return 'أكتر الأماكن: $merchant الأول بـ $amount';
  }

  @override
  String insightsChartA11yVsAverage(String category, String percent) {
    return 'الشهر ده قصاد متوسطك: أكبر زيادة في $category بـ $percent';
  }

  @override
  String insightsChartA11yInstallments(String sum) {
    return 'الأقساط: الشهر ده $sum';
  }

  @override
  String insightsChartA11ySubscriptions(String monthly, String yearly) {
    return 'الاشتراكات: $monthly في الشهر، يعني $yearly في السنة';
  }

  @override
  String insightsChartA11yCards(String card, String percent) {
    return 'الكروت: $card الأكبر بـ $percent من الصرف';
  }

  @override
  String insightsChartA11yNetWorth(String startAmount, String endAmount) {
    return 'اللي حيلتك كله: من $startAmount لـ $endAmount';
  }

  @override
  String insightsChartA11yInflation(String startAmount, String endAmount) {
    return 'الغلاء: فاتورة السوبرماركت من $startAmount لـ $endAmount';
  }

  @override
  String insightsChartDetailLegendRowA11y(
    String category,
    String amount,
    String percent,
  ) {
    return '$category: $amount، $percent. اضغط تشوف الحركات';
  }

  @override
  String insightsChartDetailCardRowA11y(String card, String amount) {
    return '$card: $amount. اضغط تفتح الكارت';
  }

  @override
  String get insightsChartDetailTypingA11y => 'زغلول بيكتب';

  @override
  String get insightsChartDetailTipLabel => 'نصيحة';

  @override
  String get insightsChartDetailDeepLabel => 'تحليل أعمق';

  @override
  String get insightsChartDetailDeepUpsell =>
      'عايز تحليل أعمق؟ جولد بيقارن بالشهر اللي فات ويتوقع آخر الشهر.';

  @override
  String insightsChartDetailNeedsData(String need) {
    String _temp0 = intl.Intl.selectLogic(need, {
      'cycle': 'محتاج شهر كامل علشان أشرحلك الشارت ده',
      'months': 'محتاج تلات شهور علشان أقارنك بنفسك',
      'accounts': 'ضيف حسابات أو أصول وأنا أشرحلك',
      'installments': 'ضيف قسط أو التزام وأنا أشرحلك',
      'subscriptions': 'لسه مفيش اشتراكات. أول ما ألاقي واحد هشرحلك',
      'other': 'محتاج بيانات أكتر علشان أشرح الشارت ده',
    });
    return '$_temp0';
  }

  @override
  String get insightsChartDetailExplainFailed => 'معرفتش أشرح الشارت ده دلوقتي';

  @override
  String get insightsChartDetailLockedTitle => 'الشارت ده في جولد';

  @override
  String get insightsChartDetailLockedBody =>
      'اتفرج على شكله، وافتحه كله مع جولد';

  @override
  String insightsDeepProjection(String state, String projected) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'over': 'بالسرعة دي هتقفل الشهر على $projected، يعني فوق ميزانيتك',
      'other': 'بالسرعة دي هتقفل الشهر على $projected، يعني في حدود ميزانيتك',
    });
    return '$_temp0';
  }

  @override
  String insightsDeepDrivers(
    String merchant,
    String merchant2,
    String merchant3,
  ) {
    return 'أكتر التجار اللي ورا التغيير: $merchant و$merchant2 و$merchant3';
  }

  @override
  String insightsExplainCashFlowBasic(
    String state,
    String income,
    String spent,
    String gap,
    String saved,
    String percent,
    String now,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'short':
          'في $now دخلك $income وصرفت $spent، يعني صرفت أكتر من دخلك بـ $gap. خلينا نظبطها سوا.',
      'other':
          'في $now دخلك $income وصرفت $spent، يعني حوشت $saved. ده $percent من دخلك. الله ينور!',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainCashFlowTip(
    String state,
    String category,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'short':
          'لو قللت $category بـ $target الشهر الجاي، ده هيساعدك تقفل الفرق.',
      'other': 'حوّل $target على الأقل من الفايض ده للتحويش قبل ما يتصرف.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainCashFlowDeep(
    String trend,
    String delta,
    String now,
    String prev,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'صافي $now أحسن من $prev بـ $delta.',
      'down': 'صافي $now أقل من $prev بـ $delta.',
      'other': 'صافي $now زي $prev تقريباً.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainCashFlowDeepTip(String target, String yearly) {
    return 'ثبّت هدف تحوّش $target كل شهر، يعني $yearly في السنة.';
  }

  @override
  String insightsExplainCategoriesBasic(
    String category,
    String percent,
    String amount,
    String category2,
    String percent2,
  ) {
    return '$category واخد $percent من صرفك، يعني $amount. وبعده $category2 بـ $percent2.';
  }

  @override
  String insightsExplainCategoriesTip(String category, String target) {
    return 'حط سقف لـ$category أقل بـ $target من الشهر ده، وهتوفر الفرق.';
  }

  @override
  String insightsExplainCategoriesDeep(
    String trend,
    String category,
    String delta,
    String prev,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': '$category زاد عن $prev بـ $delta.',
      'down': '$category قل عن $prev بـ $delta.',
      'other': '$category تقريباً زي $prev.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainCategoriesDeepTip(
    String category,
    String target,
    String yearly,
  ) {
    return 'قلّل $category بـ $target كل شهر، يعني $yearly في السنة.';
  }

  @override
  String insightsExplainBurnRateBasic(
    String state,
    String cycleDay,
    String spent,
    String budget,
    String perDay,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'over':
          'إنت في اليوم $cycleDay من الشهر وصارف $spent من $budget، يعني فوق الخط المثالي. الباقي يكفي $perDay في اليوم بس.',
      'other':
          'إنت في اليوم $cycleDay من الشهر وصارف $spent من $budget، يعني تحت الخط المثالي. مسموحلك $perDay في اليوم.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainBurnRateTip(String state, String perDay) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'over': 'نزّل صرفك اليومي لـ $perDay لحد القبض علشان الميزانية تكفي.',
      'other':
          'كمّل على نفس الإيقاع، والفرق ده هيبقى فايض آخر الشهر. تقدر تصرف $perDay في اليوم.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainBurnRateDeep(String trend, String delta) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'في نفس اليوم في الشهر اللي فات كنت صارف أقل بـ $delta.',
      'down': 'في نفس اليوم في الشهر اللي فات كنت صارف أكتر بـ $delta.',
      'other': 'صرفك زي نفس اليوم في الشهر اللي فات تقريباً.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainBurnRateDeepTip(String target) {
    return 'لو قللت $target من صرفك اليومي هتفضل تحت الخط لحد القبض.';
  }

  @override
  String insightsExplainRule503020Basic(
    String state,
    String needsPct,
    String wantsPct,
    String savingsPct,
    String now,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'wantsHigh':
          'صرفك في $now: $needsPct أساسيات و$wantsPct رفاهيات و$savingsPct تحويش. الرفاهيات أعلى من القاعدة المعروفة.',
      'savingsLow':
          'صرفك في $now: $needsPct أساسيات و$wantsPct رفاهيات و$savingsPct تحويش. التحويش أقل من القاعدة المعروفة.',
      'other':
          'صرفك في $now: $needsPct أساسيات و$wantsPct رفاهيات و$savingsPct تحويش. ده قريب من القاعدة المعروفة.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainRule503020Tip(String state, String target) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'wantsHigh': 'نزّل الرفاهيات $target الشهر الجاي وحوّلهم للتحويش.',
      'savingsLow': 'حاول تزود التحويش $target الشهر الجاي.',
      'other': 'حافظ على التحويش ده، وزوده $target لو قدرت.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainRule503020Deep(
    String trend,
    String savingsPct,
    String prev,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'التحويش زاد عن $prev لـ $savingsPct.',
      'down': 'التحويش نزل عن $prev لـ $savingsPct.',
      'other': 'التحويش ثابت تقريباً عن $prev.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainRule503020DeepTip(String percent, String yearly) {
    return 'لو التحويش وصل لـ $percent، هتحوّش $yearly في السنة.';
  }

  @override
  String insightsExplainWeekPatternBasic(
    String peakDay,
    String peakDay2,
    String percent,
    String time,
  ) {
    return 'يوم $peakDay و$peakDay2 واخدين $percent من صرفك الأسبوعي، وأكتر وقت إيدك بتفرط فيه حوالين $time.';
  }

  @override
  String insightsExplainWeekPatternTip(String target, String peakDay) {
    return 'حط سقف $target ليوم $peakDay الجاي.';
  }

  @override
  String insightsExplainWeekPatternDeep(
    String trend,
    String peakDay,
    String amount,
    String prev,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'متوسط صرفك يوم $peakDay $amount، وده أعلى من $prev.',
      'down': 'متوسط صرفك يوم $peakDay $amount، وده أقل من $prev.',
      'other': 'متوسط صرفك يوم $peakDay $amount، زي $prev تقريباً.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainWeekPatternDeepTip(
    String peakDay,
    String target,
    String yearly,
  ) {
    return 'لو قللت خروجة $peakDay بـ $target كل أسبوع، هتوفر $yearly في السنة.';
  }

  @override
  String insightsExplainMerchantsBasic(
    String merchant,
    String amount,
    String visits,
    String merchant2,
    String amount2,
  ) {
    return '$merchant في المركز الأول بـ $amount (عدد المرات: $visits)، وبعده $merchant2 بـ $amount2.';
  }

  @override
  String insightsExplainMerchantsTip(String merchant) {
    return 'جمّع مشترياتك من $merchant في زيارة واحدة كل أسبوع.';
  }

  @override
  String insightsExplainMerchantsDeep(
    String percent,
    String trend,
    String merchant,
    String delta,
    String prev,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'و$merchant زاد عن $prev بـ $delta.',
      'down': 'و$merchant قل عن $prev بـ $delta.',
      'other': 'و$merchant زي $prev تقريباً.',
    });
    return 'أول تلات تجار واخدين $percent من صرفك. $_temp0';
  }

  @override
  String insightsExplainMerchantsDeepTip(
    String merchant,
    String target,
    String yearly,
  ) {
    return 'لو قللت $merchant بالربع هتوفر $target في الشهر، يعني $yearly في السنة.';
  }

  @override
  String insightsExplainVsAverageBasic(
    String state,
    String category,
    String percent,
    String category2,
    String percent2,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'both':
          '$category زاد $percent عن متوسط آخر تلات شهور، لكن $category2 نزل $percent2. برافو على ده.',
      'rise': '$category زاد $percent عن متوسط آخر تلات شهور.',
      'drop': '$category2 نزل $percent2 عن متوسط آخر تلات شهور. برافو عليك.',
      'other': 'صرفك الشهر ده قريب من متوسط آخر تلات شهور.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainVsAverageTip(
    String state,
    String category,
    String target,
    String category2,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'both': 'لو رجّعت $category لمتوسطك هتوفر $target.',
      'rise': 'لو رجّعت $category لمتوسطك هتوفر $target.',
      'drop': 'كمّل على نفس النظام في $category2.',
      'other': 'كمّل على نفس الإيقاع.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainVsAverageDeep(String trend, String delta) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'في الإجمالي إنت فوق متوسطك بـ $delta.',
      'down': 'في الإجمالي إنت تحت متوسطك بـ $delta.',
      'other': 'في الإجمالي إنت على متوسطك تقريباً.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainVsAverageDeepTip(String category, String target) {
    return 'حط حد لـ $category على قد متوسطك، يعني $target في الشهر.';
  }

  @override
  String insightsExplainInstallmentsBasic(
    String sum,
    String item,
    String month,
  ) {
    return 'الشهر ده عليك $sum أقساط والتزامات. $item هيخلص في $month.';
  }

  @override
  String insightsExplainInstallmentsTip(String item) {
    return 'متدخلش في قسط جديد قبل ما $item يخلص.';
  }

  @override
  String insightsExplainInstallmentsDeep(String amount, String average) {
    return 'في الستة شهور الجايين هتدفع $amount كلهم، بمتوسط $average في الشهر.';
  }

  @override
  String insightsExplainInstallmentsDeepTip(String item, String monthly) {
    return 'لما $item يخلص هيفضل لك $monthly كل شهر.';
  }

  @override
  String insightsExplainSubscriptionsBasic(String monthly, String yearly) {
    return 'الاشتراكات $monthly في الشهر، يعني $yearly في السنة. الصغير بيبان فكة، بس لما بيتجمع بيفرق.';
  }

  @override
  String insightsExplainSubscriptionsTip(String item, String target) {
    return 'راجع $item، ولو مش بتستخدمه الغيه وهتوفر $target في السنة.';
  }

  @override
  String insightsExplainSubscriptionsDeep(String trend, String delta) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'الاشتراكات زادت $delta في الشهر عن تلات شهور فاتت.',
      'down': 'الاشتراكات قلت $delta في الشهر عن تلات شهور فاتت.',
      'other': 'الاشتراكات ثابتة عن تلات شهور فاتت.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainSubscriptionsDeepTip(String target) {
    return 'لو ألغيت أغلى اتنين مش بتستخدمهم هتوفر $target في السنة.';
  }

  @override
  String insightsExplainCardsBasic(
    String state,
    String percent,
    String card,
    String card2,
    String percent2,
    String utilisation,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'credit':
          '$percent من صرفك طلع من $card، وبعده $card2 بـ $percent2. استخدامك من ليميت الكريدت $utilisation.',
      'other': '$percent من صرفك طلع من $card، وبعده $card2 بـ $percent2.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainCardsTip(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'credit': 'خلّي استخدام الكريدت تحت النص وسدّده قبل ميعاده.',
      'other': 'ركّز مصاريفك اليومية على كارت واحد علشان تتابعها أسهل.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainCardsDeep(String trend, String card, String prev) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'نصيب $card من صرفك زاد عن $prev.',
      'down': 'نصيب $card من صرفك قل عن $prev.',
      'other': 'نصيب $card من صرفك ثابت عن $prev.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainCardsDeepTip(
    String amount,
    String card,
    String target,
  ) {
    return 'صرفت $amount من $card الشهر ده. حط له سقف $target للشهر الجاي.';
  }

  @override
  String insightsExplainNetWorthBasic(
    String trend,
    String startAmount,
    String month,
    String endAmount,
    String month2,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up':
          'اللي حيلتك زاد من $startAmount في $month لـ $endAmount في $month2.',
      'down':
          'اللي حيلتك نزل من $startAmount في $month لـ $endAmount في $month2.',
      'other': 'اللي حيلتك ثابت تقريباً حوالين $endAmount.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainNetWorthTip(String assetType, String percent) {
    return '$assetType هو أكبر جزء من اللي حيلتك بـ $percent. خد بالك لو كله في حاجة واحدة.';
  }

  @override
  String insightsExplainNetWorthDeep(
    String trend,
    String percent,
    String assetType2,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'اللي حيلتك زاد $percent، وأكتر حاجة زوّدته $assetType2.',
      'down': 'اللي حيلتك نزل $percent، وأكتر حاجة أثرت فيه $assetType2.',
      'other': 'مفيش تغيير كبير في الفترة دي.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainNetWorthDeepTip(String projected) {
    return 'بنفس المعدل ده ممكن توصل لـ $projected بعد سنة. ده تقدير بس.';
  }

  @override
  String insightsExplainInflationBasic(
    String trend,
    String startAmount,
    String month,
    String endAmount,
    String percent,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up':
          'متوسط فاتورة السوبرماركت كان $startAmount في $month ودلوقتي $endAmount، يعني زاد $percent.',
      'down':
          'متوسط فاتورة السوبرماركت كان $startAmount في $month ودلوقتي $endAmount، يعني نزل $percent.',
      'other': 'متوسط فاتورة السوبرماركت ثابت حوالين $endAmount.',
    });
    return '$_temp0';
  }

  @override
  String insightsExplainInflationTip(String category) {
    return 'جرّب بدائل أرخص في $category، هي أكتر حاجة سعرها زاد عليك.';
  }

  @override
  String insightsExplainInflationDeep(String average, String previous) {
    return 'متوسط أوردر الدليفري بقى $average بدل $previous.';
  }

  @override
  String insightsExplainInflationDeepTip(String target, String yearly) {
    return 'لو نزّلت متوسط الفاتورة $target، هتوفر $yearly في السنة بنفس عدد الزيارات.';
  }

  @override
  String budgetOverviewCycle(String start, String end) {
    return '$start لحد $end';
  }

  @override
  String budgetOverviewDaysLeft(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n يوم',
      many: 'فاضل $n يوم',
      few: 'فاضل $n أيام',
      two: 'فاضل يومين',
      one: 'آخر يوم',
    );
    return '$_temp0';
  }

  @override
  String get budgetOverviewCalendarMonth => 'الشهر الميلادي';

  @override
  String get budgetOverviewSetPayday => 'حدد يوم القبض';

  @override
  String budgetOverviewOverall(String spent, String budget) {
    return '$spent من $budget';
  }

  @override
  String budgetOverviewSafePerDay(String perDay) {
    return 'مسموحلك $perDay في اليوم';
  }

  @override
  String budgetOverviewCurrencyNote(String currency) {
    return 'الميزانية دي بـ$currency بس';
  }

  @override
  String budgetOverviewRowAmounts(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String get budgetOverviewStatusNear => 'قربت تخلص';

  @override
  String get budgetOverviewStatusFull => 'خلصت';

  @override
  String budgetOverviewStatusOver(String gap) {
    return 'عدّت بـ $gap';
  }

  @override
  String budgetOverviewRowA11y(
    String category,
    String spent,
    String limit,
    String percent,
  ) {
    return '$category: صرفت $spent من $limit، $percent';
  }

  @override
  String get budgetOverviewNotBudgeted => 'من غير ميزانية';

  @override
  String get budgetOverviewNotBudgetedSub => 'صرف في تصنيفات ملهاش حد';

  @override
  String get budgetOverviewEdit => 'عدّل الميزانية';

  @override
  String get budgetOverviewPrevA11y => 'الشهر اللي قبله';

  @override
  String get budgetOverviewNextA11y => 'الشهر اللي بعده';

  @override
  String get budgetOverviewEmptyTitle => 'حط حدود وشوف مسموحلك تصرف كام';

  @override
  String get budgetOverviewEmptyBody =>
      'صرف الشهر ده ظاهر تحت لحد ما تحط ميزانية.';

  @override
  String get budgetOverviewEmptyAction => 'حط ميزانية';

  @override
  String get budgetOverviewLoadingA11y => 'بحمّل الميزانية';

  @override
  String get budgetEditTitle => 'الميزانية';

  @override
  String get budgetEditCurrency => 'عملة الميزانية';

  @override
  String get budgetEditOverall => 'الإجمالي';

  @override
  String get budgetEditOverallSum => 'مجموع التصنيفات';

  @override
  String get budgetEditOverallSet => 'إجمالي أحدده أنا';

  @override
  String get budgetEditCategories => 'حد كل تصنيف';

  @override
  String get budgetEditLimitHint => 'سيبه فاضي لو مش عايز حد';

  @override
  String get budgetEditAlerts => 'نبّهني لما أوصل لـ';

  @override
  String get budgetEditAlertFirst => 'التنبيه الأول';

  @override
  String get budgetEditAlertSecond => 'التنبيه التاني';

  @override
  String get budgetEditRollover => 'رحّل اللي فاضل للشهر الجاي';

  @override
  String get budgetEditRolloverHint =>
      'اللي ما اتصرفش بيتضاف لميزانية الشهر الجاي.';

  @override
  String get budgetEditAnnual => 'ميزانيات سنوية';

  @override
  String get budgetEditAnnualHint =>
      'للحاجات اللي بتتدفع مرة في السنة، زي المصاريف المدرسية';

  @override
  String get budgetEditPayday => 'يوم القبض';

  @override
  String get budgetEditErrorLimit => 'الحد مينفعش يكون بالسالب';

  @override
  String budgetEditErrorThreshold(String min, String max) {
    return 'النسبة لازم تبقى بين $min و$max';
  }

  @override
  String get budgetEditErrorOrder => 'التنبيه الأول لازم يبقى أقل من التاني';

  @override
  String get budgetEditSaved => 'الميزانية اتحفظت ✓';

  @override
  String get budgetAnnualTitle => 'ميزانيات سنوية';

  @override
  String get budgetAnnualEmpty => 'لسه مفيش ميزانيات سنوية';

  @override
  String get budgetAnnualAdd => 'ضيف ميزانية سنوية';

  @override
  String recurringBillsSummary(String due, String subs) {
    return 'الشهر ده: $due مستحقة · $subs اشتراكات في الشهر';
  }

  @override
  String recurringBillsDetected(String merchant, String amount) {
    return 'شكلها اشتراك شهري: $merchant $amount';
  }

  @override
  String get recurringBillsTrack => 'تابعه';

  @override
  String get recurringBillsNotSub => 'مش اشتراك';

  @override
  String get recurringBillsUpcoming => 'الجاي';

  @override
  String recurringBillsInstallmentRow(String name, String index, String total) {
    return '$name · القسط $index من $total';
  }

  @override
  String get recurringBillsLastOne => 'آخر قسط! 🎉';

  @override
  String get recurringBillsMarkPaid => 'اتدفع';

  @override
  String notificationMarkPaidConfirmBody(String name, String date) {
    return '«$name» — ميعاد الدفع $date';
  }

  @override
  String get notificationMarkPaidConfirmTitle =>
      'تعلّم الفاتورة دي إنها اتدفعت؟';

  @override
  String get recurringBillsPaid => 'اتدفع ✓';

  @override
  String get recurringBillsAutoPaid => 'اتسجل لوحده من الحركة';

  @override
  String get recurringBillsDueToday => 'النهارده';

  @override
  String recurringBillsDueIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $n يوم',
      many: 'بعد $n يوم',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
      one: 'بكرة',
    );
    return '$_temp0';
  }

  @override
  String recurringBillsOverdue(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخر $n يوم',
      many: 'متأخر $n يوم',
      few: 'متأخر $n أيام',
      two: 'متأخر يومين',
      one: 'متأخر يوم',
    );
    return '$_temp0';
  }

  @override
  String get recurringBillsKindSubscription => 'اشتراك';

  @override
  String get recurringBillsKindInstallment => 'قسط';

  @override
  String get recurringBillsKindCard => 'كريدت كارد';

  @override
  String get recurringBillsKindGameya => 'جمعية';

  @override
  String get recurringBillsGameyaManual => 'الجمعية بتتسجل بإيدك';

  @override
  String get recurringBillsSubsTitle => 'الاشتراكات';

  @override
  String get recurringBillsSubsYear => 'في السنة كلها';

  @override
  String recurringBillsSubRow(String monthly, String yearly) {
    return '$monthly في الشهر · $yearly في السنة';
  }

  @override
  String recurringBillsSubsTotal(String monthly, String yearly) {
    return 'المجموع $monthly في الشهر، يعني $yearly في السنة';
  }

  @override
  String get recurringBillsAdd => 'ضيف فاتورة أو قسط';

  @override
  String get recurringBillsEmptyTitle => 'لسه مفيش فواتير ولا أقساط';

  @override
  String get recurringBillsEmptyBody =>
      'هلاقي الاشتراكات لوحدي من حركاتك، وتقدر تضيف أي قسط بإيدك.';

  @override
  String recurringBillsPaidSnack(String name) {
    return 'اتسجل إن $name اتدفع ✓';
  }

  @override
  String get recurringBillsAutoAdded => 'اتضافت لوحدها';

  @override
  String get recurringBillsNotABill => 'مش فاتورة';

  @override
  String recurringBillsNotABillDone(String name) {
    return 'تمام، مش هضيف $name تاني';
  }

  @override
  String get notificationsAutoAddedTitle => 'ضفتلك فاتورة';

  @override
  String notificationsAutoAddedOne(String name) {
    return 'لقيت إن $name بتتخصم كل فترة، فضفتها في الفواتير. لو مش فاتورة شيلها بضغطة.';
  }

  @override
  String notificationsAutoAddedMany(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لقيت $n فاتورة بتتخصم كل فترة وضفتهم في الفواتير.',
      many: 'لقيت $n فاتورة بتتخصم كل فترة وضفتهم في الفواتير.',
      few: 'لقيت $n فواتير بتتخصم كل فترة وضفتهم في الفواتير.',
      two: 'لقيت فاتورتين بتتخصم كل فترة وضفتهم في الفواتير.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAutoAddedHidden => 'ضفتلك فاتورة جديدة في الفواتير.';

  @override
  String recurringBillsRowA11y(String name, String amount, String status) {
    return '$name، $amount، $status';
  }

  @override
  String get recurringBillEditTitleAdd => 'ضيف فاتورة أو قسط';

  @override
  String get recurringBillEditTitleEdit => 'عدّل الفاتورة';

  @override
  String get recurringBillEditType => 'النوع';

  @override
  String get recurringBillEditName => 'الاسم';

  @override
  String get recurringBillEditNamePlaceholder => 'مثلاً: قسط التلاجة';

  @override
  String get recurringBillEditAmount => 'المبلغ';

  @override
  String get recurringBillEditRepeats => 'بيتكرر';

  @override
  String get recurringBillEditNextDue => 'الدفعة الجاية';

  @override
  String get recurringBillEditPaid => 'اتدفع';

  @override
  String get recurringBillEditPaidOf => 'من';

  @override
  String recurringBillEditRemind(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فكّرني قبلها بـ $n يوم',
      many: 'فكّرني قبلها بـ $n يوم',
      few: 'فكّرني قبلها بـ $n أيام',
      two: 'فكّرني قبلها بيومين',
      one: 'فكّرني قبلها بيوم',
      zero: 'فكّرني يوم الميعاد',
    );
    return '$_temp0';
  }

  @override
  String get recurringBillEditAccount => 'الحساب (اختياري)';

  @override
  String recurringBillEditDeleteTitle(String name) {
    return 'تمسح $name؟';
  }

  @override
  String get recurringBillEditDeleteBody =>
      'هتتشال من الفواتير. الحركات اللي اتسجلت قبل كده مش هتتمسح.';

  @override
  String get recurringBillEditErrorPaid => 'اللي اتدفع مينفعش يزيد عن الإجمالي';

  @override
  String recurringBillEditErrorTotal(String max) {
    return 'عدد الدفعات لازم يبقى من واحد لـ $max';
  }

  @override
  String recurringBillEditErrorRemind(String max) {
    return 'التذكير من صفر لـ $max يوم';
  }

  @override
  String get recurringBillEditErrorDue => 'اختار ميعاد الدفعة الجاية';

  @override
  String get recurringBillEditSaved => 'الفاتورة اتحفظت ✓';

  @override
  String get homeQuickAddExchange => 'غيّرت عملة';

  @override
  String get homeQuickAddExchangeHint => 'من عملة لعملة، زي دولار لجنيه';

  @override
  String get homeQuickAddExchangeA11y => 'سجّل تغيير عملة';

  @override
  String homeQuickAddVoiceLeft(String remaining, String max) {
    return 'فاضلك $remaining من $max تسجيل صوتي الشهر ده';
  }

  @override
  String get voiceLoggerTitle => 'قول اللي دفعته';

  @override
  String get voiceLoggerExampleLabel => 'مثلاً';

  @override
  String get voiceLoggerExample =>
      'دفعت ميت وخمسين جنيه خضار وخمسة وأربعين قهوة وتلاتين تاكسي';

  @override
  String get voiceLoggerListening => 'بسمعك…';

  @override
  String get voiceLoggerPausing => 'لسه بسمعك، خد وقتك';

  @override
  String get voiceLoggerDone => 'خلصت';

  @override
  String get voiceLoggerStopA11y => 'وقّف التسجيل';

  @override
  String voiceLoggerTranscriptA11y(String text) {
    return 'اللي سمعته لحد دلوقتي: $text';
  }

  @override
  String get voiceLoggerUnderstanding => 'بفهم اللي قلته…';

  @override
  String voiceLoggerParsedTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فهمت $n حاجة',
      many: 'فهمت $n حاجة',
      few: 'فهمت $n حاجات',
      two: 'فهمت حاجتين',
      one: 'فهمت حاجة واحدة',
    );
    return '$_temp0 👌';
  }

  @override
  String get voiceLoggerAccount => 'الحساب';

  @override
  String get voiceLoggerWhen => 'إمتى';

  @override
  String get voiceLoggerApplyAll => 'بينطبق على الكل';

  @override
  String get voiceLoggerAmountMissing => 'المبلغ كام؟';

  @override
  String get voiceLoggerEditA11y => 'عدّل البند ده';

  @override
  String get voiceLoggerRemoveA11y => 'شيل البند ده';

  @override
  String voiceLoggerSave(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'احفظ $n',
      many: 'احفظ $n',
      few: 'احفظ $n',
      two: 'احفظ الاتنين',
      one: 'احفظ',
    );
    return '$_temp0';
  }

  @override
  String voiceLoggerSaved(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اتسجلوا $n حركة ✓',
      many: 'اتسجلوا $n حركة ✓',
      few: 'اتسجلوا $n حركات ✓',
      two: 'اتسجلت حركتين ✓',
      one: 'اتسجلت حركة واحدة ✓',
    );
    return '$_temp0';
  }

  @override
  String get voiceLoggerEmptyTitle => 'مسمعتش مبلغ';

  @override
  String get voiceLoggerEmptyBody => 'جرّب تقول: «ميت وخمسين خضار»';

  @override
  String get voiceLoggerUnavailable => 'الصوت بالعربي مش شغال على الموبايل ده';

  @override
  String get voiceLoggerUnavailableBody => 'تقدر تكتب الحركة بإيدك في ثواني.';

  @override
  String get voiceLoggerOnlineTitle => 'نستخدم التعرف على الصوت أونلاين؟';

  @override
  String voiceLoggerOnlineBody(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'آبل',
      'other': 'جوجل',
    });
    return 'موبايلك مفيهوش تعرّف على العربي من غير نت. لو وافقت، خدمة الكلام بتاعة $_temp0 هتحوّل صوتك لنص أونلاين. زغلول مش بيحتفظ بالتسجيل.';
  }

  @override
  String get voiceLoggerOnlineAllow => 'وافق';

  @override
  String get voiceLoggerOnlineDeny => 'لأ، هكتب';

  @override
  String get voiceLoggerMicTitle => 'محتاج الميكروفون';

  @override
  String get voiceLoggerMicBody =>
      'علشان أسمع اللي بتقوله. مش بحتفظ بتسجيل صوتك.';

  @override
  String get voiceLoggerLimitTitle => 'خلّصت تسجيلاتك الصوتية الشهر ده';

  @override
  String voiceLoggerLimitBody(String max) {
    return 'استخدمت $max تسجيل صوتي الشهر ده، وبيرجعوا أول الشهر الجاي. جولد من غير حدود.';
  }

  @override
  String get captureScanTitle => 'اقرا سكرين شوت';

  @override
  String get captureScanChoose => 'اختار صورة';

  @override
  String get captureScanCamera => 'صوّر بالكاميرا';

  @override
  String get captureScanGallery => 'اختار من المعرض';

  @override
  String get captureScanCameraDenied =>
      'زغلول مش قادر يفتح الكاميرا. افتحهاله من الإعدادات، أو اختار صورة من المعرض.';

  @override
  String get captureScanWhatIRead => 'اللي اتقرأ';

  @override
  String get captureScanWhatIReadTitle => 'الموبايل قرا إيه';

  @override
  String get captureScanWhatIReadEmpty => 'مفيش حاجة اتقرأت.';

  @override
  String get captureScanChooseAnother => 'اختار صورة تانية';

  @override
  String get captureScanReading => 'بقرا الصورة…';

  @override
  String get captureScanOnDevice => 'الصورة بتتقري على موبايلك.';

  @override
  String get captureScanFound => 'ده اللي لقيته';

  @override
  String get captureScanAmount => 'المبلغ';

  @override
  String get captureScanParty => 'لمين / من مين';

  @override
  String get captureScanReference => 'رقم العملية';

  @override
  String get captureScanDate => 'إمتى';

  @override
  String get captureScanCategory => 'التصنيف';

  @override
  String get captureScanAccount => 'الحساب';

  @override
  String get captureScanEditA11y => 'عدّل';

  @override
  String get captureScanFromShare =>
      'ده اللي فهمته من الصورة اللي بعتها. راجعه واحفظ.';

  @override
  String get captureScanNoTextTitle => 'مقدرتش أقرا كلام في الصورة دي';

  @override
  String get captureScanNoTextBody =>
      'جرّب صورة أوضح وفيها نور كويس، أو اكتب الحركة بإيدك.';

  @override
  String get captureScanNoTotalTitle => 'قريت الفاتورة بس مش لاقي الإجمالي';

  @override
  String get captureScanNoTotalBody => 'اكتب المبلغ بنفسك وأنا هكمّل الباقي.';

  @override
  String get captureScanEnterAmount => 'اكتب المبلغ';

  @override
  String get captureScanDuplicateTitle => 'اتسجلت قبل كده من رسالة البنك';

  @override
  String get captureScanDuplicateView => 'شوفها';

  @override
  String get captureScanDuplicateSave => 'احفظها برضه';

  @override
  String get captureScanUnsupported => 'الملف ده مش صورة أقدر أقراها';

  @override
  String get captureScanUnavailableTitle =>
      'قراية الصور لسه مش شغالة على موبايلك';

  @override
  String get captureScanUnavailableBody =>
      'شغال عليها. دلوقتي اكتب الحركة بإيدك وأنا هسجلها.';

  @override
  String get captureShareRefusedTooLarge => 'الملف ده كبير عليا أوي';

  @override
  String get captureShareRefusedUnsupported => 'الملف ده مش نوع أقدر أقراه';

  @override
  String get captureShareRefusedUnreadable => 'معرفتش أفتح اللي بعتّه';

  @override
  String get captureShareRefusedEmpty => 'اللي بعتّه كان فاضي';

  @override
  String get captureScanPhotoTitle => 'محتاج أشوف صورك';

  @override
  String get captureScanPhotoBody =>
      'علشان تختار السكرين شوت. ببص على الصورة اللي تختارها بس.';

  @override
  String wealthOverviewUnitGold(String karat, String grams) {
    return 'دهب عيار $karat: $grams';
  }

  @override
  String wealthOverviewUnitCoins(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n جنيه دهب',
      many: '$n جنيه دهب',
      few: '$n جنيهات دهب',
      two: 'جنيهين دهب',
      one: 'جنيه دهب واحد',
    );
    return '$_temp0';
  }

  @override
  String wealthOverviewUnitsA11y(String list) {
    return 'اللي حيلتك كله: $list';
  }

  @override
  String wealthOverviewGoldTitle(String karat) {
    return 'دهب عيار $karat';
  }

  @override
  String wealthOverviewGoldSub(String grams, String value) {
    return '$grams · ≈ $value';
  }

  @override
  String wealthOverviewCertTitle(String bank) {
    return 'شهادة $bank';
  }

  @override
  String wealthOverviewCertSub(String percent, String principal) {
    return 'عائد $percent · $principal';
  }

  @override
  String wealthOverviewCertPayout(String date, String payout) {
    return 'الصرف الجاي $date: $payout';
  }

  @override
  String get wealthOverviewManualValue => 'قيمة تقديرية';

  @override
  String wealthOverviewNoRate(String currency) {
    return 'مفيش سعر لـ $currency لسه، فهو ظاهر بعملته بس';
  }

  @override
  String get wealthOverviewAssetsEmpty =>
      'لسه ماضفتش أصول. ضيف دهبك أو شهاداتك.';

  @override
  String wealthOverviewAssetRowA11y(String name, String value) {
    return '$name، $value';
  }

  @override
  String accountsOverviewHiddenCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حساب',
      many: '$n حساب',
      few: '$n حسابات',
      two: 'حسابين',
      one: 'حساب واحد',
    );
    return '$_temp0';
  }

  @override
  String get accountsHiddenTitle => 'الحسابات المخفية';

  @override
  String get accountsHiddenIntro =>
      'الحسابات دي مش ظاهرة في القوايم، بس حركاتها لسه محسوبة في الأرقام والميزانية والشارتات.';

  @override
  String get accountsHiddenUnhide => 'رجّعه';

  @override
  String get accountsHiddenUnhidden => 'الحساب رجع للقايمة';

  @override
  String get accountsHiddenEmpty => 'مفيش حسابات مخفية';

  @override
  String accountsHiddenRowA11y(String card) {
    return '$card، مخفي. اضغط تفتح الحساب';
  }

  @override
  String get wealthAssetTitleAdd => 'ضيف أصل';

  @override
  String get wealthAssetTitleEdit => 'عدّل الأصل';

  @override
  String get wealthAssetType => 'النوع';

  @override
  String get wealthAssetOptional => 'اختياري';

  @override
  String get wealthAssetGoldKarat => 'العيار';

  @override
  String get wealthAssetGoldGrams => 'الوزن بالجرام';

  @override
  String get wealthAssetGoldGramsHint => 'لحد تلات أرقام بعد العلامة';

  @override
  String get wealthAssetCoinCount => 'عدد الجنيهات';

  @override
  String get wealthAssetBoughtOn => 'اشتريته إمتى';

  @override
  String get wealthAssetPricePaid => 'دفعت فيه كام';

  @override
  String get wealthAssetCertBank => 'البنك';

  @override
  String get wealthAssetCertPrincipal => 'المبلغ';

  @override
  String get wealthAssetCertRate => 'نسبة العائد';

  @override
  String get wealthAssetCertPayout => 'العائد بيتصرف';

  @override
  String get wealthAssetCertMaturity => 'بتخلص إمتى';

  @override
  String get wealthAssetCashCurrency => 'العملة';

  @override
  String get wealthAssetCashAmount => 'المبلغ';

  @override
  String get wealthAssetName => 'الاسم';

  @override
  String get wealthAssetStocksCurrency => 'عملة التداول';

  @override
  String get wealthAssetValue => 'القيمة الحالية';

  @override
  String get wealthAssetValueHint => 'اكتبها بإيدك وحدّثها من وقت للتاني.';

  @override
  String get wealthAssetDeleteTitle => 'تمسح الأصل ده؟';

  @override
  String get wealthAssetDeleteBody =>
      'هيتشال من اللي حيلتك كله ومن أي حساب مبني عليه.';

  @override
  String get wealthAssetSaved => 'الأصل اتحفظ ✓';

  @override
  String get wealthAssetErrorType => 'اختار نوع الأصل';

  @override
  String get wealthAssetErrorGrams => 'الوزن لازم يبقى أكبر من صفر';

  @override
  String get wealthAssetErrorGramsDecimals => 'لحد تلات أرقام بعد العلامة بس';

  @override
  String wealthAssetErrorRate(String max) {
    return 'العائد من صفر لـ $max٪';
  }

  @override
  String get wealthAssetErrorMaturity =>
      'تاريخ الانتهاء لازم يبقى بعد تاريخ الشراء';

  @override
  String get wealthPricesTitle => 'الأسعار';

  @override
  String wealthPricesUpdated(String when) {
    return 'اتحدثت $when';
  }

  @override
  String get wealthPricesGoldSection => 'الدهب (سعر الجرام)';

  @override
  String wealthPricesCurrenciesSection(String currency) {
    return 'العملات مقابل $currency';
  }

  @override
  String wealthPricesGoldRowA11y(String karat, String price) {
    return 'عيار $karat: $price للجرام';
  }

  @override
  String wealthPricesCurrencyRowA11y(String currency, String rate) {
    return '$currency: $rate';
  }

  @override
  String get wealthPricesOverride => 'غيّر السعر';

  @override
  String get wealthPricesOverrideTitle => 'سعرك إنت';

  @override
  String wealthPricesOverrideField(String currency) {
    return 'السعر بـ $currency';
  }

  @override
  String get wealthPricesOverrideUse => 'استخدم سعري';

  @override
  String get wealthPricesOverrideNote =>
      'السعر اللي بتحطه بيتستخدم لحد ما ترجّع الأصلي.';

  @override
  String get wealthPricesYours => 'سعرك';

  @override
  String get wealthPricesReset => 'رجّع الأصلي';

  @override
  String get wealthPricesNeverTitle => 'لسه ما نزّلتش الأسعار';

  @override
  String get wealthPricesNeverBody => 'اتصل بالنت مرة، أو اكتب السعر بإيدك.';

  @override
  String get wealthPricesEnterManually => 'اكتب السعر بإيدك';

  @override
  String get wealthPricesFetchFailed =>
      'مقدرتش أحدّث الأسعار. شايف آخر سعر معروف.';

  @override
  String get wealthPricesPrivacy =>
      'تحديث الأسعار مبيبعتش أي حاجة عن فلوسك أو أصولك.';

  @override
  String get zakahMainTitle => 'الزكاة';

  @override
  String get zakahMainDisclaimerSummary =>
      'ده تقدير تقريبي مش فتوى. اسأل أهل العلم قبل ما تخرج زكاتك.';

  @override
  String get zakahMainDisclaimer =>
      'هذا الحساب تقديري وليس فتوى. يُرجى مراجعة أهل العلم قبل إخراج الزكاة.';

  @override
  String get zakahMainNisabReached => 'النصاب اتحقق';

  @override
  String get zakahMainNisabNotReached => 'لسه مفيش نصاب';

  @override
  String zakahMainNisabInfo(String grams, String karat, String value) {
    return 'النصاب $grams من الدهب عيار $karat، يعني حوالين $value';
  }

  @override
  String get zakahMainNisabNotReachedBody =>
      'حسابك تحت النصاب دلوقتي، فالتقدير مفيهوش مبلغ مستحق. هفضل أتابع معاك.';

  @override
  String zakahMainLotGold(String karat, String grams) {
    return 'دهب عيار $karat · $grams';
  }

  @override
  String zakahMainLotCash(String currency, String amount) {
    return 'كاش وأرصدة بـ$currency: $amount';
  }

  @override
  String zakahMainLotInvest(String currency, String amount) {
    return 'أسهم وصناديق بـ$currency: $amount';
  }

  @override
  String zakahMainLotCertificate(String amount) {
    return 'شهادات بنك: $amount';
  }

  @override
  String zakahMainLotCoin(String title, String amount) {
    return '$title · $amount';
  }

  @override
  String zakahMainDebtsLine(String debts) {
    return 'بعد خصم الديون المستحقة $debts';
  }

  @override
  String zakahMainHawlProgress(String done, String total) {
    return 'الحول: $done من $total يوم';
  }

  @override
  String get zakahMainHawlDone => 'الحول تم';

  @override
  String zakahMainDueIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'هتستحق بعد $n يوم',
      many: 'هتستحق بعد $n يوم',
      few: 'هتستحق بعد $n أيام',
      two: 'هتستحق بعد يومين',
      one: 'هتستحق بكرة',
    );
    return '$_temp0';
  }

  @override
  String zakahMainDueHijri(String hijri) {
    return 'هجري: $hijri';
  }

  @override
  String zakahMainDue(String dueNative) {
    return 'المستحق: $dueNative';
  }

  @override
  String zakahMainDueCost(String cost) {
    return 'تقريباً $cost';
  }

  @override
  String get zakahMainStatusLabel => 'حالة الدفع';

  @override
  String get zakahMainStatusPending => 'لسه';

  @override
  String get zakahMainStatusPartial => 'اتدفع جزء';

  @override
  String get zakahMainStatusPaid => 'اتدفعت';

  @override
  String zakahMainPaidOn(String date) {
    return 'اتدفعت يوم $date';
  }

  @override
  String get zakahMainStaleNote => 'الأسعار قديمة، فالمبالغ بالجنيه تقريبية.';

  @override
  String get zakahMainEmptyTitle => 'ضيف أصل علشان نحسب الزكاة';

  @override
  String get zakahMainEmptyAdd => 'ضيف أصل';

  @override
  String get zakahMainHowTitle => 'بتتحسب إزاي؟';

  @override
  String zakahMainHowNisab(String grams, String karat) {
    return 'النصاب $grams دهب عيار $karat، بسعر النهارده.';
  }

  @override
  String zakahMainHowHawl(String days) {
    return 'الحول سنة هجرية، يعني $days يوم من يوم ما حصلت على الأصل.';
  }

  @override
  String zakahMainHowRate(String percent) {
    return 'المستحق $percent من كل أصل بوحدته: الدهب بالجرام والكاش بعملته.';
  }

  @override
  String zakahMainHowPurity(String karat, String percent) {
    return 'دهب عيار $karat بيتحسب بنسبة $percent ناحية النصاب.';
  }

  @override
  String get zakahMainHowDebts =>
      'الديون لسه مش بتتخصم. لو عليك ديون حل ميعادها، اسأل عالم شرعي هتأثر على زكاتك إزاي.';

  @override
  String zakahMainLotA11y(String lot, String status, String dueNative) {
    return '$lot، $status، المستحق $dueNative';
  }

  @override
  String get chatMainSegAsk => 'اسأل';

  @override
  String get chatMainSegTips => 'نصايح';

  @override
  String get chatMainGreeting =>
      'اسألني أي حاجة عن فلوسك، بالمصري أو بالإنجليزي. بجاوبك من بياناتك اللي على موبايلك.';

  @override
  String get chatMainInputHint => 'اسألني أي حاجة عن فلوسك…';

  @override
  String get chatMainSendA11y => 'ابعت السؤال';

  @override
  String chatMainTooLong(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'السؤال ميزيدش عن $n حرف',
      many: 'السؤال ميزيدش عن $n حرف',
      few: 'السؤال ميزيدش عن $n حروف',
      two: 'السؤال ميزيدش عن حرفين',
      one: 'السؤال ميزيدش عن حرف واحد',
    );
    return '$_temp0';
  }

  @override
  String chatMainFilterNote(String cards) {
    return 'الإجابات على $cards';
  }

  @override
  String get chatMainRoast => 'اقصف جبهتي';

  @override
  String get chatMainRoastHint => 'بيغيّر الأسلوب بس، والأرقام زي ما هي.';

  @override
  String get chatMainClear => 'امسح المحادثة';

  @override
  String get chatMainCleared => 'المحادثة اتمسحت';

  @override
  String get chatMainOpenTransactions => 'افتح في الحركات';

  @override
  String get chatMainTypingA11y => 'زغلول بيكتب';

  @override
  String chatMainUserA11y(String text) {
    return 'إنت قلت: $text';
  }

  @override
  String chatMainZaghlolA11y(String text) {
    return 'زغلول رد: $text';
  }

  @override
  String get chatMainChartA11y => 'رسم صغير بيقارن الأرقام اللي فوق';

  @override
  String get chatChipCoffee => 'صرفت كام على القهوة؟';

  @override
  String get chatChipTopMerchants => 'أكتر أماكن بصرف فيها';

  @override
  String get chatChipDues => 'إيه الفواتير الجاية؟';

  @override
  String get chatChipBudgetLeft => 'فاضلي كام في الميزانية؟';

  @override
  String get chatChipBiggest => 'إيه أكبر حاجة صرفتها؟';

  @override
  String get chatChipSavings => 'حوشت كام الشهر ده؟';

  @override
  String get chatChipCompare => 'قارن الشهر ده باللي فات';

  @override
  String chatChipCard(String card) {
    return 'صرفت كام بكارت $card؟';
  }

  @override
  String get chatFallbackText => 'لسه مبعرفش أجاوب على ده. جرّب واحد من دول:';

  @override
  String get chatAnswerPickOne => 'تقصد أنهي واحد؟';

  @override
  String get chatPeriodToday => 'النهارده';

  @override
  String get chatPeriodYesterday => 'امبارح';

  @override
  String get chatPeriodThisWeek => 'الأسبوع ده';

  @override
  String get chatPeriodLastWeek => 'الأسبوع اللي فات';

  @override
  String get chatPeriodThisCycle => 'شهر المرتب ده';

  @override
  String get chatPeriodLastCycle => 'شهر المرتب اللي فات';

  @override
  String get chatPeriodThisMonth => 'الشهر ده';

  @override
  String get chatPeriodLastMonth => 'الشهر اللي فات';

  @override
  String get chatPeriodSinceYearStart => 'من أول السنة';

  @override
  String chatPeriodLastMonths(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في آخر $n شهر',
      many: 'في آخر $n شهر',
      few: 'في آخر $n شهور',
      two: 'في آخر شهرين',
      one: 'في آخر شهر',
    );
    return '$_temp0';
  }

  @override
  String chatPeriodRange(String start, String end) {
    return 'من $start لحد $end';
  }

  @override
  String chatPeriodNextDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في الـ $n يوم الجايين',
      many: 'في الـ $n يوم الجايين',
      few: 'في الـ $n أيام الجايين',
      two: 'في اليومين الجايين',
      one: 'بكرة',
    );
    return '$_temp0';
  }

  @override
  String get chatPeriodUntilPayday => 'لحد القبض';

  @override
  String chatAnswerCurrencyLead(String currency) {
    String _temp0 = intl.Intl.selectLogic(currency, {
      'EGP': 'بالجنيه:',
      'USD': 'بالدولار:',
      'EUR': 'باليورو:',
      'GBP': 'بالجنيه الإسترليني:',
      'SAR': 'بالريال السعودي:',
      'AED': 'بالدرهم الإماراتي:',
      'KWD': 'بالدينار الكويتي:',
      'other': 'بـ$currency:',
    });
    return '$_temp0';
  }

  @override
  String chatAnswerSpendOn(String amount, String subject, String span) {
    return 'صرفت $amount على $subject $span.';
  }

  @override
  String chatAnswerSpendOnCount(
    String amount,
    String subject,
    String span,
    String times,
  ) {
    return 'صرفت $amount على $subject $span في $times.';
  }

  @override
  String chatAnswerCompare(
    String amount,
    String span,
    String trend,
    String spanB,
    String delta,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'أكتر من $spanB بـ $delta',
      'down': 'أقل من $spanB بـ $delta',
      'other': 'زي $spanB تقريباً',
    });
    return 'صرفت $amount $span، $_temp0.';
  }

  @override
  String chatAnswerTopMerchants(String span, String list) {
    return 'أكتر الأماكن $span: $list.';
  }

  @override
  String chatAnswerBalance(String account, String amount, String when) {
    return 'رصيد $account $amount، آخر تحديث $when.';
  }

  @override
  String chatAnswerBalanceCredit(
    String account,
    String available,
    String limit,
  ) {
    return 'فاضل في $account $available من $limit.';
  }

  @override
  String chatAnswerBalanceUnknown(String account) {
    return 'لسه معرفش رصيد $account. هيظهر مع أول رسالة فيها الرصيد.';
  }

  @override
  String chatAnswerBudgetLeft(String left, String subject) {
    return 'فاضلك $left من ميزانية $subject.';
  }

  @override
  String chatAnswerBudgetLeftPerDay(String left, String perDay) {
    return 'فاضلك $left من الميزانية، يعني $perDay في اليوم لحد القبض.';
  }

  @override
  String chatAnswerBudgetOver(String subject, String gap) {
    return '$subject عدّى ميزانيته بـ $gap.';
  }

  @override
  String chatAnswerBudgetNone(String subject) {
    return 'مفيش ميزانية متحطة لـ $subject. تحب تحطها؟';
  }

  @override
  String chatAnswerDues(
    int count,
    String span,
    String list,
    String amount,
    String n,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عليك $n دفعة $span: $list، المجموع $amount.',
      many: 'عليك $n دفعة $span: $list، المجموع $amount.',
      few: 'عليك $n دفعات $span: $list، المجموع $amount.',
      two: 'عليك دفعتين $span: $list، المجموع $amount.',
      one: 'عليك دفعة واحدة $span: $list.',
      zero: 'مفيش فواتير ولا أقساط $span.',
    );
    return '$_temp0';
  }

  @override
  String chatAnswerBiggest(
    String span,
    String amount,
    String merchant,
    String date,
  ) {
    return 'أكبر حاجة صرفتها $span كانت $amount عند $merchant يوم $date.';
  }

  @override
  String chatAnswerBiggestNoPlace(String span, String amount, String date) {
    return 'أكبر حاجة صرفتها $span كانت $amount يوم $date.';
  }

  @override
  String chatAnswerBiggestNoPlaceCategory(
    String span,
    String amount,
    String category,
    String date,
  ) {
    return 'أكبر حاجة صرفتها $span كانت $amount ($category) يوم $date.';
  }

  @override
  String chatAnswerSavings(
    String state,
    String span,
    String gap,
    String saved,
    String percent,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'short': '$span صرفت أكتر من دخلك بـ $gap.',
      'other': '$span حوشت $saved، يعني $percent من دخلك.',
    });
    return '$_temp0';
  }

  @override
  String chatAnswerExchange(
    String span,
    String given,
    String received,
    String unit,
    String rate,
  ) {
    return '$span غيّرت $given وخدت $received. سعر البنك: $unit الواحد بـ $rate.';
  }

  @override
  String chatAnswerSpendCard(String amount, String card, String span) {
    return 'صرفت $amount بكارت $card $span.';
  }

  @override
  String chatAnswerNoData(String subject, String start, String end) {
    return 'مفيش صرف على $subject من $start لحد $end.';
  }

  @override
  String get chatAnswerNoDataGeneric => 'مفيش بيانات للفترة دي.';

  @override
  String get chatAnswerError => 'حصلت مشكلة وأنا بقرا بياناتك. جرّب تاني.';

  @override
  String get chatRoastOn =>
      'تمام، قلبي جامد وإنت كمان! هقصف على الصرف بس، مش عليك.';

  @override
  String get chatRoastOff => 'رجعنا للجد. الأرقام زي ما هي.';

  @override
  String get chatRoastOfferToggle => 'ده كان قصف سريع. تحب أفتح مود القصف؟';

  @override
  String chatRoastDelivery(String orders, String amount, String span) {
    return '$orders بـ $amount دليفري $span؟ السواق حافظ عنوانك أكتر مني! 😄';
  }

  @override
  String chatRoastDeliveryAlt(String amount, String span) {
    return '$amount دليفري $span.. المطبخ مستني زيارة منك!';
  }

  @override
  String chatRoastCoffee(String amount, String span) {
    return '$amount قهوة $span؟ كده إنت شريك في مزرعة البن! ☕';
  }

  @override
  String chatRoastCoffeeAlt(String span, String amount) {
    return 'القهوة $span بـ $amount. للأسف الكافيين مبيدفعش فواتيرك 😄';
  }

  @override
  String chatRoastTopCategory(String category, String percent) {
    return '$category واخد $percent من صرفك. ده مش بند، ده هواية!';
  }

  @override
  String chatRoastTopCategoryAlt(String category, String percent) {
    return '$category واخد $percent من صرفك ولسه بيطلب كمان!';
  }

  @override
  String chatRoastSplurge(String amount, String merchant) {
    return '$amount مرة واحدة عند $merchant؟ ده مش مشوار، ده قرار كبير!';
  }

  @override
  String chatRoastSplurgeAlt(String amount, String merchant, String span) {
    return '$amount عند $merchant دفعة واحدة $span. ده يوم تاريخي في المحفظة!';
  }

  @override
  String chatRoastWeekend(String peakDay) {
    return 'محفظتك بتخاف من يوم $peakDay، وعندها حق!';
  }

  @override
  String chatRoastWeekendAlt(String peakDay, String amount) {
    return 'يوم $peakDay بتصرف في المتوسط $amount. باقي الأيام بتغير منه!';
  }

  @override
  String chatRoastSubscriptions(String yearly) {
    return 'اشتراكاتك بتاخد $yearly في السنة. فيهم حاجة بتفتحها فعلاً؟';
  }

  @override
  String chatRoastSubscriptionsAlt(String yearly) {
    return 'اشتراكاتك بـ $yearly في السنة شغالة حتى وإنت نايم!';
  }

  @override
  String chatRoastLateNight(String time) {
    return 'أوردرات بعد الساعة $time؟ التطبيق صاحي أكتر منك!';
  }

  @override
  String chatRoastGoldEquivalent(
    String amount,
    String category,
    String grams,
    String karat,
  ) {
    return '$amount على $category كانوا يجيبوا $grams دهب عيار $karat. بس كانت حلوة، صح؟';
  }

  @override
  String get chatRoastGentle =>
      'النهارده مش هقصف جبهتك، الأرقام محتاجة جد. تحب نبص على أكبر بند سوا؟';

  @override
  String get chatRoastClean =>
      'دورت على حاجة أقصفك بيها ومالقيتش! إنت منظم غصب عني 👏';

  @override
  String get roiTipsDisclaimerSummary => 'دي أفكار عامة مش نصيحة مالية.';

  @override
  String get roiTipsDisclaimer =>
      'هذه اقتراحات عامة وليست نصيحة مالية أو استثمارية. الأرقام تقديرية وقد تختلف عن الواقع.';

  @override
  String roiTipsProjection(String years, String year1, String year2) {
    String _temp0 = intl.Intl.selectLogic(years, {
      'two': 'السنة الأولى: توفير حوالين $year1. السنة التانية: حوالين $year2.',
      'other': 'السنة الأولى: توفير حوالين $year1.',
    });
    return '$_temp0';
  }

  @override
  String get roiTipsShare => 'شارك';

  @override
  String get roiTipsNotForMe => 'مش ليّا';

  @override
  String get roiTipsDismissed => 'اتشالت. مش هتظهرلك تاني.';

  @override
  String roiTipsBadgeA11y(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n نصيحة جديدة',
      many: '$n نصيحة جديدة',
      few: '$n نصايح جديدة',
      two: 'نصيحتين جداد',
      one: 'نصيحة جديدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get roiTipsEmptyTitle => 'مفيش نصايح دلوقتي';

  @override
  String get roiTipsEmptyBody => 'هقولك أول ما ألاقي حاجة تفيدك.';

  @override
  String get roiTipsLockedBody => 'نصايح مبنية على صرفك إنت، مع جولد';

  @override
  String get roiRuleCoffeeTitle => 'ماكينة قهوة بدل الكافيهات';

  @override
  String roiRuleCoffeeBody(String monthly, String alt) {
    return 'بتصرف $monthly في الشهر في الكافيهات. ماكينة بالتقسيط مع البن واللبن تقريباً $alt في الشهر.';
  }

  @override
  String get roiRuleDeliveryTitle => 'أكل البيت بدل الدليفري كل يوم';

  @override
  String roiRuleDeliveryBody(String monthly, String alt) {
    return 'الدليفري واخد $monthly في الشهر. جهاز طبخ صغير بالتقسيط وأكل البيت تقريباً $alt في الشهر.';
  }

  @override
  String get roiRuleWaterTitle => 'فلتر مية بدل الإزايز';

  @override
  String roiRuleWaterBody(String monthly, String alt) {
    return 'إزايز المية والجراكن بـ $monthly في الشهر. فلتر مية بالتقسيط مع تغيير الشمعات تقريباً $alt في الشهر.';
  }

  @override
  String get roiRuleIdleCashTitle => 'فلوسك واقفة من غير عائد';

  @override
  String roiRuleIdleCashBody(String idle, String exampleRate) {
    return 'في حسابك $idle زيادة عن ميزانيتك بقالهم أكتر من عشرين يوم من غير عائد. صندوق نقدي أو شهادة ممكن يشغّلوهم. معدل مثال للتوضيح: $exampleRate.';
  }

  @override
  String get roiRuleCommuteTitle => 'مشاويرك المتكررة بالتطبيقات';

  @override
  String roiRuleCommuteBody(String monthly, String alt) {
    return 'مشاويرك بتطبيقات التوصيل بـ $monthly في الشهر. وسيلة مواصلات بالتقسيط مع مواصلات عامة للمشاوير الطويلة تقريباً $alt في الشهر.';
  }

  @override
  String get roiRuleCardInterestTitle => 'سدد الكريدت كارد كله';

  @override
  String roiRuleCardInterestBody(String balance, String exampleRate) {
    return 'عليك $balance على الكريدت كارد وعندك كاش أكتر منه. السداد الكامل قبل ميعاد الكشف بيوفر الفوايد. معدل مثال للتوضيح: $exampleRate في الشهر.';
  }

  @override
  String get roiRuleSubscriptionsTitle => 'اشتراك سنوي واحد بدل كذا اشتراك';

  @override
  String roiRuleSubscriptionsBody(String monthly, String alt) {
    return 'بتدفع $monthly في الشهر على اشتراكات كتير. باقة سنوية مشتركة ممكن تنزلها لحوالين $alt في الشهر.';
  }

  @override
  String get roiRuleStaplesTitle => 'اشتري الأساسيات مرة واحدة يوم القبض';

  @override
  String roiRuleStaplesBody(String monthly, String alt) {
    return 'بتشتري الأساسيات على مرات صغيرة بـ $monthly في الشهر. شراء بالجملة مرة واحدة يوم القبض ممكن يخليها حوالين $alt.';
  }

  @override
  String get commonActionCopy => 'انسخ';

  @override
  String get commonActionContactSupport => 'كلّم الدعم';

  @override
  String get commonActionSignIn => 'سجّل دخول';

  @override
  String get commonActionSignOut => 'اخرج من الحساب';

  @override
  String get commonActionManage => 'إدارة';

  @override
  String get commonSupportCodeLabel => 'كود الدعم';

  @override
  String commonSupportCodeValue(String supportCode) {
    return '$supportCode';
  }

  @override
  String get commonSupportCodeCopied => 'اتنسخ ✓';

  @override
  String commonSupportCodeCopyA11y(String supportCode) {
    return 'انسخ كود الدعم $supportCode';
  }

  @override
  String get commonSupportHint => 'ادّي كود الدعم ده للدعم عشان يلاقي موبايلك.';

  @override
  String get settingsMainTitle => 'الإعدادات';

  @override
  String settingsMainFinishSetup(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n خطوة في الإعداد',
      many: 'فاضل $n خطوة في الإعداد',
      few: 'فاضل $n خطوات في الإعداد',
      two: 'فاضل خطوتين في الإعداد',
      one: 'فاضل خطوة واحدة في الإعداد',
    );
    return '$_temp0';
  }

  @override
  String get settingsMainGoldCardTitle => 'زغلول جولد';

  @override
  String settingsMainGoldActive(String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'monthly': 'جولد · شهري',
      'yearly': 'جولد · سنوي',
      'other': 'جولد',
    });
    return '$_temp0';
  }

  @override
  String get settingsMainFreePlanNote => 'إنت على الباقة المجانية';

  @override
  String get settingsMainSectionGeneral => 'عام';

  @override
  String get settingsMainSectionData => 'بياناتك';

  @override
  String get settingsMainPreferences => 'التفضيلات';

  @override
  String get settingsMainNotifications => 'التنبيهات';

  @override
  String get settingsMainCapture => 'زغلول بيقرا منين';

  @override
  String settingsMainCaptureSub(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'ok': 'كله شغال',
      'attention': 'محتاج انتباه',
      'other': 'لسه متظبطش',
    });
    return '$_temp0';
  }

  @override
  String get settingsMainCategories => 'التصنيفات';

  @override
  String get settingsMainBackup => 'نسخة احتياطية';

  @override
  String settingsMainBackupSub(String state, String date) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'never': 'لسه مفيش نسخة',
      'other': 'آخر نسخة $date',
    });
    return '$_temp0';
  }

  @override
  String get settingsMainExports => 'إكسيل وكشوف البنوك';

  @override
  String get settingsMainPrivacy => 'خصوصيتك';

  @override
  String get settingsMainAbout => 'عن زغلول';

  @override
  String get categoriesListTitle => 'التصنيفات';

  @override
  String get categoriesListTabCategories => 'التصنيفات';

  @override
  String get categoriesListTabRules => 'القواعد';

  @override
  String categoriesListSubCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n تصنيف فرعي',
      many: '$n تصنيف فرعي',
      few: '$n تصنيفات فرعية',
      two: 'تصنيفين فرعيين',
      one: 'تصنيف فرعي واحد',
    );
    return '$_temp0';
  }

  @override
  String get categoriesListSystemNote =>
      'دي تصنيفات زغلول الأساسية. جولد بيخليك تضيف تصنيفات فرعية.';

  @override
  String get categoriesListNew => 'تصنيف جديد';

  @override
  String get categoriesListNewSub => 'تصنيف فرعي جديد';

  @override
  String categoriesListRulesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n قاعدة',
      many: '$n قاعدة',
      few: '$n قواعد',
      two: 'قاعدتين',
      one: 'قاعدة واحدة',
      zero: 'مفيش قواعد',
    );
    return '$_temp0';
  }

  @override
  String get categoriesListRulesSearch => 'دوّر في القواعد';

  @override
  String categoriesListRuleA11y(String merchant, String category) {
    return '$merchant بيتصنف $category';
  }

  @override
  String get categoriesListRuleEditA11y => 'غيّر تصنيف القاعدة';

  @override
  String get categoriesListRuleDeleteA11y => 'امسح القاعدة';

  @override
  String get categoriesListRulesEmpty =>
      'لما تصلّح تصنيف، هسألك لو عايزني أفتكره.';

  @override
  String get categoriesListRuleDeleteTitle => 'تمسح القاعدة دي؟';

  @override
  String get categoriesListRuleDeleteBody =>
      'زغلول مش هيطبّقها على الحركات الجاية.';

  @override
  String get categoriesListRuleDeleted => 'القاعدة اتمسحت';

  @override
  String get categoriesListNoResults => 'مفيش قاعدة بالاسم ده';

  @override
  String get categoriesEditTitleNew => 'تصنيف جديد';

  @override
  String get categoriesEditTitleEdit => 'عدّل التصنيف';

  @override
  String get categoriesEditName => 'اسم التصنيف';

  @override
  String get categoriesEditParent => 'تحت تصنيف';

  @override
  String get categoriesEditParentNone => 'مفيش (تصنيف رئيسي)';

  @override
  String get categoriesEditBucket => 'النوع';

  @override
  String get categoriesEditBucketNeeds => 'أساسيات';

  @override
  String get categoriesEditBucketWants => 'رفاهيات';

  @override
  String get categoriesEditBucketObligations => 'التزامات';

  @override
  String get categoriesEditBucketSavings => 'تحويش';

  @override
  String get categoriesEditBucketIncome => 'دخل';

  @override
  String get categoriesEditBucketGiving => 'عطاء';

  @override
  String get categoriesEditBucketRequired => 'اختار النوع';

  @override
  String get categoriesEditIcon => 'الأيقونة';

  @override
  String get categoriesEditColor => 'اللون';

  @override
  String get categoriesEditDelete => 'امسح التصنيف';

  @override
  String categoriesEditDeleteTitle(String category) {
    return 'تمسح \"$category\"؟';
  }

  @override
  String get categoriesEditDeleteBody =>
      'اختار تصنيف تتنقل له حركاته قبل ما نمسحه.';

  @override
  String get categoriesEditMoveTo => 'انقل الحركات لـ';

  @override
  String get categoriesEditMoveRequired => 'اختار تصنيف تتنقل له الحركات';

  @override
  String get categoriesEditDeleteConfirm => 'امسح وانقل';

  @override
  String get categoriesEditDeleted => 'التصنيف اتمسح والحركات اتنقلت';

  @override
  String get categoriesEditLockedBody => 'التصنيفات الخاصة بيك مع جولد';

  @override
  String get templatesBuilderTitle => 'قالب رسالة جديد';

  @override
  String get templatesBuilderPickTitle => 'الصق رسالة أو اختار واحدة';

  @override
  String get templatesBuilderFromReview => 'من اللي مستني رأيك';

  @override
  String get templatesBuilderPaste => 'الصق رسالة';

  @override
  String get templatesBuilderEmpty => 'الصق رسالة من البنك عشان نبدأ';

  @override
  String get templatesBuilderPrivate =>
      'الرسالة بتفضل على موبايلك ومش بتتبعت لحد.';

  @override
  String get templatesBuilderTagTitle => 'علّم الأجزاء';

  @override
  String get templatesBuilderTapHint => 'دوس على الجزء وبعدين اختار هو إيه.';

  @override
  String get templatesBuilderTagAmount => 'المبلغ';

  @override
  String get templatesBuilderTagCurrency => 'العملة';

  @override
  String get templatesBuilderTagMerchant => 'التاجر';

  @override
  String get templatesBuilderTagLast4 => 'آخر أربع أرقام';

  @override
  String get templatesBuilderTagBalance => 'الرصيد';

  @override
  String get templatesBuilderTagDate => 'التاريخ';

  @override
  String get templatesBuilderDirection => 'الاتجاه';

  @override
  String get templatesBuilderSender => 'اسم المرسل';

  @override
  String get templatesBuilderSenderHint => 'زي ما بيظهر على الرسايل';

  @override
  String get templatesBuilderTestTitle => 'جرّب القالب';

  @override
  String templatesBuilderTestResult(String done, String total) {
    return 'الرسايل الشبه دي اللي القالب فهمها: $done من $total';
  }

  @override
  String get templatesBuilderTestFailTitle => 'في رسالة مافهمتهاش';

  @override
  String templatesBuilderTestFailReason(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'amount': 'مش لاقي المبلغ فيها.',
      'direction': 'مش عارف دي صرف ولا دخل.',
      'other': 'شكلها مختلف عن القالب.',
    });
    return '$_temp0';
  }

  @override
  String get templatesBuilderSave => 'احفظ القالب';

  @override
  String get templatesBuilderSaved => 'القالب اتحفظ ✓';

  @override
  String get templatesBuilderErrorAmount => 'علّم المبلغ الأول';

  @override
  String get templatesBuilderErrorSender => 'اكتب اسم المرسل';

  @override
  String get templatesBuilderErrorSelfParse =>
      'القالب لازم يقرا الرسالة اللي عملته عليها';

  @override
  String get templatesBuilderLockedBody =>
      'علّم زغلول يفهم رسايل بنك مش مدعوم، مع جولد';

  @override
  String get backupSettingsTitle => 'نسخة احتياطية';

  @override
  String get backupSettingsWhere => 'النسخة تتحفظ فين؟';

  @override
  String get backupSettingsAccount => 'الحساب';

  @override
  String get backupSettingsAccountChange => 'غيّر';

  @override
  String backupSettingsLast(String date, String size) {
    return 'آخر نسخة: $date · $size';
  }

  @override
  String get backupSettingsNever => 'لسه ما عملتش نسخة';

  @override
  String get backupSettingsFreeNudge =>
      'النسخة الأولى ببلاش، وبتحمي بياناتك لو الموبايل ضاع.';

  @override
  String get backupSettingsNow => 'اعمل نسخة دلوقتي';

  @override
  String get backupSettingsFreeReplaces => 'النسخة الجديدة بتحل محل القديمة.';

  @override
  String get backupSettingsAuto => 'نسخ تلقائي';

  @override
  String get backupSettingsAutoOff => 'مقفول';

  @override
  String get backupSettingsAutoDaily => 'كل يوم';

  @override
  String get backupSettingsAutoWeekly => 'كل أسبوع';

  @override
  String get backupSettingsAutoMonthly => 'كل شهر';

  @override
  String get backupSettingsAutoLocked => 'النسخ التلقائي مع جولد';

  @override
  String get backupSettingsVersions => 'النسخ المحفوظة';

  @override
  String get backupSettingsVersionsLocked => 'جولد بيحتفظ بخمس نسخ';

  @override
  String get backupSettingsGoldKeeps =>
      'لو بقيت جولد، نسختك الحالية بتبقى أول نسخة في السجل.';

  @override
  String get backupSettingsPassphrase => 'كلمة سر النسخة';

  @override
  String get backupSettingsPassphraseChange => 'غيّر';

  @override
  String get backupSettingsRestore => 'استرجاع نسخة';

  @override
  String get backupSettingsIncludes =>
      'في النسخة: حركاتك وإعداداتك وتصنيفاتك وقواعدك والكروت اللي مش بتتابعها.';

  @override
  String get backupSettingsExcludes =>
      'مفيهاش مفاتيح الحماية ولا أذونات الموبايل. هتفعّلهم من جديد بعد الاسترجاع.';

  @override
  String backupSettingsStale(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر نسخة بقالها $n يوم',
      many: 'آخر نسخة بقالها $n يوم',
      few: 'آخر نسخة بقالها $n أيام',
      two: 'آخر نسخة بقالها يومين',
      one: 'آخر نسخة بقالها يوم',
    );
    return '$_temp0';
  }

  @override
  String get backupSettingsRunning => 'بعمل النسخة…';

  @override
  String get backupSettingsCancelNote => 'تقدر تلغي قبل ما الرفع يخلص.';

  @override
  String get backupSettingsDone => 'النسخة اتعملت ✓';

  @override
  String get backupSettingsErrorNetwork =>
      'النسخة ماتعملتش لأن النت مش ثابت. النسخة اللي فاتت لسه موجودة.';

  @override
  String backupSettingsErrorStorage(String provider) {
    return 'المساحة على $provider خلصت. فضّي مساحة وجرّب تاني. النسخة اللي فاتت لسه موجودة.';
  }

  @override
  String backupSettingsErrorAuth(String provider) {
    return 'الدخول على $provider خلص. سجّل دخول تاني وجرّب تاني.';
  }

  @override
  String get backupSettingsErrorIcloud =>
      'iCloud مش شغال على الموبايل ده. سجّل دخول بحساب Apple من إعدادات الآيفون وشغّل iCloud Drive.';

  @override
  String get backupSettingsErrorGeneric =>
      'النسخة الاحتياطية ماتعملتش. جرّب تاني.';

  @override
  String get backupSettingsErrorNotConfiguredDev =>
      'النسخة الاحتياطية على Google Drive مش هتشتغل في نسخة التجربة دي: اتعملت من غير الـ client ID بتاع تسجيل الدخول بجوجل (ZAGHLOL_GOOGLE_SERVER_CLIENT_ID على أندرويد، ZAGHLOL_GOOGLE_IOS_CLIENT_ID على الآيفون). بياناتك في أمان على موبايلك. اعمل build للتطبيق تاني بالـ client ID من مشروع Google Cloud.';

  @override
  String get backupSettingsErrorNotConfigured =>
      'النسخة الاحتياطية على Google Drive مش متاحة في النسخة دي من زغلول. بياناتك في أمان على موبايلك. حدّث التطبيق وجرّب تاني.';

  @override
  String get backupSettingsPendingUpload =>
      'النسخة اتحفظت في iCloud على الموبايل، بس لسه بتترفع. هتتحسب نسختك الاحتياطية أول ما الرفع يخلص، فخلّي الموبايل على النت.';

  @override
  String get backupPassphraseTitle => 'اختار كلمة سر للنسخة';

  @override
  String get backupPassphraseNew => 'كلمة السر';

  @override
  String get backupPassphraseConfirm => 'اكتبها تاني';

  @override
  String get backupPassphraseWeak => 'ضعيفة';

  @override
  String get backupPassphraseFair => 'كويسة';

  @override
  String get backupPassphraseStrong => 'قوية';

  @override
  String get backupPassphraseWarning =>
      'لو نسيت كلمة السر، محدش يقدر يفتح نسختك، ولا حتى إحنا.';

  @override
  String get backupPassphraseUnderstand => 'فاهم إنها مش بتترجّع';

  @override
  String get backupPassphraseTooShort => 'استخدم عشرة حروف على الأقل';

  @override
  String get backupPassphraseMismatch => 'كلمة السر في الخانتين مش زي بعض';

  @override
  String get backupPassphraseAckRequired => 'علّم إنك فاهم الأول';

  @override
  String get backupPassphraseSave => 'احفظ وابدأ النسخة';

  @override
  String get backupPassphraseChangeTitle => 'غيّر كلمة سر النسخة';

  @override
  String get backupPassphraseCurrent => 'كلمة السر الحالية';

  @override
  String get backupPassphraseCurrentWrong => 'كلمة السر الحالية مش صح';

  @override
  String get backupPassphraseChanged => 'كلمة السر اتغيرت ✓';

  @override
  String get exportsMainTitle => 'إكسيل وكشوف البنوك';

  @override
  String get exportsMainExportSection => 'تصدير';

  @override
  String get exportsMainFormat => 'الصيغة';

  @override
  String get exportsMainFormatCsv => 'CSV';

  @override
  String get exportsMainFormatExcel => 'Excel';

  @override
  String get exportsMainDates => 'الفترة';

  @override
  String get exportsMainCategories => 'التصنيفات';

  @override
  String get exportsMainCategoriesAll => 'كل التصنيفات';

  @override
  String get exportsMainCards => 'الكروت';

  @override
  String get exportsMainPreview => 'معاينة أول عشرين صف';

  @override
  String get exportsMainPreviewEmpty => 'مفيش حركات في الفترة دي';

  @override
  String get exportsMainFreePreview => 'المعاينة ببلاش. التصدير مع جولد.';

  @override
  String get exportsMainExport => 'صدّر';

  @override
  String get exportsMainCurrencyNote =>
      'كل صف فيه عملته، ومفيش أي تحويل بين العملات.';

  @override
  String get exportsMainCsvGoalsNote =>
      'الأهداف وحركاتها في ملف الإكسل، مش في الـCSV.';

  @override
  String get exportsMainUnencrypted =>
      'الملف اللي بتصدّره مش متشفّر. احفظه في مكان بتثق فيه.';

  @override
  String get exportsMainPreparing => 'بجهّز الملف…';

  @override
  String get exportsMainReady => 'الملف جاهز ✓';

  @override
  String get exportsMainSave => 'احفظ الملف';

  @override
  String get exportsMainFailed => 'معرفتش أجهّز الملف. جرّب تاني.';

  @override
  String get exportsImportSection => 'استيراد';

  @override
  String get exportsImportZaghlolCsv => 'ملف زغلول CSV';

  @override
  String get exportsImportPdfTitle => 'كشف حساب PDF';

  @override
  String exportsImportPdfBanks(String banks) {
    return '$banks';
  }

  @override
  String get exportsImportOnlineTitle => 'كشف بنك أونلاين';

  @override
  String exportsImportOnlineBanks(String banks) {
    return '$banks';
  }

  @override
  String get exportsImportPick => 'اختار الملف';

  @override
  String get exportsImportParsing => 'بقرا الملف…';

  @override
  String get exportsImportPasswordTitle => 'الكشف محمي بكلمة سر';

  @override
  String get exportsImportPasswordBody =>
      'اكتب كلمة السر. بتتستخدم على موبايلك بس ومش بتتحفظ.';

  @override
  String get exportsImportPasswordLabel => 'كلمة سر الكشف';

  @override
  String get exportsImportPasswordWrong => 'كلمة السر دي غلط';

  @override
  String exportsImportFound(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لقيت $n حركة',
      many: 'لقيت $n حركة',
      few: 'لقيت $n حركات',
      two: 'لقيت حركتين',
      one: 'لقيت حركة واحدة',
    );
    return '$_temp0';
  }

  @override
  String exportsImportDuplicates(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حركة موجودة عندك (هتتخطى)',
      many: '$n حركة موجودة عندك (هتتخطى)',
      few: '$n حركات موجودة عندك (هتتخطى)',
      two: 'حركتين موجودين عندك (هيتخطوا)',
      one: 'حركة واحدة موجودة عندك (هتتخطى)',
    );
    return '$_temp0';
  }

  @override
  String exportsImportUntracked(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n كارت مش متتبعين (هيتخطوا)',
      many: '$n كارت مش متتبعين (هيتخطوا)',
      few: '$n كروت مش متتبعة (هتتخطى)',
      two: 'كارتين مش متتبعين (هيتخطوا)',
      one: 'كارت واحد مش متتبع (هيتخطى)',
    );
    return '$_temp0';
  }

  @override
  String exportsImportImportButton(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استورد $n حركة',
      many: 'استورد $n حركة',
      few: 'استورد $n حركات',
      two: 'استورد حركتين',
      one: 'استورد حركة',
    );
    return '$_temp0';
  }

  @override
  String get exportsImportNothingNew => 'كل الحركات دي موجودة عندك قبل كده';

  @override
  String get exportsImportImporting => 'بضيف الحركات…';

  @override
  String exportsImportDone(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اتضافت $n حركة ✓',
      many: 'اتضافت $n حركة ✓',
      few: 'اتضافت $n حركات ✓',
      two: 'اتضافت حركتين ✓',
      one: 'اتضافت حركة ✓',
    );
    return '$_temp0';
  }

  @override
  String get exportsImportEmptyTitle => 'مفيش حركات في الملف ده';

  @override
  String get exportsImportUnsupportedTitle => 'الملف ده مش كشف مدعوم';

  @override
  String exportsImportUnsupportedBody(String banks) {
    return 'دي الجهات المدعومة: $banks';
  }

  @override
  String get exportsImportWrongType => 'نوع الملف مش اللي اخترته';

  @override
  String get exportsImportFailed => 'معرفتش أقرا الملف. جرّب ملف تاني.';

  @override
  String get exportsImportLockedBody => 'ضيف شهور فاتت وكشوف البنوك مع جولد';

  @override
  String get goldPaywallTitle => 'زغلول جولد';

  @override
  String get goldPaywallCloseA11y => 'اقفل';

  @override
  String get goldPaywallHeadline => 'كل أدواتك في مكان واحد';

  @override
  String get goldPaywallBenefitCharts =>
      'تحليل أعمق للشارتات: قارن بالشهر اللي فات واعرف هتخلص فين';

  @override
  String get goldPaywallBenefitVoice => 'تسجيل بالصوت من غير حدود';

  @override
  String get goldPaywallBenefitExport => 'تصدير واستيراد وكشوف البنوك';

  @override
  String get goldPaywallBenefitBackup => 'نسخ تلقائي بخمس نسخ محفوظة';

  @override
  String get goldPaywallBenefitAssets => 'دهب وشهادات وأصول';

  @override
  String get goldPaywallBenefitCustom => 'تصنيفات وقوالب رسايل خاصة بيك';

  @override
  String goldPaywallPlanName(String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'monthly': 'شهري',
      'yearly': 'سنوي',
      'other': 'جولد',
    });
    return '$_temp0';
  }

  @override
  String goldPaywallPlanPrice(String plan, String storePrice) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'monthly': '$storePrice في الشهر',
      'yearly': '$storePrice في السنة',
      'other': '$storePrice',
    });
    return '$_temp0';
  }

  @override
  String get goldPaywallBestValue => 'الأوفر';

  @override
  String get goldPaywallContinue => 'يلا نشترك';

  @override
  String get goldPaywallPlanRequired => 'اختار باقة الأول';

  @override
  String get goldPaywallRestore => 'استرجع مشترياتي';

  @override
  String get goldPaywallTerms => 'الشروط';

  @override
  String get goldPaywallPrivacy => 'الخصوصية';

  @override
  String goldPaywallRenewal(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'يتجدد الاشتراك تلقائياً ما لم يُلغَ قبل نهاية الفترة من إعدادات حساب Apple.',
      'other': 'يتجدد الاشتراك تلقائياً ما لم يُلغَ قبل نهاية الفترة من Google Play.',
    });
    return '$_temp0';
  }

  @override
  String get goldPaywallRenewalSummary =>
      'بيتجدد لوحده وتقدر تلغيه من المتجر في أي وقت.';

  @override
  String get goldPaywallPricesLoading => 'بحمّل الأسعار…';

  @override
  String get goldPaywallPricesFailed =>
      'مش قادر أحمّل الأسعار. اتأكد من النت وجرّب تاني.';

  @override
  String get goldPaywallPurchasing => 'بفتح المتجر…';

  @override
  String get goldPaywallPending => 'الدفع لسه معلّق. جولد هيشتغل أول ما يتم.';

  @override
  String get goldPaywallVerifying => 'بتأكد من الدفع…';

  @override
  String get goldPaywallVerifyOffline => 'هكمّل التأكد أول ما النت يرجع.';

  @override
  String get goldPaywallSuccess => 'جولد اشتغل ✓';

  @override
  String get goldPaywallSuccessMascot =>
      'ألف مبروك. جولد اشتغل وكل حاجة اتفتحت.';

  @override
  String get goldPaywallCancelled => 'الشراء اتلغى. مفيش حاجة اتخصمت.';

  @override
  String get goldPaywallInvalid =>
      'مقدرناش نتأكد من الشراء. جرّب «استرجع مشترياتي»، ولو لسه كلّم الدعم.';

  @override
  String get goldPaywallStoreError => 'المتجر رجّع مشكلة. جرّب تاني كمان شوية.';

  @override
  String goldPaywallAlreadyGold(String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'monthly': 'إنت جولد: شهري',
      'yearly': 'إنت جولد: سنوي',
      'other': 'إنت جولد',
    });
    return '$_temp0';
  }

  @override
  String get goldPaywallProtectNote =>
      'بعد الشراء، سجّل دخول على الموبايل ده عشان تحمي الجولد.';

  @override
  String get goldAccountTitle => 'جولد وحسابك';

  @override
  String goldAccountPlan(String plan, String date) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'monthly': 'جولد · شهري · بيتجدد $date',
      'yearly': 'جولد · سنوي · بيتجدد $date',
      'other': 'الباقة المجانية',
    });
    return '$_temp0';
  }

  @override
  String get goldAccountSeeGold => 'شوف جولد';

  @override
  String get goldAccountManage => 'إدارة الاشتراك';

  @override
  String get goldAccountRestore => 'استرجع مشترياتي';

  @override
  String get goldAccountRestoring => 'بدوّر على مشترياتك…';

  @override
  String get goldAccountRestoreDone => 'الجولد رجع ✓';

  @override
  String get goldAccountRestoreNone =>
      'مفيش مشتريات أقدر أرجّعها على الحساب ده';

  @override
  String get goldAccountEndedTitle => 'الجولد خلص';

  @override
  String get goldAccountEndedBody =>
      'بياناتك كلها لسه موجودة، وتقدر ترجع جولد في أي وقت.';

  @override
  String get goldAccountOtherPhone => 'استخدم جولد على موبايل تاني (اختياري)';

  @override
  String get goldAccountGoogle => 'كمّل بحساب Google';

  @override
  String get goldAccountApple => 'كمّل بحساب Apple';

  @override
  String get goldAccountPrivacy =>
      'بنربط باقة جولد بس. بيانات فلوسك عمرها ما بتتبعت.';

  @override
  String get goldAccountSigningIn => 'بدخل…';

  @override
  String get goldAccountSignInCancelled => 'الدخول اتلغى.';

  @override
  String get goldAccountSignInFailed => 'الدخول ما كملش. جرّب تاني.';

  @override
  String get goldAccountSignInAgain => 'سجّل دخول تاني عشان تكمّل';

  @override
  String goldAccountSignedInAs(String email) {
    return 'داخل بـ $email';
  }

  @override
  String goldAccountNextMove(String date) {
    return 'تقدر تنقل الجولد تاني يوم $date';
  }

  @override
  String get goldAccountSignOutTitle => 'تخرج من الحساب؟';

  @override
  String goldAccountSignOutBody(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'linked': 'بياناتك كلها هتفضل على الموبايل. الجولد هيقف على الموبايل ده لحد ما تسجّل دخول تاني بنفس الحساب.',
      'other': 'بياناتك كلها هتفضل على الموبايل، والجولد هيفضل شغال.',
    });
    return '$_temp0';
  }

  @override
  String get goldAccountReplaceTitle => 'الموبايل ده مربوط بحساب تاني';

  @override
  String get goldAccountReplaceBody =>
      'تربطه بالحساب ده بدله؟ باقة الجولد بس هي اللي بتتربط.';

  @override
  String get goldAccountReplaceConfirm => 'اربطه بالحساب ده';

  @override
  String get goldAccountLostPhone =>
      'موبايلك القديم ضاع أو اتباع؟ كلّم الدعم وهنساعدك.';

  @override
  String get goldAccountDeleteRow => 'امسح الحساب';

  @override
  String get goldAccountDeleteTitle => 'تمسح حسابك؟';

  @override
  String get goldAccountDeleteBody =>
      'هنمسح حسابك والربط بالجولد من عندنا. مشترياتك هتفضل على حساب المتجر بتاعك.';

  @override
  String get goldAccountDeleteConfirm => 'امسح الحساب';

  @override
  String get goldAccountDeleted => 'الحساب اتمسح';

  @override
  String get goldSeatCooldownTitle => 'نقلت الجولد من قريب';

  @override
  String goldSeatCooldownBody(String date) {
    return 'تقدر تنقله تاني يوم $date، أو كلّم الدعم.';
  }

  @override
  String get goldSeatAttestTitle => 'مقدرناش نتأكد من الموبايل ده';

  @override
  String get goldSeatAttestBody =>
      'جرّب تاني بعد شوية. لو لسه، سجّل دخول بالحساب اللي اشتريت بيه، أو كلّم الدعم.';

  @override
  String get goldSeatAttestPlayServices =>
      'حدّث خدمات Google Play من المتجر وجرّب تاني.';

  @override
  String get goldSeatAttestUnavailable =>
      'التأكد من الموبايل مش متاح دلوقتي. سجّل دخول بالحساب اللي اشتريت بيه، أو كلّم الدعم.';

  @override
  String get goldSeatAccountRequiredTitle => 'سجّل دخول الأول';

  @override
  String get goldSeatAccountRequiredBody =>
      'سجّل دخول بالحساب اللي اشتريت بيه.';

  @override
  String get goldSeatMovedUserTitle => 'الجولد اتنقل لموبايل تاني';

  @override
  String get goldSeatMovedUserBody =>
      'لو عايزه على الموبايل ده، استرجع مشترياتك أو سجّل دخول.';

  @override
  String get goldSeatVerifiedNoSeatTitle =>
      'دفعتك اتأكدت، بس الجولد مش على الموبايل ده';

  @override
  String get goldSeatVerifiedNoSeatBody => 'لو عايزه هنا، دوس استرجع مشترياتك.';

  @override
  String get goldSeatMovedSupportTitle => 'الدعم نقل الجولد لموبايل تاني';

  @override
  String get goldSeatMovedSupportBody =>
      'لو ده مش اللي طلبته، كلّم الدعم وادّيهم كود الدعم.';

  @override
  String get goldSeatPausedTitle => 'الجولد واقف مؤقتاً';

  @override
  String get goldSeatPausedBody =>
      'سجّل دخول عشان تستخدم الجولد على الموبايل ده. مكانك محفوظ ومش هيتحسب نقلة.';

  @override
  String get goldSeatTamperedTitle => 'اتصل بالنت عشان نتأكد من الجولد';

  @override
  String get goldSeatTamperedBody =>
      'ساعة الموبايل اتغيّرت. أول ما النت يشتغل هنتأكد، وبياناتك كلها لسه موجودة.';

  @override
  String goldSeatHeldElsewhere(String date) {
    return 'الدفع تم. الجولد لسه على الموبايل التاني، وتقدر تنقله يوم $date.';
  }

  @override
  String get goldSeatHeldElsewhereAccount =>
      'الدفع تم. عشان الجولد ييجي هنا، سجّل دخول بالحساب اللي عليه الجولد.';

  @override
  String get goldSeatSupportNoticeTitle => 'الدعم ربط الجولد بحساب';

  @override
  String get goldSeatSupportNoticeBody =>
      'الدعم ربط الجولد بتاعك بحساب. لو ده مش إنت، كلّم الدعم.';

  @override
  String get goldSeatSignInLinked =>
      'الحساب اتربط، بس الجولد لسه مجاش على الموبايل ده.';

  @override
  String get goldSeatRestoreSuggested =>
      'جرّب «استرجع مشترياتي»، والجولد هيرجع على الموبايل ده.';

  @override
  String get goldSeatRestoreAction => 'استرجع مشترياتي';

  @override
  String goldSeatSupportPath(String date) {
    return 'الجولد مش هينفع ينتقل للموبايل ده قبل يوم $date. كلّم الدعم وهنساعدك.';
  }

  @override
  String get goldSeatProtectTitle => 'سجّل دخول هنا عشان تحمي الجولد';

  @override
  String get goldSeatProtectBody =>
      'الربط بيتعمل من الموبايل اللي اشتريت عليه بس. بعدها تقدر تنقل الجولد لموبايل جديد بحسابك.';

  @override
  String get goldSeatProtectDone => 'الجولد اتربط بحسابك ✓';

  @override
  String goldSeatDeleteWarning(String state, String date) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'cooldown':
          'لو مسحت كل حاجة، هيتحسب إن الجولد اتنقل، ومش هتقدر ترجّعه على الموبايل ده قبل يوم $date.',
      'other': 'لو مسحت كل حاجة ورجعت الجولد، ده هيتحسب نقلة الشهر ده.',
    });
    return '$_temp0';
  }

  @override
  String get notificationsSettingsTitle => 'التنبيهات';

  @override
  String get notificationsSettingsBudget => 'تنبيهات الميزانية';

  @override
  String get notificationsSettingsSpikes => 'لما الصرف يزيد';

  @override
  String get notificationsSettingsDues => 'الأقساط والفواتير';

  @override
  String notificationsSettingsDueDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبلها بـ $n يوم',
      many: 'قبلها بـ $n يوم',
      few: 'قبلها بـ $n أيام',
      two: 'قبلها بيومين',
      one: 'قبلها بيوم',
      zero: 'يوم الميعاد نفسه',
    );
    return '$_temp0';
  }

  @override
  String get notificationsSettingsDuplicates => 'حركة اتسجلت مرتين';

  @override
  String get notificationsSettingsRenewals => 'فواتير اتضافت لوحدها';

  @override
  String get notificationsSettingsBackup => 'مشاكل النسخة الاحتياطية';

  @override
  String get notificationsSettingsWeekly => 'ملخص الأسبوع';

  @override
  String get notificationsSettingsWeeklySub => 'كل جمعة الصبح';

  @override
  String get notificationsSettingsQuiet => 'ساعات الهدوء';

  @override
  String notificationsSettingsQuietRange(String start, String end) {
    return 'من $start لحد $end';
  }

  @override
  String get notificationsSettingsHideAmounts => 'اخفي المبالغ على شاشة القفل';

  @override
  String get notificationsSettingsHideAmountsHint =>
      'التنبيه بيوصل من غير مبلغ ولا اسم تاجر.';

  @override
  String get notificationsSettingsDaysRange =>
      'اختار من يوم الميعاد لحد تلاتين يوم قبله';

  @override
  String get notificationsSettingsQuietSame =>
      'بداية ونهاية ساعات الهدوء لازم يختلفوا';

  @override
  String get notificationsSettingsOsOffTitle => 'التنبيهات مقفولة لزغلول';

  @override
  String get notificationsSettingsOsOffBody =>
      'شغّلها من إعدادات الموبايل عشان توصلك.';

  @override
  String get notificationsAlertBudgetNearTitle => 'قربت توصل لحد الميزانية';

  @override
  String notificationsAlertBudgetNear(
    String percent,
    String category,
    String left,
  ) {
    return 'صرفت $percent من ميزانية $category، وفاضلك $left.';
  }

  @override
  String notificationsAlertBudgetNearHidden(String category) {
    return 'ميزانية $category قربت تخلص.';
  }

  @override
  String get notificationsAlertBudgetReachedTitle => 'وصلت لحد الميزانية';

  @override
  String notificationsAlertBudgetReached(
    String category,
    String spent,
    String budget,
  ) {
    return 'ميزانية $category خلصت: صرفت $spent من $budget.';
  }

  @override
  String notificationsAlertBudgetReachedHidden(String category) {
    return 'ميزانية $category خلصت.';
  }

  @override
  String get notificationsAlertSpikeTitle => 'صرفك النهارده أكتر من المعتاد';

  @override
  String notificationsAlertSpike(String spent, String delta) {
    return 'صرفت النهارده $spent، أكتر من المعتاد بـ $delta.';
  }

  @override
  String get notificationsAlertSpikeHidden =>
      'صرفك النهارده أكتر من المعتاد. افتح زغلول وراجع.';

  @override
  String get notificationsAlertDueTitle => 'قسط أو فاتورة قربت';

  @override
  String notificationsAlertDue(
    int count,
    String item,
    String amount,
    String n,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$item بيستحق بعد $n يوم: $amount',
      many: '$item بيستحق بعد $n يوم: $amount',
      few: '$item بيستحق بعد $n أيام: $amount',
      two: '$item بيستحق بعد يومين: $amount',
      one: '$item بيستحق بكرة: $amount',
      zero: '$item بيستحق النهارده: $amount',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAlertDueHidden => 'عندك قسط أو فاتورة بتستحق قريب.';

  @override
  String notificationsAlertOverdueTitle(String name) {
    return '$name عدّى ميعاده';
  }

  @override
  String notificationsAlertOverdue(int count, String n, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كان المفروض يتدفع من $n يوم بـ $amount. دفعته؟',
      many: 'كان المفروض يتدفع من $n يوم بـ $amount. دفعته؟',
      few: 'كان المفروض يتدفع من $n أيام بـ $amount. دفعته؟',
      two: 'كان المفروض يتدفع من يومين بـ $amount. دفعته؟',
      one: 'كان المفروض يتدفع من يوم بـ $amount. دفعته؟',
    );
    return '$_temp0';
  }

  @override
  String notificationsAlertOverdueHidden(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كان المفروض يتدفع من $n يوم. دفعته؟',
      many: 'كان المفروض يتدفع من $n يوم. دفعته؟',
      few: 'كان المفروض يتدفع من $n أيام. دفعته؟',
      two: 'كان المفروض يتدفع من يومين. دفعته؟',
      one: 'كان المفروض يتدفع من يوم. دفعته؟',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAlertOverdueActionPaid => 'أيوه دفعته';

  @override
  String get notificationsAlertDuplicateTitle => 'ممكن حركة تكون اتسجلت مرتين';

  @override
  String notificationsAlertDuplicate(String merchant, String amount) {
    return '$merchant: $amount ظهرت مرتين تقريباً في نفس الوقت. بص عليها.';
  }

  @override
  String get notificationsAlertDuplicateHidden =>
      'في حركة ممكن تكون مكررة. افتح زغلول وراجعها.';

  @override
  String get notificationsAlertRenewalTitle => 'اشتراك هيتجدد';

  @override
  String notificationsAlertRenewal(
    String merchant,
    String date,
    String amount,
  ) {
    return '$merchant هيتجدد يوم $date بـ $amount.';
  }

  @override
  String get notificationsAlertRenewalHidden => 'في اشتراك هيتجدد قريب.';

  @override
  String get notificationsAlertBackupTitle => 'النسخة الاحتياطية ماتعملتش';

  @override
  String get notificationsAlertBackupBody =>
      'جرّب تاني من الإعدادات. بياناتك لسه على الموبايل.';

  @override
  String get notificationsAlertWeeklyTitle => 'ملخص أسبوعك جاهز';

  @override
  String notificationsAlertWeekly(String spent, String category) {
    return 'صرفت $spent الأسبوع ده، وأكتر حاجة كانت $category.';
  }

  @override
  String get notificationsAlertWeeklyHidden =>
      'ملخص أسبوعك جاهز. افتح زغلول تشوفه.';

  @override
  String get privacyMainTitle => 'خصوصيتك';

  @override
  String get privacyMainStaysTitle => 'اللي بيفضل على موبايلك';

  @override
  String get privacyMainStaysBody =>
      'رسايلك وحركاتك وأرصدتك وميزانياتك وأصولك وقواعدك. كله متشفّر.';

  @override
  String get privacyMainAppLock => 'قفل التطبيق';

  @override
  String get privacyMainServerRow => 'اللي سيرفر زغلول يعرفه عنك';

  @override
  String get privacyServerTitle => 'اللي سيرفر زغلول يعرفه عنك';

  @override
  String get privacyServerSummary =>
      'فلوسك وحركاتك عمرها ما بتسيب موبايلك. السيرفر بيعرف الحاجات دي بس:';

  @override
  String get privacyServerItemId =>
      'رقم عشوائي للتطبيق، مش اسمك ولا رقم موبايلك';

  @override
  String get privacyServerItemPurchase => 'شراء الجولد بتاعك، عشان نتأكد منه';

  @override
  String get privacyServerItemSignIn => 'تسجيل دخولك، لو استخدمته بس';

  @override
  String get privacyServerItemMerchants => 'أسماء التجار، لو سمحت بس';

  @override
  String get privacyServerItemVersion =>
      'نوع الموبايل وإصدار التطبيق وإصدار قايمة التجار';

  @override
  String get privacyServerItemAttest =>
      'إثبات إن الموبايل حقيقي (Play Integrity أو App Attest) وقت الاسترجاع، وأحياناً وقت الشراء';

  @override
  String get privacyServerItemBankRequest =>
      'طلب دعم بنك، لو طلبته بس: اسم البنك وبلده ونوع التنبيه';

  @override
  String get privacyServerSeatKeysSummary =>
      'على الآيفون بس: زغلول بيعرف إن التثبيتات القديمة كانت على نفس الموبايل.';

  @override
  String get privacyServerSeatKeys =>
      'على الآيفون، يرسل التطبيق عند الاسترجاع أو تسجيل الدخول إثباتاً من هذا التثبيت ومن حتى أربعة تثبيتات سابقة، ليعرف الخادم أنها على الجهاز نفسه. يحفظ الخادم صورة مشفّرة فقط، ولا يسجّل المفاتيح.';

  @override
  String get privacyServerDeleteKeepsSummary =>
      'لو مسحت كل حاجة من الآيفون، الجولد يقدر يرجع عليه من غير نقلة.';

  @override
  String get privacyServerDeleteKeeps =>
      'يُبقي «امسح كل حاجة» على الآيفون مفاتيح التعريف على الجهاز، ليعود الجولد إليه دون احتساب نقلة. ويحتفظ الخادم بتجزئة مفتاحية للمفتاح مع الشراء حتى يُحذف الشراء. مسح الآيفون بالكامل يزيلها.';

  @override
  String get privacyServerTimeNonceSummary =>
      'رقم عشوائي بيتأكد بيه السيرفر من الوقت، ومفيهوش أي حاجة عنك.';

  @override
  String get privacyServerTimeNonce =>
      'تحمل بعض الطلبات رقماً عشوائياً يُستخدم مرة واحدة للتحقق من الوقت. لا يتضمن أي معلومة عن الجهاز أو المستخدم، ولا يُخزَّن.';

  @override
  String get privacyServerSupportNoticeSummary =>
      'لو الدعم ربط الجولد بحساب، موبايلك اللي اشتريت عليه بيتبلّغ.';

  @override
  String get privacyServerSupportNotice =>
      'إذا ربط الدعم الجولد بحساب، يُبلَّغ الهاتف الذي اشتُري عليه عند اتصاله التالي. يكرّر الخادم الإشعار حتى تؤكد مزامنة ذلك الهاتف استلامه، حتى لا يضيع إن فُقدت الاستجابة.';

  @override
  String get privacyServerSupportRowsSummary =>
      'لما تمسح حسابك، بنمسح كل حاجة، وأثر الدعم بيتمسح بعد سنة.';

  @override
  String get privacyServerSupportRows =>
      'عند حذف الحساب تُحذف بياناته من الخادم، عدا سجلات تدقيق الدعم التي تحمل بصمة مشفّرة للبريد ومعرّف الحساب، وتُحذف تلقائياً بعد سنة من إنشائها.';

  @override
  String get privacyContributeLabel => 'ساعد في تحسين قايمة التجار';

  @override
  String get privacyContributeSentence =>
      'لو شغّلتها، بنبعت اسم التاجر والتصنيف اللي اخترته بس.';

  @override
  String get voiceOnlineConsentLabel => 'التعرّف على الصوت أونلاين';

  @override
  String get voiceOnlineConsentSentence =>
      'بس لو تليفونك مش بيعرف يسمعك من غير نت. الصوت بيروح جوجل أو أبل، مش زغلول.';

  @override
  String get privacyContributeInfoTitle => 'بالظبط إيه اللي بيتبعت؟';

  @override
  String get privacyContributeSends =>
      'بنبعت: اسم التاجر بعد تنضيفه، وكود البنك، والتصنيف اللي اخترته.';

  @override
  String get privacyContributeNeverSends =>
      'مبنبعتش: مبالغ، ولا تواريخ، ولا أرقام كروت، ولا أرقام تليفونات، ولا حسابات إنستاباي، ولا أسماء ناس.';

  @override
  String get privacyContributeFilters =>
      'بنستبعد أي اسم شكله اسم شخص، والتصنيفات الخاصة بيك عمرها ما بتتبعت.';

  @override
  String get privacyContributeOffHint => 'تقدر تقفلها في أي وقت.';

  @override
  String get privacyContributeTurnedOn =>
      'شكراً. هنبعت اسم التاجر والتصنيف بس.';

  @override
  String privacyRootedRow(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'الآيفون ده متعمله جيلبريك، فحماية بياناتك أضعف.',
      'other': 'الموبايل ده متعمله روت، فحماية بياناتك أضعف.',
    });
    return '$_temp0';
  }

  @override
  String get privacyRootedTitle => 'يعني إيه حماية أضعف؟';

  @override
  String get privacyRootedBody =>
      'على موبايل متعدّل، تطبيق تاني ممكن يوصل لملفات زغلول بسهولة أكتر. بياناتك لسه متشفّرة، بس الأمان مش كامل.';

  @override
  String get privacyDeleteRow => 'امسح كل حاجة';

  @override
  String get privacyDeleteTitle => 'تمسح كل حاجة من على الموبايل ده؟';

  @override
  String get privacyDeleteBody =>
      'هنمسح كل حركاتك وإعداداتك من على الموبايل ده. مفيش رجوع.';

  @override
  String privacyDeleteLastBackup(String date) {
    return 'آخر نسخة احتياطية: $date';
  }

  @override
  String get privacyDeleteNoBackup =>
      'مفيش نسخة احتياطية. اللي هتمسحه مش هيرجع.';

  @override
  String get privacyDeleteIosKeys =>
      'على الآيفون، مفاتيح تعريف الموبايل بتفضل عليه عشان الجولد يرجع من غير نقلة، ومفيهاش أي بيانات مالية. مسح الآيفون كله بيشيلها.';

  @override
  String get privacyDeleteIosServer =>
      'والسيرفر بيحتفظ بصورة مشفّرة من المفتاح مع الشراء لحد ما الشراء يتمسح.';

  @override
  String get privacyDeleteTypePrompt => 'اكتب «احذف» أو DELETE عشان تأكد';

  @override
  String get privacyDeleteTypeLabel => 'كلمة التأكيد';

  @override
  String get privacyDeleteTypeMismatch => 'الكلمة مش مطابقة';

  @override
  String get privacyDeleteConfirm => 'امسح كل حاجة';

  @override
  String get privacyDeleteWorking => 'بمسح…';

  @override
  String get privacyDeleteServerCopy =>
      'النسخة اللي على السيرفر هتنتهي لوحدها.';

  @override
  String get widgetOpenZaghlol => 'افتح زغلول';

  @override
  String get privacyDeleteBackupsKept =>
      'النسخ الاحتياطية اللي على Google Drive أو iCloud هتفضل زي ما هي. لو عايز تمسحها، امسحها من هناك.';

  @override
  String get privacyDeleteStoreAccountKept =>
      'شراءك من المتجر وحسابك مش هيتأثروا.';

  @override
  String get privacyDeleteFailed =>
      'مقدرناش نمسح كل حاجة. افتح زغلول تاني وهنكمّل.';

  @override
  String get settingsPrefsTitle => 'التفضيلات';

  @override
  String get settingsPrefsLanguage => 'اللغة';

  @override
  String get settingsPrefsLanguageAr => 'العربية';

  @override
  String get settingsPrefsLanguageEn => 'English';

  @override
  String get settingsPrefsDigits => 'الأرقام';

  @override
  String get settingsPrefsDigitsArabic => 'عربي';

  @override
  String get settingsPrefsDigitsWestern => 'إنجليزي';

  @override
  String get settingsPrefsTheme => 'الشكل';

  @override
  String get settingsPrefsThemeSystem => 'زي الموبايل';

  @override
  String get settingsPrefsThemeLight => 'فاتح';

  @override
  String get settingsPrefsThemeDark => 'غامق';

  @override
  String get settingsPrefsThemeDarkQuip => 'يعني تبقى فلوسك والمود؟';

  @override
  String get settingsPrefsCurrency => 'العملة الأساسية';

  @override
  String get settingsPrefsApprox => 'اعرض مجموع تقريبي (≈)';

  @override
  String get settingsPrefsApproxHint =>
      'بيتحسب بسعر تقريبي ومكتوب عليه كده. مفيش حاجة بتتحوّل فعلاً.';

  @override
  String get settingsPrefsCombineInto => 'حوّل المجموع لـ';

  @override
  String get settingsPrefsPayday => 'يوم القبض';

  @override
  String settingsPrefsPaydayDay(String day) {
    return 'يوم $day';
  }

  @override
  String get settingsPrefsPaydayMonth => 'أول الشهر';

  @override
  String get settingsPrefsPaydayRange =>
      'اختار يوم من أول الشهر لحد تمانية وعشرين';

  @override
  String get settingsPrefsPaydayChangeTitle => 'تغيّر يوم القبض في نص الشهر؟';

  @override
  String get settingsPrefsPaydayChangeBody =>
      'الشهر الحالي هيخلص بدري، وهيبدأ شهر جديد من يوم القبض الجديد.';

  @override
  String get settingsPrefsIncome => 'هدف الدخل الشهري';

  @override
  String get settingsPrefsIncomeOptional => 'اختياري';

  @override
  String get settingsPrefsIncomeNegative => 'المبلغ ميكونش بالسالب';

  @override
  String get settingsPrefsAppLock => 'قفل التطبيق';

  @override
  String get settingsPrefsLockAfter => 'اقفل بعد';

  @override
  String get settingsPrefsLockImmediately => 'على طول';

  @override
  String settingsPrefsLockAfterMinutes(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دقيقة',
      many: '$n دقيقة',
      few: '$n دقايق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String settingsPrefsBiometricsUnavailable(String platform) {
    String _temp0 = intl.Intl.selectLogic(platform, {
      'ios': 'البصمة مش متاحة. هنستخدم كود الآيفون بدلها.',
      'other': 'البصمة مش متاحة. هنستخدم قفل الموبايل بدلها.',
    });
    return '$_temp0';
  }

  @override
  String get shareStudioTitle => 'شارك إنجازك';

  @override
  String get shareStudioCloseA11y => 'اقفل';

  @override
  String get shareStudioTemplateSavings => 'التحويش';

  @override
  String get shareStudioTemplateDelivery => 'تقليل الدليفري';

  @override
  String get shareStudioTemplateBudget => 'تحت الميزانية';

  @override
  String get shareStudioShowAmounts => 'اعرض المبالغ';

  @override
  String get shareStudioShowAmountsHint => 'وإنت مقفلها بتظهر النسب بس.';

  @override
  String get shareStudioCertificate => 'شهادة تقدير من الكابتن زغلول';

  @override
  String shareStudioCardSavings(String percent) {
    return 'وفرت $percent من مرتبي الشهر ده!';
  }

  @override
  String shareStudioCardSavingsAmount(String amount) {
    return 'وفرت $amount الشهر ده!';
  }

  @override
  String shareStudioCardDelivery(String percent) {
    return 'قللت الدليفري $percent الشهر ده!';
  }

  @override
  String shareStudioCardDeliveryAmount(String amount) {
    return 'قللت الدليفري $amount الشهر ده!';
  }

  @override
  String shareStudioCardBudget(String percent) {
    return 'خلصت الشهر تحت الميزانية بـ $percent!';
  }

  @override
  String shareStudioCardBudgetAmount(String amount) {
    return 'خلصت الشهر تحت الميزانية بـ $amount!';
  }

  @override
  String get shareStudioHashtag => '#زغلول_ضبط_الميزانية';

  @override
  String get shareStudioShare => 'شارك';

  @override
  String shareStudioPreviewA11y(String text) {
    return 'معاينة الكارت: $text';
  }

  @override
  String get shareStudioUnencrypted =>
      'الصورة مش متشفّرة، ولما تشاركها بتبقى بره زغلول.';

  @override
  String get shareStudioEmptyTitle => 'لسه مفيش إنجاز تشاركه';

  @override
  String get shareStudioEmptyBody => 'كمّل تسجيل وهتلاقي إنجازات هنا.';

  @override
  String get shareStudioRendering => 'بجهّز الكارت…';

  @override
  String get shareStudioRenderFailed => 'معرفتش أجهّز الصورة. جرّب تاني.';

  @override
  String get aboutMainTitle => 'عن زغلول';

  @override
  String aboutMainVersion(String appVersion, String build) {
    return 'الإصدار $appVersion (رقم $build)';
  }

  @override
  String aboutMainCatalog(String date) {
    return 'قايمة التجار اتحدّثت $date';
  }

  @override
  String aboutMainPrices(String date) {
    return 'الأسعار اتحدّثت $date';
  }

  @override
  String get aboutMainCatalogNever =>
      'قايمة التجار: لسه ما اتحدّثتش (شغال من غير نت)';

  @override
  String get aboutMainPricesNever => 'الأسعار: لسه ما اتحدّثتش';

  @override
  String get aboutMainTerms => 'الشروط';

  @override
  String get aboutMainPrivacy => 'سياسة الخصوصية';

  @override
  String get aboutMainLicenses => 'تراخيص المصدر المفتوح';

  @override
  String get aboutMainDisclaimers => 'تنبيهات مهمة';

  @override
  String get aboutMainSupport => 'كلّم الدعم';

  @override
  String get aboutMainSupportSubject => 'مساعدة في زغلول';

  @override
  String get aboutDiagTitle => 'بيانات تشخيص';

  @override
  String get aboutDiagBody =>
      'ملف فيه أكواد أعطال بس، من غير رسايل ولا مبالغ ولا أسماء. تبعته للدعم لو احتجت.';

  @override
  String get aboutDiagShare => 'ابعت الملف';

  @override
  String get aboutDiagEmpty => 'مفيش أعطال مسجلة.';

  @override
  String get legalTermsSummary =>
      'الشروط باختصار: بتستخدم زغلول لإدارة فلوسك بنفسك، وقرارك المالي مسؤوليتك.';

  @override
  String get legalTermsOpen => 'اقرا الشروط كاملة';

  @override
  String get legalPrivacySummary =>
      'الخصوصية باختصار: بيانات فلوسك بتفضل على موبايلك، والسيرفر مبيعرفش غير اللي مكتوب في «خصوصيتك».';

  @override
  String get legalPrivacyOpen => 'اقرا السياسة كاملة';

  @override
  String get legalLicensesSummary =>
      'زغلول بيستخدم برامج مفتوحة المصدر، وده ترخيص كل واحد منها.';

  @override
  String get legalLicensesTitle => 'تراخيص المصدر المفتوح';

  @override
  String get legalDisclaimerTitle => 'تنبيهات مهمة';

  @override
  String get legalDisclaimerCoachingSummary =>
      'نصايح زغلول أفكار عامة، مش نصيحة مالية.';

  @override
  String get legalDisclaimerCoaching =>
      'توجيهات الكابتن زغلول وتفسيرات الرسوم البيانية واقتراحاته أفكار عامة للتوعية، وليست نصيحة مالية أو استثمارية أو قانونية. القرار النهائي لك.';

  @override
  String get legalDisclaimerEstimatesSummary =>
      'الأرقام تقريبية، وكشف البنك هو المرجع.';

  @override
  String get legalDisclaimerEstimates =>
      'الأرقام المعروضة تقديرية، ومبنية على الرسائل التي يقرؤها التطبيق وعلى ما تدخله بنفسك، وقد تختلف عن كشوف حساباتك الرسمية.';

  @override
  String get legalDisclaimerPricesSummary =>
      'أسعار الدهب والعملات إرشادية، وممكن تتأخر عن السوق.';

  @override
  String get legalDisclaimerPrices =>
      'أسعار الذهب والعملات المعروضة إرشادية فقط، وقد تتأخر أو تختلف عن سعر السوق وقت التنفيذ.';

  @override
  String get legalDisclaimerZakahRef =>
      'حساب الزكاة تقدير مش فتوى. التفاصيل في شاشة الزكاة.';

  @override
  String get legalDisclaimerRoiRef =>
      'نصايح الاستثمار أفكار عامة مش نصيحة مالية. التفاصيل في شاشة النصايح.';

  @override
  String get legalDisclaimerFooter => 'زغلول بيدّي أفكار عامة، مش نصيحة مالية.';

  @override
  String get errorsGenericUnexpectedTitle => 'حصلت مشكلة صغيرة';

  @override
  String get errorsGenericUnexpectedBody =>
      'مش بسببك، وبياناتك في أمان على موبايلك. ارجع للرئيسية وجرّب تاني.';

  @override
  String get errorsGenericGoHome => 'ارجع للرئيسية';

  @override
  String get errorsGenericActionFailed =>
      'الحاجة دي ماتمتش. جرّب تاني كمان شوية.';

  @override
  String get errorsNetworkOffline =>
      'مفيش نت دلوقتي. اللي بتشوفه محفوظ على موبايلك.';

  @override
  String get errorsNetworkTimeout => 'الاتصال أخد وقت طويل. جرّب تاني.';

  @override
  String get errorsNetworkServer => 'السيرفر مشغول دلوقتي. هنجرّب تاني لوحدنا.';

  @override
  String get errorsNetworkRateLimited =>
      'الطلبات كتير شوية. استنى شوية وجرّب تاني.';

  @override
  String get errorsStorageOpenTitle => 'مقدرناش نفتح بياناتك';

  @override
  String get errorsStorageOpenBody =>
      'ممكن ترجّعها من نسخة احتياطية أو تبدأ من جديد. الملف القديم هيفضل لحد ما تختار.';

  @override
  String get errorsStorageRestore => 'استرجع من نسخة';

  @override
  String get errorsStorageStartFreshWarn =>
      'هنمسح الملف القديم اللي مش بيتفتح. مفيش رجوع.';

  @override
  String get errorsStorageFull =>
      'المساحة على الموبايل خلصت. فضّي مساحة وجرّب تاني. الرسايل اللي وصلت متحفظة.';

  @override
  String get errorsStorageMigrationTitle => 'التحديث ماكملش';

  @override
  String get errorsStorageMigrationBody =>
      'رجّعنا بياناتك زي ما كانت. جرّب تاني.';

  @override
  String get errorsStorageIo => 'حصلت مشكلة في قراية أو حفظ ملف. جرّب تاني.';

  @override
  String get errorsCapturePermission =>
      'الإذن ده مقفول. شغّله من إعدادات الموبايل.';

  @override
  String get errorsCaptureUnavailable => 'الحاجة دي مش متاحة على الموبايل ده.';

  @override
  String get errorsCaptureSpool =>
      'في رسايل مقدرتش أقراها. دوّر في الرسايل القديمة تاني.';

  @override
  String get errorsCaptureKeyChanged =>
      'الحماية على الموبايل اتجدّدت بعد تغيير القفل، ورسايل مستنية ممكن تكون ضاعت. دوّر في الرسايل القديمة تاني.';

  @override
  String get errorsCaptureConfig =>
      'بظبّط إعدادات اللقط لوحدي. مفيش حاجة مطلوبة منك.';

  @override
  String get errorsCaptureOcr =>
      'معرفتش أقرا الصورة. جرّب صورة أوضح أو اكتب الحركة بإيدك.';

  @override
  String get errorsMoneyCurrency => 'العملتين مختلفتين، مينفعش نجمعهم.';

  @override
  String get errorsMoneyOffset => 'المبلغ الراجع أكبر من الحركة نفسها.';

  @override
  String get errorsAccountTokenExpired => 'سجّل دخول تاني عشان تكمّل.';

  @override
  String get errorsAccountFailed => 'العملية ماتمتش. جرّب تاني كمان شوية.';

  @override
  String accountsOverviewApproxNotIncluded(String currencies) {
    return 'مش محسوبة في التقريبي: $currencies';
  }

  @override
  String get accountsOverviewApproxLabel => 'تقريبي';

  @override
  String get goldSeatTamperedClockBody =>
      'ظبّط التاريخ والوقت في موبايلك على تلقائي، وبعدها افتح زغلول تاني.';

  @override
  String get transactionsEditLinksRemoved =>
      'المبلغ اتغيّر، فالروابط اتشالت: الفلوس الراجعة والتقسيم المرتبطين بالحركة دي اتفكّوا.';

  @override
  String get goldAccountSignedIn => 'مسجّل دخول';

  @override
  String insightsChartsPeakHour(String time) {
    return 'أكتر ساعة بتصرف فيها حوالين $time';
  }

  @override
  String get homeFeedExcludedFromSpending => 'مش محسوبة في المصاريف';

  @override
  String get notificationsAlertBackupReminderTitle => 'وقت النسخة الاحتياطية';

  @override
  String get notificationsAlertBackupReminderBody =>
      'خد نسخة احتياطية من الإعدادات عشان بياناتك تفضل في أمان.';

  @override
  String transactionsReimbUnassigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مبلغ اتفكّ لأن المصروف قلّ',
      many: '$count مبلغ اتفكّ لأن المصروف قلّ',
      few: '$count مبالغ اتفكّت لأن المصروف قلّ',
      two: 'مبلغين اتفكّوا لأن المصروف قلّ',
      one: 'مبلغ واحد اتفكّ لأن المصروف قلّ',
    );
    return '$_temp0';
  }

  @override
  String iosSetupNudgeSilent(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'بقالي $n يوم ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.',
      many:
          'بقالي $n يوم ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.',
      few:
          'بقالي $n أيام ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.',
      two: 'بقالي يومين ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.',
      one: 'بقالي يوم ما وصلتنيش رسالة بنك ولا دفع بـ Apple Pay. يمكن الاختصارات اتقفلت.',
    );
    return '$_temp0';
  }

  @override
  String get iosSetupNudgeCheck => 'راجع الاختصارات';

  @override
  String get iosSetupNudgeSnoozeA11y => 'فكّرني بعد ٧ أيام';

  @override
  String get chatMainTitle => 'اسأل زغلول';

  @override
  String get chatMainRoastTag => 'قصف جبهة';

  @override
  String insightsChartsSavedFootnote(
    String amount,
    String percent,
    String now,
  ) {
    return 'وفرت $amount في $now ($percent)';
  }

  @override
  String insightsChartsMonthsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText شهر',
      few: '$countText شهور',
      two: 'شهرين',
      one: 'شهر',
    );
    return '$_temp0';
  }

  @override
  String get insightsChartsSpendLabel => 'المصروف';

  @override
  String budgetOverviewZaghlolWarn(
    String category,
    String percent,
    int daysCount,
    String days,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      daysCount,
      locale: localeName,
      other: '$days يوم',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return 'حاسب يا كبير! $category وصل $percent وإحنا لسه فاضل $_temp0 على القبض.';
  }

  @override
  String budgetOverviewOfLimit(String limit) {
    return 'من $limit';
  }

  @override
  String get recurringBillsAddShort => 'ضيف';

  @override
  String get recurringBillsKpiDue => 'أقساط عليك الشهر ده';

  @override
  String get recurringBillsKpiSubs => 'الاشتراكات بتاكل في السنة';

  @override
  String recurringBillsInstallmentOf(String index, String total) {
    return 'قسط $index من $total';
  }

  @override
  String recurringBillsGameyaMonth(String index, String total) {
    return 'الشهر $index من $total';
  }

  @override
  String get importFlowTitle => 'ضيف كشف حساب';

  @override
  String get importFlowSub =>
      'ضيف شهور فاتت مرة واحدة. الملف بيتقرا على موبايلك بس، ومش بيتبعت لأي حد.';

  @override
  String get importFlowGroupEgypt => 'بنوك مصر';

  @override
  String get importFlowGroupOnline => 'بنوك أونلاين';

  @override
  String get importFlowHowTo => 'إزاي أنزّل الكشف؟';

  @override
  String get importFlowHowToBody =>
      'افتح تطبيق البنك أو موقعه، دوّر على صفحة الكشوف، اختار الشهور اللي عايزها ونزّل الملف. وبعدين ارجع هنا واختاره.';

  @override
  String get importFlowBankCib => 'CIB';

  @override
  String get importFlowBankNbe => 'البنك الأهلي';

  @override
  String get importFlowBankMisr => 'بنك مصر';

  @override
  String get importFlowBankQnb => 'QNB';

  @override
  String get importFlowBankWise => 'Wise';

  @override
  String get importFlowBankRevolut => 'Revolut';

  @override
  String get importFlowBankPayoneer => 'Payoneer';

  @override
  String get importFlowBadgeNbe => 'NBE';

  @override
  String get importFlowBadgeMisr => 'BM';

  @override
  String get importFlowSubCib => 'PDF من الموبايل أو الإيميل';

  @override
  String get importFlowFmtPdf => 'PDF';

  @override
  String get importFlowFmtCsv => 'CSV';

  @override
  String get importFlowFmtCsvAllCurrencies => 'كل العملات · CSV';

  @override
  String get importFlowZaghlolSub => 'نسخة إنت صدرتها قبل كده';

  @override
  String get importFlowSoon => 'قريب';

  @override
  String importFlowSummaryRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get importFlowRowFound => 'حركات في الكشف';

  @override
  String get importFlowRowDup => 'موجودة قبل كده من الرسايل';

  @override
  String get importFlowRowUntracked => 'كروت مش بتتابعها';

  @override
  String get importFlowRowUnreadable => 'صفوف معرفتش أقراها';

  @override
  String get importFlowRowNew => 'حركات جديدة هتتضاف';

  @override
  String importFlowSkipped(String n) {
    return '$n — هنتخطاها';
  }

  @override
  String importFlowTarget(String card) {
    return 'على $card';
  }

  @override
  String get importFlowTargetChange => 'غيّر';

  @override
  String importFlowConfirm(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ضيف $n حركة',
      many: 'ضيف $n حركة',
      few: 'ضيف $n حركات',
      two: 'ضيف حركتين',
      one: 'ضيف حركة',
    );
    return '$_temp0';
  }

  @override
  String importFlowDoneTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ضفت $n حركة 🎉',
      many: 'ضفت $n حركة 🎉',
      few: 'ضفت $n حركات 🎉',
      two: 'ضفت حركتين 🎉',
      one: 'ضفت حركة 🎉',
    );
    return '$_temp0';
  }

  @override
  String get importFlowDoneFromFile => 'من ملف زغلول بتاعك';

  @override
  String get importFlowDoneAuto => 'اتصنفوا لوحدهم';

  @override
  String get importFlowDoneReview => 'مستنيين رأيك';

  @override
  String get importFlowDoneTop => 'أكتر حاجات صرفت عليها';

  @override
  String get importFlowDoneBubble =>
      'الشارتات والميزانية اتحدثوا بالشهور دي. دلوقتي أقدر أقارنلك بينهم.';

  @override
  String importFlowDoneReviewButton(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'راجع الـ $n',
      many: 'راجع الـ $n',
      few: 'راجع الـ $n',
      two: 'راجع الحركتين',
      one: 'راجع الحركة',
    );
    return '$_temp0';
  }

  @override
  String get importFlowDoneOpenCard => 'افتح الكارت';

  @override
  String get importFlowUnavailable => 'المصدر ده لسه مش جاهز';

  @override
  String stmtImportTitle(String bank) {
    return 'كشف $bank';
  }

  @override
  String get stmtImportSub =>
      'اختار الكشف PDF أو صور صفحاته. بيتقرا على موبايلك بس، ومفيش حاجة بتتحفظ غير لما تأكّد.';

  @override
  String get stmtImportPickPdf => 'اختار ملف PDF';

  @override
  String get stmtImportPickImages => 'اختار صور الصفحات';

  @override
  String get stmtImportErrNoRows =>
      'ملقيتش جدول حركات في الملف ده. جرّب PDF من تطبيق البنك، أو صور أوضح.';

  @override
  String get stmtImportErrNoText =>
      'مفيش كلام أقدر أقراه في الملف ده. لو ده سكان، جرّب صور أوضح.';

  @override
  String get stmtImportErrNoOcr =>
      'الموبايل ده مش بيقرا الكلام من الصور، فالكشوف المصوّرة مش هتشتغل هنا. جرّب PDF نازل من تطبيق البنك.';

  @override
  String get stmtImportErrPassword =>
      'الـ PDF ده عليه كلمة سر ومعرفتش أفتحه. اختار الملف تاني واكتب كلمة السر.';

  @override
  String get stmtImportErrSave => 'معرفتش أحفظ، فمفيش حاجة اتضافت. جرّب تاني.';

  @override
  String get stmtImportErrYear => 'اختار السنة الأول.';

  @override
  String get stmtMapTitle => 'أنهي عمود إيه؟';

  @override
  String get stmtMapHint =>
      'معرفتش أميّز الأعمدة من عناوينها. قولّي مرة واحدة وهفتكرها للبنك ده.';

  @override
  String stmtMapColumn(String n) {
    return 'عمود $n';
  }

  @override
  String get stmtMapRoleDate => 'التاريخ';

  @override
  String get stmtMapRoleDescription => 'الوصف';

  @override
  String get stmtMapRoleDebit => 'فلوس خارجة';

  @override
  String get stmtMapRoleCredit => 'فلوس داخلة';

  @override
  String get stmtMapRoleAmount => 'المبلغ (بعلامته)';

  @override
  String get stmtMapRoleBalance => 'الرصيد';

  @override
  String get stmtMapRoleIgnore => 'تجاهل';

  @override
  String get stmtMapDayFirst => 'اليوم قبل الشهر';

  @override
  String get stmtMapCurrency => 'العملة';

  @override
  String get stmtMapInvalid => 'اختار عمود تاريخ، وعمود وصف، وأعمدة الفلوس.';

  @override
  String get stmtImportReviewTitle => 'راجع الصفوف';

  @override
  String get stmtImportNothingSaved =>
      'مفيش حاجة بتتحفظ غير لما تدوس الزرار اللي تحت.';

  @override
  String get stmtImportAccountTitle => 'الكشف ده لأنهي حساب؟';

  @override
  String get stmtImportCurrencyLabel => 'عملة الكشف';

  @override
  String get stmtImportAccountNew => 'حساب جديد';

  @override
  String get stmtImportAccountName => 'اسم الحساب';

  @override
  String get stmtImportAccountLast4 => 'آخر ٤ أرقام (اختياري)';

  @override
  String stmtImportAccountNoneYet(String currency) {
    return 'معندكش حساب بـ$currency لسه. اعمل واحد للكشف ده.';
  }

  @override
  String get stmtImportYearTitle => 'الكشف ده من سنة كام؟';

  @override
  String get stmtImportYearBody =>
      'التواريخ اللي فيه من غير سنة. اختار سنة آخر تاريخ.';

  @override
  String stmtImportSectionAnswer(String n) {
    return 'محتاجين رأيك ($n)';
  }

  @override
  String stmtImportSectionRows(String n) {
    return 'صفوف هتتضاف ($n)';
  }

  @override
  String stmtImportSectionDup(String n) {
    return 'موجودة عندك أصلًا ($n)';
  }

  @override
  String get stmtImportReasonDirection => 'مش عارف دي فلوس داخلة ولا خارجة.';

  @override
  String get stmtImportReasonBalance =>
      'الرصيد المكتوب بعد الصف ده مش مظبوط مع اللي قبله.';

  @override
  String get stmtImportChoiceKeep => 'سيبه زي ما اتقرأ';

  @override
  String get stmtImportChoiceOut => 'فلوس خارجة';

  @override
  String get stmtImportChoiceIn => 'فلوس داخلة';

  @override
  String get stmtImportChoiceSkip => 'تخطّى';

  @override
  String get stmtImportRowSkipped => 'اتخطّى';

  @override
  String get stmtImportRowUndo => 'رجّعه';

  @override
  String get stmtImportRowEdit => 'غيّر الصف ده';

  @override
  String get stmtImportDupNote => 'شبه حركة عندك فعلًا، فهيتخطّى.';

  @override
  String get stmtImportDupAddAnyway => 'ضيفه برضو';

  @override
  String get stmtImportBlockedAnswers => 'جاوب على الصفوف اللي فوق الأول.';

  @override
  String get stmtImportBlockedYear => 'اختار السنة الأول.';

  @override
  String get stmtImportBlockedAccount =>
      'اختار الحساب أو اعمل واحد جديد الأول.';

  @override
  String get stmtImportNothingToAdd => 'مفيش حاجة تتضاف.';

  @override
  String stmtImportRowSemantics(
    String date,
    String description,
    String amount,
    String direction,
  ) {
    return '$date، $description، $amount، $direction';
  }

  @override
  String get commonAmountsHide => 'إخفاء المبالغ';

  @override
  String get commonAmountsShow => 'إظهار المبالغ';

  @override
  String get commonAmountHidden => 'المبلغ مخفي';

  @override
  String get settingsPrefsHideAmounts => 'اخفي المبالغ في التطبيق';

  @override
  String get settingsPrefsHaptics => 'الاهتزاز';

  @override
  String get settingsPrefsHideAmountsHint =>
      'كل مبلغ بيظهر ****. والإشعارات والويدجت والكروت اللي بتشاركها بتخفي المبالغ كمان.';

  @override
  String get shareStudioShowAmountsLocked =>
      'المبالغ مخفية في التطبيق كله، فالكارت هيطلع بالنسب بس. اظهرها من الأيقونة اللي جنب المبالغ.';

  @override
  String get salaryExpectedTitle => 'المرتب — متوقع';

  @override
  String salaryExpectedSub(String day) {
    return 'ميعاده يوم $day · مش محسوب لحد ما يتأكد';
  }

  @override
  String get salaryActionArrived => 'نزل';

  @override
  String get salaryActionNotYet => 'لسه';

  @override
  String get salaryActionSkip => 'تخطي الشهر ده';

  @override
  String get salaryRecorded => 'اتسجل المرتب';

  @override
  String get salaryErrorGeneric => 'معرفتش أسجل المرتب. جرب تاني.';

  @override
  String get salaryFoundTitle => 'في مبلغ نزل قبل كده';

  @override
  String salaryFoundBody(String amount) {
    return 'في دخل بـ $amount نزل في ميعاد المرتب. هو ده المرتب؟';
  }

  @override
  String get salaryFoundYes => 'أيوه، هو ده';

  @override
  String get salaryFoundNo => 'لأ، دخل تاني';

  @override
  String get salaryAddSwitch => 'ده مرتب؟';

  @override
  String get salaryAddSwitchHint =>
      'لو رسالة البنك وصلت بعد كده، هتتحسب مرة واحدة بس';

  @override
  String get salaryMergedTitle => 'المرتب ده اتدمج مع اللي سجلته';

  @override
  String get salaryMergedUndo => 'رجّع اللي سجلته';

  @override
  String get salaryMergedUndone => 'رجعنا اللي سجلته';

  @override
  String get salaryMergedGone => 'اللي سجلته اتمسح ومينفعش يرجع';

  @override
  String get settingsSalaryTitle => 'مرتبي';

  @override
  String get settingsSalaryUnset => 'ضيفه وزغلول يتابعه معاك';

  @override
  String settingsSalarySummary(String amount, String day) {
    return '$amount · يوم $day';
  }

  @override
  String get settingsSalaryAmount => 'المبلغ';

  @override
  String get settingsSalaryDay => 'يوم القبض (١–٢٨)';

  @override
  String get settingsSalaryAccount => 'بينزل فين';

  @override
  String get settingsSalaryAccountDefault => 'الكاش';

  @override
  String get settingsSalaryRemove => 'شيل المرتب';

  @override
  String get settingsSalaryInvalid => 'اكتب مبلغ صح ويوم من ١ لـ ٢٨';

  @override
  String get notificationsSalaryNudgeTitle => 'المرتب نزل؟';

  @override
  String get notificationsSalaryNudgeBody =>
      'لسه مجاليش رسالة بالمرتب. لو نزل، سجّله من الرئيسية بضغطة.';

  @override
  String get commonPeriodLastMonth => 'الشهر اللي فات';

  @override
  String get commonPeriodThisYear => 'السنة دي';

  @override
  String get insightsChartsPeriodSheetTitle => 'اختار الفترة';

  @override
  String get insightsChartsPeriodPrev => 'الفترة اللي قبلها';

  @override
  String get insightsChartsPeriodNext => 'الفترة اللي بعدها';

  @override
  String insightsChartsPeriodA11y(String name, String range) {
    return 'فترة الرسومات: $name، $range. دوس مرتين عشان تغيّرها';
  }

  @override
  String get insightsChartsPeriodNeedsCycle =>
      'الرسم ده بيشتغل بشهر المرتب. اختار الشهر ده أو الشهر اللي فات عشان تشوفه.';

  @override
  String get insightsChartsPeriodBudgetNote =>
      'تقدّم الميزانية بيعرض الشهر الحالي دايماً.';

  @override
  String insightsChartsDaysCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText يوم',
      few: '$countText أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String insightsChartsWeeksCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText أسبوع',
      few: '$countText أسابيع',
      two: 'أسبوعين',
      one: 'أسبوع',
    );
    return '$_temp0';
  }

  @override
  String get insightsChartsPeriodNowThisCycle => 'الشهر ده';

  @override
  String get insightsChartsPeriodNowLastCycle => 'الشهر اللي فات';

  @override
  String get insightsChartsPeriodNowThisMonth => 'الشهر ده';

  @override
  String get insightsChartsPeriodNowLastMonth => 'الشهر اللي فات';

  @override
  String insightsChartsPeriodNowMonths(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $n شهر',
      many: 'آخر $n شهر',
      few: 'آخر $n شهور',
      two: 'آخر شهرين',
      one: 'آخر شهر',
    );
    return '$_temp0';
  }

  @override
  String get insightsChartsPeriodNowThisYear => 'السنة دي';

  @override
  String get insightsChartsPeriodNowLastYear => 'السنة اللي فاتت';

  @override
  String insightsChartsPeriodNowRange(String start, String end) {
    return 'الفترة من $start لـ $end';
  }

  @override
  String get insightsChartsPeriodPrevCycleNow => 'الشهر اللي فات';

  @override
  String get insightsChartsPeriodPrevMonthNow => 'الشهر اللي فات';

  @override
  String get insightsChartsPeriodPrevYearNow => 'السنة اللي فاتت';

  @override
  String get insightsChartsPeriodPrevCycle => 'الشهر اللي قبله';

  @override
  String get insightsChartsPeriodPrevMonth => 'الشهر اللي قبله';

  @override
  String insightsChartsPeriodPrevMonths(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الـ$n شهر اللي قبلهم',
      many: 'الـ$n شهر اللي قبلهم',
      few: 'الـ$n شهور اللي قبلهم',
      two: 'الشهرين اللي قبلهم',
      one: 'الشهر اللي قبله',
    );
    return '$_temp0';
  }

  @override
  String get insightsChartsPeriodPrevYear => 'السنة اللي قبلها';

  @override
  String get insightsChartsPeriodPrevRange => 'الفترة اللي قبلها';

  @override
  String commonPeriodLastCycles(String n) {
    return 'آخر $n شهور مرتب';
  }

  @override
  String insightsChartsCyclesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText شهر',
      few: '$countText شهور',
      two: 'شهرين',
      one: 'شهر',
    );
    return '$_temp0';
  }

  @override
  String insightsChartsPeriodPrevSameDays(String prev) {
    return 'نفس الأيام من $prev';
  }

  @override
  String get networthTitle => 'صافي ثروتك جه منين؟';

  @override
  String get networthOpenA11y => 'افتح تفاصيل صافي الثروة';

  @override
  String get networthGroupAccounts => 'حساباتك';

  @override
  String get networthGroupAssets => 'أصولك';

  @override
  String get networthGroupLiabilities => 'عليك';

  @override
  String get networthGroupExcluded => 'مش داخلة في الحساب';

  @override
  String get networthNet => 'الصافي';

  @override
  String networthSrcReported(String date) {
    return 'من رسالة البنك · $date';
  }

  @override
  String networthSrcAvailable(String date) {
    return 'الرصيد المتاح من رسالة البنك · $date';
  }

  @override
  String networthSrcLimitMinusAvailable(String date) {
    return 'محسوب من الحد والمتاح · $date';
  }

  @override
  String networthSrcUser(String date) {
    return 'أدخلته بإيدك · $date';
  }

  @override
  String networthSrcComputed(String date) {
    return 'محسوب من الحركات بعد رصيد $date';
  }

  @override
  String get networthSrcUnknown => 'مش معروف — حط الرصيد';

  @override
  String get networthSrcAsset => 'قيمة أنت حطيتها';

  @override
  String get networthSrcInstallments => 'أقساط لسه متبقية';

  @override
  String get networthStale => 'قديم';

  @override
  String get networthSetBalance => 'حط الرصيد';

  @override
  String networthSheetTitle(String name) {
    return 'رصيد $name';
  }

  @override
  String get networthSheetAmount => 'الرصيد دلوقتي';

  @override
  String get networthSheetAmountOwed => 'المستحق عليك دلوقتي';

  @override
  String get networthSheetHint => 'هنحسب من الرقم ده على الحركات الجاية.';

  @override
  String get networthSheetSave => 'احفظ';

  @override
  String get networthSheetInvalid => 'اكتب مبلغ صحيح';

  @override
  String get networthSheetFailed => 'معرفناش نحفظ الرصيد';

  @override
  String get networthFreeNote => 'الأصول والأقساط ضمن دهب';

  @override
  String get networthEmpty => 'لسه مفيش أرصدة تتحسب';

  @override
  String networthOpenBankA11y(String name) {
    return 'افتح حركات $name';
  }

  @override
  String networthLineA11y(String name, String source) {
    return '$name، $source';
  }

  @override
  String get networthSrcUnknownCard => 'مش معروف — حط الحد أو الرصيد';

  @override
  String get networthEdit => 'عدّل الرصيد';

  @override
  String get networthClear => 'امسح الرصيد اللي حطيته';

  @override
  String get networthBankPartial => 'مش شامل كل الحسابات';

  @override
  String get networthCardOwed => 'المستحق عليك';

  @override
  String get insightsSummarySpent => 'صرفت';

  @override
  String get insightsSummaryIncome => 'دخلك';

  @override
  String get insightsSummarySaved => 'وفّرت';

  @override
  String get insightsSummaryRate => 'نسبة التوفير';

  @override
  String insightsChangeUpPct(String pct) {
    return '▲ $pct';
  }

  @override
  String insightsChangeDownPct(String pct) {
    return '▼ $pct';
  }

  @override
  String insightsChangeUpPts(String n) {
    return '▲ $n نقط';
  }

  @override
  String insightsChangeDownPts(String n) {
    return '▼ $n نقط';
  }

  @override
  String get insightsChangeSame => '= نفسه';

  @override
  String insightsChangeSamePct(String pct) {
    return '= $pct';
  }

  @override
  String get insightsChangeNew => 'جديد';

  @override
  String insightsChangeA11yUp(String pct) {
    return 'زاد $pct';
  }

  @override
  String insightsChangeA11yDown(String pct) {
    return 'نزل $pct';
  }

  @override
  String insightsChangeA11yUpPts(String n) {
    return 'زاد $n نقط';
  }

  @override
  String insightsChangeA11yDownPts(String n) {
    return 'نزل $n نقط';
  }

  @override
  String get insightsChangeA11ySame => 'زي ما هو';

  @override
  String get insightsChangeA11yNew => 'جديد، مفيش مقارنة';

  @override
  String insightsSummaryTileA11y(
    String label,
    String value,
    String change,
    String baseline,
  ) {
    return '$label: $value. $change، قصاد $baseline';
  }

  @override
  String insightsSummaryBaseline(String prev) {
    return 'قصاد $prev';
  }

  @override
  String insightsSummaryBaselineDays(String days, String prev) {
    return 'مقارنة بنفس الـ $days يوم من $prev';
  }

  @override
  String get insightsSummaryEmpty =>
      'لسه مفيش حركات في الفترة دي. أول ما تسجّل صرف أو دخل هحسبلك الملخص.';

  @override
  String insightsOneLinerDownRiser(String category, String pct, String prev) {
    return 'صرفك على $category زاد $pct بس إجمالي صرفك أقل من $prev. كمل كده يا كبير';
  }

  @override
  String insightsOneLinerDown(String prev) {
    return 'صرفك أقل من $prev. كمل كده يا كبير';
  }

  @override
  String insightsOneLinerUpRiser(String category, String pct, String prev) {
    return 'صرفك زاد عن $prev، وأكتر حاجة زادت $category بـ $pct. خد بالك شوية';
  }

  @override
  String insightsOneLinerUp(String prev) {
    return 'صرفك زاد عن $prev. خد بالك شوية';
  }

  @override
  String insightsOneLinerSame(String prev) {
    return 'صرفك زي $prev تقريباً. ثبات حلو';
  }

  @override
  String get insightsOneLinerNoBaseline =>
      'لسه مفيش فترة قبل دي أقارنك بيها. كمّل وأنا هحسبها معاك.';

  @override
  String insightsChartsCashFlowTotalsNote(String now) {
    return 'الإجماليات عن $now';
  }

  @override
  String insightsChartsCashFlowSub(String span, String note) {
    return '$span · $note';
  }

  @override
  String insightsChartsLastNMonths(String n) {
    return 'آخر $n شهور';
  }

  @override
  String insightsChartsPeriodOpenNote(String now) {
    return '$now لسه ماخلصش';
  }

  @override
  String insightsChartsCategoriesSub(String n) {
    return 'أكبر $n تصنيفات والباقي في «تانية»';
  }

  @override
  String get insightsChartsMerchantsSub => 'اضغط على أي مكان تشوف حركاته';

  @override
  String insightsChartsSeeTransactions(String count) {
    return 'شوف الـ $count حركة';
  }

  @override
  String get insightsChartsSeeTransactionsA11y => 'افتح الحركات';

  @override
  String insightsChartsBubbleSaved(String amount) {
    return 'وفّرت $amount';
  }

  @override
  String insightsChartsBubbleIncome(String amount) {
    return 'دخلك $amount';
  }

  @override
  String insightsChartsBubbleSpent(String amount) {
    return 'صرفت $amount';
  }

  @override
  String insightsChartsSliceBubble(String name, String amount, String percent) {
    return '$name · $amount · $percent';
  }

  @override
  String get insightsChartsBarHint => 'دوس على عمود تشوف تفاصيله';

  @override
  String get insightsChartsScrubHint =>
      'اضغط مطوّل واسحب على الخط عشان تشوف كل نقطة';

  @override
  String insightsChartsPartialLegend(String name) {
    return '$name (لسه ماخلصش)';
  }

  @override
  String insightsChartsPartialBarA11y(String name) {
    return '$name، لسه ماخلصش';
  }

  @override
  String insightsChartsPlaceCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مرة',
      few: '$n مرات',
      two: 'مرتين',
      one: 'مرة',
    );
    return '$_temp0';
  }

  @override
  String insightsChartsPlaceRowA11y(String name, String count, String amount) {
    return '$name: $count، $amount. افتح حركاته';
  }

  @override
  String insightsChartsSliceRowA11y(
    String name,
    String amount,
    String percent,
    String change,
  ) {
    return '$name: $amount، $percent. $change';
  }

  @override
  String insightsChartsChipA11y(String name, String change) {
    return '$name: $change';
  }

  @override
  String insightsChartsAllCharts(String n) {
    return 'كل الرسوم ($n)';
  }

  @override
  String get insightsChartsFewerCharts => 'رسوم أقل';

  @override
  String get insightsChartsHiddenNote =>
      'المبالغ مخفية · الرسوم باينة شكلها بس';

  @override
  String insightsAxisThousands(String n) {
    return '$n ألف';
  }

  @override
  String insightsAxisMillions(String n) {
    return '$n مليون';
  }

  @override
  String get insightsChartsPresetThisCycle => 'الشهر ده';

  @override
  String get insightsChartsPresetLastCycle => 'الشهر اللي فات';

  @override
  String insightsChartsPresetLastCycles(String n) {
    return 'آخر $n شهور';
  }

  @override
  String insightsThinNeedMonths(String months) {
    return 'محتاج $months كمان عشان الرسم ده يبان.';
  }

  @override
  String insightsThinNeedTxns(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'محتاج $n حركة كمان',
      few: 'محتاج $n حركات كمان',
      two: 'محتاج حركتين كمان',
      one: 'محتاج حركة كمان',
    );
    return '$_temp0 عشان الرسم ده يبان.';
  }

  @override
  String get insightsThinNeedIncome => 'ضيف دخلك الأول وأنا أقسمهولك.';

  @override
  String get insightsThinNoData =>
      'لسه مفيش حاجة هنا. أول ما تتسجّل حركات هتلاقي الرسم ده جاهز.';

  @override
  String get insightsThinSeeDetails => 'شوف التفاصيل';

  @override
  String insightsChartsDrillTotal(String count) {
    return '$count حركة';
  }

  @override
  String insightsChartsDrillTotalVs(String count, String range) {
    return '$count حركة · مقارنة بـ $range';
  }

  @override
  String insightsChartsDrillTotalA11y(
    String amount,
    String count,
    String change,
  ) {
    return 'الإجمالي $amount، $count حركة. $change';
  }

  @override
  String get insightsChartsDrillVs => 'قصاد الفترة اللي قبلها';

  @override
  String get insightsChartsRetry => 'حاول تاني';

  @override
  String get insightsV2TabOverview => 'نظرة عامة';

  @override
  String get insightsV2TabCategories => 'التصنيفات';

  @override
  String get insightsV2TabTrends => 'الاتجاهات';

  @override
  String get insightsV2HeroLabel => 'صرفت لحد النهارده';

  @override
  String get insightsV2HeroLabelClosed => 'إجمالي صرفك في الشهر';

  @override
  String insightsV2HeroDay(String day, String total) {
    return 'اليوم $day من $total';
  }

  @override
  String insightsV2HeroVs(String trend, String delta) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'أكتر بـ $delta من نفس اليوم الشهر اللي فات',
      'down': 'أقل بـ $delta من نفس اليوم الشهر اللي فات',
      'other': 'زي نفس اليوم الشهر اللي فات بالظبط',
    });
    return '$_temp0';
  }

  @override
  String insightsV2HeroVsClosed(String trend, String delta) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'أكتر بـ $delta من الشهر اللي فات',
      'down': 'أقل بـ $delta من الشهر اللي فات',
      'other': 'زي الشهر اللي فات بالظبط',
    });
    return '$_temp0';
  }

  @override
  String get insightsV2HeroThin =>
      'لسه مفيش بيانات كفاية نقارن بيها بالشهر اللي فات';

  @override
  String insightsV2HeroProjection(
    String period,
    String state,
    String projected,
    String budget,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'under':
          'لو كملت كده هتقفل $period على حوالي $projected، تحت ميزانيتك ($budget)',
      'over':
          'لو كملت كده هتقفل $period على حوالي $projected، فوق ميزانيتك ($budget)',
      'other': 'لو كملت كده هتقفل $period على حوالي $projected',
    });
    return '$_temp0';
  }

  @override
  String insightsV2HeroClosedBudget(String state, String budget) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'under': 'قفلت الشهر تحت ميزانيتك ($budget)',
      'over': 'قفلت الشهر فوق ميزانيتك ($budget)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get insightsV2LegendThis => 'الشهر ده';

  @override
  String get insightsV2LegendLast => 'الشهر اللي فات';

  @override
  String get insightsV2LegendBudget => 'الميزانية';

  @override
  String get insightsV2LegendProjected => 'المتوقع';

  @override
  String insightsV2PaceDay(String day) {
    return 'يوم $day';
  }

  @override
  String get insightsV2StatIncome => 'دخلك';

  @override
  String get insightsV2StatLeft => 'فاضل في الميزانية';

  @override
  String get insightsV2StatBills => 'فواتير جاية';

  @override
  String insightsV2OtherCurrency(String amount) {
    return 'وكمان صرفت $amount';
  }

  @override
  String insightsV2PaceA11y(String day, String total, String spent) {
    return 'رسم سرعة الصرف: لحد اليوم $day من $total صرفت $spent';
  }

  @override
  String insightsV2PaceA11yPrev(String previous) {
    return 'الشهر اللي فات لحد نفس اليوم: $previous';
  }

  @override
  String insightsV2PaceA11yProjected(String projected) {
    return 'المتوقع في آخر الشهر: $projected';
  }

  @override
  String get insightsV2ScrubHint => 'اسحب صباعك على الرسم علشان تشوف كل يوم';

  @override
  String insightsV2ScrubSpent(String day, String spent) {
    return 'يوم $day · صرفت لحد يومها $spent';
  }

  @override
  String insightsV2ScrubLast(String previous) {
    return 'الشهر اللي فات: $previous';
  }

  @override
  String get insightsV2CatTitle => 'صرفت فين';

  @override
  String get insightsV2CatSub => 'الشرطة الرمادي = نفس الأيام الشهر اللي فات';

  @override
  String get insightsV2CatSeeAll => 'شوف كل التصنيفات';

  @override
  String insightsV2CatRowA11y(String category, String amount, String status) {
    return '$category: $amount. $status';
  }

  @override
  String get insightsV2SavedTitle => 'وفّرت كام كل شهر';

  @override
  String get insightsV2SavedSub => 'الدخل ناقص الصرف · الشهر ده متوقع';

  @override
  String insightsV2SavedAverage(String average) {
    return 'متوسطك $average';
  }

  @override
  String insightsV2SavedBarA11y(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String insightsV2SavedBarProjectedA11y(String month, String amount) {
    return '$month (متوقع): $amount';
  }

  @override
  String insightsV2SavedA11y(String list) {
    return 'رسم اللي وفّرته كل شهر. $list';
  }

  @override
  String get insightsV2UpTitle => 'جاي قريب';

  @override
  String insightsV2UpIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $n يوم',
      many: 'بعد $n يوم',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
      one: 'بكرة',
      zero: 'النهارده',
    );
    return '$_temp0';
  }

  @override
  String insightsV2UpA11y(String item, String when, String amount) {
    return '$item، $when، $amount';
  }

  @override
  String get insightsV2CatsTitle => 'التصنيفات';

  @override
  String insightsV2CatsSub(int count, String n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$total على $n تصنيف',
      many: '$total على $n تصنيف',
      few: '$total على $n تصنيفات',
      two: '$total على تصنيفين',
      one: '$total على تصنيف واحد',
      zero: '$total من غير تصنيفات',
    );
    return '$_temp0';
  }

  @override
  String get insightsV2CatsSortAmount => 'الأكبر الأول';

  @override
  String get insightsV2CatsSortChange => 'أكتر تغيير';

  @override
  String insightsV2CatsSortA11y(String label) {
    return 'الترتيب: $label. دوس علشان تغيّره.';
  }

  @override
  String insightsV2CatsStripA11y(String list) {
    return 'نسبة كل تصنيف. $list';
  }

  @override
  String insightsV2CatsStripSeg(String name, String percent) {
    return '$name $percent';
  }

  @override
  String insightsV2CatsTip(int count, String n, String name, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $amount · $n حركة',
      many: '$name · $amount · $n حركة',
      few: '$name · $amount · $n حركات',
      two: '$name · $amount · حركتين',
      one: '$name · $amount · حركة',
      zero: '$name · $amount',
    );
    return '$_temp0';
  }

  @override
  String get insightsV2CatsOpenTxns => 'افتح الحركات';

  @override
  String insightsV2CatsTrendTitle(String name) {
    return '$name على آخر ست شهور';
  }

  @override
  String get insightsV2CatsTrendOpen => 'آخر عمود لسه مفتوح، فهو لسه بيكبر.';

  @override
  String insightsV2CatsTrendA11y(String name, String list) {
    return '$name في آخر ست فترات. $list';
  }

  @override
  String insightsV2CatsTrendItem(String period, String amount) {
    return '$period: $amount';
  }

  @override
  String insightsV2CatsTrendItemOpen(String period, String amount) {
    return '$period: $amount لحد دلوقتي';
  }

  @override
  String get insightsV2TrendsInOutTitle => 'الداخل والخارج';

  @override
  String get insightsV2TrendsInOutSub => 'آخر ست شهور';

  @override
  String get insightsV2TrendsLegendSpent => 'صرفت';

  @override
  String get insightsV2TrendsLegendIncome => 'دخلك';

  @override
  String get insightsV2TrendsLegendProjected => 'متوقع';

  @override
  String insightsV2TrendsInOutA11y(String list) {
    return 'رسم الداخل والخارج. $list';
  }

  @override
  String get insightsV2TrendsLegendExchangeIn => 'غيّرت عملة: دخل';

  @override
  String get insightsV2TrendsLegendExchangeOut => 'غيّرت عملة: خرج';

  @override
  String insightsV2TrendsInOutExchangeA11y(
    String month,
    String inAmount,
    String outAmount,
  ) {
    return '$month، غيّرت عملة: دخل $inAmount، خرج $outAmount';
  }

  @override
  String insightsV2TrendsInOutBarA11y(
    String month,
    String income,
    String spend,
  ) {
    return '$month: دخلك $income، صرفت $spend';
  }

  @override
  String insightsV2TrendsInOutBarProjectedA11y(
    String month,
    String income,
    String spend,
  ) {
    return '$month (متوقع): دخلك $income، صرفت $spend';
  }

  @override
  String insightsV2TrendsInOutEmptyA11y(String month) {
    return '$month: مفيش بيانات';
  }

  @override
  String get insightsV2TrendsDayTitle => 'صرفك يوم بيوم';

  @override
  String get insightsV2TrendsDaySub => 'كل ما المربع يغمق صرفت أكتر';

  @override
  String insightsV2TrendsDayPriciest(String weekday) {
    return '$weekday أغلى يوم عندك';
  }

  @override
  String get insightsV2TrendsDayLess => 'أقل';

  @override
  String get insightsV2TrendsDayMore => 'أكتر';

  @override
  String insightsV2TrendsDayCellA11y(String date, String amount) {
    return '$date: صرفت $amount. اضغط تشوف المعاملات';
  }

  @override
  String insightsV2TrendsDayCellNoSpendA11y(String date) {
    return '$date: مصرفتش حاجة';
  }

  @override
  String insightsV2TrendsDayCellFutureA11y(String date) {
    return '$date: لسه ماجاش';
  }

  @override
  String insightsV2TrendsDayA11y(String days) {
    return 'رسم صرفك يوم بيوم. $days يوم، الأغمق هو الأكتر صرفًا';
  }

  @override
  String get devMoodsRowTitle => 'حالات زغلول';

  @override
  String get devMoodsRowSubtitle => 'شوف كل حركات زغلول (نسخ التجربة)';

  @override
  String get devMoodsHint =>
      'دوس على أي حالة تشوفها. اللي بيتكرر هيفضل شغال لحد ما تختار غيره.';

  @override
  String get devMoodsTalk => 'بيتكلم';

  @override
  String get devMoodsReduceNote =>
      'تقليل الحركة شغال، فزغلول واقف ثابت. اقفله علشان تشوف الحالات.';

  @override
  String get devTryPaydayTitle => 'معاينة يوم القبض';

  @override
  String get devTryPaydayEgp => 'قبض بالجنيه';

  @override
  String get devTryPaydayUsd => 'قبض بالدولار';

  @override
  String get devTryPaydayNote =>
      'معاينة بس: مفيش قبض بيتعلّم ولا معاملة بتتسجل.';

  @override
  String get devTryToastTitle => 'رسالة اتحفظ';

  @override
  String get devTryToastPlain => 'اتحفظ عادي';

  @override
  String get devTryToastBudget => 'اتحفظ مع سطر الميزانية';

  @override
  String get devTryToastBudgetLine => 'فاضل ٢٠٠ ج.م في الأكل';

  @override
  String get devTryVibTitle => 'الاهتزاز';

  @override
  String get devTryVibPayday => 'اهتزاز القبض';

  @override
  String get devTryVibSaved => 'اهتزاز اتحفظ';

  @override
  String get devTryVibOops => 'اهتزاز أوبس';

  @override
  String get devTryVibBirdTap => 'اهتزاز لمسة الطير';

  @override
  String get devTryVibOff => 'الاهتزاز مقفول من الإعدادات، فمش هتحس بحاجة.';

  @override
  String get devTryVibReduce =>
      'تقليل الحركة شغال، فهتحس بنقرة واحدة خفيفة بس.';

  @override
  String devTryAvatarKind(String kind) {
    return 'الطير: $kind';
  }

  @override
  String get devTryRive => 'Rive';

  @override
  String devTryRiveProbe(int loaded, int failed, int paint) {
    return 'Rive اتحمّل $loaded · فشل $failed · أخطاء رسم $paint';
  }

  @override
  String get devTryStill => 'صورة ثابتة';

  @override
  String get devMoodTourGuide => 'أهلاً';

  @override
  String get devMoodProud => 'فخور';

  @override
  String get devMoodShocked => 'مصدوم';

  @override
  String get devMoodDetective => 'مخبر';

  @override
  String get devMoodProfessor => 'أستاذ';

  @override
  String get devMoodListening => 'سامعك';

  @override
  String get devMoodThinking => 'بيفكر';

  @override
  String get devMoodScanning => 'بيقرا الرسايل';

  @override
  String get devMoodCounting => 'بيعدّ الفلوس';

  @override
  String get devMoodSaved => 'اتسجلت';

  @override
  String get devMoodPayday => 'المرتب نزل';

  @override
  String get devMoodOops => 'أوبس';

  @override
  String get devMoodSleep => 'لسه مفيش حاجة';

  @override
  String get devMoodPull => 'اسحب للتحديث';

  @override
  String get devMoodTap => 'دوس على زغلول';

  @override
  String paydayAutoBanner(String day) {
    return 'خلّيت يوم القبض $day لأن مرتبك بينزل يوم $day';
  }

  @override
  String paydayAutoBannerCapped(String day, String salaryDay) {
    return 'خلّيت يوم القبض $day لأن مرتبك بينزل يوم $salaryDay';
  }

  @override
  String get paydayAutoUndo => 'تراجع';

  @override
  String get paydayAutoDismissA11y => 'اقفل الرسالة';

  @override
  String accountsDetailDueAmountMin(String amount, String min, String date) {
    return 'عليك $amount (الأدنى $min) لحد $date';
  }

  @override
  String accountsDetailDueAmount(String amount, String date) {
    return 'عليك $amount لحد $date';
  }

  @override
  String accountsDetailDueMin(String min, String date) {
    return 'الحد الأدنى $min لحد $date';
  }

  @override
  String accountsDetailDueRemaining(String amount) {
    return 'لسه باقي من الحد الأدنى $amount';
  }

  @override
  String get accountsDetailDuePaid => 'سددت المطلوب للكشف ده';

  @override
  String get chatLlmInputHint => 'اسألني بكلامك عن فلوسك…';

  @override
  String chatLlmInputCounter(int max, int n) {
    return '$n من $max';
  }

  @override
  String get chatLlmInputStop => 'وقّف';

  @override
  String get chatLlmInputStopA11y => 'وقّف السؤال';

  @override
  String chatQuotaRemaining(int count, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n سؤال',
      many: 'فاضل $n سؤال',
      few: 'فاضل $n أسئلة',
      two: 'فاضل سؤالين',
      one: 'فاضل سؤال واحد',
      zero: 'خلصت أسئلة الشهر',
    );
    return '$_temp0';
  }

  @override
  String chatQuotaRemainingA11y(int count, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n سؤال أونلاين الشهر ده',
      many: 'فاضل $n سؤال أونلاين الشهر ده',
      few: 'فاضل $n أسئلة أونلاين الشهر ده',
      two: 'فاضل سؤالين أونلاين الشهر ده',
      one: 'فاضل سؤال أونلاين واحد الشهر ده',
      zero: 'خلصت الأسئلة الأونلاين الشهر ده',
    );
    return '$_temp0';
  }

  @override
  String get chatQuotaUnknown => '—';

  @override
  String get chatQuotaUnknownA11y => 'عدد الأسئلة هيظهر بعد أول سؤال أونلاين';

  @override
  String get chatQuotaInfoTitle => 'الأسئلة الأونلاين';

  @override
  String get chatQuotaInfoBody =>
      'الأسئلة اللي بجاوبها من موبايلك ببلاش ومن غير حد. الأسئلة اللي محتاجة المساعد الأونلاين ليها عدد في الشهر، وبيرجع أول كل شهر.';

  @override
  String get chatQuotaLastOne => 'ده آخر سؤال أونلاين الشهر ده';

  @override
  String chatQuotaFreeOut(String date) {
    return 'خلّصت أسئلتك الأونلاين ببلاش الشهر ده. لسه بجاوبك على الأسئلة العادية من موبايلك، والعداد بيرجع يوم $date.';
  }

  @override
  String chatQuotaGoldHint(int count, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مع جولد بيبقى عندك $n سؤال في الشهر.',
      many: 'مع جولد بيبقى عندك $n سؤال في الشهر.',
      few: 'مع جولد بيبقى عندك $n أسئلة في الشهر.',
      two: 'مع جولد بيبقى عندك سؤالين في الشهر.',
      one: 'مع جولد بيبقى عندك سؤال واحد في الشهر.',
    );
    return '$_temp0';
  }

  @override
  String get chatQuotaSeeGold => 'شوف جولد';

  @override
  String chatQuotaGoldOut(String date) {
    return 'خلّصت أسئلتك الأونلاين الشهر ده، وبترجع يوم $date. لحد ساعتها بجاوبك على الأسئلة العادية من موبايلك.';
  }

  @override
  String get chatConsentTitle => 'السؤال ده محتاج المساعد الأونلاين';

  @override
  String chatConsentIntro(String aiProvider) {
    return 'مقدرش أجاوبه من موبايلك لوحدي. لو وافقت، هبعت نص سؤالك لسيرفر زغلول ولـ $aiProvider علشان يفهموه، والحساب كله بيحصل على موبايلك.';
  }

  @override
  String get chatConsentPreviewTitle => 'ده اللي هيتبعت بالظبط';

  @override
  String get chatConsentSendsTitle => 'بيتبعت';

  @override
  String get chatConsentSends =>
      'سؤالك بيتبعت من غير أسماء حساباتك وكروتك وبنوكك، ومن غير أسماء الأماكن اللي بتشتري منها واللي زغلول عارفها. أي حاجة تانية تكتبها، زي مبلغ، بتتبعت زي ما هي.';

  @override
  String get chatConsentNeverTitle => 'عمره ما بيتبعت';

  @override
  String get chatConsentNever =>
      'حركاتك وأرصدتك وميزانياتك ورسايل البنوك. ولا حاجة فيهم بتسيب موبايلك.';

  @override
  String chatConsentStorage(String aiProvider) {
    return 'سيرفر زغلول مبيحفظش سؤالك، و$aiProvider مبيتعلمش منه. التفاصيل في سياسة الخصوصية.';
  }

  @override
  String chatConsentQuota(int count, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'عندك $n سؤال أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.',
      many:
          'عندك $n سؤال أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.',
      few:
          'عندك $n أسئلة أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.',
      two: 'عندك سؤالين أونلاين في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.',
      one: 'عندك سؤال أونلاين واحد في الشهر. الأسئلة اللي بجاوبها من موبايلك مش محسوبة.',
    );
    return '$_temp0';
  }

  @override
  String get chatConsentAllow => 'تمام، ابعت';

  @override
  String get chatConsentSettingsHint => 'تقدر تقفلها في أي وقت من «خصوصيتك».';

  @override
  String get chatConsentDeclined =>
      'ولا يهمك، سؤالك ماتبعتش. جرّب واحد من دول:';

  @override
  String get chatLlmStatusSending => 'ببعت سؤالك من غير بياناتك…';

  @override
  String get chatLlmStatusComputing => 'بحسبها على موبايلك…';

  @override
  String get chatLlmStatusThinkingA11y => 'زغلول بيفكر. سؤالك بس اللي اتبعت';

  @override
  String get chatLlmStatusStopped => 'وقّفت السؤال.';

  @override
  String get chatLlmStatusNotQueued => 'سؤالك ماتبعتش، ومش هيتبعت بعدين.';

  @override
  String get chatLlmStatusOffline =>
      'السؤال ده محتاج نت. ابعته تاني لما النت يرجع، ولحد ساعتها جرّب دول:';

  @override
  String get chatLlmStatusTimeout =>
      'المساعد الأونلاين اتأخر في الرد، ومتحسبش من أسئلتك.';

  @override
  String get chatLlmStatusError =>
      'حصلت مشكلة وأنا بفهم سؤالك، ومتحسبش من أسئلتك.';

  @override
  String get chatLlmStatusSlowDown =>
      'أسئلة كتير ورا بعض. استنى دقيقة وجرّب تاني.';

  @override
  String get chatLlmStatusIntegrity =>
      'مقدرتش أتأكد إن نسخة زغلول دي سليمة. حدّثها من المتجر أو جرّب تاني.';

  @override
  String get chatLlmStatusPaused =>
      'المساعد الأونلاين واخد راحة الشهر ده. لسه بجاوبك على الأسئلة العادية من موبايلك.';

  @override
  String get chatSentBadge => 'أونلاين';

  @override
  String get chatSentBadgeA11y => 'الإجابة دي اتفهمت بالمساعد الأونلاين';

  @override
  String get chatSentToggle => 'اللي بعته';

  @override
  String get chatSentTitle => 'ده سؤالك زي ما خرج من موبايلك:';

  @override
  String chatSentChip(int n, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'account': 'حساب $n',
      'card': 'كارت $n',
      'bank': 'بنك $n',
      'merchant': 'مكان $n',
      'other': 'اسم $n',
    });
    return '$_temp0';
  }

  @override
  String chatSentChipA11y(int n, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'account': 'حساب رقم $n، اسمه فضل على موبايلك',
      'card': 'كارت رقم $n، رقمه فضل على موبايلك',
      'bank': 'بنك رقم $n، اسمه فضل على موبايلك',
      'merchant': 'مكان رقم $n، اسمه فضل على موبايلك',
      'other': 'اسم رقم $n، فضل على موبايلك',
    });
    return '$_temp0';
  }

  @override
  String chatSentHidden(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'phone': 'رقم موبايل',
      'email': 'إيميل',
      'instapay': 'عنوان إنستاباي',
      'number': 'رقم طويل',
      'other': 'متشال',
    });
    return '$_temp0';
  }

  @override
  String get chatSentChipsNote =>
      'المربعات دي مكان الأسامي. معناها فضل على موبايلك ومتبعتش.';

  @override
  String chatSentAlsoSent(String aiProvider) {
    return 'ومعاه بس: لغة التطبيق وإصداره، ورقم عشوائي للتطبيق، وإثبات إن الموبايل حقيقي. $aiProvider بيوصله السؤال واللغة بس.';
  }

  @override
  String chatSentTextA11y(String text) {
    return 'اللي اتبعت: $text';
  }

  @override
  String get chatSentLocal => 'اتجاوب على موبايلك';

  @override
  String chatClarifyNoCard(String last4) {
    return 'مش لاقي كارت آخره $last4. تقصد أنهي كارت؟';
  }

  @override
  String chatClarifySameLast4(String last4) {
    return 'عندك أكتر من كارت آخره $last4. تقصد أنهي واحد؟';
  }

  @override
  String chatClarifyNoBankAccount(String bank) {
    return 'مش لاقي حساب ليك في $bank. تقصد أنهي حساب؟';
  }

  @override
  String chatClarifyUnknownBank(String bank) {
    return 'مش عارف بنك اسمه $bank. تقصد أنهي حساب؟';
  }

  @override
  String get chatClarifyNoAccount => 'مش لاقي الحساب ده. تقصد أنهي واحد؟';

  @override
  String get chatClarifyNotSent => 'سؤالك ماتبعتش ومتحسبش من أسئلتك.';

  @override
  String chatClarifyNotFound(String query) {
    return 'ملقتش «$query» في حركاتك. تقصد واحد من دول؟';
  }

  @override
  String chatLlmAnswerAverage(
    String average,
    String span,
    String state,
    String subject,
  ) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'day': 'في اليوم',
      'week': 'في الأسبوع',
      'other': 'في الشهر',
    });
    return 'متوسط صرفك على $subject $span: $average $_temp0.';
  }

  @override
  String chatLlmAnswerFullUnits(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'day': 'حسبت الأيام الكاملة بس، من غير النهارده.',
      'week': 'حسبت الأسابيع الكاملة بس، من غير الأسبوع ده.',
      'other': 'حسبت الشهور الكاملة بس، من غير الشهر ده.',
    });
    return '$_temp0';
  }

  @override
  String chatLlmAnswerIncome(String income, String span) {
    return 'دخلك $span: $income.';
  }

  @override
  String chatLlmAnswerBreakdown(String list, String span) {
    return 'فلوسك راحت فين $span: $list.';
  }

  @override
  String chatLlmAnswerTopCategories(String list, String span) {
    return 'أكتر التصنيفات صرفًا $span: $list.';
  }

  @override
  String get chatLlmAnswerOtherBucket => 'حاجات تانية';

  @override
  String chatLlmAnswerChangePct(String percent) {
    return 'يعني فرق $percent.';
  }

  @override
  String chatLlmAnswerSafeSpend(String perDay) {
    return 'تقدر تصرف $perDay في اليوم لحد القبض.';
  }

  @override
  String get chatLlmAnswerSafeSpendNone =>
      'لسه مفيش ميزانية، فمقدرش أحسب تصرف كام في اليوم. حط ميزانية وأنا أحسبهالك.';

  @override
  String chatUnitMonths(int count, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n شهر',
      many: '$n شهر',
      few: '$n شهور',
      two: 'شهرين',
      one: 'شهر',
    );
    return '$_temp0';
  }

  @override
  String chatWhatIfCutPercent(
    String amount,
    String monthly,
    String months,
    String percent,
    String subject,
  ) {
    return 'لو قللت $subject $percent، هتوفر حوالي $monthly في الشهر، يعني $amount في $months.';
  }

  @override
  String chatWhatIfCutAmount(
    String amount,
    String monthly,
    String months,
    String subject,
  ) {
    return 'لو قللت $subject بـ $monthly في الشهر، هتوفر $amount في $months.';
  }

  @override
  String chatWhatIfCapped(String average, String subject) {
    return 'متوسط صرفك على $subject $average بس، فده أقصى توفير في الشهر.';
  }

  @override
  String chatWhatIfSave(String amount, String monthly, String months) {
    return 'لو حوشت $monthly كل شهر، هيبقى معاك $amount بعد $months، من غير أي عائد.';
  }

  @override
  String chatWhatIfBasis(int count, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'على أساس متوسط آخر $n شهر كامل',
      many: 'على أساس متوسط آخر $n شهر كامل',
      few: 'على أساس متوسط آخر $n شهور كاملة',
      two: 'على أساس متوسط آخر شهرين كاملين',
      one: 'على أساس آخر شهر كامل',
    );
    return '$_temp0';
  }

  @override
  String get chatWhatIfNotEnough =>
      'لسه مفيش شهر كامل أحسب عليه. استناني لآخر الشهر وأنا أحسبهالك.';

  @override
  String get chatSuggestIntro => 'دي أكتر حاجات ممكن توفر منها الشهر الجاي:';

  @override
  String chatSuggestAboveAverage(String amount, String category, String gap) {
    return '$category الشهر اللي فات $amount، يعني $gap فوق متوسطك. لو رجعته للمتوسط هتوفر $gap.';
  }

  @override
  String chatSuggestSubscription(String item, String monthly) {
    return 'اشتراك $item بـ $monthly في الشهر. لو مش بتستخدمه، وقفه ووفر $monthly.';
  }

  @override
  String chatSuggestCreep(
    String category,
    String endAmount,
    String gap,
    String startAmount,
  ) {
    return '$category بيزيد كل شهر، من $startAmount لـ $endAmount. لو رجعته لأوله هتوفر $gap.';
  }

  @override
  String chatSuggestCash(String amount, String target) {
    return '$amount كاش سحبته ومش متسجل راح فين. لو سجلته، ممكن توفر حوالي $target.';
  }

  @override
  String get chatSuggestCashTip => 'سجّل الكاش وإنت بتصرفه، حتى بصوتك.';

  @override
  String chatSuggestSaveLabel(String monthly) {
    return 'توفير متوقع: $monthly في الشهر';
  }

  @override
  String get chatSuggestNone =>
      'مش لاقي حاجة واضحة توفر منها. صرفك ماشي على متوسطه، كمّل كده!';

  @override
  String get chatSuggestFooter => 'دي اقتراحات بس، ومفيش حاجة اتغيرت.';

  @override
  String chatInvestLead(String amount, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'saved': 'الشهر اللي فات فضل معاك $amount.',
      'whatIf': 'لو كنت وفرت $amount:',
      'other': 'لو معاك $amount:',
    });
    return '$_temp0';
  }

  @override
  String chatInvestGold(String date, String grams, String karat, String price) {
    return 'كان ممكن يجيب حوالي $grams دهب عيار $karat، بسعر $price للجرام يوم $date.';
  }

  @override
  String chatInvestUsd(String amount2, String date, String rate) {
    return 'كان ممكن يساوي ≈ $amount2، بسعر $rate للدولار يوم $date.';
  }

  @override
  String chatInvestCertificate(
    String exampleRate,
    String months,
    String payout,
  ) {
    return 'في شهادة بعائد مثال $exampleRate لمدة $months، كان ممكن يطلع عائد حوالي $payout، قبل الضرايب والمصاريف. ده معدل للتوضيح، مش عرض.';
  }

  @override
  String get chatInvestStocks =>
      'مبلغ زي ده ممكن يبقى بداية صغيرة في الأسهم عمومًا. اتعلم الأول، واتعامل مع جهة مرخصة.';

  @override
  String get chatInvestSmall =>
      'كل جنيه بيفرق، كمّل كده والشهر الجاي هيبقى أحسن.';

  @override
  String get chatInvestNothingSaved =>
      'الشهر اللي فات مفضلش حاجة. تعالى نشوف نوفر منين الشهر الجاي.';

  @override
  String chatInvestNoPrice(String currency) {
    return '$currency مش داخل هنا، علشان مفيش سعر ليه.';
  }

  @override
  String get chatInvestGramsHiddenA11y => 'الوزن مخفي';

  @override
  String get chatInvestSuggestChip => 'أوفر منين؟';

  @override
  String get chatInvestChip => 'لو كنت حوشت؟';

  @override
  String get chatInvestDisclaimerSummary => 'ده توضيح بس، مش نصيحة استثمار.';

  @override
  String get chatInvestDisclaimer =>
      'هذه الأرقام للتوضيح فقط وليست نصيحة استثمارية. الأسعار والعوائد تتغير، والقيم السابقة لا تدل على القيم المستقبلية. القرار النهائي لك.';

  @override
  String get chatRefuseOffTopic =>
      'أنا شاطر في الفلوس بس 😄 اسألني عن صرفك أو تحويشك:';

  @override
  String get chatRefuseUnsafe =>
      'ده مش حاجة أقدر أساعد فيها. لو عندك سؤال عن فلوسك، أنا موجود.';

  @override
  String get chatRefuseSupport =>
      'لو الدنيا تقيلة عليك، كلم حد بتثق فيه. إنت مش لوحدك.';

  @override
  String get chatRefuseSpecificPick =>
      'مقدرش أرشحلك سهم أو صندوق بعينه. أقدر أوريك فلوسك كانت ممكن تساوي كام، كتوضيح بس.';

  @override
  String get privacyAskLlmLabel => 'اسأل المساعد الأونلاين';

  @override
  String get privacyAskLlmSentence =>
      'بيبعت نص سؤالك بس، من غير أسماء حساباتك وكروتك وبنوكك. حركاتك وأرصدتك عمرها ما بتسيب موبايلك.';

  @override
  String privacyAskLlmQuota(int count, String date, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n سؤال الشهر ده، والعداد بيرجع يوم $date.',
      many: 'فاضل $n سؤال الشهر ده، والعداد بيرجع يوم $date.',
      few: 'فاضل $n أسئلة الشهر ده، والعداد بيرجع يوم $date.',
      two: 'فاضل سؤالين الشهر ده، والعداد بيرجع يوم $date.',
      one: 'فاضل سؤال واحد الشهر ده، والعداد بيرجع يوم $date.',
      zero: 'خلصت أسئلة الشهر، وبترجع يوم $date.',
    );
    return '$_temp0';
  }

  @override
  String get privacyAskLlmQuotaUnknown =>
      'عدد الأسئلة هيظهر بعد أول سؤال أونلاين.';

  @override
  String get privacyAskLlmDetails => 'إيه اللي بيتبعت؟';

  @override
  String get privacyAskLlmTurnedOff =>
      'اتقفل. مش هبعت أي سؤال غير لما توافق تاني.';

  @override
  String get privacyServerItemAskLlm =>
      'نص سؤالك للمساعد الأونلاين لو وافقت، من غير ما يتحفظ، وعدّاد أسئلتك في الشهر';

  @override
  String get categorizationAiChipLabel => 'اقتراح زغلول';

  @override
  String get categorizationAiChipLabelA11y => 'اقتراح من زغلول، لسه متأكدتش';

  @override
  String get categorizationAiChipHint =>
      'زغلول خمّن التصنيف ده من اسم المحل. قولّه لو صح.';

  @override
  String get categorizationAiChipRightLabel => 'صح';

  @override
  String get categorizationAiChipWrongLabel => 'مش صح';

  @override
  String get categorizationAiChipRightA11y => 'التصنيف ده صح';

  @override
  String get categorizationAiChipWrongA11y => 'التصنيف ده غلط';

  @override
  String categorizationAiChipRightDone(String merchant, String category) {
    return 'تمام، هفتكر إن $merchant يعني $category.';
  }

  @override
  String categorizationAiChipWrongDone(String merchant, String category) {
    return 'تمام، $merchant بقى $category في كل حركاته.';
  }

  @override
  String get categorizationAiPickerTitle => 'التصنيف الصح إيه؟';

  @override
  String categorizationAiPickerHint(String merchant) {
    return 'اختار تصنيف $merchant، وهيتطبق على كل حركاته.';
  }

  @override
  String categorizationAiUndoMessage(String category) {
    return 'اتغيّر لـ $category.';
  }

  @override
  String get categorizationAiUndoAction => 'تراجع';

  @override
  String categorizationAiCardTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عندك $n محل مش عارف أصنفهم',
      many: 'عندك $n محل مش عارف أصنفهم',
      few: 'عندك $n محلات مش عارف أصنفهم',
      two: 'عندك محلين مش عارف أصنفهم',
      one: 'عندك محل واحد مش عارف أصنفه',
    );
    return '$_temp0';
  }

  @override
  String get categorizationAiCardBody =>
      'تحب زغلول يخمّن تصنيفهم من اسم المحل؟ بيتبعت اسم المحل بس، والكلمة الأخيرة ليك.';

  @override
  String get categorizationAiCardAllow => 'يلا يخمّن';

  @override
  String get categorizationAiCardNotNow => 'مش دلوقتي';

  @override
  String get categorizationAiCardNever => 'بلاش تسألني تاني';

  @override
  String get categorizationAiConsentTitle => 'تحب زغلول يخمّن التصنيفات؟';

  @override
  String categorizationAiConsentIntro(String aiProvider) {
    return 'للمحلات اللي مش عارفها، هبعت اسم المحل لسيرفر زغلول ولـ $aiProvider علشان يخمّنوا تصنيفه. وأنت اللي بتقرر لو التخمين صح.';
  }

  @override
  String get categorizationAiConsentSendsTitle => 'بيتبعت';

  @override
  String get categorizationAiConsentSends => 'اسم المحل بس، ولغة التطبيق.';

  @override
  String categorizationAiConsentSendsMore(String aiProvider) {
    return 'ومعاه: إصدار التطبيق ونوع الموبايل، ورقم عشوائي للتطبيق، وإثبات إن الموبايل حقيقي. $aiProvider بيوصله اسم المحل واللغة بس.';
  }

  @override
  String get categorizationAiConsentNeverTitle => 'عمره ما بيتبعت';

  @override
  String get categorizationAiConsentNever =>
      'المبلغ ولا الرصيد ولا التاريخ ولا البنك ولا الكارت ولا نص الرسالة. والتحويلات وأسامي الناس مش بتتبعت خالص.';

  @override
  String get categorizationAiConsentStorage =>
      'سيرفر زغلول بيحتفظ باسم المحل وتصنيفه علشان نحسّن قايمة المحلات، من غير أي حاجة تدل عليك.';

  @override
  String get categorizationAiConsentFeedback =>
      'لما تقول «صح» أو «مش صح»، بنبعت اسم المحل والتصنيف بس، وحد من فريقنا بيراجع الغلط. لو اخترت تصنيف من عندك، مبنبعتش اسمه.';

  @override
  String categorizationAiConsentQuota(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'عندك $n تخمين في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.',
      many:
          'عندك $n تخمين في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.',
      few:
          'عندك $n تخمينات في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.',
      two: 'عندك تخمينين في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.',
      one: 'عندك تخمين واحد في الشهر. المحلات اللي زغلول يعرفها أصلًا مش محسوبة.',
    );
    return '$_temp0';
  }

  @override
  String get categorizationAiConsentAllow => 'موافق، خمّن';

  @override
  String get categorizationAiConsentNotNow => 'مش دلوقتي';

  @override
  String get categorizationAiConsentSettingsHint =>
      'تقدر تقفله في أي وقت من «خصوصيتك».';

  @override
  String get categorizationAiConsentDeclined => 'ولا يهمك، مبعتّش حاجة.';

  @override
  String get categorizationAiQueuePassiveRow => 'خلّي زغلول يخمّن التصنيفات';

  @override
  String categorizationAiQueueCounter(int count, String max, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n تخمين من $max',
      many: 'فاضل $n تخمين من $max',
      few: 'فاضل $n تخمينات من $max',
      two: 'فاضل تخمينين من $max',
      one: 'فاضل تخمين واحد من $max',
      zero: 'خلصت تخمينات الشهر',
    );
    return '$_temp0';
  }

  @override
  String get categorizationAiQueueCounterUnknown => '—';

  @override
  String categorizationAiQueueCounterA11y(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n تخمين تصنيف الشهر ده',
      many: 'فاضل $n تخمين تصنيف الشهر ده',
      few: 'فاضل $n تخمينات تصنيف الشهر ده',
      two: 'فاضل تخمينين تصنيف الشهر ده',
      one: 'فاضل تخمين تصنيف واحد الشهر ده',
      zero: 'خلصت تخمينات التصنيف الشهر ده',
    );
    return '$_temp0';
  }

  @override
  String categorizationAiQueueResetOn(String date) {
    return 'زغلول هيخمّن تاني يوم $date.';
  }

  @override
  String categorizationAiQueueGoldHint(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مع جولد بيبقى عندك $n تخمين في الشهر.',
      many: 'مع جولد بيبقى عندك $n تخمين في الشهر.',
      few: 'مع جولد بيبقى عندك $n تخمينات في الشهر.',
      two: 'مع جولد بيبقى عندك تخمينين في الشهر.',
      one: 'مع جولد بيبقى عندك تخمين واحد في الشهر.',
    );
    return '$_temp0';
  }

  @override
  String get categorizationAiQueueOffline =>
      'المحلات دي مستنية النت، وهتتخمّن أول ما يرجع.';

  @override
  String get categorizationAiQueueNoGuess =>
      'زغلول مقدرش يخمّن ده. اختار التصنيف بإيدك.';

  @override
  String get privacyLlmCatLabel => 'زغلول يخمّن التصنيف';

  @override
  String privacyLlmCatSentence(String aiProvider) {
    return 'بيبعت اسم المحل بس لسيرفر زغلول ولـ $aiProvider، من غير المبلغ ولا الرصيد ولا الرسايل.';
  }

  @override
  String privacyLlmCatQuota(int count, String date, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n تخمين الشهر ده، والعداد بيرجع يوم $date.',
      many: 'فاضل $n تخمين الشهر ده، والعداد بيرجع يوم $date.',
      few: 'فاضل $n تخمينات الشهر ده، والعداد بيرجع يوم $date.',
      two: 'فاضل تخمينين الشهر ده، والعداد بيرجع يوم $date.',
      one: 'فاضل تخمين واحد الشهر ده، والعداد بيرجع يوم $date.',
      zero: 'خلصت تخمينات الشهر، وبترجع يوم $date.',
    );
    return '$_temp0';
  }

  @override
  String get privacyLlmCatQuotaUnknown =>
      'عدد التخمينات هيظهر بعد أول مرة زغلول يخمّن.';

  @override
  String get privacyLlmCatDetails => 'إيه اللي بيتبعت؟';

  @override
  String get privacyLlmCatTurnedOff =>
      'اتقفل. مش هبعت أي اسم محل غير لما توافق تاني، والتصنيفات اللي اتحطت قبل كده فاضلة.';

  @override
  String get privacyServerItemLlmCat =>
      'اسم المحل لتخمين التصنيف لو وافقت، وإجابتك «صح» أو «مش صح» على التخمين، من غير أي حاجة تدل عليك، وعدّاد التخمينات في الشهر';

  @override
  String homeHeroAfterGoals(String payday) {
    return 'بعد الفواتير والحصّالة · $payday';
  }

  @override
  String homeStreakTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم ورا بعض تحت المسموح',
      many: '$n يوم ورا بعض تحت المسموح',
      few: '$n أيام ورا بعض تحت المسموح',
      two: 'يومين ورا بعض تحت المسموح',
      one: 'يوم واحد تحت المسموح',
    );
    return '$_temp0';
  }

  @override
  String homeStreakBest(String n) {
    return 'رقمك القياسي $n';
  }

  @override
  String get homeStreakZero => 'سلسلة جديدة بتبدأ النهارده';

  @override
  String get homeStreakTapHint => 'دوس مرتين تشوف الستريك بيتحسب إزاي';

  @override
  String get homeStreakExplain =>
      'اليوم بيتحسب لما مصاريفك تبقى قد المسموح أو أقل.';

  @override
  String homeStreakDayKeptA11y(String weekday) {
    return '$weekday: تحت المسموح';
  }

  @override
  String homeStreakDayMissedA11y(String weekday) {
    return '$weekday: فوق المسموح';
  }

  @override
  String homeStreakDayOpenA11y(String weekday) {
    return '$weekday: اليوم لسه شغال';
  }

  @override
  String homeNextDueLabel(int count, String item, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جاي عليك: $item بعد $n يوم',
      many: 'جاي عليك: $item بعد $n يوم',
      few: 'جاي عليك: $item بعد $n أيام',
      two: 'جاي عليك: $item بعد يومين',
      one: 'جاي عليك: $item بكرة',
      zero: 'جاي عليك: $item النهارده',
    );
    return '$_temp0';
  }

  @override
  String homeNextDueOverdue(String item, String date) {
    return 'متأخر عليك: $item من $date';
  }

  @override
  String homeSetupProgress(String done, String total) {
    return '$done من $total';
  }

  @override
  String get homeSetupSms => 'زغلول بيقرا رسايل البنك';

  @override
  String get homeSetupNotifications => 'زغلول بيقرا إشعارات البنوك';

  @override
  String get homeSetupShortcuts => 'اختصارات زغلول شغّالة';

  @override
  String get homeSetupCards => 'كروتك اتراجعت';

  @override
  String get homeSetupLock => 'اقفل التطبيق';

  @override
  String get homeSetupTurnOn => 'شغّل';

  @override
  String get homeSetupReview => 'راجعها';

  @override
  String get homeSetupDismissA11y => 'اقفل كارت الإعداد';

  @override
  String get homeSetupDismissed => 'تقدر تكمّل من الإعدادات';

  @override
  String get homeSetupDone => 'الإعداد خلص ✓';

  @override
  String get homeGoalQTitle => 'بتحوّش لحاجة؟';

  @override
  String get homeGoalQUmrah => 'عمرة';

  @override
  String get homeGoalQPhone => 'موبايل';

  @override
  String get homeGoalQWedding => 'جواز';

  @override
  String get homeGoalQEmergency => 'طوارئ';

  @override
  String get homeGoalQOther => 'حاجة تانية';

  @override
  String get homeGoalQDismissA11y => 'اقفل السؤال';

  @override
  String homeMascotProudStreak(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم نضاف ورا بعض! عاش يا كبير 👏',
      many: '$n يوم نضاف ورا بعض! عاش يا كبير 👏',
      few: '$n أيام نضاف ورا بعض! عاش يا كبير 👏',
      two: 'يومين نضاف ورا بعض! عاش يا كبير 👏',
      one: 'يوم نضيف! عاش يا كبير 👏',
    );
    return '$_temp0';
  }

  @override
  String get moneyGoalsTitle => 'الحصّالة';

  @override
  String get moneyGoalsTotal => 'محوّش لحد دلوقتي';

  @override
  String moneyGoalsPerPayday(String amount) {
    return '$amount كل قبض';
  }

  @override
  String moneyGoalsItemOf(String saved, String target) {
    return '$saved من $target';
  }

  @override
  String moneyGoalsItemLeft(int count, String monthly, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $n شهر · $monthly في الشهر',
      many: 'فاضل $n شهر · $monthly في الشهر',
      few: 'فاضل $n شهور · $monthly في الشهر',
      two: 'فاضل شهرين · $monthly في الشهر',
      one: 'فاضل شهر · $monthly في الشهر',
    );
    return '$_temp0';
  }

  @override
  String moneyGoalsItemCatchUp(String monthly) {
    return 'زوّد $monthly في الشهر وتلحق ميعادك';
  }

  @override
  String get moneyGoalsStatusOnTrack => 'ماشي تمام';

  @override
  String get moneyGoalsStatusBehind => 'متأخر شوية';

  @override
  String get moneyGoalsStatusReached => 'اتقفل';

  @override
  String get moneyGoalsStatusDatePassed => 'الميعاد عدّى';

  @override
  String get moneyGoalsGoldNote => 'الهدف بالجرام، مش بالجنيه';

  @override
  String get moneyGoalNotCounted => 'مش محسوب: الحساب المربوط مخفي';

  @override
  String get moneyGoalsFooter =>
      'اللي بتحوّشه بيتخصم من «مسموحلك تصرف النهارده» قبل ما تشوفه.';

  @override
  String get moneyGoalsEmptyTitle => 'بتحوّش لإيه؟';

  @override
  String get moneyGoalsEmptyBody => 'اعمل هدف وزغلول يحسبلك تحط كام كل قبض.';

  @override
  String get moneyGoalsNew => 'هدف جديد';

  @override
  String get moneyGoalDetailNeeded => 'محتاج كل قبض';

  @override
  String get moneyGoalDetailPlanned => 'إنت مخطط';

  @override
  String get moneyGoalDetailReserve => 'اخصمه من المسموح اليومي';

  @override
  String get moneyGoalDetailAdd => 'حط في الحصّالة';

  @override
  String get moneyGoalDetailTakeOut => 'اسحب';

  @override
  String get moneyGoalDetailPickTxn => 'اختار حركة';

  @override
  String moneyGoalDetailAdded(String goal) {
    return 'اتضاف على $goal';
  }

  @override
  String get moneyGoalDetailTooMuch => 'المبلغ أكبر من اللي في الهدف.';

  @override
  String get moneyGoalDetailHistoryEmpty => 'لسه مفيش حاجة. حط أول مبلغ.';

  @override
  String moneyGoalDetailLinked(String account) {
    return 'ماشي مع رصيد $account';
  }

  @override
  String get moneyGoalDetailMoveDate => 'غيّر الميعاد';

  @override
  String get moneyGoalFormName => 'الاسم';

  @override
  String get moneyGoalFormTarget => 'الهدف';

  @override
  String get moneyGoalFormBy => 'لحد إمتى؟ (اختياري)';

  @override
  String get moneyGoalFormPerPayday => 'كل قبض (اختياري)';

  @override
  String get moneyGoalFormTypeAmount => 'مبلغ';

  @override
  String get moneyGoalFormTypeGold => 'جرامات دهب';

  @override
  String moneyGoalFormSuggest(String amount) {
    return '$amount توصّلك في ميعادك';
  }

  @override
  String moneyGoalFormCurrencyLocked(String currency) {
    return 'الهدف ده فيه فلوس بـ $currency بالفعل.';
  }

  @override
  String get moneyGoalFormDeleteTitle => 'تمسح الهدف؟';

  @override
  String get moneyGoalFormDeleteBody =>
      'هتتمسح الإضافات اللي سجلتها. الحركات نفسها هتفضل.';

  @override
  String mascotGoalOnTrack(int count, String goal, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ماشي بالمسطرة! $goal فاضلها $n قبض بس وتتقفل.',
      many: 'ماشي بالمسطرة! $goal فاضلها $n قبض بس وتتقفل.',
      few: 'ماشي بالمسطرة! $goal فاضلها $n قبضات بس وتتقفل.',
      two: 'ماشي بالمسطرة! $goal فاضلها قبضين بس وتتقفل.',
      one: 'ماشي بالمسطرة! $goal فاضلها قبض واحد بس وتتقفل.',
    );
    return '$_temp0';
  }

  @override
  String mascotGoalMilestone(String percent, String goal) {
    return 'وصلت $percent من $goal! كمّل يا بطل 👏';
  }

  @override
  String mascotGoalReached(String goal) {
    return '$goal اتقفل! مبروك يا كبير 🎉';
  }

  @override
  String mascotGoalBehind(String goal, String amount) {
    return '$goal محتاج زقة صغيرة: $amount زيادة كل قبض.';
  }

  @override
  String get insightsForecastTitle => 'الأيام الجاية';

  @override
  String get insightsForecastChartTitle => 'فلوسك المتوقعة كل يوم';

  @override
  String get insightsForecastEstimate => '≈ تقدير';

  @override
  String insightsForecastLow(String date, String amount) {
    return 'أقل يوم: $date · هيفضل معاك ≈ $amount';
  }

  @override
  String get insightsForecastUpcoming => 'اللي جاي';

  @override
  String insightsForecastItemAverage(String months) {
    return 'متوسط آخر $months';
  }

  @override
  String insightsForecastStartBalance(String when) {
    return 'الحسبة بادئة من رصيدك المعروف ($when).';
  }

  @override
  String get insightsForecastStartBudget =>
      'الحسبة بادئة من اللي فاضل في ميزانيتك.';

  @override
  String get insightsForecastDisclaimer =>
      'هذه أرقام تقديرية وليست رصيدًا فعليًا.';

  @override
  String get insightsForecastEmpty => 'قولي ميعاد القبض وأوريك الأيام الجاية.';

  @override
  String get insightsForecastEarly => 'الحسبة هتبقى أدق بعد أسبوعين.';

  @override
  String insightsForecastBarA11y(String date, String amount) {
    return '$date: ≈ $amount';
  }

  @override
  String insightsForecastBarLowA11y(String date, String amount) {
    return '$date: ≈ $amount، أضيق يوم';
  }

  @override
  String mascotForecastLow(String date, String item, String item2) {
    return 'يوم $date عليه $item و$item2 مع بعض. خليك خفيف يومين قبلها.';
  }

  @override
  String get insightsFeesTitle => 'رادار الرسوم';

  @override
  String get insightsFeesTotal => 'رسوم دفعتها الشهر ده';

  @override
  String insightsFeesDeltaMore(String amount, String month) {
    return '$amount أكتر من $month';
  }

  @override
  String insightsFeesDeltaLess(String amount, String month) {
    return '$amount أقل من $month';
  }

  @override
  String insightsFeesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حركة',
      many: '$n حركة',
      few: '$n حركات',
      two: 'حركتين',
      one: 'حركة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get insightsFeesSection => 'راحوا فين؟';

  @override
  String get insightsFeesTypeFx => 'فرق عملة على مشتريات بره';

  @override
  String get insightsFeesTypeAtm => 'سحب من ATM بنك تاني';

  @override
  String get insightsFeesTypeTransfer => 'رسوم تحويل';

  @override
  String get insightsFeesTypeWallet => 'سحب كاش من المحفظة';

  @override
  String get insightsFeesTypeCard => 'مصاريف كارت أو حساب';

  @override
  String get insightsFeesTypeLate => 'غرامة تأخير';

  @override
  String get insightsFeesTypeOther => 'رسوم تانية';

  @override
  String get insightsFeesFooter =>
      'زغلول بيلقط الرسوم من نفس رسايل البنك اللي بيقراها. بيانات الرسوم بتفضل على موبايلك.';

  @override
  String get insightsFeesCounted =>
      'بنحسب بس الرسوم المكتوبة في الرسالة أو اللي إنت علّمتها.';

  @override
  String get insightsFeesEmpty => 'مفيش رسوم الشهر ده. عاش!';

  @override
  String transactionsDetailFeeLine(String amount, String feeType) {
    return 'رسوم: $amount · $feeType';
  }

  @override
  String get transactionsDetailFeeIncluded => 'محسوبة جوه المبلغ';

  @override
  String get transactionsDetailFeeSeparate => 'اتخصمت لوحدها';

  @override
  String get transactionsDetailFeeMark => 'دي رسوم';

  @override
  String get transactionsDetailFeeUnmark => 'مش رسوم';

  @override
  String get transactionsDetailFeeTypePick => 'اختار نوع الرسوم';

  @override
  String get transactionsDetailFeeChangeType => 'غيّر نوع الرسوم';

  @override
  String get transactionsDetailFeeMarked => 'علّمناها رسوم.';

  @override
  String get transactionsDetailFeeUnmarked => 'مبقتش بتتحسب رسوم.';

  @override
  String insightsFeesRowA11y(String type, String count, String amount) {
    return '$type، $count، $amount';
  }

  @override
  String insightsFeesCardA11y(String amount) {
    return 'رادار الرسوم، $amount';
  }

  @override
  String mascotFeesAtm(int count, String amount, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$n سحبة من ماكينة بنك تاني كلّفوك $amount. اسحب من ماكينة بنكك وتوفّرهم.',
      many:
          '$n سحبة من ماكينة بنك تاني كلّفوك $amount. اسحب من ماكينة بنكك وتوفّرهم.',
      few:
          '$n سحبات من ماكينة بنك تاني كلّفوك $amount. اسحب من ماكينة بنكك وتوفّرهم.',
      two:
          'سحبتين من ماكينة بنك تاني كلّفوك $amount. اسحب من ماكينة بنكك وتوفّرهم.',
      one:
          'سحبة واحدة من ماكينة بنك تاني كلّفتك $amount. اسحب من ماكينة بنكك وتوفّرها.',
    );
    return '$_temp0';
  }

  @override
  String mascotFeesFx(String amount) {
    return 'مشترياتك بره كلّفتك $amount فرق عملة الشهر ده.';
  }

  @override
  String insightsRecapTitle(String month) {
    return 'حصاد $month';
  }

  @override
  String insightsRecapProgress(String n, String total) {
    return '$n من $total';
  }

  @override
  String get insightsRecapSavedLabel => 'وفّرت من دخلك';

  @override
  String get insightsRecapSavedBest => 'أحسن شهر ليك من ساعة ما بدأنا.';

  @override
  String insightsRecapMerchant(String visits) {
    return 'أكتر مكان روحته · $visits';
  }

  @override
  String get insightsRecapQuietDay => 'أهدى يوم في الأسبوع · ولا جنيه';

  @override
  String insightsRecapCategoryDown(
    String category,
    String percent,
    String month,
  ) {
    return '$category نزل $percent عن $month';
  }

  @override
  String insightsRecapCategoryUp(
    String category,
    String percent,
    String month,
  ) {
    return '$category زاد $percent عن $month';
  }

  @override
  String insightsRecapGoals(String amount) {
    return 'حطيت $amount في الحصّالة';
  }

  @override
  String get insightsRecapShare => 'شارك الحصاد';

  @override
  String get insightsRecapShareNote =>
      'المبالغ مستخبية في الصورة. النِسب بس اللي بتظهر.';

  @override
  String get insightsRecapCloseA11y => 'اقفل الحصاد';

  @override
  String get insightsRecapNextA11y => 'الكارت اللي بعده';

  @override
  String get insightsRecapPrevA11y => 'الكارت اللي قبله';

  @override
  String get insightsWeekTitle => 'ملخص الأسبوع';

  @override
  String get insightsWeekSpent => 'صرفت في الأسبوع';

  @override
  String insightsWeekVs(String amount) {
    return 'الأسبوع اللي قبله: $amount';
  }

  @override
  String insightsWeekDayA11y(String day, String amount) {
    return '$day: $amount';
  }

  @override
  String get insightsWeekEmpty => 'مفيش مصاريف في الأسبوع ده.';

  @override
  String get insightsWeekPrevA11y => 'الأسبوع اللي قبله';

  @override
  String get insightsWeekNextA11y => 'الأسبوع اللي بعده';

  @override
  String get insightsRecapsRow => 'حصاد الشهور';

  @override
  String get insightsRecapsEmpty =>
      'لسه مفيش حصاد. أول واحد هيظهر بعد ما تسجّل شهر.';

  @override
  String get insightsRecapsNew => 'جديد';

  @override
  String insightsRecapOpening(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم متسجّلين',
      many: '$n يوم متسجّلين',
      few: '$n أيام متسجّلين',
      two: 'يومين متسجّلين',
      one: 'يوم واحد متسجّل',
    );
    return '$_temp0';
  }

  @override
  String get insightsRecapSpentLabel => 'اتصرف من دخلك';

  @override
  String insightsRecapQuietWeekday(String weekday) {
    return 'أهدى يوم: $weekday';
  }

  @override
  String get insightsRecapSeeYou => 'أشوفك الشهر الجاي.';

  @override
  String get insightsRecapBannerAction => 'شوفه';

  @override
  String get insightsRecapBannerDismissA11y => 'اقفل تنبيه الحصاد';

  @override
  String get insightsRecapShareNoAmount => 'نِسب بس من غير مبالغ.';

  @override
  String get mascotRecapGood =>
      'شهر نضيف يا كبير. الشهر الجاي نكسر رقم التوفير؟';

  @override
  String get mascotRecapHard => 'شهر تقيل وعدّى. نبدأ الجديد على نضافة؟';

  @override
  String get notificationsSettingsGoals => 'الحصّالة';

  @override
  String get notificationsSettingsTightDays => 'الأيام الضيقة';

  @override
  String get notificationsSettingsTightBelow => 'نبّهني لو نزلت عن';

  @override
  String get notificationsSettingsRecap => 'حصاد الشهر';

  @override
  String notificationsAlertGoalMilestone(String percent, String goal) {
    return 'وصلت $percent من $goal';
  }

  @override
  String get notificationsAlertGoalMilestoneHidden =>
      'وصلت لنسبة جديدة في هدف من الحصّالة.';

  @override
  String notificationsAlertGoalBehind(String goal) {
    return '$goal محتاج زقة صغيرة. افتح الحصّالة.';
  }

  @override
  String get notificationsAlertGoalBehindHidden =>
      'في هدف محتاج زقة صغيرة. افتح الحصّالة.';

  @override
  String get notificationsAlertTightDay =>
      'بكرة يوم ضيق شوية. افتح «الأيام الجاية».';

  @override
  String notificationsAlertRecapReady(String month) {
    return 'حصاد $month جاهز';
  }

  @override
  String get settingsPrefsShowStreak => 'ورّيني السلسلة في الرئيسية';

  @override
  String chatChipsGoal(String goal) {
    return 'فاضلي كام على $goal؟';
  }

  @override
  String get chatChipsFees => 'دفعت رسوم كام الشهر ده؟';

  @override
  String get chatChipsTight => 'أنهي يوم أضيق قبل القبض؟';

  @override
  String get moneyGoalsBlockStart => 'بتحوّش لحاجة؟ ابدأ هدف';

  @override
  String get moneyGoalsSeeAll => 'شوف الكل';

  @override
  String get moneyGoalsArchived => 'الأهداف اللي اتأرشفت';

  @override
  String moneyGoalsItemA11y(
    String goal,
    String saved,
    String target,
    String percent,
  ) {
    return '$goal: $saved من $target، $percent';
  }

  @override
  String get moneyGoalsKeepSaving => 'كمّل حوّش';

  @override
  String moneyGoalDetailToGo(String amount) {
    return 'فاضل $amount';
  }

  @override
  String moneyGoalDetailTargetDate(String date) {
    return 'الميعاد $date';
  }

  @override
  String get moneyGoalDetailHistoryTitle => 'السجل';

  @override
  String get moneyGoalDetailEntryManual => 'حطّيت';

  @override
  String get moneyGoalDetailEntryWithdraw => 'سحبت';

  @override
  String get moneyGoalDetailEntryTxn => 'من حركة';

  @override
  String get moneyGoalDetailAmount => 'المبلغ';

  @override
  String get moneyGoalDetailGrams => 'الجرامات';

  @override
  String get moneyGoalDetailDate => 'التاريخ';

  @override
  String get moneyGoalDetailNote => 'ملاحظة (اختياري)';

  @override
  String get moneyGoalDetailDateFuture => 'التاريخ مينفعش يبقى في المستقبل.';

  @override
  String get moneyGoalDetailAmountInvalid => 'اكتب مبلغ أكبر من صفر.';

  @override
  String get moneyGoalDetailFailed =>
      'حصلت مشكلة ومفيش حاجة اتغيرت. جرّب تاني.';

  @override
  String get moneyGoalDetailEntryRemoved => 'الإضافة اتمسحت';

  @override
  String get moneyGoalDetailRestore => 'رجّع الهدف';

  @override
  String get moneyGoalDetailArchivedNote => 'الهدف ده في الأرشيف.';

  @override
  String get moneyGoalDetailNoTxns => 'مفيش حركات بنفس العملة تنفع.';

  @override
  String get moneyGoalFormEditTitle => 'تعديل الهدف';

  @override
  String get moneyGoalFormIconA11y => 'اختار أيقونة';

  @override
  String moneyGoalFormKarat(String karat) {
    return 'عيار $karat';
  }

  @override
  String moneyGoalGoldLine(String karat, String grams) {
    return 'دهب عيار $karat، $grams';
  }

  @override
  String get moneyGoalFormCurrency => 'العملة';

  @override
  String get moneyGoalFormNameInvalid =>
      'الاسم لازم يكون من حرف واحد لحد تلاتين حرف.';

  @override
  String get moneyGoalFormNameTaken => 'عندك هدف بنفس الاسم.';

  @override
  String get moneyGoalFormTargetInvalid => 'اكتب هدف أكبر من صفر.';

  @override
  String get moneyGoalFormDateInvalid => 'اختار شهر جاي.';

  @override
  String get moneyGoalFormAmountInvalid => 'المبلغ مينفعش يبقى بالسالب.';

  @override
  String get moneyGoalFormDatePick => 'اختار الشهر';

  @override
  String get moneyGoalFormDateClear => 'من غير ميعاد';

  @override
  String get moneyGoalFormArchive => 'أرشف الهدف';

  @override
  String get moneyGoalFormDelete => 'امسح الهدف';

  @override
  String get moneyGoalFormDiscardTitle => 'تسيب التعديلات؟';

  @override
  String get moneyGoalFormDiscardBody => 'التعديلات اللي عملتها مش هتتحفظ.';

  @override
  String get moneyGoalFormDiscardKeep => 'كمّل تعديل';

  @override
  String get moneyGoalFormDiscardLeave => 'سيبها';

  @override
  String get transactionsDetailGoalPut => 'حطها في هدف';

  @override
  String get transactionsDetailGoalSheetTitle => 'اختار الهدف';

  @override
  String get transactionsDetailGoalNone =>
      'مفيش هدف بنفس العملة. اعمل هدف الأول.';

  @override
  String transactionsDetailGoalChipA11y(String goal) {
    return 'اتحطت في $goal. افتح الهدف';
  }

  @override
  String get transactionsDetailGoalRemove => 'شيلها من الهدف';

  @override
  String get transactionsDetailGoalFailed =>
      'مقدرناش نحطها في الهدف ومفيش حاجة اتغيرت.';

  @override
  String get insightsForecastWhatCounted => 'إيه اللي بيتحسب؟';

  @override
  String get insightsForecastCountedStart =>
      'نقطة البداية: رصيدك المعروف، أو اللي فاضل في ميزانية الشهر.';

  @override
  String get insightsForecastCountedDues =>
      'الفواتير والاشتراكات والأقساط اللي معاد دفعها قبل آخر الشهر، وأقساط الكروت.';

  @override
  String get insightsForecastCountedIncome => 'مرتبك المتوقع وعوائد الشهادات.';

  @override
  String get insightsForecastCountedEveryday =>
      'مصروفك اليومي: متوسط آخر ٣ شهور، أو سرعة الشهر ده لحد ما الحسبة تتجمع.';

  @override
  String get insightsForecastCountedSetAside =>
      'اللي بتحطه على جنب للأهداف بيتخصم من أول يوم.';

  @override
  String get insightsForecastCountedHero =>
      'توقع الصرف في نظرة عامة هو إجمالي الصرف. هنا فلوسك اللي فاضلة كل يوم، فالرقمين ممكن يختلفوا شوية.';

  @override
  String get insightsForecastWarnBelow => 'نبهني لو نزلت عن';

  @override
  String insightsForecastWarnBelowField(String currency) {
    return 'المبلغ ($currency)';
  }

  @override
  String get insightsForecastWarnBelowInvalid => 'اكتب صفر أو رقم أكبر.';

  @override
  String insightsForecastOverdue(String date) {
    return 'متأخر من $date';
  }

  @override
  String get insightsForecastOverdueHint =>
      'لسه عليك؟ افتحه وعلّمه مدفوع أو وقّفه.';

  @override
  String get insightsForecastSalary => 'المرتب';

  @override
  String get insightsForecastPayout => 'عائد شهادة';

  @override
  String get insightsForecastEveryday => 'المصروف اليومي';

  @override
  String get insightsForecastEverydayPace => 'سرعة الشهر ده';

  @override
  String get insightsForecastEmptyNoStart =>
      'محتاج رصيد كارت أو ميزانية الأول عشان أحسب الأيام الجاية.';

  @override
  String get insightsForecastEmptyNothing => 'مفيش حاجة جاية لآخر الشهر.';

  @override
  String get insightsForecastLinkRow => 'شوف فلوسك يوم بيوم';

  @override
  String get insightsCompareWith => 'قارن بـ';

  @override
  String insightsCompareAverage(String months) {
    return 'متوسط $months';
  }

  @override
  String insightsCompareSameLastYear(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'month': 'نفس الشهر من سنة',
      'other': 'نفس الفترة من سنة',
    });
    return '$_temp0';
  }

  @override
  String insightsCompareOpenNote(String now) {
    return '$now لسه ماخلصش، فبقارن بنفس عدد الأيام.';
  }

  @override
  String insightsCompareTipNow(String item, String amount) {
    return '$item · $amount';
  }

  @override
  String insightsCompareChange(String trend, String pct, String now) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'زادت $pct',
      'down': 'قلّت $pct',
      'newItem': 'جديدة',
      'gone': 'قلّت $pct، مفيش في $now',
      'other': 'زي ما هي',
    });
    return '$_temp0';
  }

  @override
  String insightsCompareLineMain(
    String trend,
    String item,
    String delta,
    String compared,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'أكبر فرق كان في $item: زاد $delta عن $compared.',
      'other': 'أكبر فرق كان في $item: قلّ $delta عن $compared.',
    });
    return '$_temp0';
  }

  @override
  String insightsCompareTipThen(String name, String amount, String change) {
    return '$name $amount · $change';
  }

  @override
  String insightsCompareChartA11y(String now, String compared) {
    return 'رسم بيقارن $now بـ$compared. دوس على أي عمود تسمع الفرق.';
  }

  @override
  String insightsCompareGroupA11y(
    String item,
    String now,
    String amount,
    String compared,
    String amount2,
    String change,
  ) {
    return '$item: $now $amount، $compared $amount2، $change';
  }

  @override
  String insightsCompareLineRest(String trend, String compared) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up': 'والباقي زاد شوية كمان.',
      'down': 'والباقي قلّ عن $compared.',
      'other': 'الباقي قريب من $compared.',
    });
    return '$_temp0';
  }

  @override
  String insightsCompareLineFlat(String now, String compared) {
    return 'صرفك في $now قريب من $compared، مفيش حاجة اتغيرت أوي.';
  }

  @override
  String insightsCompareLineNothingThen(String compared) {
    return 'مفيش صرف في $compared، فمفيش حاجة أقارن بيها لسه.';
  }

  @override
  String insightsCompareLineNothingNow(String now, String compared) {
    return 'لسه مفيش حاجة في $now. أول ما تصرف هقارنها بـ$compared.';
  }

  @override
  String insightsCompareOpenCategory(String item, String period) {
    return 'شوف $item في $period';
  }

  @override
  String insightsCompareOpenPlace(String place) {
    return 'شوف حركات $place';
  }

  @override
  String insightsCompareOpenCard(String card) {
    return 'افتح $card';
  }

  @override
  String insightsCatPageSubtitle(String period, String share) {
    return '$period · $share من صرفك';
  }

  @override
  String insightsCatPageOtherCurrency(String amount) {
    return 'كمان $amount في نفس التصنيف';
  }

  @override
  String get insightsCatPageAvg => 'متوسط الحركة';

  @override
  String get insightsCatPageCount => 'عدد الحركات';

  @override
  String get insightsCatPageOver => 'عدّيت الميزانية بـ';

  @override
  String insightsCatPageBudgetNote(String name) {
    return 'الخط المتقطّع هو ميزانية $name النهارده، مرسوم على كل الشهور.';
  }

  @override
  String insightsCatPageTrendBudgetA11y(String amount) {
    return 'الميزانية النهارده $amount';
  }

  @override
  String get insightsCatPagePlacesTitle => 'بتتصرف فين';

  @override
  String get insightsCatPageNoPlace => 'من غير اسم مكان';

  @override
  String insightsCatPageAllTxns(String category, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شوف كل حركات $category ($n)',
      one: 'شوف حركة $category',
    );
    return '$_temp0';
  }

  @override
  String insightsCatPageTipBigPlace(
    String place,
    String amount,
    String share,
    String category,
  ) {
    return '$place لوحده $amount، يعني $share من $category.';
  }

  @override
  String insightsCatPageTipPlaceCount(
    String place,
    String times,
    String period,
  ) {
    return 'دفعت لـ$place $times في $period.';
  }

  @override
  String insightsCatPageTipSaving(String saving) {
    return 'لو قلّلت مرتين في الأسبوع، توفّر ≈ $saving في الشهر.';
  }

  @override
  String get insightsCatPageTipUncategorised =>
      'الحركات دي من غير تصنيف. صنّفها وأنا أقدر أساعدك أكتر.';

  @override
  String insightsCatPageEmpty(String category, String period) {
    return 'مفيش صرف على $category في $period.';
  }

  @override
  String get insightsCatPageOpenHint => 'بيفتح صفحة التصنيف';

  @override
  String insightsChartDetailLegendRowPageA11y(
    String category,
    String amount,
    String percent,
  ) {
    return '$category: $amount، $percent. اضغط تفتح صفحته';
  }

  @override
  String insightsThinNeedPlaces(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'محتاج أسعار من $n مكان كمان عشان الرسم ده يبان.',
      few: 'محتاج أسعار من $n أماكن كمان عشان الرسم ده يبان.',
      two: 'محتاج أسعار من مكانين كمان عشان الرسم ده يبان.',
      one: 'محتاج أسعار من مكان كمان عشان الرسم ده يبان.',
    );
    return '$_temp0';
  }

  @override
  String insightsThinProgressTxns(int count, String have, String need) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$have من $need حركة',
      few: '$have من $need حركات',
      two: '$have من حركتين',
    );
    return '$_temp0';
  }

  @override
  String insightsThinProgressMonths(int count, String have, String need) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$have من $need شهر',
      few: '$have من $need شهور',
      two: '$have من شهرين',
    );
    return '$_temp0';
  }

  @override
  String insightsThinProgressPlaces(int count, String have, String need) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$have من $need مكان',
      few: '$have من $need أماكن',
      two: '$have من مكانين',
    );
    return '$_temp0';
  }

  @override
  String insightsThinLeft(String what) {
    return 'فاضل $what';
  }

  @override
  String insightsChartsTxnsCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n حركة',
      few: '$n حركات',
      two: 'حركتين',
      one: 'حركة',
    );
    return '$_temp0';
  }

  @override
  String insightsChartsPlacesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مكان',
      few: '$n أماكن',
      two: 'مكانين',
      one: 'مكان',
    );
    return '$_temp0';
  }

  @override
  String insightsThinProgressA11y(String progress, String left) {
    return '$progress، $left';
  }

  @override
  String chatAnswerGoalLeft(
    String goal,
    String left,
    String target,
    String percent,
  ) {
    return '$goal: فاضلك $left عشان توصل لـ$target (حوّشت $percent).';
  }

  @override
  String chatAnswerGoalReached(String goal, String saved) {
    return '$goal: وصلت للهدف! معاك $saved.';
  }

  @override
  String chatAnswerGoalSaved(String goal, String saved) {
    return '$goal: حوّشت $saved لحد دلوقتي. لسه ملهوش مبلغ مطلوب.';
  }

  @override
  String chatAnswerFees(int count, String n, String span, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دفعت $n رسم $span، المجموع $total.',
      many: 'دفعت $n رسم $span، المجموع $total.',
      few: 'دفعت $n رسوم $span، المجموع $total.',
      two: 'دفعت رسمين $span، المجموع $total.',
      one: 'دفعت رسم واحد $span، $total.',
    );
    return '$_temp0';
  }

  @override
  String chatAnswerTightest(String date, String amount) {
    return 'أضيق يوم متوقع $date، فاضلك فيه ≈ $amount.';
  }

  @override
  String chatAnswerTightestShort(String date, String amount) {
    return 'أضيق يوم متوقع $date، ممكن يبقى ناقصك ≈ $amount.';
  }

  @override
  String get chatAnswerNoGoals =>
      'لسه معندكش هدف في الحصّالة. ابدأ واحد من «الحصّالة».';

  @override
  String get chatAnswerNoFees => 'ملقتش رسوم في الفترة دي.';

  @override
  String get chatAnswerGoalNotFound => 'مش لاقي هدف بالاسم ده.';

  @override
  String get chatChartChipsLabel => 'اسأل زغلول عن الرسم ده';

  @override
  String get chatChartChipPaceFaster => 'ليه ماشي أسرع الشهر ده؟';

  @override
  String get chatChartChipPaceHow => 'ماشي إزاي الشهر ده؟';

  @override
  String get chatChartChipMonthEnd => 'هيفضل معايا كام آخر الشهر؟';

  @override
  String get chatChartChipTopDay => 'إيه أكتر يوم صرفت فيه؟';

  @override
  String chatChartChipCompare(String period) {
    return 'قارن $period باللي قبله';
  }

  @override
  String chatChartChipSavings(String period) {
    return 'حوشت كام في $period؟';
  }

  @override
  String get chatChartChipHint => 'بيفتح اسأل زغلول ويجاوب من على موبايلك';

  @override
  String chatAnswerPace(
    String trend,
    String day,
    String spent,
    String pct,
    String ideal,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up':
          'لحد يوم $day صرفت $spent، أسرع من الميزانية بحوالي $pct (المفروض $ideal).',
      'down':
          'لحد يوم $day صرفت $spent، أبطأ من الميزانية بحوالي $pct. ماشي كويس.',
      'other': 'لحد يوم $day صرفت $spent، ماشي على قد الميزانية تقريباً.',
    });
    return '$_temp0';
  }

  @override
  String chatAnswerPaceNoBudget(
    String trend,
    String spent,
    String delta,
    String range,
  ) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'up':
          'مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات ($range): صرفت $spent، أكتر بـ $delta.',
      'down':
          'مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات ($range): صرفت $spent، أقل بـ $delta.',
      'other':
          'مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات ($range): صرفت $spent، زيه تقريباً.',
    });
    return '$_temp0';
  }

  @override
  String chatAnswerPaceDrivers(String list) {
    return 'أكتر حاجات زادت عن نفس الأيام من الشهر اللي فات: $list.';
  }

  @override
  String chatAnswerPaceDriverItem(String category, String delta) {
    return '$category (+$delta)';
  }

  @override
  String get chatAnswerPaceNoDrivers =>
      'مفيش تصنيف واحد زاد أوي، الزيادة متوزعة.';

  @override
  String chatAnswerMonthEnd(String trend, String date, String amount) {
    String _temp0 = intl.Intl.selectLogic(trend, {
      'left': 'آخر الشهر ($date) هيفضل معاك ≈ $amount.',
      'other': 'آخر الشهر ($date) ممكن تبقى ناقص ≈ $amount.',
    });
    return '$_temp0';
  }

  @override
  String chatAnswerTopSpendDay(
    String span,
    String day,
    String amount,
    String category,
  ) {
    return 'أكتر يوم صرفت فيه $span كان $day: $amount، وأكبر جزء منه على $category.';
  }
}
