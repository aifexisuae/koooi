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
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get signInOr => 'أو';

  @override
  String get errorGoogle => 'لم يكتمل تسجيل الدخول عبر Google. حاول مجددًا.';

  @override
  String get setupTitle => 'إعداد ملفك الشخصي';

  @override
  String get setupIntro => 'أخبرنا قليلًا عنك. يمكنك تغيير ذلك لاحقًا.';

  @override
  String get displayName => 'اسم العرض';

  @override
  String get homeLocation => 'موقع السكن';

  @override
  String get homeFromHere => 'من موقعك الحالي. اضغط لتغييره.';

  @override
  String get homePrivacy =>
      'أي مدينة في العالم. نحفظ المدينة فقط، وليس موقعك الدقيق أبدًا.';

  @override
  String get homeUseHere => 'استخدم موقعي الحالي';

  @override
  String get homeSearch => 'ابحث عن بلدة أو مدينة';

  @override
  String get homeSearchHint => 'بلدة أو مدينة أو منطقة';

  @override
  String get homeSearchNone =>
      'لم نعثر على أماكن. تحقق من الكتابة أو جرّب مدينة قريبة.';

  @override
  String get homeSearchFailed => 'البحث لا يعمل الآن. حاول مجددًا.';

  @override
  String get homeLocationOff =>
      'الموقع متوقف لتطبيق Koooi. فعّله من إعدادات الهاتف أو ابحث أدناه.';

  @override
  String get homeHereFailed =>
      'لم نتمكن من معرفة المدينة التي أنت فيها. ابحث عنها أدناه.';

  @override
  String get homeOpenSettings => 'فتح الإعدادات';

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
  String get welcomeHeadline => 'صيد أذكى في كل رحلة';

  @override
  String get welcomeTagline =>
      'اعرف ما اصطدته ومتى تنشط الأسماك، واحتفظ بمذكرات خاصة لكل رحلة.';

  @override
  String get exploreAsGuest => 'تصفّح كضيف';

  @override
  String get groupProfile => 'الملف الشخصي';

  @override
  String get groupMore => 'المزيد';

  @override
  String get privateProfileShort => 'ملف خاص';

  @override
  String get signInToLog => 'سجّل الدخول لتسجيل صيدك';

  @override
  String get signInToLogBody => 'مذكرات صيدك خاصة وتُحفظ في حسابك.';

  @override
  String get signInToCommunity => 'سجّل الدخول للانضمام إلى المجتمع';

  @override
  String get signInToCommunityBody =>
      'شاهد منشورات الصيادين القريبين منك، وشارك صيدك وتابع الآخرين.';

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
  String get errorHomeRequired => 'اختر موقع سكنك.';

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
  String get nextWindowTitle => 'نافذة التغذية التالية';

  @override
  String get windowOnNowTitle => 'نافذة التغذية الآن';

  @override
  String windowStartsAt(String time) {
    return 'تبدأ الساعة $time';
  }

  @override
  String windowUntil(String time) {
    return 'حتى $time';
  }

  @override
  String get moonApproximate =>
      'أوقات لموقعك، محسوبة على هاتفك. دليل للتخطيط، وليست توقعًا للصيد.';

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
  String get rangeNote =>
      'تُعرض الرياح والأمواج من أدنى إلى أعلى قيمة بين عدة توقعات. استعد للأعلى، وقد يكون البحر أشد من ذلك.';

  @override
  String get tideUnavailable => 'بيانات المد غير متاحة لهذا المكان.';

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
  String get nearYou => 'بالقرب منك';

  @override
  String get locationFinding => 'جارٍ تحديد موقعك…';

  @override
  String get locationNotFound => 'تعذّر تحديد الموقع · اضغط للمحاولة مجددًا';

  @override
  String get locationOffTap => 'الموقع متوقف · اضغط للسماح';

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
      'تبقى صورتك خاصة على هاتفك وفي مذكرتك. اقتراحات الأسماك نماذج حاليًا.';

  @override
  String get logPhotoAiNote =>
      'تبقى صورتك خاصة في مذكرتك. لاقتراح نوع السمكة، تُرسل إلى خدمة ذكاء اصطناعي.';

  @override
  String get fishIdOff => 'اقتراحات الأسماك غير متاحة الآن. اختر النوع بنفسك.';

  @override
  String get fishIdQuota => 'استخدمت اقتراحات الأسماك لليوم. اختر النوع بنفسك.';

  @override
  String get fishIdFailed =>
      'تعذّر فحص الصورة. اختر النوع بنفسك، أو ابدأ من جديد للمحاولة مرة أخرى.';

  @override
  String get fishIdNone =>
      'لا يوجد تطابق في قائمة الأسماك لدينا. اختر النوع بنفسك.';

  @override
  String get logPhotoFailed =>
      'تعذّر فتح الكاميرا أو الصور. تحقّق من أذونات التطبيق.';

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
  String get suggestSpeciesTitle => 'اقترح سمكة';

  @override
  String get suggestSpeciesHint => 'ليست في القائمة؟ أخبر فريق المراجعة.';

  @override
  String get suggestSpeciesName => 'اسم السمكة';

  @override
  String get suggestSpeciesSend => 'إرسال';

  @override
  String get suggestSpeciesThanks => 'شكرًا. سيراجعها أحد المختصين.';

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
  String get liveConditionsTitle => 'الأحوال الآن';

  @override
  String get liveAir => 'الهواء';

  @override
  String get liveWind => 'الرياح';

  @override
  String get liveRain => 'احتمال المطر';

  @override
  String get liveWaves => 'الأمواج';

  @override
  String get liveSea => 'البحر';

  @override
  String get liveSunrise => 'الشروق';

  @override
  String get liveSunset => 'الغروب';

  @override
  String get mapSaveSpotTitle => 'احفظ هذا الموقع';

  @override
  String get mapSpotName => 'اسم الموقع';

  @override
  String get mapSpotPrivateNote => 'خاص. لا يرى الموقع الدقيق أحد غيرك.';

  @override
  String get mapSaveSpot => 'احفظ الموقع';

  @override
  String get mapSpotSaved => 'تم حفظ الموقع.';

  @override
  String get mapMyLocation => 'موقعي';

  @override
  String get mapSpotNotSaved => 'تعذّر حفظ الموقع. حاول مجددًا عند الاتصال.';

  @override
  String get mapSignInToSave => 'سجّل الدخول لحفظ مواقعك.';

  @override
  String get logSavedSyncing =>
      'تم الحفظ. ستتم مزامنة صيدك مع حسابك عند الاتصال بالإنترنت.';

  @override
  String get logNoSpot => 'لا يوجد موقع محفوظ';

  @override
  String get logUseArea => 'استخدام منطقتي التقريبية';

  @override
  String get logUseAreaHelp =>
      'مقرّبة إلى نحو 11 كم، لمعرفة المنطقة الإدارية فقط. يبقى موقعك الدقيق على هذا الهاتف.';

  @override
  String get logSaveCatch => 'احفظ الصيد';

  @override
  String get diarySynced => 'تمت المزامنة';

  @override
  String get diaryWaitingToSync => 'بانتظار المزامنة';

  @override
  String get diarySyncNow => 'زامن الآن';

  @override
  String get diarySyncOffline => 'غير متصل. ستتم المزامنة لاحقًا';

  @override
  String get diaryEmptySignedIn =>
      'لا يوجد صيد بعد. سجّل صيدك الأول وسيظهر هنا.';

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
  String get statByTime => 'الصيد حسب وقت اليوم';

  @override
  String get statBySpot => 'الصيد حسب المكان';

  @override
  String get timeDawn => 'الفجر (4–8 ص)';

  @override
  String get timeDay => 'النهار (8 ص–4 م)';

  @override
  String get timeDusk => 'الغروب (4–8 م)';

  @override
  String get timeNight => 'الليل (8 م–4 ص)';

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

  @override
  String get shareNeedsSync => 'انتظر حتى تتم مزامنة هذا الصيد ثم حاول مجددًا.';

  @override
  String get sharePublicDistrictAuto => 'المنطقة فقط، يحددها Koooi';

  @override
  String get sharePublicSpecies => 'النوع واليوم والحجم';

  @override
  String get feedAll => 'الكل';

  @override
  String get feedNearMe => 'بالقرب مني';

  @override
  String get feedCatches => 'صيد';

  @override
  String get feedQuestions => 'أسئلة';

  @override
  String get clubsAndEvents => 'الأندية والفعاليات';

  @override
  String get postReact => 'إعجاب';

  @override
  String postComments(int count) {
    return '$count تعليقات';
  }

  @override
  String get postReport => 'إبلاغ';

  @override
  String postBlock(String name) {
    return 'حظر $name';
  }

  @override
  String get postReportTitle => 'لماذا تبلغ عن هذا؟';

  @override
  String get reportSpam => 'رسائل مزعجة أو بيع';

  @override
  String get reportUnsafe => 'صيد غير آمن أو غير قانوني';

  @override
  String get reportAbuse => 'إساءة أو تحرش';

  @override
  String get reportSent => 'شكرًا. يراجع المشرفون البلاغات في التطبيق الكامل.';

  @override
  String blockedUser(String name) {
    return 'لن ترى منشورات $name.';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get newPost => 'منشور جديد';

  @override
  String get newPostHint => 'شارك قصة أو اطرح سؤالًا';

  @override
  String get postAction => 'نشر';

  @override
  String get postPrototype => 'نموذج أولي: لم يُنشر أي شيء.';

  @override
  String get feedEmpty => 'لا منشورات هنا بعد.';

  @override
  String eventEntries(int count) {
    return '$count مشاركات';
  }

  @override
  String get eventRules => 'القواعد';

  @override
  String get eventEnter => 'شارك في هذه الفعالية';

  @override
  String get eventEnterPrototype =>
      'نموذج أولي: يفتح التسجيل مع حسابات الأندية.';

  @override
  String eventOrganiser(String club) {
    return 'ينظمها $club';
  }

  @override
  String get shopsVerified => 'متجر موثّق';

  @override
  String get shopsPending => 'التحقق قيد الانتظار';

  @override
  String get shopsOffers => 'العروض';

  @override
  String get shopsList => 'المتاجر';

  @override
  String shopHours(String hours) {
    return 'مفتوح $hours';
  }

  @override
  String get offerSponsored => 'مموّل';

  @override
  String offerValidUntil(String date) {
    return 'صالح حتى $date';
  }

  @override
  String get offerExpired => 'منتهي';

  @override
  String get offerTerms => 'الشروط';

  @override
  String get offerClaim => 'احصل على العرض';

  @override
  String get offerShowAtCounter =>
      'اعرض هذا الرمز عند المحاسب. يؤكده المتجر مرة واحدة.';

  @override
  String get offerSampleCode => 'رمز تجريبي. لن يعمل في المتاجر.';

  @override
  String get offerNotFound => 'هذا العرض غير متاح.';

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsColourTheme => 'سمة الألوان';

  @override
  String get settingsColourThemeHint =>
      'اختر ألوانك المفضلة. تُحفظ على هذا الجهاز.';

  @override
  String get settingsDefaultTag => 'افتراضي';

  @override
  String get themeOcean => 'أزرق المحيط وأشعة الشمس';

  @override
  String get themeElectric => 'الأزرق الكهربائي والمرجاني';

  @override
  String get themeIndigo => 'النيلي والوردي';

  @override
  String get themeNavy => 'الكحلي والليموني';

  @override
  String get themePremium => 'المحيط الفاخر (البحر العميق والكهرماني)';

  @override
  String get liveHighTide => 'المد';

  @override
  String get liveLowTide => 'الجزر';

  @override
  String get liveTideNote =>
      'أوقات المد تقديرات من نموذج توقعات، وليست جدول مد رسميًا.';

  @override
  String advisoryFor(String region) {
    return 'تنبيه لـ $region';
  }

  @override
  String get communityPost => 'انشر في المجتمع';

  @override
  String get communityPosted => 'تم النشر في موجز المجتمع.';

  @override
  String get communityOff => 'منشورات المجتمع غير متاحة بعد.';

  @override
  String get communityNeedsDistrict =>
      'لا يوجد مكان لهذا الصيد بعد. أضف موقعًا ثم حاول مجددًا.';

  @override
  String get communityAnonymous => 'صياد';

  @override
  String get communityBlockAuthor => 'حظر هذا الشخص';

  @override
  String get communityBlocked => 'تم الحظر. لن ترى منشوراته.';

  @override
  String get communityCommentHint => 'اكتب تعليقًا';

  @override
  String get communityCommentSend => 'إرسال';

  @override
  String get communityComments => 'التعليقات';

  @override
  String get communityDistrict => 'المنطقة';

  @override
  String get communityFollow => 'متابعة';

  @override
  String get communityFollowed => 'تتابعه';

  @override
  String get communityNoComments => 'لا توجد تعليقات بعد.';

  @override
  String get communityReported => 'شكرًا. سيراجعه أحد المشرفين.';

  @override
  String get communityStoryPosted => 'تم نشر قصتك.';

  @override
  String get communityUnfollow => 'إلغاء المتابعة';

  @override
  String get communityUnfollowed => 'تم إلغاء المتابعة';

  @override
  String get feedFollowing => 'المتابَعون';

  @override
  String get feedStories => 'قصص';

  @override
  String get reportOther => 'شيء آخر';

  @override
  String get reportPrivateInfo => 'يشارك معلومات خاصة';

  @override
  String get learnTitle => 'تعلّم';

  @override
  String get learnEmpty => 'لا توجد مقالات بعد. عد قريبًا.';

  @override
  String get learnFallback => 'غير متوفر بلغتك بعد، لذا يُعرض بالإنجليزية.';

  @override
  String get inboxTitle => 'الإشعارات';

  @override
  String get inboxEmpty =>
      'لا جديد. سنخبرك عندما يعلّق أحد أو يعجبه منشورك أو يتابعك.';

  @override
  String get inboxMarkAll => 'تعليم الكل كمقروء';

  @override
  String get inboxComment => 'علّق أحدهم على منشورك.';

  @override
  String inboxLike(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أعجب $count أشخاص بمنشورك.',
      one: 'أعجب أحدهم بمنشورك.',
    );
    return '$_temp0';
  }

  @override
  String get inboxFollow => 'بدأ أحدهم بمتابعتك.';

  @override
  String get inboxRemoved =>
      'أزال مشرف شيئًا نشرته. اضغط لمعرفة السبب أو للطعن.';

  @override
  String get removalsTitle => 'أزالها المشرفون';

  @override
  String get removalsIntro =>
      'أُزيلت هذه المنشورات أو التعليقات. يمكنك الطعن في كل منها مرة واحدة خلال 30 يومًا. يراجعه مشرف آخر.';

  @override
  String get removalsEmpty => 'لم يُزَل أي شيء يخصك.';

  @override
  String removalReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get appealLabel => 'لماذا يجب أن يعود؟';

  @override
  String get appealButton => 'إرسال الطعن';

  @override
  String get appealSent => 'تم إرسال الطعن. سيظهر القرار هنا.';

  @override
  String get appealFailed => 'تعذر إرسال الطعن. اكتب 10 أحرف على الأقل.';

  @override
  String get appealOpen => 'الطعن قيد المراجعة';

  @override
  String get exportData => 'تنزيل بياناتي';

  @override
  String get exportDataSubtitle => 'كل ما يحتفظ به Koooi عنك في ملف';

  @override
  String get inboxAppealUpheld => 'تمت مراجعة طعنك. تبقى الإزالة.';

  @override
  String get inboxAppealOverturned => 'قُبل طعنك. منشورك مرئي مجددًا.';

  @override
  String get inboxSettings => 'ما الذي تريد أن نخبرك به';

  @override
  String get inboxPrefSocial => 'التعليقات والإعجابات والمتابعات';

  @override
  String get inboxPrefModeration => 'قرارات الإشراف على منشوراتي';

  @override
  String get inboxTicketReply => 'رد دعم Koooi على سؤالك. اضغط لقراءته.';

  @override
  String get supportTitle => 'المساعدة والدعم';

  @override
  String get supportIntro =>
      'اسألنا أي شيء عن Koooi. نرد هنا ونخبرك في الإشعارات.';

  @override
  String get supportNew => 'اطلب المساعدة';

  @override
  String get supportCategory => 'الموضوع';

  @override
  String get supportSubject => 'العنوان';

  @override
  String get supportMessage => 'الرسالة';

  @override
  String get supportPrivacyNote =>
      'لا تشارك كلمات المرور أو مواقع الصيد الدقيقة. يرى فريق الدعم اسمك المعروض فقط.';

  @override
  String get supportSend => 'إرسال';

  @override
  String get supportReply => 'أضف ردًا';

  @override
  String get supportClose => 'أغلق هذه التذكرة';

  @override
  String get supportFromYou => 'أنت';

  @override
  String get supportFromStaff => 'دعم Koooi';

  @override
  String get supportFormError => 'يرجى ملء العنوان والرسالة.';

  @override
  String get supportLimit =>
      'فتحت عدة تذاكر اليوم. يرجى الإضافة إلى تذكرة موجودة.';

  @override
  String get supportEmpty => 'لم تسأل أي شيء بعد.';

  @override
  String get supportNotFound => 'هذه التذكرة غير متاحة.';

  @override
  String get supportOpenFailed =>
      'تعذر الإرسال. تحقق من الموضوع (من 3 إلى 120 حرفًا) والرسالة.';

  @override
  String get supportCatAccount => 'حسابي';

  @override
  String get supportCatAppProblem => 'شيء لا يعمل';

  @override
  String get supportCatSafety => 'مخاوف تتعلق بالسلامة';

  @override
  String get supportCatPrivacy => 'الخصوصية أو بياناتي';

  @override
  String get supportCatOther => 'شيء آخر';

  @override
  String get supportStateOpen => 'بانتظار الدعم';

  @override
  String get supportStateAnswered => 'تم الرد';

  @override
  String get supportStateClosed => 'مغلقة';

  @override
  String get groupLegal => 'قانوني';

  @override
  String get legalPrivacy => 'إشعار الخصوصية';

  @override
  String get legalTerms => 'شروط الاستخدام';

  @override
  String get legalCommunity => 'قواعد المجتمع';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountSubtitle => 'يحذف مذكرتك ومواقعك وصورك نهائيًا';

  @override
  String get deleteAccountTitle => 'هل تريد حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'سيؤدي هذا إلى حذف حسابك ومذكرتك ومواقعك وصورك وروابط المشاركة نهائيًا. لا يمكن التراجع عن ذلك. اكتب DELETE للتأكيد.';

  @override
  String get deleteAccountTypeHint => 'اكتب DELETE';

  @override
  String get deleteAccountConfirm => 'احذف نهائيًا';

  @override
  String get deleteAccountDone => 'تم حذف حسابك.';

  @override
  String get deleteAccountFailed => 'لم يتم الحذف. حاول مرة أخرى.';

  @override
  String get deleteAccountStaff => 'يغلق المسؤول حسابات الموظفين.';

  @override
  String get liveNoOffers => 'لا توجد عروض حالية.';

  @override
  String get liveNoShops => 'لا توجد متاجر موثّقة بعد.';

  @override
  String get myOffersTitle => 'عروضي';

  @override
  String get myOffersEmpty => 'لم تحصل على أي عروض بعد.';

  @override
  String get claimSignIn => 'سجّل الدخول للحصول على العروض.';

  @override
  String get claimAlready => 'لقد حصلت على هذا العرض مسبقًا. تجده في عروضي.';

  @override
  String get claimUnavailable => 'لا يمكن الحصول على هذا العرض الآن.';

  @override
  String get claimCodeOnce =>
      'احفظه الآن. لن نعرضه مجددًا حفاظًا على الأمان، لكن يمكنك طلب رمز جديد من عروضي.';

  @override
  String get claimNewCode => 'احصل على رمز جديد';

  @override
  String get claimCancel => 'إلغاء المطالبة';

  @override
  String get claimStateClaimed => 'جاهز للاستخدام';

  @override
  String get claimStateRedeemed => 'مستخدم';

  @override
  String get claimStateExpired => 'منتهي';

  @override
  String get claimStateCancelled => 'ملغى';

  @override
  String get offerSoldOut => 'نفدت المطالبات';

  @override
  String get offerTranslationMissing => 'لم يترجم المتجر هذا العرض بعد.';

  @override
  String claimUseBy(String date) {
    return 'استخدمه قبل $date';
  }

  @override
  String claimCodeEnds(String hint) {
    return 'ينتهي الرمز بـ …$hint';
  }

  @override
  String offerPrice(String price) {
    return '₹$price';
  }

  @override
  String offerWasPrice(String price) {
    return 'كان ₹$price';
  }

  @override
  String get eventsNone => 'لا توجد مسابقات مفتوحة الآن.';

  @override
  String get eventsLoadFailed =>
      'تعذّر تحميل المسابقات. اسحب للأسفل للمحاولة مجددًا.';

  @override
  String get eventRegister => 'سجّل';

  @override
  String get eventRegistered => 'أنت مسجَّل.';

  @override
  String get eventJoinClub => 'انضم إلى النادي';

  @override
  String get eventMembersOnly => 'لأعضاء النادي فقط';

  @override
  String get eventSignIn => 'سجّل الدخول للمشاركة';

  @override
  String get eventNotOpenYet => 'يمكنك إدخال صيدك عند بدء المسابقة.';

  @override
  String get eventClosed => 'المشاركات مغلقة.';

  @override
  String get eventSubmitTitle => 'أدخل صيدًا';

  @override
  String get eventSubmitHelp =>
      'اختر صيدًا متزامنًا من مذكرتك. يرى المنظمون النوع والحجم والوقت والصور، ولا يرون مكانك أو طُعمك أبدًا.';

  @override
  String get eventNoCatches =>
      'سجّل الصيد في مذكرتك أولًا. يظهر هنا بعد المزامنة.';

  @override
  String get eventEntryOk => 'أُرسلت المشاركة. سيراجعها المنظمون.';

  @override
  String get eventErrRegister => 'سجّل في المسابقة أولًا.';

  @override
  String get eventErrEligible =>
      'هذا الصيد لا يطابق قواعد المسابقة (النوع أو المياه أو الوزن أو الطول).';

  @override
  String get eventErrLimit => 'استخدمت كل مشاركاتك.';

  @override
  String get eventErrAlready => 'هذا الصيد مُدخل بالفعل.';

  @override
  String get eventErrMembers => 'هذه المسابقة لأعضاء النادي فقط.';

  @override
  String get eventErrFailed => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get eventMyEntries => 'مشاركاتك';

  @override
  String get eventWithdraw => 'سحب';

  @override
  String get eventStatePending => 'بانتظار المراجعة';

  @override
  String get eventStateAccepted => 'مقبولة';

  @override
  String get eventStateRejected => 'مرفوضة';

  @override
  String get eventStateWithdrawn => 'مسحوبة';

  @override
  String get eventResults => 'النتائج';

  @override
  String get eventYou => 'أنت';

  @override
  String get eventAngler => 'صياد';

  @override
  String get eventScoringHeaviest => 'تفوز أثقل سمكة';

  @override
  String get eventScoringLongest => 'تفوز أطول سمكة';

  @override
  String get eventScoringCount => 'يفوز صاحب أكثر عدد من الأسماك';

  @override
  String get eventAnySpecies => 'أي نوع';

  @override
  String get eventAnyWater => 'أي مياه';

  @override
  String get waterLake => 'بحيرة';

  @override
  String eventSponsored(String name) {
    return 'برعاية $name';
  }

  @override
  String eventSubmitUntil(String time) {
    return 'تُغلق المشاركات $time';
  }

  @override
  String eventMaxEntries(int count) {
    return 'حتى $count مشاركات لكل صياد';
  }

  @override
  String eventGrams(int value) {
    return '$value غ';
  }

  @override
  String eventMm(int value) {
    return '$value مم';
  }

  @override
  String get skyMoonrise => 'شروق القمر';

  @override
  String get skyMoonset => 'غروب القمر';

  @override
  String get skyNone => 'لا يوجد اليوم';

  @override
  String get windowOverhead => 'القمر في السمت';

  @override
  String get windowUnderfoot => 'القمر تحت الأفق';

  @override
  String get windowRise => 'شروق القمر';

  @override
  String get windowSet => 'غروب القمر';

  @override
  String get forecastTitle => 'الأيام القادمة';

  @override
  String get forecastToday => 'اليوم';

  @override
  String get weatherClear => 'صافٍ';

  @override
  String get weatherCloudy => 'غائم';

  @override
  String get weatherFog => 'ضباب';

  @override
  String get weatherDrizzle => 'رذاذ';

  @override
  String get weatherRainy => 'مطر';

  @override
  String get weatherStorm => 'عاصفة رعدية';

  @override
  String get liveWavePeriod => 'فترة الموج';

  @override
  String liveWindFrom(String degrees) {
    return 'الرياح من $degrees°';
  }

  @override
  String get tideChartTitle => 'مستوى البحر، اليومان القادمان';

  @override
  String get hourlyTitle => 'ساعة بساعة';

  @override
  String get hourNow => 'الآن';

  @override
  String get swellTitle => 'الموج المتضخم';

  @override
  String get swellHeight => 'ارتفاع الموج المتضخم';

  @override
  String get swellPeriod => 'الفترة';

  @override
  String swellFrom(String degrees) {
    return 'من $degrees°';
  }

  @override
  String get swellNoData => 'لا توجد توقعات للموج المتضخم لهذه المدة';

  @override
  String get tideChartNow => 'الآن';

  @override
  String dataTime(String time) {
    return 'بيانات التوقعات من $time';
  }

  @override
  String officialAdvisories(String source) {
    return 'تحذيرات البحر الرسمية ($source)';
  }

  @override
  String get officialAdvisoriesNote =>
      'تحقق دائمًا من التحذيرات الرسمية قبل الخروج. لا يحدد Koooi متى يكون الوضع آمنًا.';

  @override
  String get accessOpen => 'دخول مفتوح';

  @override
  String get accessPermit => 'يلزم تصريح';

  @override
  String get accessRestricted => 'مقيّد';

  @override
  String get accessClosed => 'مغلق';

  @override
  String get placeDirections => 'الاتجاهات';

  @override
  String get publicPlace => 'مكان عام';

  @override
  String get mapWaterType => 'نوع المياه';

  @override
  String get conditionsHere => 'الأحوال هنا';

  @override
  String get conditionsUnavailable => 'الأحوال المباشرة غير متاحة الآن.';

  @override
  String get spotDeleteTitle => 'حذف هذا الموقع؟';

  @override
  String get spotDeleteBody => 'سيختفي من خريطتك على جميع أجهزتك.';

  @override
  String get spotDeleted => 'تم حذف الموقع.';

  @override
  String get spotDeleteFailed => 'تعذّر الحذف. حاول مجددًا عند الاتصال.';

  @override
  String get ordersProducts => 'المنتجات';

  @override
  String get ordersMine => 'طلباتي';

  @override
  String get ordersNoProducts => 'لا توجد منتجات للحجز بعد.';

  @override
  String get ordersPayAtShop =>
      'احجز الآن وادفع في المتجر عند الاستلام. لا دفع داخل التطبيق.';

  @override
  String get ordersReserve => 'احجز';

  @override
  String get ordersOutOfStock => 'غير متوفر';

  @override
  String get ordersQuantity => 'الكمية';

  @override
  String ordersConfirmTitle(String shop) {
    return 'الحجز لدى $shop؟';
  }

  @override
  String ordersConfirmTotal(String amount) {
    return 'الإجمالي المستحق في المتجر: $amount';
  }

  @override
  String get ordersConfirm => 'احجز';

  @override
  String get ordersBack => 'ليس الآن';

  @override
  String ordersPlaced(String ref) {
    return 'تم الحجز. اعرض $ref في المتجر.';
  }

  @override
  String get ordersSignIn => 'سجّل الدخول للحجز.';

  @override
  String get ordersSoldOutNow => 'عذرًا، نفد للتو.';

  @override
  String get ordersEmpty => 'لم تحجز أي شيء بعد.';

  @override
  String ordersCollectBy(String date) {
    return 'الاستلام قبل $date';
  }

  @override
  String get ordersCancel => 'إلغاء الحجز';

  @override
  String get ordersStatePlaced => 'بانتظار المتجر';

  @override
  String get ordersStateAccepted => 'قبله المتجر';

  @override
  String get ordersStateReady => 'جاهز للاستلام';

  @override
  String get ordersStateCollected => 'تم الاستلام';

  @override
  String get ordersStateDeclined => 'رفضه المتجر';

  @override
  String get ordersStateCancelled => 'ملغى';

  @override
  String get ordersStateExpired => 'لم يُستلم في الوقت';

  @override
  String get trackRecordingNotice => 'يتم تسجيل مسارك';

  @override
  String get tripStartEntry => 'ابدأ رحلة صيد';

  @override
  String get tripInProgress => 'رحلة جارية، اضغط للفتح';

  @override
  String get tripTitle => 'متتبع الرحلة';

  @override
  String get tripName => 'اسم الرحلة';

  @override
  String get tripOfflineNote =>
      'يعمل دون اتصال. يعتمد GPS على الأقمار الصناعية، فلا حاجة إلى إشارة الجوال.';

  @override
  String get tripStartButton => 'ابدأ الرحلة';

  @override
  String get tripPrivateNote =>
      'أنت وحدك ترى هذا المسار وصوره. تُحفظ على هذا الهاتف.';

  @override
  String get tripTimesNote =>
      'يُحفظ أيضًا وقت بدء الرحلة وانتهائها في يومياتك الخاصة. أما المسار فلا يُحفظ.';

  @override
  String get tripEndConfirm => 'إنهاء هذه الرحلة؟';

  @override
  String get tripEndConfirmBody =>
      'يتوقف التسجيل وتُحفظ الرحلة على هذا الهاتف.';

  @override
  String get tripKeepGoing => 'تابع التسجيل';

  @override
  String get tripEnd => 'إنهاء الرحلة';

  @override
  String get tripPhotoAdded => 'أُضيفت الصورة وثُبّتت على مسارك';

  @override
  String get tripNotRecording => 'لا توجد رحلة قيد التسجيل';

  @override
  String get tripRecording => 'يسجّل';

  @override
  String get tripNoRoute => 'يظهر مسارك هنا عندما يحدد الهاتف موقعه.';

  @override
  String get tripWaitingGps => 'بانتظار GPS…';

  @override
  String get tripGpsOk => 'GPS';

  @override
  String get tripTime => 'الوقت';

  @override
  String get tripDistance => 'المسافة';

  @override
  String get tripPhotos => 'الصور';

  @override
  String get tripCatches => 'الصيد';

  @override
  String get tripAddPhoto => 'أضف صورة';

  @override
  String get tripLogCatch => 'سجّل صيدًا';

  @override
  String get tripSummaryTitle => 'ملخص الرحلة';

  @override
  String get tripNotFound => 'لم تعد هذه الرحلة على هذا الهاتف.';

  @override
  String get tripDuration => 'المدة';

  @override
  String get mapModeFishing => 'الصيد';

  @override
  String get mapModeBoating => 'الإبحار';

  @override
  String get mapModeWeather => 'الطقس';

  @override
  String get mapMySpots => 'أماكني';

  @override
  String mapMySpotsNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n أماكن لا يراها غيرك',
      one: 'مكان واحد لا يراه غيرك',
      zero: 'لا أماكن محفوظة بعد. اضغط مطولاً على الخريطة للإضافة.',
    );
    return '$_temp0';
  }

  @override
  String get mapWeatherHere => 'التوقعات الحالية لموقعك.';

  @override
  String get mapWeatherNone => 'لا تتوفر توقعات الآن. حاول مجدداً عند الاتصال.';

  @override
  String get mapTide => 'المد والجزر';

  @override
  String get mapSheetMore => 'عرض المزيد';

  @override
  String get mapSheetLess => 'عرض أقل';

  @override
  String get mapLayers => 'طبقات الخريطة';

  @override
  String get mapLayerDepth => 'تظليل العمق (GEBCO)';

  @override
  String get mapLayerDepthNote =>
      'عمق قاع البحر من نموذج عالمي. ليس للملاحة: راجع جهاز قياس العمق.';

  @override
  String get mapLayerSeamarks => 'العلامات البحرية والعوامات (OpenSeaMap)';

  @override
  String get mapOffline => 'خريطة دون اتصال';

  @override
  String get mapOfflineTitle => 'احفظ هذه المنطقة للاستخدام دون اتصال';

  @override
  String get mapOfflineHint =>
      'حرّك الخريطة وكبّرها إلى منطقة الصيد ثم نزّلها. كرّر ذلك لمناطق أخرى.';

  @override
  String mapOfflineInfo(String tiles, String zoom) {
    return '$tiles مربعات خريطة، بتفاصيل حتى التكبير $zoom';
  }

  @override
  String get mapOfflineTooBig =>
      'هذه المنطقة كبيرة جدًا لتنزيل واحد. كبّر الخريطة واحفظها على أجزاء.';

  @override
  String get mapOfflineDownload => 'تنزيل المنطقة';

  @override
  String mapOfflineProgress(String done, String total) {
    return 'جارٍ تنزيل $done من $total';
  }

  @override
  String get mapOfflineDone => 'تم حفظ المنطقة. تعمل الخريطة هنا دون اتصال.';

  @override
  String get mapOfflineFailed =>
      'تعذّر تنزيل بعض مربعات الخريطة. حاول مجددًا مع اتصال.';

  @override
  String mapOfflineAreas(String count) {
    return 'المناطق المحفوظة على هذا الهاتف: $count';
  }

  @override
  String get mapOfflineDelete => 'حذف الخرائط دون اتصال';

  @override
  String get mapOfflineUnavailable =>
      'تحتاج الخرائط دون اتصال إلى الخريطة الجديدة. افتح الخريطة مرة مع اتصال.';

  @override
  String get navSpeed => 'السرعة';

  @override
  String get navCourse => 'الاتجاه';

  @override
  String get navPosition => 'الموقع';

  @override
  String get navNoFix => 'في انتظار GPS…';

  @override
  String navTo(String name) {
    return 'إلى $name';
  }

  @override
  String get navNavigateHere => 'انتقل إلى هنا';

  @override
  String get navStop => 'إيقاف التوجيه';

  @override
  String get navTripStart => 'بداية الرحلة';

  @override
  String get navBackToStart => 'العودة إلى البداية';

  @override
  String get trackStart => 'سجّل المسار';

  @override
  String get trackStop => 'أوقف التسجيل';

  @override
  String get trackSaved => 'تم حفظ المسار على هذا الهاتف';

  @override
  String get tracksTitle => 'المسارات والعلامات';

  @override
  String get tracksPrivateNote =>
      'تبقى المسارات والعلامات على هذا الهاتف. لا يراها أحد ما لم تشاركها.';

  @override
  String get tracksEmpty =>
      'لا مسارات بعد. اضغط «سجّل المسار» على الخريطة عند الانطلاق.';

  @override
  String get trackShow => 'اعرض على الخريطة';

  @override
  String get trackExport => 'تصدير GPX';

  @override
  String get trackDelete => 'حذف';

  @override
  String get trackUnfinished => 'غير مكتمل';

  @override
  String get waypointMark => 'علّم المكان';

  @override
  String get waypointMarked => 'تم تعليم المكان على هذا الهاتف';

  @override
  String waypointDefaultName(String number) {
    return 'علامة $number';
  }

  @override
  String get waypointsTitle => 'العلامات';

  @override
  String get waypointsEmpty =>
      'لا علامات بعد. اضغط «علّم المكان» على الخريطة لحفظ موقعك، حتى دون إشارة.';

  @override
  String get copiedToClipboard => 'تم النسخ';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosTitle => 'شارك موقعي';

  @override
  String sosPositionAt(String time) {
    return 'الموقع عند $time';
  }

  @override
  String get sosShare => 'مشاركة الموقع';

  @override
  String get sosSms => 'إرسال برسالة نصية';

  @override
  String get sosWhatsApp => 'إرسال عبر واتساب';

  @override
  String sosCall(String number, String service) {
    return 'اتصل بـ $number · $service';
  }

  @override
  String get sosPolice => 'الشرطة';

  @override
  String get sosCoastGuard => 'خفر السواحل';

  @override
  String get sosEmergency => 'الطوارئ';

  @override
  String get sosNationalGuard => 'الحرس الوطني للإنقاذ البحري';

  @override
  String get sosVhf =>
      'لا توجد إشارة هاتف في البحر؟ استخدم قناة VHF رقم 16: قل MAYDAY ثلاث مرات، واسم قاربك، وهذا الموقع.';

  @override
  String sosMessage(String position, String link) {
    return 'أحتاج إلى مساعدة في البحر. موقعي: $position $link';
  }

  @override
  String get sosNoPosition => 'الموقع غير معروف بعد. شغّل الموقع وانتظر GPS.';

  @override
  String get seaStateTitle => 'البحر';

  @override
  String seaState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'calm': 'هادئ',
      'smooth': 'ناعم',
      'slight': 'خفيف الموج',
      'moderate': 'معتدل',
      'rough': 'مضطرب',
      'veryRough': 'مضطرب جدًا',
      'other': 'هائج',
    });
    return '$_temp0';
  }

  @override
  String get tideRising => 'مدّ صاعد';

  @override
  String get tideFalling => 'جزر نازل';

  @override
  String get trackDistance => 'الرحلة';

  @override
  String get logSectionCatch => 'الصيد';

  @override
  String get logSectionTackle => 'العدة والطريقة';

  @override
  String get logSectionWater => 'الماء';

  @override
  String get logSectionWeather => 'الطقس وقت الصيد';

  @override
  String get logBaitLure => 'الطُعم أو الطُعم الصناعي';

  @override
  String baitPreset(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'liveBait': 'طُعم حي',
      'squid': 'حبار',
      'sardine': 'سردين',
      'prawn': 'روبيان',
      'jig': 'جيغ',
      'popper': 'بوبر',
      'softPlastic': 'طُعم بلاستيكي',
      'spoon': 'ملعقة',
      'other': 'طُعم جر',
    });
    return '$_temp0';
  }

  @override
  String get logHookSize => 'مقاس الخطاف';

  @override
  String get logHookHint => 'مثلًا 4/0';

  @override
  String get logTechnique => 'الأسلوب';

  @override
  String technique(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'trolling': 'الجر',
      'jigging': 'الجيغ',
      'bottom': 'صيد القاع',
      'popping': 'البوبنغ',
      'casting': 'الرمي',
      'liveBait': 'الطُعم الحي',
      'handline': 'الخيط اليدوي',
      'spinning': 'السبننغ',
      'fly': 'الذبابة',
      'other': 'أخرى',
    });
    return '$_temp0';
  }

  @override
  String get logDepthM => 'عمق الماء (م)';

  @override
  String get logWaterTempC => 'حرارة الماء (°م)';

  @override
  String get logTideState => 'المد والجزر';

  @override
  String tideState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'rising': 'مدّ صاعد',
      'falling': 'جزر نازل',
      'high': 'مدّ عالٍ',
      'other': 'جزر منخفض',
    });
    return '$_temp0';
  }

  @override
  String get logWeatherAuto =>
      'مُعبأ من التوقعات المباشرة. غيّر ما هو غير صحيح.';

  @override
  String get logWeatherNone =>
      'لا توجد توقعات مباشرة لهذا الوقت. املأ ما تتذكره.';

  @override
  String get logWeatherClear => 'مسح الطقس';

  @override
  String get logWeatherFill => 'املأ من التوقعات';

  @override
  String get tabPlan => 'خطة';

  @override
  String get plannerTitle => 'مخطط الصيد';

  @override
  String get planPlaceTitle => 'التخطيط لـ';

  @override
  String get planMyLocation => 'موقعي';

  @override
  String get planPublicPlaces => 'أماكن عامة';

  @override
  String get planChangePlace => 'تغيير المكان';

  @override
  String get planPrevWeek => 'أيام سابقة';

  @override
  String get planNextWeek => 'أيام لاحقة';

  @override
  String get planPickDate => 'اختر تاريخًا';

  @override
  String get planNoData => 'لا بيانات';

  @override
  String planDayUnavailable(int days) {
    return 'لا توقعات لهذا اليوم بعد. تصل التوقعات إلى نحو $days يومًا، والأمواج أقل من ذلك.';
  }

  @override
  String get planOffline =>
      'التوقعات غير متاحة الآن (دون اتصال أو متوقفة). أوقات القمر أدناه محسوبة على هاتفك.';

  @override
  String get planLive => 'مباشر';

  @override
  String get planForecastBadge => 'توقعات';

  @override
  String get planUnknown => 'غير معروف';

  @override
  String get planTideNotThisDay =>
      'أوقات المد غير متاحة لهذا اليوم. نموذج المد يغطي ما يزيد قليلًا على أسبوع.';

  @override
  String get planCompare => 'قارن الأيام';

  @override
  String get planDetails => 'تفاصيل اليوم';

  @override
  String get planWarning =>
      'تحذير ساري. راجع التحذيرات الرسمية قبل التخطيط للخروج.';

  @override
  String get planWindowsNote =>
      'أوقات التغذية تقديرات من القمر، وليست وعدًا بالصيد.';

  @override
  String get planChecklistForDay => 'قائمة التحقق لهذا اليوم';

  @override
  String planTripNote(String date, String place) {
    return 'رحلة $date · $place';
  }

  @override
  String planDaySemantics(String day, String details) {
    return '$day. $details';
  }

  @override
  String get planCompareNote => 'أعلى رياح وأمواج لكل يوم. المطر أعلى احتمال.';

  @override
  String get planCustomise => 'اختر ما يظهر هنا';

  @override
  String get planCustomiseNote =>
      'شغّل البطاقات أو أوقفها، واسحبها لتغيير الترتيب. يُحفظ ذلك على هذا الهاتف. تظهر صورة المد وتحذيرات السلامة وقواعد الصيد دائمًا.';

  @override
  String get planCustomiseReset => 'العودة إلى الترتيب المعتاد';

  @override
  String get planCardDays => 'شريط 7 أيام';

  @override
  String get planCardTrip => 'الرحلة وقائمة التحقق';

  @override
  String get planCardOutlook => 'ملخص اليوم';

  @override
  String get planCardForecast => 'التوقعات المفصلة';

  @override
  String get planNoTideData => 'لا توجد بيانات للمد';

  @override
  String get planTideUp => 'المد يرتفع';

  @override
  String get planTideDown => 'المد ينحسر';

  @override
  String planHourNow(String time) {
    return 'الآن، $time';
  }

  @override
  String planHourAt(String time) {
    return 'الساعة $time';
  }

  @override
  String planInMinutes(int minutes) {
    return 'بعد $minutes دقيقة';
  }

  @override
  String planInHours(int hours, int minutes) {
    return 'بعد $hours س $minutes د';
  }

  @override
  String get planFeeding => 'التغذية';

  @override
  String planFeedingNext(String time) {
    return 'التالية $time';
  }

  @override
  String get planFeedingNone => 'لا مزيد هذا اليوم';

  @override
  String get planScrubHint => 'مرّر إصبعك لرؤية أي ساعة.';

  @override
  String get planTimeOfDay => 'وقت اليوم';

  @override
  String get planStripWaves => 'أعلى موج في كل يوم، بالقدم';

  @override
  String get planStripWind => 'أقوى رياح في كل يوم، km/h';

  @override
  String get planRainShort => 'المطر';

  @override
  String get planTemp => 'الحرارة';

  @override
  String get planSourceLine => 'توقعات هذا المكان';

  @override
  String get checklistStart => 'ابدأ قائمة تجهيز الرحلة';

  @override
  String get checklistTitle => 'قائمة تجهيز الرحلة';

  @override
  String get checklistPickIntro =>
      'اختر قائمة لهذه الرحلة، وضع علامة على كل شيء أثناء التجهيز.';

  @override
  String get checklistNoteHint => 'إلى أين تذهب؟ (اختياري)';

  @override
  String checklistItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String checklistProgress(int done, int total) {
    return '$done من $total جاهز';
  }

  @override
  String get checklistHeadOut => 'انطلق';

  @override
  String checklistHeadedOut(String when) {
    return 'انطلقت $when';
  }

  @override
  String get checklistSafeTrip => 'رحلة آمنة وصيد موفق!';

  @override
  String get checklistRecent => 'قوائم تجهيز الرحلات';

  @override
  String get checklistEmpty =>
      'لا توجد قوائم بعد. ابدأ واحدة قبل رحلتك القادمة.';

  @override
  String get checklistSignIn => 'سجّل الدخول لاستخدام قوائم التجهيز';

  @override
  String get checklistSignInBody => 'تُحفظ قوائمك في حسابك ولا يراها غيرك.';

  @override
  String get checklistDelete => 'حذف القائمة';

  @override
  String get regulationsTitle => 'قواعد الصيد';

  @override
  String get regulationsIntro =>
      'المواسم وحدود الأحجام وقواعد المعدات والتراخيص في مكان صيدك. راجع الإشعار الرسمي دائمًا أيضًا.';

  @override
  String regulationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'season': 'موسم',
      'size_limit': 'حد الحجم',
      'bag_limit': 'حد الكمية',
      'gear_restriction': 'قاعدة معدات',
      'licence': 'ترخيص',
      'other': 'عام',
    });
    return '$_temp0';
  }

  @override
  String get regulationsAll => 'الكل';

  @override
  String get regulationsAllRegions => 'كل المناطق';

  @override
  String get regulationsEmpty => 'لا توجد قواعد لعرضها بعد.';

  @override
  String regulationsFrom(String date) {
    return 'من $date';
  }

  @override
  String regulationsBetween(String from, String until) {
    return 'من $from إلى $until';
  }

  @override
  String get regulationsIndicative => 'مؤقت: تحقّق';

  @override
  String get regulationsInForce => 'سارٍ الآن';

  @override
  String get regulationsInForceNow => 'قاعدة صيد سارية الآن';

  @override
  String regulationsNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قواعد صيد جديدة',
      one: 'قاعدة صيد جديدة',
    );
    return '$_temp0';
  }

  @override
  String get regulationsSeeAll => 'اضغط لعرض القواعد';

  @override
  String get regulationsGotIt => 'فهمت';

  @override
  String get regulationsSeen => 'تمت المشاهدة';

  @override
  String get regulationsDisclaimer =>
      'للإرشاد فقط وليس استشارة قانونية. القواعد تتغير، والإشعار الرسمي من إدارة المصايد هو المرجع دائمًا.';

  @override
  String get groupsRetry => 'حاول مرة أخرى';

  @override
  String get groupsInviteNew => 'إنشاء رمز جديد';

  @override
  String get groupsTitle => 'مجموعاتي';

  @override
  String get groupsTileSubtitle => 'خطّط للرحلات مع أصدقاء الصيد';

  @override
  String get groupsSignIn => 'سجّل الدخول لاستخدام المجموعات';

  @override
  String get groupsSignInBody => 'المجموعات خاصة. لا يراها إلا أعضاؤها.';

  @override
  String get groupsEmpty => 'لا توجد مجموعات بعد';

  @override
  String get groupsEmptyBody =>
      'أنشئ مجموعة خاصة لمن تصيد معهم، أو انضم إلى مجموعة برمز.';

  @override
  String get groupsCreate => 'إنشاء مجموعة';

  @override
  String get groupsJoin => 'الانضمام برمز';

  @override
  String groupsMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص',
      many: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get groupsArchived => 'مؤرشفة';

  @override
  String get groupsRemovedName => 'مجموعة أُزيلت';

  @override
  String get groupsRemovedBody => 'أزال أحد المشرفين هذه المجموعة.';

  @override
  String get groupsName => 'اسم المجموعة';

  @override
  String get groupsNameShort => 'استخدم حرفين على الأقل.';

  @override
  String get groupsAbout => 'عن المجموعة (اختياري)';

  @override
  String get groupsMyName => 'اسمك في هذه المجموعة';

  @override
  String get groupsNameNeeded => 'أدخل اسمًا.';

  @override
  String get groupsCurrency => 'العملة';

  @override
  String get groupsEdit => 'تعديل المجموعة';

  @override
  String get groupsTrips => 'الرحلات';

  @override
  String get groupsPastTrips => 'الرحلات السابقة والملغاة';

  @override
  String get groupsNoTrips => 'لا توجد رحلات مخططة بعد.';

  @override
  String get groupsPlanTrip => 'تخطيط رحلة';

  @override
  String get groupsEditTrip => 'تعديل الرحلة';

  @override
  String get groupsTripName => 'اسم الرحلة';

  @override
  String get groupsTripStart => 'تبدأ';

  @override
  String get groupsTripEnd => 'تنتهي';

  @override
  String get groupsTripNoEnd => 'غير محدد';

  @override
  String get groupsTripClearEnd => 'مسح وقت الانتهاء';

  @override
  String get groupsTripEndEarly =>
      'يجب أن تنتهي الرحلة بعد بدايتها وخلال 31 يومًا.';

  @override
  String groupsTripZone(String zone) {
    return 'الأوقات حسب $zone.';
  }

  @override
  String get groupsTripWho => 'من سيأتي';

  @override
  String get groupsTripWhoNeeded => 'اختر شخصًا واحدًا على الأقل.';

  @override
  String groupsTripBy(String name) {
    return 'خطّط لها $name';
  }

  @override
  String get groupsTripCancel => 'إلغاء الرحلة';

  @override
  String get groupsTripCancelAsk => 'هل تريد إلغاء هذه الرحلة؟';

  @override
  String get groupsTripCancelBody => 'ستظهر ملغاة لكل من في المجموعة.';

  @override
  String get groupsTripKeep => 'الإبقاء عليها';

  @override
  String get groupsTripCancelled => 'ملغاة';

  @override
  String get groupsPeople => 'الأشخاص';

  @override
  String get groupsEarlierPeople => 'لم يعودوا في المجموعة';

  @override
  String groupsYou(String name) {
    return '$name (أنت)';
  }

  @override
  String get groupsAdmin => 'مشرف';

  @override
  String get groupsNoAccount => 'أُضيف بالاسم، بلا حساب';

  @override
  String get groupsFormer => 'عضو سابق';

  @override
  String get groupsLeft => 'غادر';

  @override
  String get groupsRemoved => 'أُزيل';

  @override
  String get groupsAddNamed => 'إضافة صديق بالاسم';

  @override
  String get groupsAddNamedBody =>
      'لصديق ليس لديه التطبيق. يمكنه لاحقًا أخذ مكانه برمز.';

  @override
  String get groupsFriendName => 'اسم الصديق';

  @override
  String get groupsAdd => 'إضافة';

  @override
  String get groupsInvite => 'دعوة أشخاص';

  @override
  String groupsInviteFor(String name) {
    return 'دعوة إلى $name';
  }

  @override
  String get groupsInviteBody =>
      'في Koooi افتح مجموعاتي واختر \"الانضمام برمز\" ثم اكتب هذا الرمز أو امسحه.';

  @override
  String groupsInviteUntil(String date) {
    return 'صالح حتى $date.';
  }

  @override
  String get groupsInviteOnce => 'لشخص واحد فقط، ولمرة واحدة.';

  @override
  String get groupsInviteReplaces => 'إنشاء رمز جديد يوقف رمزك السابق.';

  @override
  String groupsInviteShare(String group, String code) {
    return 'انضم إلى \"$group\" على Koooi. افتح مجموعاتي واختر الانضمام برمز وأدخل $code';
  }

  @override
  String get groupsCode => 'رمز الدعوة';

  @override
  String get groupsCodeCheck => 'متابعة';

  @override
  String get groupsScan => 'مسح رمز QR';

  @override
  String get groupsScanHint => 'وجّه الكاميرا نحو الرمز على هاتف صديقك.';

  @override
  String get groupsScanFailed =>
      'لا يمكن استخدام الكاميرا. اسمح بها في إعدادات الهاتف أو اكتب الرمز.';

  @override
  String get groupsCodeBad => 'هذا الرمز لا يعمل. اطلب رمزًا جديدًا.';

  @override
  String groupsPlaceHeld(String name) {
    return 'ستأخذ المكان المحجوز باسم $name.';
  }

  @override
  String get groupsAlreadyIn => 'أنت بالفعل في هذه المجموعة.';

  @override
  String get groupsOpen => 'فتح المجموعة';

  @override
  String get groupsJoinNow => 'الانضمام إلى المجموعة';

  @override
  String get groupsMenu => 'خيارات المجموعة';

  @override
  String groupsPersonMenu(String name) {
    return 'خيارات $name';
  }

  @override
  String get groupsRename => 'تغيير الاسم';

  @override
  String get groupsMakeAdmin => 'تعيين مشرفًا';

  @override
  String get groupsStopAdmin => 'إلغاء الإشراف';

  @override
  String get groupsGiveCode => 'إعطاؤه رمزًا';

  @override
  String get groupsRemove => 'إزالة من المجموعة';

  @override
  String groupsRemoveAsk(String name) {
    return 'هل تريد إزالة $name؟';
  }

  @override
  String get groupsRemoveBody =>
      'لن يرى هذه المجموعة بعد الآن. تبقى الرحلات التي شارك فيها كما هي.';

  @override
  String get groupsBlocked => 'تم الحظر. سيبقى في هذه المجموعة.';

  @override
  String get groupsArchive => 'أرشفة المجموعة';

  @override
  String get groupsUnarchive => 'إعادة من الأرشيف';

  @override
  String get groupsArchivedNote => 'هذه المجموعة مؤرشفة. لا يمكن تغيير شيء.';

  @override
  String get groupsLeave => 'مغادرة المجموعة';

  @override
  String get groupsLeaveAsk => 'هل تريد مغادرة هذه المجموعة؟';

  @override
  String get groupsLeaveBody => 'لن تراها بعد الآن. ستحتاج إلى رمز للعودة.';

  @override
  String get groupsReport => 'الإبلاغ عن المجموعة';

  @override
  String get groupsErrorNotFound => 'لم يعد هذا موجودًا.';

  @override
  String get groupsErrorNotAllowed => 'لا يمكنك فعل ذلك في هذه المجموعة.';

  @override
  String get groupsErrorName => 'هناك من يحمل هذا الاسم في المجموعة.';

  @override
  String get groupsErrorLimit => 'تم بلوغ الحد الأقصى. حاول لاحقًا.';

  @override
  String get groupsErrorChanged =>
      'غيّر شخص آخر هذه الرحلة للتو. هذه أحدث نسخة.';

  @override
  String get groupsErrorClosed =>
      'لا يمكن تغيير هذا بعد الآن، أو أن المجموعات متوقفة.';

  @override
  String get groupsErrorInvalid => 'تحقق مما أدخلته وحاول مرة أخرى.';

  @override
  String get spendTitle => 'المصاريف';

  @override
  String get spendGeneral => 'المصاريف العامة';

  @override
  String get spendGeneralBody => 'تكاليف لا تخص رحلة معينة';

  @override
  String get spendAdd => 'إضافة مصروف';

  @override
  String get spendEdit => 'تعديل المصروف';

  @override
  String get spendEmpty => 'لا توجد مصاريف بعد';

  @override
  String get spendEmptyBody => 'أضف ما دفعه أحدكم، وسيحسب Koooi من يدين لمن.';

  @override
  String get spendTotal => 'إجمالي المصروف';

  @override
  String get spendMyShare => 'حصتك';

  @override
  String spendYouGet(String amount) {
    return 'تسترد $amount';
  }

  @override
  String spendYouOwe(String amount) {
    return 'عليك $amount';
  }

  @override
  String get spendEven => 'حسابك مسوّى';

  @override
  String spendGets(String amount) {
    return 'يسترد $amount';
  }

  @override
  String spendOwes(String amount) {
    return 'عليه $amount';
  }

  @override
  String get spendIsEven => 'حسابه مسوّى';

  @override
  String get spendBalances => 'الأرصدة';

  @override
  String spendPaidShare(String paid, String share) {
    return 'دفع $paid، الحصة $share';
  }

  @override
  String get spendPlan => 'من يدفع لمن';

  @override
  String get spendPlanWhy =>
      'هذه أقل دفعات تسوّي كل شيء، لذا قد تدفع لشخص لم تقترض منه. وقد تتغير حتى تُضاف كل المصاريف.';

  @override
  String get spendPlanWhyLarge =>
      'هذه الدفعات تسوّي كل شيء. مع هذا العدد قد توجد طريقة أقصر. وقد تتغير حتى تُضاف كل المصاريف.';

  @override
  String spendPays(String from, String to) {
    return '$from يدفع إلى $to';
  }

  @override
  String spendYouPay(String to) {
    return 'تدفع إلى $to';
  }

  @override
  String spendPaysYou(String from) {
    return '$from يدفع لك';
  }

  @override
  String get spendEachShare => 'حصة كل شخص';

  @override
  String get spendClose => 'إغلاق المصاريف';

  @override
  String get spendCloseAsk => 'هل تريد إغلاق هذه المصاريف؟';

  @override
  String spendClosePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دفعة تسوّي كل شيء.',
      few: '$count دفعات تسوّي كل شيء.',
      two: 'دفعتان تسوّيان كل شيء.',
      one: 'دفعة واحدة تسوّي كل شيء.',
      zero: 'لا أحد مدين بشيء.',
    );
    return '$_temp0';
  }

  @override
  String get spendCloseBody =>
      'بعد ذلك لا يمكن لأحد إضافة المصاريف أو تغييرها. يمكن للمنظم أو المشرف إعادة فتحها.';

  @override
  String get spendCloseBlocked =>
      'حُلّوا أولًا كل اعتراض وأجيبوا عن كل دفعة معلّقة.';

  @override
  String get spendReopen => 'إعادة فتح المصاريف';

  @override
  String get spendReopenBody =>
      'تبقى الدفعات المؤكدة وتُحسب. ويُعاد حساب من يدفع لمن عند الإغلاق.';

  @override
  String get spendReopenReason => 'لماذا؟';

  @override
  String get spendSettled => 'سُوّيت حسابات الجميع.';

  @override
  String get spendLeftGroup => 'لقد غادرت هذه المجموعة. ترى ما يخصك فقط.';

  @override
  String get spendPastTitle => 'مبالغ مفتوحة في مجموعات غادرتها';

  @override
  String get spendPlanKept =>
      'هذه أقل دفعات تسوّي كل شيء، لذا قد تدفع لشخص لم تقترض منه.';

  @override
  String get spendPlanKeptLarge =>
      'هذه الدفعات تسوّي كل شيء. مع هذا العدد قد توجد طريقة أقصر.';

  @override
  String get spendPaid => 'مدفوعة';

  @override
  String spendPaidPart(String amount) {
    return 'دُفع $amount';
  }

  @override
  String spendPendingPart(String amount) {
    return 'بانتظار التأكيد $amount';
  }

  @override
  String spendLeftPart(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String get spendRecord => 'اضغط لتسجيل دفعة';

  @override
  String get spendRecordTitle => 'تسجيل دفعة';

  @override
  String get spendRecordWaits => 'يؤكدها من يستلمها. وحتى ذلك الحين لا تُحسب.';

  @override
  String get spendRecordCounts => 'تُحسب فورًا.';

  @override
  String spendTooMuch(String amount) {
    return 'المتبقي للدفع $amount على الأكثر.';
  }

  @override
  String get spendHow => 'الطريقة';

  @override
  String get spendPayNote => 'ملاحظة أو مرجع (اختياري)';

  @override
  String get spendCash => 'نقدًا';

  @override
  String get spendBank => 'تحويل مصرفي';

  @override
  String get spendApp => 'تطبيق دفع';

  @override
  String get spendOtherWay => 'أخرى';

  @override
  String get spendRecorded => 'الدفعات المسجلة';

  @override
  String get spendStPending => 'بانتظار التأكيد';

  @override
  String get spendStConfirmed => 'مؤكدة';

  @override
  String get spendStDisputed => 'لم تُستلم';

  @override
  String get spendStCancelled => 'سُحبت';

  @override
  String get spendStReversed => 'أُلغيت';

  @override
  String spendPaySays(String name, String amount) {
    return 'يقول $name إنه دفع لك $amount.';
  }

  @override
  String spendPaySaysTo(String from, String amount, String to) {
    return 'هل استلم $to مبلغ $amount من $from؟';
  }

  @override
  String get spendPayAnswer => 'الرد';

  @override
  String get spendPayGotIt => 'نعم، تم الاستلام';

  @override
  String get spendPayNotGot => 'لا، لم يُستلم';

  @override
  String get spendPayNotGotBody =>
      'سيرى الدافع السبب. يمكنك تأكيدها لاحقًا إذا وصل المبلغ.';

  @override
  String get spendPayReverse => 'إلغاء التأكيد';

  @override
  String get spendPayReverseBody =>
      'يعود المبلغ مستحقًا. يرى الجميع السبب في السجل.';

  @override
  String get spendPayCancel => 'سحب الدفعة';

  @override
  String spendPayReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get spendHistory => 'السجل';

  @override
  String get spendHistoryMore => 'عرض الأقدم';

  @override
  String get spendHiAdded => 'أُضيف مصروف';

  @override
  String get spendHiChanged => 'عُدّل مصروف';

  @override
  String get spendHiDeleted => 'حُذف مصروف';

  @override
  String get spendHiFlag => 'قُدّم اعتراض';

  @override
  String get spendHiFlagDone => 'حُلّ اعتراض';

  @override
  String get spendHiClosed => 'أُغلقت المصاريف';

  @override
  String get spendHiReopened => 'أُعيد فتح المصاريف';

  @override
  String get spendHiPayRecorded => 'سُجّلت دفعة';

  @override
  String get spendHiPayConfirmed => 'أُكّدت دفعة';

  @override
  String get spendHiPayDisputed => 'دفعة لم تُستلم';

  @override
  String get spendHiPayCancelled => 'سُحبت دفعة';

  @override
  String get spendHiPayReversed => 'أُلغي تأكيد دفعة';

  @override
  String get spendMeet => 'نقطة اللقاء';

  @override
  String get spendMeetField => 'نقطة اللقاء (اختياري)';

  @override
  String get spendMeetHint => 'تراها هذه المجموعة فقط.';

  @override
  String get spendComing => 'من سيأتي';

  @override
  String get spendComingYou => 'هل ستأتي؟';

  @override
  String get spendGoing => 'قادم';

  @override
  String get spendMaybe => 'ربما';

  @override
  String get spendDeclined => 'لن يأتي';

  @override
  String get spendNoAnswer => 'لم يُجب بعد';

  @override
  String get spendAnswerFor => 'الرد عن أصدقاء بلا حساب';

  @override
  String get spendBring => 'ما يجب إحضاره';

  @override
  String get spendBringAdd => 'إضافة شيء لإحضاره';

  @override
  String get spendBringWhat => 'ماذا';

  @override
  String get spendBringWho => 'من يحضره؟';

  @override
  String get spendBringNobody => 'لا أحد بعد';

  @override
  String get spendSplitSave => 'حفظ هذا التقسيم';

  @override
  String get spendSplitName => 'الاسم';

  @override
  String get spendSplitSaved => 'التقسيمات المحفوظة';

  @override
  String spendSplitDelete(String name) {
    return 'هل تريد حذف التقسيم “$name”؟';
  }

  @override
  String get spendSplitDeleteBody => 'لن تتغير المصاريف المضافة من قبل.';

  @override
  String get spendSearch => 'البحث في المصاريف';

  @override
  String get spendSearchNone => 'لم يُعثر على شيء.';

  @override
  String get spendExport => 'تصدير كجدول بيانات';

  @override
  String get spendList => 'كل المصاريف';

  @override
  String spendNewest(int count) {
    return 'تظهر أحدث $count من المصاريف. الأرصدة تشملها كلها.';
  }

  @override
  String spendPaidBy(String names) {
    return 'دفعها $names';
  }

  @override
  String spendBackTo(String names) {
    return 'استردها $names';
  }

  @override
  String get spendOffline => 'لا يوجد اتصال. هذه آخر نسخة على هاتفك.';

  @override
  String get spendClosed => 'أُغلقت هذه المصاريف.';

  @override
  String get spendWaiting => 'بانتظار الإرسال';

  @override
  String get spendWaitingBody =>
      'محفوظ على هذا الهاتف. لم يُحسب في الأرصدة بعد.';

  @override
  String spendRefused(String reason) {
    return 'لم يُضف: $reason';
  }

  @override
  String get spendKept => 'لا يوجد اتصال. حُفظ على الهاتف وسيُرسل لاحقًا.';

  @override
  String get spendKindExpense => 'مصروف';

  @override
  String get spendKindRefund => 'مبلغ مسترد';

  @override
  String get spendWhat => 'لأجل ماذا';

  @override
  String get spendWhatNeeded => 'اكتب لأجل ماذا كان.';

  @override
  String spendAmount(String currency) {
    return 'المبلغ ($currency)';
  }

  @override
  String spendAmountBad(String example) {
    return 'أدخل مبلغًا مثل $example.';
  }

  @override
  String get spendDate => 'التاريخ';

  @override
  String get spendCategory => 'الفئة';

  @override
  String get spendCatBoat => 'القارب';

  @override
  String get spendCatFuel => 'الوقود';

  @override
  String get spendCatBait => 'الطُّعم';

  @override
  String get spendCatTackle => 'العُدّة';

  @override
  String get spendCatFood => 'الطعام والشراب';

  @override
  String get spendCatIce => 'الثلج';

  @override
  String get spendCatTransport => 'النقل';

  @override
  String get spendCatStay => 'الإقامة';

  @override
  String get spendCatPermits => 'التصاريح';

  @override
  String get spendCatOther => 'أخرى';

  @override
  String get spendWhoPaid => 'من دفع';

  @override
  String get spendWhoGot => 'من استرد المبلغ';

  @override
  String get spendSeveral => 'عدة أشخاص';

  @override
  String get spendPayersBad => 'يجب أن يساوي مجموع ما دُفع المبلغ.';

  @override
  String get spendSplit => 'كيف يُقسم';

  @override
  String get spendEqual => 'بالتساوي';

  @override
  String get spendExact => 'مبالغ';

  @override
  String get spendPercent => 'نسبة';

  @override
  String get spendShares => 'أجزاء';

  @override
  String spendSplitBadExact(String amount) {
    return 'يجب أن يساوي مجموع المبالغ الإجمالي. المتبقي: $amount';
  }

  @override
  String get spendSplitBadPercent => 'يجب أن يكون مجموع النسب 100.';

  @override
  String get spendSplitBadShares => 'أدخل عددًا صحيحًا من الأجزاء لكل شخص.';

  @override
  String get spendNote => 'ملاحظة (اختياري)';

  @override
  String spendAddedBy(String name) {
    return 'أضافها $name';
  }

  @override
  String get spendDeleteAsk => 'هل تريد حذف هذا المصروف؟';

  @override
  String get spendDeleteBody => 'ستتغير أرصدة كل من يشملهم.';

  @override
  String get spendFlag => 'هذا غير صحيح';

  @override
  String get spendFlagBody =>
      'سيرى الجميع السبب. لا يمكن إغلاق المصاريف حتى يُحل.';

  @override
  String get spendFlagReason => 'ما الخطأ؟';

  @override
  String get spendFlagSend => 'إرسال';

  @override
  String spendFlagBy(String name, String reason) {
    return '$name يعترض: $reason';
  }

  @override
  String get spendFlagged => 'هناك اعتراض';

  @override
  String get spendFlagTakeBack => 'أصبح صحيحًا';

  @override
  String get spendFlagSettle => 'حل الاعتراض';

  @override
  String get spendFlagSettleReason => 'كيف حُل؟';

  @override
  String get spendReasonShort => 'اكتب 3 أحرف على الأقل.';

  @override
  String get spendLeaveOpen => 'ما زال عليك تسوية مبالغ في هذه المجموعة.';

  @override
  String get spendTripLeft =>
      'لهذا الشخص مصاريف في الرحلة ولا يمكن إزالته منها.';

  @override
  String get spendErrorChanged => 'غيّر شخص آخر هذا للتو. هذه أحدث نسخة.';

  @override
  String get spendNoCard =>
      'يحتفظ Koooi بالحساب فقط. ادفعوا لبعضكم خارج التطبيق.';

  @override
  String get gearTitle => 'معداتي';

  @override
  String get gearTileSubtitle => 'العُدّة والخيط والصيانة';

  @override
  String get gearTabGear => 'المعدات';

  @override
  String get gearTabUpkeep => 'الصيانة';

  @override
  String gearBoxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صندوق عُدّتي · $count قطع',
      one: 'صندوق عُدّتي · قطعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get gearScan => 'امسح المعدّة';

  @override
  String get gearAdd => 'أضف معدّة';

  @override
  String get gearEmptyTitle => 'صندوق عُدّتك فارغ';

  @override
  String get gearEmptyBody =>
      'أضف بكرة أو قصبة أو طُعمًا صناعيًا لمتابعة خيطها وصيانتها.';

  @override
  String get gearUnavailable =>
      'تحتاج قائمة المعدات إلى حساب واتصال بالإنترنت.';

  @override
  String get gearLoadFailed =>
      'تعذّر تحميل معداتك. اسحب للأسفل للمحاولة مجددًا.';

  @override
  String get gearCatReel => 'البكرات';

  @override
  String get gearCatRod => 'القصبات';

  @override
  String get gearCatLure => 'الطُعوم الصناعية';

  @override
  String get gearCatLine => 'الخيوط';

  @override
  String get gearCatHook => 'الخطاطيف';

  @override
  String get gearCatNet => 'الشباك';

  @override
  String get gearCatBoat => 'القوارب';

  @override
  String get gearCatOther => 'أخرى';

  @override
  String get gearOneReel => 'بكرة';

  @override
  String get gearOneRod => 'قصبة';

  @override
  String get gearOneLure => 'طُعم صناعي';

  @override
  String get gearOneLine => 'خيط';

  @override
  String get gearOneHook => 'خطاف';

  @override
  String get gearOneNet => 'شبكة';

  @override
  String get gearOneBoat => 'قارب';

  @override
  String get gearOneOther => 'معدّة أخرى';

  @override
  String get gearStatusOverdue => 'متأخرة';

  @override
  String get gearStatusSoon => 'مستحقة قريبًا';

  @override
  String get gearStatusOk => 'جيدة';

  @override
  String get gearLineOverdue => 'استبدل الخيط';

  @override
  String get gearLineSoon => 'حان وقت الخيط قريبًا';

  @override
  String get gearLineOk => 'الخيط جيد';

  @override
  String get gearName => 'الاسم';

  @override
  String get gearCategory => 'النوع';

  @override
  String get gearBrand => 'العلامة التجارية';

  @override
  String get gearModel => 'الطراز';

  @override
  String get gearSeries => 'المقاس / السلسلة';

  @override
  String get gearPurchased => 'تاريخ الشراء';

  @override
  String get gearPricePaid => 'السعر المدفوع';

  @override
  String get gearNotes => 'ملاحظات';

  @override
  String get gearSpecs => 'المواصفات';

  @override
  String get gearAddSpec => 'أضف مواصفة';

  @override
  String get gearSpecName => 'المواصفة';

  @override
  String get gearSpecValue => 'القيمة';

  @override
  String get gearSpecRemove => 'إزالة';

  @override
  String get specGearRatio => 'نسبة التروس';

  @override
  String get specLineCapacity => 'سعة الخيط';

  @override
  String get specLength => 'الطول';

  @override
  String get specPower => 'القوة';

  @override
  String get specAction => 'الحركة';

  @override
  String get specWeight => 'الوزن';

  @override
  String get specBearings => 'المحامل';

  @override
  String get specMaxDrag => 'أقصى سحب';

  @override
  String get specLureWeight => 'وزن الطُعم';

  @override
  String get specLineStrength => 'قوة الخيط';

  @override
  String get gearCurrentLine => 'الخيط الحالي';

  @override
  String get gearChangedToday => 'غُيّر اليوم';

  @override
  String get gearSpooled => 'لُفّ في';

  @override
  String get gearLineHealth => 'حالة الخيط';

  @override
  String gearLineUsed(int pct) {
    return 'استُخدم $pct%';
  }

  @override
  String gearLineSessions(int sessions, int months, int interval) {
    return '$sessions رحلات منذ آخر تغيير · استبدله كل $months أشهر أو $interval رحلة';
  }

  @override
  String get gearNoLine => 'لم يُسجّل خيط بعد';

  @override
  String get gearLogLine => 'سجّل الخيط';

  @override
  String gearLineSheetTitle(String name) {
    return 'خيط جديد على $name';
  }

  @override
  String get gearLineType => 'نوع الخيط';

  @override
  String get gearLineBrand => 'علامة الخيط';

  @override
  String get gearLineStrength => 'القوة (رطل)';

  @override
  String get gearSpoolDate => 'تاريخ اللف';

  @override
  String get lineTypeBraid => 'مضفّر';

  @override
  String get lineTypeMono => 'أحادي';

  @override
  String get lineTypeFluoro => 'فلوروكربون';

  @override
  String gearUpkeepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهام صيانة',
      one: 'مهمة صيانة واحدة',
      zero: 'لا مهام صيانة',
    );
    return '$_temp0';
  }

  @override
  String get gearAddTask => 'أضف مهمة صيانة';

  @override
  String get gearTaskName => 'المهمة';

  @override
  String get gearTaskHint => 'مثلًا: التنظيف والتشحيم';

  @override
  String get gearEveryDays => 'كل كم يومًا';

  @override
  String get gearEverySessions => 'كل كم رحلة';

  @override
  String get gearTaskNeedsName => 'اكتب اسم المهمة.';

  @override
  String get gearTaskNeedsInterval => 'حدّد الأيام أو الرحلات أو كليهما.';

  @override
  String get gearFilterAll => 'الكل';

  @override
  String get gearFilterOk => 'محدّثة';

  @override
  String get gearDueToday => 'اليوم';

  @override
  String gearDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلال $count أيام',
      one: 'خلال يوم',
    );
    return '$_temp0';
  }

  @override
  String gearOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخرة $count أيام',
      one: 'متأخرة يومًا',
    );
    return '$_temp0';
  }

  @override
  String gearTripsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count رحلات',
      one: 'بقيت رحلة',
      zero: 'مستحقة الآن',
    );
    return '$_temp0';
  }

  @override
  String gearEveryDaysText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count يومًا',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String gearEveryTripsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count رحلات',
      one: 'كل رحلة',
    );
    return '$_temp0';
  }

  @override
  String gearLastDone(String date) {
    return 'آخر مرة $date';
  }

  @override
  String get gearNeverDone => 'لم تُنجز بعد';

  @override
  String gearTripsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رحلات منذ ذلك',
      one: 'رحلة واحدة منذ ذلك',
    );
    return '$_temp0';
  }

  @override
  String get gearReplaceLine => 'استبدل خيط الصيد';

  @override
  String get gearMarkDone => 'تمّت';

  @override
  String get gearUpkeepEmptyTitle => 'لا صيانة بعد';

  @override
  String get gearUpkeepEmptyBody =>
      'افتح معدّة وأضف مهمة، مثل تنظيف البكرة كل 3 أشهر.';

  @override
  String get gearScanHint => 'ضع المعدّة في وسط الإطار';

  @override
  String get gearScanLabel => 'وجّه الكاميرا إلى البكرة أو القصبة أو علبتها';

  @override
  String get gearScanTake => 'التقط صورة';

  @override
  String get gearScanGallery => 'اختر صورة';

  @override
  String get gearAnalysing => 'جارٍ التعرّف على معدّتك…';

  @override
  String get gearAnalysingSub => 'قراءة الملصق';

  @override
  String get gearReviewTitle => 'راجع واحفظ';

  @override
  String get gearAiIdentified => 'تعرّف عليه الذكاء الاصطناعي';

  @override
  String get gearAiFilled => 'ملأها الذكاء الاصطناعي: راجعها وعدّلها';

  @override
  String get gearAiMark => 'ذكاء اصطناعي';

  @override
  String get gearFillYourself => 'املأها بنفسك';

  @override
  String gearConfidence(int pct) {
    return 'متأكد بنسبة $pct%';
  }

  @override
  String get gearScanAgain => 'امسح مجددًا';

  @override
  String get gearSaveToList => 'احفظ في معداتي';

  @override
  String get gearScanOff => 'مسح المعدات غير متاح الآن. أضف التفاصيل بنفسك.';

  @override
  String get gearScanQuota => 'استخدمت عمليات المسح لليوم. حاول غدًا.';

  @override
  String get gearScanFailed =>
      'تعذّرت قراءة المعدّة. جرّب صورة أوضح أو أضفها بنفسك.';

  @override
  String get gearScanNothing => 'لم يُعثر على شيء مقروء. املأ التفاصيل بنفسك.';

  @override
  String get gearFormNew => 'أضف معدّة';

  @override
  String get gearFormEdit => 'عدّل المعدّة';

  @override
  String get gearNameRequired => 'أعطها اسمًا.';

  @override
  String get gearPriceInvalid => 'أدخل السعر رقمًا.';

  @override
  String get gearEdit => 'تعديل';

  @override
  String get gearDelete => 'احذف المعدّة';

  @override
  String gearDeleteConfirm(String name) {
    return 'حذف $name؟ سيُحذف سجل الخيط والصيانة أيضًا.';
  }

  @override
  String get gearSaveFailed => 'تعذّر الحفظ. تحقّق من الاتصال وحاول مجددًا.';

  @override
  String get gearPickDate => 'اختر تاريخًا';

  @override
  String get tripShareTitle => 'شارك هذه الرحلة';

  @override
  String get tripShareCommunity => 'انشر في المجتمع';

  @override
  String get tripShareApps => 'شارك مع الصور';

  @override
  String get tripShareIntro =>
      'منشورات المجتمع نصية فقط حاليًا. تُرسل الصور عبر تطبيق آخر مثل واتساب. لا يُرفق مسارك أبدًا.';

  @override
  String get tripShareNote =>
      'يُنشر هذا النص والمنطقة فقط. يبقى مسارك وصورك وموقعك الدقيق على هذا الهاتف.';

  @override
  String tripShareText(String duration, String distance, String catches) {
    return 'رحلة صيدي: $duration ساعة، $distance، الصيد: $catches.';
  }

  @override
  String get tripLast => 'رحلتك الأخيرة';

  @override
  String get tripAll => 'كل الرحلات';

  @override
  String get tripInterrupted => 'لم تُنهَ هذه الرحلة';

  @override
  String get tripInterruptedBody =>
      'أُغلق Koooi أثناء التسجيل. كل ما سُجّل حتى ذلك الحين محفوظ. تابع، أو احفظ الرحلة كمنتهية.';

  @override
  String get tripResume => 'تابع التسجيل';

  @override
  String get tripFinish => 'احفظها كمنتهية';

  @override
  String get tripGpsWeak => 'إشارة GPS ضعيفة، لا يُسجَّل المسار الآن';

  @override
  String get seaTitle => 'الأمواج والموج المتضخم';

  @override
  String get waveHeight => 'ارتفاع الموج';

  @override
  String forecastElsewhere(String place) {
    return 'موقعك غير متاح. هذه القراءات لـ $place.';
  }

  @override
  String forecastFor(String place) {
    return 'التوقعات لـ $place';
  }

  @override
  String forecastNear(String place) {
    return 'التوقعات بالقرب من $place';
  }

  @override
  String get placeDubai => 'دبي';

  @override
  String get placeKochi => 'كوتشي';

  @override
  String get videoCreate => 'أنشئ قصة فيديو';

  @override
  String get videoTitle => 'قصة فيديو';

  @override
  String get videoTripTitle => 'رحلة صيدي';

  @override
  String get videoMadeWith => 'صُنع باستخدام Koooi';

  @override
  String get videoLoadingMap => 'جارٍ تحميل خريطة مسارك…';

  @override
  String get videoNoMap =>
      'تعذّر تحميل خريطة مسارك. اتصل بالإنترنت وحاول مرة أخرى. رحلتك محفوظة على هذا الهاتف.';

  @override
  String get videoRetry => 'حاول مرة أخرى';

  @override
  String get videoTooShort =>
      'هذه الرحلة قصيرة جدًا لإنشاء فيديو. تُستبعد دائمًا المنطقة المحيطة بالبداية والنهاية.';

  @override
  String get videoLength => 'المدة';

  @override
  String get videoPhotos => 'الصور في الفيديو';

  @override
  String get videoPrivacy =>
      'يُنشأ الفيديو على هذا الهاتف ولا يُرسل إلا عندما تشاركه. يعرض شكل مسارك والساحل وأوقات صورك، لذا قد يتعرف الناس على المنطقة. تُستبعد أول وآخر 300 متر وأسماء الأماكن والإحداثيات.';

  @override
  String get videoMake => 'أنشئ الفيديو وشاركه';

  @override
  String get videoShareAgain => 'شارك الفيديو';

  @override
  String get videoFailed =>
      'تعذّر إنشاء الفيديو. تأكد من وجود مساحة خالية في الهاتف وحاول مرة أخرى.';

  @override
  String get videoPreview => 'معاينة الفيديو. انقر للتشغيل أو الإيقاف المؤقت.';

  @override
  String videoSeconds(String seconds) {
    return '$seconds ث';
  }

  @override
  String videoPhotosFit(String count) {
    return 'انقر على صورة لاستبعادها. تتسع هذه المدة لعدد $count، الصيد أولًا، موزعة على الرحلة.';
  }

  @override
  String videoMaking(String percent) {
    return 'جارٍ إنشاء الفيديو: $percent. أبقِ Koooi مفتوحًا.';
  }

  @override
  String get pushOpen => 'فتح';

  @override
  String inboxUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إشعارات غير مقروءة',
      one: 'إشعار واحد غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String inboxTideWindow(String start, String end) {
    return 'وقت جيد للصيد غدًا، من $start إلى $end: يتغيّر المد بينما تبقى الرياح والأمواج هادئة.';
  }

  @override
  String inboxGearLine(String gear) {
    return 'خيط $gear';
  }

  @override
  String inboxGearDue(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهام للمعدات تحتاج إلى اهتمام: $names',
      one: 'مهمة واحدة للمعدات تحتاج إلى اهتمام: $names',
    );
    return '$_temp0';
  }

  @override
  String inboxEventTomorrow(String club, String time) {
    return '$club: فعالية غدًا الساعة $time.';
  }

  @override
  String get inboxEventTomorrowAny => 'تبدأ فعالية للنادي غدًا.';

  @override
  String inboxAdvisoryDanger(String title) {
    return 'تحذير سلامة: $title';
  }

  @override
  String inboxAdvisoryCaution(String title) {
    return 'تنبيه سلامة: $title';
  }

  @override
  String get inboxPushNote =>
      'هذه المفاتيح تحدد أيضًا ما يصل إلى هذا الهاتف كإشعار.';

  @override
  String get inboxPrefTides => 'أوقات جيدة للصيد (في المساء السابق)';

  @override
  String get inboxPrefGear => 'صيانة المعدات المستحقة';

  @override
  String get inboxPrefClubs => 'فعاليات النادي (قبلها بيوم)';

  @override
  String get inboxPrefAdvisories => 'تنبيهات السلامة لمنطقتي';

  @override
  String get diaryCollection => 'المجموعة';

  @override
  String collectionProgress(int caught, int total) {
    return 'صدت $caught من أصل $total نوعًا';
  }

  @override
  String get collectionEverywhere => 'كل الأماكن';

  @override
  String get collectionAll => 'الكل';

  @override
  String get collectionCaught => 'تم صيدها';

  @override
  String get collectionNotCaught => 'لم تُصَد بعد';

  @override
  String get collectionSearch => 'ابحث عن سمكة';

  @override
  String get collectionNoMatch => 'لا توجد أسماك مطابقة.';

  @override
  String collectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عدد مرات الصيد: $count',
      one: 'صيد واحد',
    );
    return '$_temp0';
  }

  @override
  String collectionNoPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عدد الصيد بلا مكان: $count، ويُحتسب ضمن كل الأماكن فقط.',
      one: 'يوجد صيد واحد بلا مكان، لذا يُحتسب ضمن كل الأماكن فقط.',
    );
    return '$_temp0';
  }

  @override
  String get collectionFirst => 'أول صيد';

  @override
  String get collectionLatest => 'آخر صيد';

  @override
  String get collectionLongest => 'الأطول';

  @override
  String get collectionHeaviest => 'الأثقل';

  @override
  String get collectionLivesIn => 'تعيش في';

  @override
  String get collectionRelease => 'هذه السمكة تحت ضغط. يرجى إطلاقها.';

  @override
  String get collectionSaved => 'غير متصل. هذه مجموعتك كما كانت عند آخر تحميل.';

  @override
  String get collectionFailed => 'تعذّر تحميل مجموعتك';

  @override
  String get collectionFailedBody => 'تحقق من الاتصال ثم حاول مرة أخرى.';

  @override
  String get collectionSignIn => 'سجّل الدخول لبدء مجموعة أسماكك';

  @override
  String get collectionSignInBody =>
      'كل نوع تصيده يملأ بطاقة. لا يراها أحد غيرك.';

  @override
  String get recordsTitle => 'أرقامك القياسية';

  @override
  String get recordsOwn => 'حسب القياسات التي أدخلتها بنفسك.';

  @override
  String get recordsEmpty =>
      'أضف الطول أو الوزن عند تسجيل سمكة، وستظهر أرقامك القياسية هنا.';

  @override
  String get recordsWaiting => 'يوجد صيد جديد من هذا النوع بانتظار المزامنة.';

  @override
  String get recordsSaved => 'غير متصل. هذه أرقامك كما كانت عند آخر تحميل.';

  @override
  String get recordsFailed => 'تعذّر تحميل أرقامك القياسية.';

  @override
  String get recordsNotOnPhone =>
      'هذا الصيد ليس على هذا الهاتف بعد. زامن يومياتك لتراه.';
}
