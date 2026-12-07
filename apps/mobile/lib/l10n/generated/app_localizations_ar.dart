// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Koooi';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabMap => 'الخريطة';

  @override
  String get tabLogCatch => 'سجّل صيدك';

  @override
  String get tabCommunity => 'المجتمع';

  @override
  String get tabShops => 'المتاجر';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get comingSoonBody => 'هذا الجزء من Koooi قيد الإنشاء.';

  @override
  String get language => 'اللغة';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageArabic => 'العربية';

  @override
  String get account => 'الحساب';

  @override
  String get accountTitle => 'حسابك';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signInIntro =>
      'سنرسل إليك رمزًا عبر البريد الإلكتروني. جديد على Koooi؟ الرمز نفسه ينشئ حسابك.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String codeSentTo(String email) {
    return 'أرسلنا رمزًا إلى $email. تنتهي صلاحيته خلال ساعة.';
  }

  @override
  String get codeLabel => 'الرمز';

  @override
  String get verifyCode => 'تسجيل الدخول';

  @override
  String get useDifferentEmail => 'استخدم بريدًا إلكترونيًا آخر';

  @override
  String get signInUnavailable =>
      'تسجيل الدخول غير متاح بعد. ما زلنا نجهّز الحسابات.';

  @override
  String get setupTitle => 'إعداد ملفك الشخصي';

  @override
  String get setupIntro => 'أخبرنا قليلًا عنك. يمكنك تغيير ذلك لاحقًا.';

  @override
  String get displayName => 'اسم العرض';

  @override
  String get homeDistrict => 'منطقتك';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get acceptTerms => 'أوافق على شروط الاستخدام وإشعار الخصوصية.';

  @override
  String get confirmAdult => 'أؤكد أن عمري 18 عامًا أو أكثر.';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ.';

  @override
  String signedInAs(String email) {
    return 'مسجّل الدخول باسم $email';
  }

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get profilePrivate => 'ملفك الشخصي خاص. لا يراه أحد غيرك.';

  @override
  String get signInToLog => 'سجّل الدخول لتسجيل صيدك';

  @override
  String get signInToLogBody => 'مذكرات صيدك خاصة وتُحفظ في حسابك.';

  @override
  String get errorInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get errorInvalidCode =>
      'الرمز غير صحيح أو منتهي الصلاحية. تحقق من أحدث رسالة وحاول مجددًا.';

  @override
  String get errorTooMany =>
      'محاولات كثيرة جدًا. يُرجى الانتظار بضع دقائق ثم المحاولة مجددًا.';

  @override
  String get errorNameRequired => 'أدخل اسمًا للعرض (حتى 60 حرفًا).';

  @override
  String get errorDistrictRequired => 'اختر منطقتك.';

  @override
  String get errorTermsRequired => 'يُرجى قبول شروط الاستخدام وإشعار الخصوصية.';

  @override
  String get errorAdultRequired => 'يُرجى تأكيد أن عمرك 18 عامًا أو أكثر.';

  @override
  String get errorGeneric => 'حدث خطأ ما. حاول مجددًا.';

  @override
  String get sampleData => 'بيانات تجريبية';

  @override
  String get prototypeNotice =>
      'نموذج أولي: كل ما هنا بيانات تجريبية. لا يُحفظ أي شيء في حسابك.';

  @override
  String get habitatFreshwater => 'مياه عذبة';

  @override
  String get habitatBrackish => 'مياه قليلة الملوحة';

  @override
  String get habitatMarine => 'بحري';

  @override
  String get waterBackwater => 'مياه راكدة';

  @override
  String get waterRiver => 'نهر';

  @override
  String get waterSea => 'بحر';

  @override
  String get waterReservoir => 'خزان';

  @override
  String get waterPond => 'بركة أو قناة';

  @override
  String get moonNew => 'محاق';

  @override
  String get moonWaxingCrescent => 'هلال متزايد';

  @override
  String get moonFirstQuarter => 'التربيع الأول';

  @override
  String get moonWaxingGibbous => 'أحدب متزايد';

  @override
  String get moonFull => 'بدر';

  @override
  String get moonWaningGibbous => 'أحدب متناقص';

  @override
  String get moonLastQuarter => 'التربيع الأخير';

  @override
  String get moonWaningCrescent => 'هلال متناقص';

  @override
  String get advisoryLabel => 'تنبيه';

  @override
  String advisorySource(String source, String date) {
    return 'المصدر: $source · حتى $date';
  }

  @override
  String get moonCardTitle => 'القمر وأوقات التغذية';

  @override
  String moonLit(String percent) {
    return '$percent مضاء';
  }

  @override
  String get windowMajor => 'رئيسية';

  @override
  String get windowMinor => 'ثانوية';

  @override
  String get windowNow => 'الآن';

  @override
  String get moonApproximate => 'أوقات تقريبية، محسوبة على هاتفك.';

  @override
  String get weatherCardTitle => 'الطقس';

  @override
  String weatherWind(String speed, String direction) {
    return 'الرياح $speed كم/س $direction';
  }

  @override
  String weatherRain(String percent) {
    return 'احتمال المطر $percent';
  }

  @override
  String get weatherPartlyCloudy => 'غائم جزئيًا';

  @override
  String updatedMinutesAgo(int minutes) {
    return 'حُدّث قبل $minutes دقيقة';
  }

  @override
  String get staleWarning => 'قد تكون قديمة. تحقق مجددًا قبل الخروج.';

  @override
  String get tideCardTitle => 'المد والجزر';

  @override
  String get tideHigh => 'مد';

  @override
  String get tideLow => 'جزر';

  @override
  String tideStation(String name) {
    return 'المحطة: $name';
  }

  @override
  String get tideUnavailable => 'بيانات المد غير متاحة للمياه الداخلية.';

  @override
  String get savedSpots => 'أماكنك';

  @override
  String get privateSpot => 'خاص';

  @override
  String get logCatchCta => 'سجّل صيدًا';

  @override
  String nearDistrict(String district) {
    return 'بالقرب من $district';
  }

  @override
  String get diary => 'اليوميات';

  @override
  String get mapSearchHint => 'ابحث عن الأماكن بالمالايالامية أو الإنجليزية';

  @override
  String get filterAll => 'الكل';

  @override
  String get layerShops => 'متاجر قريبة';

  @override
  String get mapNoResults => 'لا توجد أماكن مطابقة. جرّب اسمًا أو مرشحًا آخر.';

  @override
  String get mapShowList => 'عرض القائمة';

  @override
  String get mapShowMap => 'عرض الخريطة';

  @override
  String get mapSampleNote =>
      'خريطة تخطيطية تجريبية. الخرائط الحقيقية في المرحلة التالية.';

  @override
  String get openSpot => 'افتح المكان';

  @override
  String get spotAccess => 'الوصول';

  @override
  String spotSource(String source, String date) {
    return 'المصدر: $source · تم التحقق في $date';
  }

  @override
  String get spotRecentCatches => 'صيد عام حديث هنا';

  @override
  String get spotNoCatches => 'لا يوجد صيد عام بعد.';

  @override
  String get spotSave => 'احفظ بشكل خاص';

  @override
  String get spotSaved => 'حُفظ في أماكنك الخاصة';

  @override
  String get spotSuggestCorrection => 'اقترح تصحيحًا';

  @override
  String get correctionSent =>
      'شكرًا. في التطبيق الكامل يُرسل هذا إلى فريقنا للمراجعة.';

  @override
  String get spotPrivateNote =>
      'أنت فقط من يرى هذا المكان. لا يُشارك موقعه الدقيق أبدًا.';

  @override
  String get spotLocalityNote => 'تُعرض الأماكن العامة على مستوى المنطقة.';

  @override
  String get spotShopNearby => 'متجر أدوات صيد قريب';

  @override
  String get spotNotFound => 'هذا المكان غير متاح.';

  @override
  String get released => 'أُطلق';

  @override
  String get logStepPhoto => 'أضف صورة';

  @override
  String get logTakePhoto => 'التقط صورة';

  @override
  String get logChooseGallery => 'اختر من المعرض';

  @override
  String get logNoPhoto => 'سجّل بدون صورة';

  @override
  String get logPhotoSampleNote =>
      'يستخدم النموذج الأولي صورة تجريبية بدلًا من الكاميرا.';

  @override
  String get logIdentifying => 'جارٍ فحص صورتك…';

  @override
  String get logSuggestions => 'ما هذه السمكة؟';

  @override
  String get logAiDisclaimer => 'هذه اقتراحات وليست حكمًا. أنت تختار النوع.';

  @override
  String logConfidence(String percent) {
    return 'تطابق $percent';
  }

  @override
  String get logNoneOfThese => 'ليست أيًا منها، سأختار بنفسي';

  @override
  String get logPickSpecies => 'اختر النوع';

  @override
  String get logUnknownSpecies => 'لا أعرف';

  @override
  String get logDetails => 'تفاصيل الصيد';

  @override
  String get logChange => 'تغيير';

  @override
  String get logWhen => 'متى';

  @override
  String get logWhere => 'أين';

  @override
  String get logWeightKg => 'الوزن (كغ)';

  @override
  String get logLengthCm => 'الطول (سم)';

  @override
  String get logBait => 'الطُعم';

  @override
  String get logNote => 'قصة أو ملاحظات';

  @override
  String get logReleased => 'أطلقت هذه السمكة';

  @override
  String get logKeepPrivate => 'إبقاء خاص';

  @override
  String get logKeepPrivateHelp =>
      'أنت فقط من يراه. يمكنك مشاركة بطاقة آمنة لاحقًا.';

  @override
  String get logSaveDraft => 'احفظ في اليوميات';

  @override
  String get logSavedOnPhone =>
      'حُفظ على هذا الهاتف. ستتم المزامنة عند تفعيل الحسابات.';

  @override
  String get logInvalidNumber => 'أدخل رقمًا، مثل 1.5';

  @override
  String get logStartOver => 'ابدأ من جديد';

  @override
  String get unknownSpecies => 'سمكة غير محددة';

  @override
  String get diaryCatches => 'الصيد';

  @override
  String get diaryAnalytics => 'التحليلات';

  @override
  String get diaryOnThisPhone => 'على هذا الهاتف';

  @override
  String get diaryEmpty => 'لا صيد بعد. سجّل أول صيد لك!';

  @override
  String get diaryDeleteDraft => 'حذف هذه المسودة؟';

  @override
  String get diaryDeleteBody =>
      'إنها على هذا الهاتف فقط، لذا لا يمكن استعادتها.';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get share => 'مشاركة';

  @override
  String get statCatches => 'صيد';

  @override
  String get statSpecies => 'أنواع';

  @override
  String get statReleased => 'مُطلقة';

  @override
  String get statBySpecies => 'الصيد حسب النوع';

  @override
  String get statByMoon => 'الصيد حسب طور القمر';

  @override
  String get statPersonalBests => 'أفضل أرقامك';

  @override
  String statZeroTrips(int count) {
    return 'تُحتسب أيضًا $count رحلات بلا صيد.';
  }

  @override
  String get shareTitle => 'معاينة المشاركة';

  @override
  String get shareWhatPublic => 'ما سيصبح عامًا';

  @override
  String get sharePublicPhoto => 'الصورة والنوع والتاريخ';

  @override
  String sharePublicDistrict(String district) {
    return 'المنطقة فقط: $district';
  }

  @override
  String get sharePrivateSpot => 'المكان الدقيق وGPS يبقيان خاصين';

  @override
  String get sharePrivateNotes => 'ملاحظاتك تبقى خاصة';

  @override
  String get shareMapBlurred => 'الخريطة مموهة حتى المنطقة';

  @override
  String get shareCopyCaption => 'نسخ التعليق';

  @override
  String get shareCaptionCopied => 'تم نسخ التعليق';

  @override
  String shareCaption(String species, String district, String date) {
    return '$species اصطيدت في $district بتاريخ $date. مسجّلة عبر Koooi.';
  }

  @override
  String get sharePublish => 'انشر في المجتمع';

  @override
  String get sharePublishPrototype => 'نموذج أولي: لم يُنشر أي شيء.';
}
