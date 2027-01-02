// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Koooi';

  @override
  String get tabToday => 'आज';

  @override
  String get tabMap => 'नक्शा';

  @override
  String get tabLogCatch => 'मछली दर्ज करें';

  @override
  String get tabCommunity => 'समुदाय';

  @override
  String get tabShops => 'दुकानें';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get comingSoonBody => 'Koooi का यह हिस्सा अभी बन रहा है।';

  @override
  String get language => 'भाषा';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageArabic => 'العربية';

  @override
  String get account => 'खाता';

  @override
  String get accountTitle => 'आपका खाता';

  @override
  String get signInTitle => 'साइन इन करें';

  @override
  String get signInIntro =>
      'हम आपको एक कोड ईमेल करेंगे। Koooi पर नए हैं? वही कोड आपका खाता बना देगा।';

  @override
  String get emailLabel => 'ईमेल पता';

  @override
  String get sendCode => 'कोड भेजें';

  @override
  String codeSentTo(String email) {
    return 'हमने $email पर एक कोड भेजा है। यह एक घंटे में समाप्त हो जाएगा।';
  }

  @override
  String get codeLabel => 'कोड';

  @override
  String get verifyCode => 'साइन इन';

  @override
  String get useDifferentEmail => 'दूसरा ईमेल इस्तेमाल करें';

  @override
  String get signInUnavailable =>
      'साइन इन अभी उपलब्ध नहीं है। हम अभी खाते तैयार कर रहे हैं।';

  @override
  String get continueWithGoogle => 'Google के साथ जारी रखें';

  @override
  String get signInOr => 'या';

  @override
  String get errorGoogle => 'Google साइन इन पूरा नहीं हुआ। फिर कोशिश करें।';

  @override
  String get setupTitle => 'अपनी प्रोफ़ाइल सेट करें';

  @override
  String get setupIntro =>
      'अपने बारे में थोड़ा बताएँ। आप इसे बाद में बदल सकते हैं।';

  @override
  String get displayName => 'प्रदर्शन नाम';

  @override
  String get homeLocation => 'घर का स्थान';

  @override
  String get homeFromHere => 'आपकी मौजूदा लोकेशन से। बदलने के लिए टैप करें।';

  @override
  String get homePrivacy =>
      'दुनिया का कोई भी शहर। केवल शहर सहेजा जाता है, आपकी सटीक स्थिति कभी नहीं।';

  @override
  String get homeUseHere => 'मेरी मौजूदा लोकेशन इस्तेमाल करें';

  @override
  String get homeSearch => 'कस्बा या शहर खोजें';

  @override
  String get homeSearchHint => 'कस्बा, शहर या इलाका';

  @override
  String get homeSearchNone =>
      'कोई जगह नहीं मिली। वर्तनी जाँचें या पास का शहर खोजें।';

  @override
  String get homeSearchFailed => 'खोज अभी काम नहीं कर रही। फिर कोशिश करें।';

  @override
  String get homeLocationOff =>
      'Koooi के लिए लोकेशन बंद है। फ़ोन की सेटिंग में चालू करें या नीचे खोजें।';

  @override
  String get homeHereFailed =>
      'आप जिस शहर में हैं वह नहीं मिला। उसे नीचे खोजें।';

  @override
  String get homeOpenSettings => 'सेटिंग खोलें';

  @override
  String get appLanguage => 'ऐप की भाषा';

  @override
  String get acceptTerms =>
      'मैं उपयोग की शर्तें और गोपनीयता सूचना स्वीकार करता/करती हूँ।';

  @override
  String get confirmAdult =>
      'मैं पुष्टि करता/करती हूँ कि मेरी उम्र 18 वर्ष या अधिक है।';

  @override
  String get save => 'सहेजें';

  @override
  String get saved => 'सहेजा गया।';

  @override
  String signedInAs(String email) {
    return '$email के रूप में साइन इन';
  }

  @override
  String get signOut => 'साइन आउट';

  @override
  String get profilePrivate =>
      'आपकी प्रोफ़ाइल निजी है। केवल आप इसे देख सकते हैं।';

  @override
  String get welcomeHeadline => 'हर यात्रा में बेहतर मछली पकड़ें';

  @override
  String get welcomeTagline =>
      'जानें आपने कौन सी मछली पकड़ी और मछली कब काटती है, और हर यात्रा की निजी डायरी रखें।';

  @override
  String get exploreAsGuest => 'मेहमान के रूप में देखें';

  @override
  String get groupProfile => 'प्रोफ़ाइल';

  @override
  String get groupMore => 'और';

  @override
  String get privateProfileShort => 'निजी प्रोफ़ाइल';

  @override
  String get signInToLog => 'अपनी पकड़ दर्ज करने के लिए साइन इन करें';

  @override
  String get signInToLogBody =>
      'आपकी पकड़ डायरी निजी है और आपके खाते में सहेजी जाती है।';

  @override
  String get signInToCommunity => 'समुदाय से जुड़ने के लिए साइन इन करें';

  @override
  String get signInToCommunityBody =>
      'पास के मछुआरों की पोस्ट देखें, अपनी पकड़ साझा करें और दूसरों को फ़ॉलो करें।';

  @override
  String get errorInvalidEmail => 'मान्य ईमेल पता दर्ज करें।';

  @override
  String get errorInvalidCode =>
      'कोड गलत है या समाप्त हो गया है। नया ईमेल देखकर फिर कोशिश करें।';

  @override
  String get errorTooMany => 'बहुत अधिक प्रयास। कुछ मिनट बाद फिर कोशिश करें।';

  @override
  String get errorNameRequired => 'प्रदर्शन नाम दर्ज करें (60 अक्षरों तक)।';

  @override
  String get errorHomeRequired => 'अपने घर का स्थान चुनें।';

  @override
  String get errorTermsRequired =>
      'कृपया उपयोग की शर्तें और गोपनीयता सूचना स्वीकार करें।';

  @override
  String get errorAdultRequired =>
      'कृपया पुष्टि करें कि आपकी उम्र 18 वर्ष या अधिक है।';

  @override
  String get errorGeneric => 'कुछ गलत हो गया। फिर कोशिश करें।';

  @override
  String get sampleData => 'नमूना डेटा';

  @override
  String get prototypeNotice =>
      'प्रोटोटाइप: यहाँ सब कुछ नमूना डेटा है। आपके खाते में कुछ भी सेव नहीं होता।';

  @override
  String get habitatFreshwater => 'मीठा पानी';

  @override
  String get habitatBrackish => 'खारा-मीठा पानी';

  @override
  String get habitatMarine => 'समुद्री';

  @override
  String get waterBackwater => 'बैकवाटर';

  @override
  String get waterRiver => 'नदी';

  @override
  String get waterSea => 'समुद्र';

  @override
  String get waterReservoir => 'जलाशय';

  @override
  String get waterPond => 'तालाब या नहर';

  @override
  String get moonNew => 'अमावस्या';

  @override
  String get moonWaxingCrescent => 'बढ़ता अर्धचंद्र';

  @override
  String get moonFirstQuarter => 'शुक्ल अष्टमी';

  @override
  String get moonWaxingGibbous => 'बढ़ता चंद्रमा';

  @override
  String get moonFull => 'पूर्णिमा';

  @override
  String get moonWaningGibbous => 'घटता चंद्रमा';

  @override
  String get moonLastQuarter => 'कृष्ण अष्टमी';

  @override
  String get moonWaningCrescent => 'घटता अर्धचंद्र';

  @override
  String get advisoryLabel => 'चेतावनी';

  @override
  String advisorySource(String source, String date) {
    return 'स्रोत: $source · $date तक';
  }

  @override
  String get moonCardTitle => 'चंद्रमा और भोजन का समय';

  @override
  String moonLit(String percent) {
    return '$percent प्रकाशित';
  }

  @override
  String get windowMajor => 'मुख्य';

  @override
  String get windowMinor => 'गौण';

  @override
  String get windowNow => 'अभी';

  @override
  String get nextWindowTitle => 'अगला भोजन समय';

  @override
  String get windowOnNowTitle => 'अभी भोजन समय';

  @override
  String windowStartsAt(String time) {
    return '$time बजे शुरू';
  }

  @override
  String windowUntil(String time) {
    return '$time तक';
  }

  @override
  String get moonApproximate =>
      'आपकी जगह के लिए समय, आपके फ़ोन पर निकाले गए। योजना के लिए सुझाव, पकड़ का पूर्वानुमान नहीं।';

  @override
  String get weatherCardTitle => 'मौसम';

  @override
  String weatherWind(String speed, String direction) {
    return 'हवा $speed कि.मी./घंटा $direction';
  }

  @override
  String weatherRain(String percent) {
    return 'बारिश की संभावना $percent';
  }

  @override
  String get weatherPartlyCloudy => 'आंशिक रूप से बादल';

  @override
  String updatedMinutesAgo(int minutes) {
    return '$minutes मिनट पहले अपडेट';
  }

  @override
  String get staleWarning => 'पुराना हो सकता है। जाने से पहले दोबारा देखें।';

  @override
  String get tideCardTitle => 'ज्वार-भाटा';

  @override
  String get tideHigh => 'ज्वार';

  @override
  String get tideLow => 'भाटा';

  @override
  String tideStation(String name) {
    return 'स्टेशन: $name';
  }

  @override
  String get rangeNote =>
      'हवा और लहरें कई पूर्वानुमानों में सबसे कम से सबसे ज़्यादा तक दिखाई गई हैं। सबसे ज़्यादा के हिसाब से तैयारी करें; समुद्र इससे भी ज़्यादा उग्र हो सकता है।';

  @override
  String get tideUnavailable => 'इस जगह के लिए ज्वार डेटा उपलब्ध नहीं है।';

  @override
  String get savedSpots => 'आपकी जगहें';

  @override
  String get privateSpot => 'निजी';

  @override
  String get logCatchCta => 'पकड़ दर्ज करें';

  @override
  String nearDistrict(String district) {
    return '$district के पास';
  }

  @override
  String get nearYou => 'आपके पास';

  @override
  String get locationFinding => 'आपकी जगह ढूँढ रहे हैं…';

  @override
  String get locationNotFound => 'स्थान नहीं मिला · फिर कोशिश के लिए टैप करें';

  @override
  String get locationOffTap => 'लोकेशन बंद है · अनुमति देने के लिए टैप करें';

  @override
  String get diary => 'डायरी';

  @override
  String get mapSearchHint => 'जगहें मलयालम या अंग्रेज़ी में खोजें';

  @override
  String get filterAll => 'सभी';

  @override
  String get layerShops => 'पास की दुकानें';

  @override
  String get mapNoResults => 'कोई जगह नहीं मिली। दूसरा नाम या फ़िल्टर आज़माएँ।';

  @override
  String get mapShowList => 'सूची दिखाएँ';

  @override
  String get mapShowMap => 'नक्शा दिखाएँ';

  @override
  String get mapSampleNote => 'नमूना रूपरेखा नक्शा। असली नक्शा अगले चरण में।';

  @override
  String get openSpot => 'जगह खोलें';

  @override
  String get spotAccess => 'पहुँच';

  @override
  String spotSource(String source, String date) {
    return 'स्रोत: $source · $date को जाँचा';
  }

  @override
  String get spotRecentCatches => 'यहाँ हाल की सार्वजनिक पकड़';

  @override
  String get spotNoCatches => 'अभी तक कोई सार्वजनिक पकड़ नहीं।';

  @override
  String get spotSave => 'निजी रूप से सेव करें';

  @override
  String get spotSaved => 'आपकी निजी जगहों में सेव किया';

  @override
  String get spotSuggestCorrection => 'सुधार सुझाएँ';

  @override
  String get correctionSent =>
      'धन्यवाद। पूरे ऐप में यह हमारी टीम के पास समीक्षा के लिए जाएगा।';

  @override
  String get spotPrivateNote =>
      'यह जगह केवल आप देख सकते हैं। इसका सटीक स्थान कभी साझा नहीं होता।';

  @override
  String get spotLocalityNote =>
      'सार्वजनिक जगहें इलाके के स्तर पर दिखाई जाती हैं।';

  @override
  String get spotShopNearby => 'पास में मछली पकड़ने की दुकान';

  @override
  String get spotNotFound => 'यह जगह उपलब्ध नहीं है।';

  @override
  String get released => 'छोड़ दी';

  @override
  String get logStepPhoto => 'फ़ोटो जोड़ें';

  @override
  String get logTakePhoto => 'फ़ोटो लें';

  @override
  String get logChooseGallery => 'गैलरी से चुनें';

  @override
  String get logNoPhoto => 'बिना फ़ोटो के दर्ज करें';

  @override
  String get logPhotoSampleNote =>
      'आपकी फ़ोटो आपके फ़ोन और डायरी में निजी रहती है। मछली के सुझाव अभी नमूने हैं।';

  @override
  String get logPhotoAiNote =>
      'आपकी फ़ोटो आपकी डायरी में निजी रहती है। मछली का सुझाव देने के लिए इसे एक AI सेवा को भेजा जाता है।';

  @override
  String get fishIdOff =>
      'मछली के सुझाव अभी उपलब्ध नहीं हैं। प्रजाति खुद चुनें।';

  @override
  String get fishIdQuota => 'आज के मछली सुझाव पूरे हो गए। प्रजाति खुद चुनें।';

  @override
  String get fishIdFailed =>
      'फ़ोटो की जाँच नहीं हो सकी। प्रजाति खुद चुनें, या फिर से शुरू करें।';

  @override
  String get fishIdNone =>
      'हमारी मछली सूची में कोई मेल नहीं मिला। प्रजाति खुद चुनें।';

  @override
  String get logPhotoFailed =>
      'कैमरा या फ़ोटो नहीं खुल सके। ऐप की अनुमतियाँ जाँचें।';

  @override
  String get logIdentifying => 'आपकी फ़ोटो देखी जा रही है…';

  @override
  String get logSuggestions => 'यह कौन सी मछली है?';

  @override
  String get logAiDisclaimer =>
      'ये केवल सुझाव हैं, फ़ैसला नहीं। प्रजाति आप चुनें।';

  @override
  String logConfidence(String percent) {
    return '$percent मेल';
  }

  @override
  String get logNoneOfThese => 'इनमें से कोई नहीं, मैं चुनूँगा';

  @override
  String get logPickSpecies => 'प्रजाति चुनें';

  @override
  String get logUnknownSpecies => 'मुझे नहीं पता';

  @override
  String get suggestSpeciesTitle => 'मछली सुझाएँ';

  @override
  String get suggestSpeciesHint => 'सूची में नहीं है? हमारे क्यूरेटर को बताएँ।';

  @override
  String get suggestSpeciesName => 'मछली का नाम';

  @override
  String get suggestSpeciesSend => 'भेजें';

  @override
  String get suggestSpeciesThanks => 'धन्यवाद। एक क्यूरेटर इसकी समीक्षा करेगा।';

  @override
  String get logDetails => 'पकड़ का विवरण';

  @override
  String get logChange => 'बदलें';

  @override
  String get logWhen => 'कब';

  @override
  String get logWhere => 'कहाँ';

  @override
  String get logWeightKg => 'वज़न (कि.ग्रा.)';

  @override
  String get logLengthCm => 'लंबाई (से.मी.)';

  @override
  String get logBait => 'चारा या ल्यूर';

  @override
  String get logNote => 'कहानी या नोट';

  @override
  String get logReleased => 'मैंने यह मछली छोड़ दी';

  @override
  String get logKeepPrivate => 'निजी रखें';

  @override
  String get logKeepPrivateHelp =>
      'केवल आप देखेंगे। बाद में सुरक्षित कार्ड साझा कर सकते हैं।';

  @override
  String get logSaveDraft => 'डायरी में सेव करें';

  @override
  String get logSavedOnPhone =>
      'इस फ़ोन पर सेव हुआ। खाते चालू होने पर सिंक होगा।';

  @override
  String get logInvalidNumber => 'संख्या दर्ज करें, जैसे 1.5';

  @override
  String get logStartOver => 'फिर से शुरू करें';

  @override
  String get unknownSpecies => 'अज्ञात मछली';

  @override
  String get diaryCatches => 'पकड़';

  @override
  String get diaryAnalytics => 'विश्लेषण';

  @override
  String get diaryOnThisPhone => 'इस फ़ोन पर';

  @override
  String get liveConditionsTitle => 'अभी की स्थिति';

  @override
  String get liveAir => 'हवा का तापमान';

  @override
  String get liveWind => 'हवा';

  @override
  String get liveRain => 'बारिश की संभावना';

  @override
  String get liveWaves => 'लहरें';

  @override
  String get liveSea => 'समुद्र';

  @override
  String get liveSunrise => 'सूर्योदय';

  @override
  String get liveSunset => 'सूर्यास्त';

  @override
  String get mapSaveSpotTitle => 'यह जगह सेव करें';

  @override
  String get mapSpotName => 'जगह का नाम';

  @override
  String get mapSpotPrivateNote => 'निजी। सटीक जगह केवल आप देख सकते हैं।';

  @override
  String get mapSaveSpot => 'जगह सेव करें';

  @override
  String get mapSpotSaved => 'जगह सेव हुई।';

  @override
  String get mapMyLocation => 'मेरी लोकेशन';

  @override
  String get mapSpotNotSaved =>
      'जगह सेव नहीं हुई। ऑनलाइन होने पर दोबारा कोशिश करें।';

  @override
  String get mapSignInToSave => 'अपनी जगहें सेव करने के लिए साइन इन करें।';

  @override
  String get logSavedSyncing =>
      'सेव हुआ। ऑनलाइन होने पर आपकी पकड़ आपके खाते में सिंक होगी।';

  @override
  String get logNoSpot => 'कोई सेव जगह नहीं';

  @override
  String get logUseArea => 'मेरा मोटा इलाका इस्तेमाल करें';

  @override
  String get logUseAreaHelp =>
      'लगभग 11 किमी तक गोल किया गया, सिर्फ़ ज़िला पता करने के लिए। आपकी सटीक जगह इसी फ़ोन में रहती है।';

  @override
  String get logSaveCatch => 'पकड़ सेव करें';

  @override
  String get diarySynced => 'सिंक हुआ';

  @override
  String get diaryWaitingToSync => 'सिंक की प्रतीक्षा';

  @override
  String get diarySyncNow => 'अभी सिंक करें';

  @override
  String get diarySyncOffline => 'ऑफ़लाइन। बाद में सिंक होगा';

  @override
  String get diaryEmptySignedIn =>
      'अभी कोई पकड़ नहीं। अपनी पहली पकड़ दर्ज करें, वह यहाँ दिखेगी।';

  @override
  String get diaryEmpty => 'अभी कोई पकड़ नहीं। पहली दर्ज करें!';

  @override
  String get diaryDeleteDraft => 'यह ड्राफ़्ट हटाएँ?';

  @override
  String get diaryDeleteBody =>
      'यह केवल इस फ़ोन पर है, इसलिए वापस नहीं मिलेगा।';

  @override
  String get delete => 'हटाएँ';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get share => 'साझा करें';

  @override
  String get statCatches => 'पकड़';

  @override
  String get statSpecies => 'प्रजातियाँ';

  @override
  String get statReleased => 'छोड़ी गईं';

  @override
  String get statBySpecies => 'प्रजाति के अनुसार';

  @override
  String get statByMoon => 'चंद्र कला के अनुसार';

  @override
  String get statPersonalBests => 'व्यक्तिगत सर्वश्रेष्ठ';

  @override
  String get statByTime => 'दिन के समय के अनुसार';

  @override
  String get statBySpot => 'जगह के अनुसार';

  @override
  String get timeDawn => 'भोर (4–8 बजे)';

  @override
  String get timeDay => 'दिन (8–4 बजे)';

  @override
  String get timeDusk => 'शाम (4–8 बजे)';

  @override
  String get timeNight => 'रात (8–4 बजे)';

  @override
  String statZeroTrips(int count) {
    return 'बिना पकड़ वाली $count यात्राएँ भी गिनी गई हैं।';
  }

  @override
  String get shareTitle => 'साझा पूर्वावलोकन';

  @override
  String get shareWhatPublic => 'क्या सार्वजनिक होगा';

  @override
  String get sharePublicPhoto => 'फ़ोटो, प्रजाति और तारीख';

  @override
  String sharePublicDistrict(String district) {
    return 'केवल ज़िला: $district';
  }

  @override
  String get sharePrivateSpot => 'सटीक जगह और GPS निजी रहेंगे';

  @override
  String get sharePrivateNotes => 'आपके नोट निजी रहेंगे';

  @override
  String get shareMapBlurred => 'नक्शा ज़िले तक धुंधला';

  @override
  String get shareCopyCaption => 'कैप्शन कॉपी करें';

  @override
  String get shareCaptionCopied => 'कैप्शन कॉपी हुआ';

  @override
  String shareCaption(String species, String district, String date) {
    return '$date को $district में पकड़ी गई $species। Koooi पर दर्ज।';
  }

  @override
  String get sharePublish => 'समुदाय में प्रकाशित करें';

  @override
  String get sharePublishPrototype => 'प्रोटोटाइप: कुछ भी प्रकाशित नहीं हुआ।';

  @override
  String get shareNeedsSync =>
      'इस पकड़ के सिंक होने तक रुकें, फिर दोबारा कोशिश करें।';

  @override
  String get sharePublicDistrictAuto => 'केवल ज़िला, Koooi द्वारा तय';

  @override
  String get sharePublicSpecies => 'प्रजाति, दिन और आकार';

  @override
  String get feedAll => 'सभी';

  @override
  String get feedNearMe => 'मेरे पास';

  @override
  String get feedCatches => 'पकड़';

  @override
  String get feedQuestions => 'सवाल';

  @override
  String get clubsAndEvents => 'क्लब और आयोजन';

  @override
  String get postReact => 'पसंद';

  @override
  String postComments(int count) {
    return '$count टिप्पणियाँ';
  }

  @override
  String get postReport => 'रिपोर्ट करें';

  @override
  String postBlock(String name) {
    return '$name को ब्लॉक करें';
  }

  @override
  String get postReportTitle => 'आप इसे क्यों रिपोर्ट कर रहे हैं?';

  @override
  String get reportSpam => 'स्पैम या बिक्री';

  @override
  String get reportUnsafe => 'असुरक्षित या अवैध मछली पकड़ना';

  @override
  String get reportAbuse => 'दुर्व्यवहार या उत्पीड़न';

  @override
  String get reportSent =>
      'धन्यवाद। पूरे ऐप में मॉडरेटर रिपोर्ट की समीक्षा करते हैं।';

  @override
  String blockedUser(String name) {
    return 'अब आपको $name की पोस्ट नहीं दिखेंगी।';
  }

  @override
  String get undo => 'पूर्ववत करें';

  @override
  String get newPost => 'नई पोस्ट';

  @override
  String get newPostHint => 'कहानी साझा करें या सवाल पूछें';

  @override
  String get postAction => 'पोस्ट करें';

  @override
  String get postPrototype => 'प्रोटोटाइप: कुछ भी पोस्ट नहीं हुआ।';

  @override
  String get feedEmpty => 'यहाँ अभी कोई पोस्ट नहीं।';

  @override
  String eventEntries(int count) {
    return '$count प्रविष्टियाँ';
  }

  @override
  String get eventRules => 'नियम';

  @override
  String get eventEnter => 'इस आयोजन में भाग लें';

  @override
  String get eventEnterPrototype =>
      'प्रोटोटाइप: क्लब खातों के साथ प्रविष्टियाँ खुलेंगी।';

  @override
  String eventOrganiser(String club) {
    return 'आयोजक: $club';
  }

  @override
  String get shopsVerified => 'सत्यापित दुकान';

  @override
  String get shopsPending => 'सत्यापन लंबित';

  @override
  String get shopsOffers => 'ऑफ़र';

  @override
  String get shopsList => 'दुकानें';

  @override
  String shopHours(String hours) {
    return 'खुला $hours';
  }

  @override
  String get offerSponsored => 'प्रायोजित';

  @override
  String offerValidUntil(String date) {
    return '$date तक मान्य';
  }

  @override
  String get offerExpired => 'समाप्त';

  @override
  String get offerTerms => 'शर्तें';

  @override
  String get offerClaim => 'ऑफ़र लें';

  @override
  String get offerShowAtCounter =>
      'यह कोड काउंटर पर दिखाएँ। दुकान इसे एक बार पुष्टि करेगी।';

  @override
  String get offerSampleCode => 'नमूना कोड। यह दुकानों में काम नहीं करेगा।';

  @override
  String get offerNotFound => 'यह ऑफ़र उपलब्ध नहीं है।';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get settingsColourTheme => 'रंग थीम';

  @override
  String get settingsColourThemeHint =>
      'अपने पसंदीदा रंग चुनें। इस डिवाइस पर सेव होंगे।';

  @override
  String get settingsDefaultTag => 'डिफ़ॉल्ट';

  @override
  String get themeOcean => 'समुद्री नीला और धूप';

  @override
  String get themeElectric => 'इलेक्ट्रिक नीला और मूंगा';

  @override
  String get themeIndigo => 'नील और गुलाबी';

  @override
  String get themeNavy => 'नेवी नीला और लाइम';

  @override
  String get themePremium => 'ओशन प्रीमियम (गहरा समुद्र और एम्बर)';

  @override
  String get liveHighTide => 'ज्वार';

  @override
  String get liveLowTide => 'भाटा';

  @override
  String get liveTideNote =>
      'ज्वार का समय एक पूर्वानुमान मॉडल है, आधिकारिक ज्वार तालिका नहीं।';

  @override
  String advisoryFor(String region) {
    return '$region के लिए सूचना';
  }

  @override
  String get communityPost => 'कम्युनिटी में पोस्ट करें';

  @override
  String get communityPosted => 'कम्युनिटी फ़ीड में पोस्ट किया गया।';

  @override
  String get communityOff => 'कम्युनिटी पोस्ट अभी खुली नहीं हैं।';

  @override
  String get communityNeedsDistrict =>
      'इस कैच की अभी कोई जगह नहीं है। एक जगह जोड़ें, फिर दोबारा कोशिश करें।';

  @override
  String get communityAnonymous => 'मछुआरा';

  @override
  String get communityBlockAuthor => 'इस व्यक्ति को ब्लॉक करें';

  @override
  String get communityBlocked =>
      'ब्लॉक किया गया। अब आपको उनकी पोस्ट नहीं दिखेंगी।';

  @override
  String get communityCommentHint => 'टिप्पणी लिखें';

  @override
  String get communityCommentSend => 'भेजें';

  @override
  String get communityComments => 'टिप्पणियाँ';

  @override
  String get communityDistrict => 'ज़िला';

  @override
  String get communityFollow => 'फ़ॉलो करें';

  @override
  String get communityFollowed => 'फ़ॉलो कर रहे हैं';

  @override
  String get communityNoComments => 'अभी कोई टिप्पणी नहीं।';

  @override
  String get communityReported => 'धन्यवाद। एक मॉडरेटर इसे देखेगा।';

  @override
  String get communityStoryPosted => 'आपकी कहानी पोस्ट हो गई।';

  @override
  String get communityUnfollow => 'अनफ़ॉलो करें';

  @override
  String get communityUnfollowed => 'अनफ़ॉलो किया';

  @override
  String get feedFollowing => 'फ़ॉलो किए गए';

  @override
  String get feedStories => 'कहानियाँ';

  @override
  String get reportOther => 'कुछ और';

  @override
  String get reportPrivateInfo => 'निजी जानकारी साझा करता है';

  @override
  String get learnTitle => 'सीखें';

  @override
  String get learnEmpty => 'अभी कोई लेख नहीं। जल्द फिर देखें।';

  @override
  String get learnFallback =>
      'अभी आपकी भाषा में नहीं है, इसलिए अंग्रेज़ी में दिखाया गया है।';

  @override
  String get inboxTitle => 'सूचनाएँ';

  @override
  String get inboxEmpty =>
      'कुछ नया नहीं। कोई टिप्पणी, लाइक या फ़ॉलो करे तो हम बताएँगे।';

  @override
  String get inboxMarkAll => 'सभी को पढ़ा हुआ मानें';

  @override
  String get inboxComment => 'किसी ने आपकी पोस्ट पर टिप्पणी की।';

  @override
  String inboxLike(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोगों ने आपकी पोस्ट लाइक की।',
      one: 'किसी ने आपकी पोस्ट लाइक की।',
    );
    return '$_temp0';
  }

  @override
  String get inboxFollow => 'किसी ने आपको फ़ॉलो करना शुरू किया।';

  @override
  String get inboxRemoved =>
      'एक मॉडरेटर ने आपकी पोस्ट की गई सामग्री हटा दी। कारण देखने या अपील करने के लिए टैप करें।';

  @override
  String get removalsTitle => 'मॉडरेटर द्वारा हटाया गया';

  @override
  String get removalsIntro =>
      'ये पोस्ट या टिप्पणियाँ हटा दी गईं। आप हर एक पर 30 दिनों के भीतर एक बार अपील कर सकते हैं। कोई दूसरा मॉडरेटर इसकी समीक्षा करेगा।';

  @override
  String get removalsEmpty => 'आपकी कोई सामग्री नहीं हटाई गई है।';

  @override
  String removalReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String get appealLabel => 'इसे वापस क्यों आना चाहिए?';

  @override
  String get appealButton => 'अपील भेजें';

  @override
  String get appealSent => 'अपील भेज दी गई। फ़ैसला यहाँ दिखेगा।';

  @override
  String get appealFailed => 'अपील नहीं भेजी जा सकी। कम से कम 10 अक्षर लिखें।';

  @override
  String get appealOpen => 'अपील की समीक्षा हो रही है';

  @override
  String get exportData => 'मेरा डेटा डाउनलोड करें';

  @override
  String get exportDataSubtitle =>
      'Koooi के पास आपके बारे में जो कुछ है, एक फ़ाइल में';

  @override
  String get inboxAppealUpheld => 'आपकी अपील की समीक्षा हुई। हटाना बरकरार है।';

  @override
  String get inboxAppealOverturned =>
      'आपकी अपील स्वीकार हुई। आपकी पोस्ट फिर से दिख रही है।';

  @override
  String get inboxSettings => 'किन बातों की सूचना दें';

  @override
  String get inboxPrefSocial => 'टिप्पणियाँ, लाइक और फ़ॉलो';

  @override
  String get inboxPrefModeration => 'मेरी पोस्ट पर मॉडरेशन के फ़ैसले';

  @override
  String get inboxTicketReply =>
      'Koooi सहायता ने आपके सवाल का जवाब दिया। पढ़ने के लिए टैप करें।';

  @override
  String get supportTitle => 'मदद और सहायता';

  @override
  String get supportIntro =>
      'Koooi के बारे में कुछ भी पूछें। हम यहीं जवाब देंगे और सूचनाओं में बताएँगे।';

  @override
  String get supportNew => 'मदद माँगें';

  @override
  String get supportCategory => 'विषय';

  @override
  String get supportSubject => 'शीर्षक';

  @override
  String get supportMessage => 'संदेश';

  @override
  String get supportPrivacyNote =>
      'पासवर्ड या मछली पकड़ने की सटीक जगह साझा न करें। हमारी सहायता टीम केवल आपका प्रदर्शित नाम देखती है।';

  @override
  String get supportSend => 'भेजें';

  @override
  String get supportReply => 'जवाब जोड़ें';

  @override
  String get supportClose => 'यह टिकट बंद करें';

  @override
  String get supportFromYou => 'आप';

  @override
  String get supportFromStaff => 'Koooi सहायता';

  @override
  String get supportFormError => 'कृपया शीर्षक और संदेश भरें।';

  @override
  String get supportLimit =>
      'आज आपने कई टिकट खोले हैं। कृपया किसी मौजूदा टिकट में जोड़ें।';

  @override
  String get supportEmpty => 'आपने अभी तक कुछ नहीं पूछा है।';

  @override
  String get supportNotFound => 'यह टिकट उपलब्ध नहीं है।';

  @override
  String get supportOpenFailed =>
      'भेजा नहीं जा सका। विषय (3 से 120 अक्षर) और संदेश जाँचें।';

  @override
  String get supportCatAccount => 'मेरा अकाउंट';

  @override
  String get supportCatAppProblem => 'कुछ काम नहीं कर रहा';

  @override
  String get supportCatSafety => 'सुरक्षा चिंता';

  @override
  String get supportCatPrivacy => 'निजता या मेरा डेटा';

  @override
  String get supportCatOther => 'कुछ और';

  @override
  String get supportStateOpen => 'सहायता की प्रतीक्षा';

  @override
  String get supportStateAnswered => 'जवाब मिला';

  @override
  String get supportStateClosed => 'बंद';

  @override
  String get groupLegal => 'कानूनी';

  @override
  String get legalPrivacy => 'गोपनीयता सूचना';

  @override
  String get legalTerms => 'उपयोग की शर्तें';

  @override
  String get legalCommunity => 'समुदाय के नियम';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountSubtitle =>
      'आपकी डायरी, जगहें और फ़ोटो हमेशा के लिए हटाता है';

  @override
  String get deleteAccountTitle => 'अपना खाता हटाएँ?';

  @override
  String get deleteAccountBody =>
      'यह आपका खाता, डायरी, जगहें, फ़ोटो और शेयर लिंक हमेशा के लिए हटा देगा। इसे वापस नहीं किया जा सकता। पुष्टि के लिए DELETE टाइप करें।';

  @override
  String get deleteAccountTypeHint => 'DELETE टाइप करें';

  @override
  String get deleteAccountConfirm => 'हमेशा के लिए हटाएँ';

  @override
  String get deleteAccountDone => 'आपका खाता हटा दिया गया है।';

  @override
  String get deleteAccountFailed =>
      'हटाया नहीं जा सका। कृपया फिर से कोशिश करें।';

  @override
  String get deleteAccountStaff => 'स्टाफ़ खाते एक व्यवस्थापक बंद करता है।';

  @override
  String get liveNoOffers => 'अभी कोई लाइव ऑफ़र नहीं।';

  @override
  String get liveNoShops => 'अभी कोई सत्यापित दुकान नहीं।';

  @override
  String get myOffersTitle => 'मेरे ऑफ़र';

  @override
  String get myOffersEmpty => 'आपने अभी कोई ऑफ़र क्लेम नहीं किया।';

  @override
  String get claimSignIn => 'ऑफ़र क्लेम करने के लिए साइन इन करें।';

  @override
  String get claimAlready =>
      'आप यह ऑफ़र पहले ही क्लेम कर चुके हैं। \'मेरे ऑफ़र\' में देखें।';

  @override
  String get claimUnavailable => 'यह ऑफ़र अभी क्लेम नहीं हो सकता।';

  @override
  String get claimCodeOnce =>
      'इसे अभी सहेज लें। सुरक्षा के लिए यह दोबारा नहीं दिखेगा, पर \'मेरे ऑफ़र\' से नया कोड ले सकते हैं।';

  @override
  String get claimNewCode => 'नया कोड लें';

  @override
  String get claimCancel => 'क्लेम रद्द करें';

  @override
  String get claimStateClaimed => 'उपयोग के लिए तैयार';

  @override
  String get claimStateRedeemed => 'उपयोग हुआ';

  @override
  String get claimStateExpired => 'समाप्त';

  @override
  String get claimStateCancelled => 'रद्द';

  @override
  String get offerSoldOut => 'सब क्लेम हो गए';

  @override
  String get offerTranslationMissing =>
      'दुकान ने अभी यह ऑफ़र अनुवाद नहीं किया।';

  @override
  String claimUseBy(String date) {
    return '$date तक उपयोग करें';
  }

  @override
  String claimCodeEnds(String hint) {
    return 'कोड का अंत …$hint';
  }

  @override
  String offerPrice(String price) {
    return '₹$price';
  }

  @override
  String offerWasPrice(String price) {
    return 'पहले ₹$price';
  }

  @override
  String get eventsNone => 'अभी कोई खुली प्रतियोगिता नहीं।';

  @override
  String get eventsLoadFailed =>
      'प्रतियोगिताएँ लोड नहीं हो सकीं। फिर कोशिश के लिए नीचे खींचें।';

  @override
  String get eventRegister => 'पंजीकरण करें';

  @override
  String get eventRegistered => 'आप पंजीकृत हैं।';

  @override
  String get eventJoinClub => 'क्लब से जुड़ें';

  @override
  String get eventMembersOnly => 'केवल क्लब सदस्य';

  @override
  String get eventSignIn => 'भाग लेने के लिए साइन इन करें';

  @override
  String get eventNotOpenYet =>
      'प्रतियोगिता शुरू होने पर आप मछलियाँ दर्ज कर सकते हैं।';

  @override
  String get eventClosed => 'प्रविष्टियाँ बंद हैं।';

  @override
  String get eventSubmitTitle => 'एक मछली दर्ज करें';

  @override
  String get eventSubmitHelp =>
      'अपनी डायरी से सिंक हुई एक मछली चुनें। आयोजक प्रजाति, आकार, समय और फ़ोटो देखते हैं, आपकी जगह या चारा कभी नहीं।';

  @override
  String get eventNoCatches =>
      'पहले अपनी डायरी में मछली दर्ज करें। सिंक होने पर यहाँ दिखेगी।';

  @override
  String get eventEntryOk => 'प्रविष्टि भेज दी गई। आयोजक इसकी जाँच करेंगे।';

  @override
  String get eventErrRegister => 'पहले प्रतियोगिता के लिए पंजीकरण करें।';

  @override
  String get eventErrEligible =>
      'यह मछली प्रतियोगिता के नियमों (प्रजाति, जल, वज़न या लंबाई) पर खरी नहीं उतरती।';

  @override
  String get eventErrLimit => 'आपने अपनी सभी प्रविष्टियाँ इस्तेमाल कर ली हैं।';

  @override
  String get eventErrAlready => 'यह मछली पहले ही दर्ज है।';

  @override
  String get eventErrMembers => 'यह प्रतियोगिता केवल क्लब सदस्यों के लिए है।';

  @override
  String get eventErrFailed => 'कुछ गड़बड़ हुई। कृपया फिर कोशिश करें।';

  @override
  String get eventMyEntries => 'आपकी प्रविष्टियाँ';

  @override
  String get eventWithdraw => 'वापस लें';

  @override
  String get eventStatePending => 'जाँच की प्रतीक्षा';

  @override
  String get eventStateAccepted => 'स्वीकृत';

  @override
  String get eventStateRejected => 'अस्वीकृत';

  @override
  String get eventStateWithdrawn => 'वापस ली गई';

  @override
  String get eventResults => 'नतीजे';

  @override
  String get eventYou => 'आप';

  @override
  String get eventAngler => 'मछुआरा';

  @override
  String get eventScoringHeaviest => 'सबसे भारी मछली जीतती है';

  @override
  String get eventScoringLongest => 'सबसे लंबी मछली जीतती है';

  @override
  String get eventScoringCount => 'सबसे ज़्यादा मछलियाँ जीतती हैं';

  @override
  String get eventAnySpecies => 'कोई भी प्रजाति';

  @override
  String get eventAnyWater => 'कोई भी जल';

  @override
  String get waterLake => 'झील';

  @override
  String eventSponsored(String name) {
    return 'प्रायोजक: $name';
  }

  @override
  String eventSubmitUntil(String time) {
    return 'प्रविष्टियाँ $time पर बंद';
  }

  @override
  String eventMaxEntries(int count) {
    return 'प्रति मछुआरा अधिकतम $count प्रविष्टियाँ';
  }

  @override
  String eventGrams(int value) {
    return '$value ग्राम';
  }

  @override
  String eventMm(int value) {
    return '$value मिमी';
  }

  @override
  String get skyMoonrise => 'चंद्रोदय';

  @override
  String get skyMoonset => 'चंद्रास्त';

  @override
  String get skyNone => 'आज नहीं';

  @override
  String get windowOverhead => 'चंद्रमा सिर के ऊपर';

  @override
  String get windowUnderfoot => 'चंद्रमा पैरों के नीचे';

  @override
  String get windowRise => 'चंद्रोदय';

  @override
  String get windowSet => 'चंद्रास्त';

  @override
  String get forecastTitle => 'अगले दिन';

  @override
  String get forecastToday => 'आज';

  @override
  String get weatherClear => 'साफ़';

  @override
  String get weatherCloudy => 'बादल';

  @override
  String get weatherFog => 'कोहरा';

  @override
  String get weatherDrizzle => 'बूंदाबांदी';

  @override
  String get weatherRainy => 'बारिश';

  @override
  String get weatherStorm => 'आंधी-तूफ़ान';

  @override
  String get liveWavePeriod => 'लहर अंतराल';

  @override
  String liveWindFrom(String degrees) {
    return 'हवा की दिशा $degrees°';
  }

  @override
  String get tideChartTitle => 'समुद्र स्तर, अगले दो दिन';

  @override
  String get hourlyTitle => 'घंटे-दर-घंटे';

  @override
  String get hourNow => 'अभी';

  @override
  String get swellTitle => 'स्वेल लहरें';

  @override
  String get swellHeight => 'स्वेल ऊँचाई';

  @override
  String get swellPeriod => 'अंतराल';

  @override
  String swellFrom(String degrees) {
    return 'दिशा $degrees°';
  }

  @override
  String get swellNoData => 'इतने आगे का स्वेल पूर्वानुमान नहीं है';

  @override
  String get tideChartNow => 'अभी';

  @override
  String dataTime(String time) {
    return '$time का पूर्वानुमान डेटा';
  }

  @override
  String officialAdvisories(String source) {
    return 'आधिकारिक समुद्री चेतावनियाँ ($source)';
  }

  @override
  String get officialAdvisoriesNote =>
      'निकलने से पहले हमेशा आधिकारिक चेतावनियाँ देखें। Koooi यह नहीं बताता कि कब सुरक्षित है।';

  @override
  String get accessOpen => 'खुली पहुँच';

  @override
  String get accessPermit => 'अनुमति ज़रूरी';

  @override
  String get accessRestricted => 'प्रतिबंधित';

  @override
  String get accessClosed => 'बंद';

  @override
  String get placeDirections => 'रास्ता';

  @override
  String get publicPlace => 'सार्वजनिक जगह';

  @override
  String get mapWaterType => 'पानी का प्रकार';

  @override
  String get conditionsHere => 'यहाँ की स्थिति';

  @override
  String get conditionsUnavailable => 'लाइव स्थिति अभी उपलब्ध नहीं है।';

  @override
  String get spotDeleteTitle => 'यह जगह हटाएँ?';

  @override
  String get spotDeleteBody => 'यह आपके सभी डिवाइस के नक्शे से हट जाएगी।';

  @override
  String get spotDeleted => 'जगह हटा दी गई।';

  @override
  String get spotDeleteFailed =>
      'हटाया नहीं जा सका। ऑनलाइन होने पर फिर कोशिश करें।';

  @override
  String get ordersProducts => 'सामान';

  @override
  String get ordersMine => 'मेरे ऑर्डर';

  @override
  String get ordersNoProducts => 'अभी रिज़र्व करने के लिए कोई सामान नहीं।';

  @override
  String get ordersPayAtShop =>
      'अभी रिज़र्व करें, लेते समय दुकान पर भुगतान करें। ऐप में कोई भुगतान नहीं।';

  @override
  String get ordersReserve => 'रिज़र्व करें';

  @override
  String get ordersOutOfStock => 'स्टॉक में नहीं';

  @override
  String get ordersQuantity => 'मात्रा';

  @override
  String ordersConfirmTitle(String shop) {
    return '$shop पर रिज़र्व करें?';
  }

  @override
  String ordersConfirmTotal(String amount) {
    return 'दुकान पर देने की कुल राशि: $amount';
  }

  @override
  String get ordersConfirm => 'रिज़र्व करें';

  @override
  String get ordersBack => 'अभी नहीं';

  @override
  String ordersPlaced(String ref) {
    return 'रिज़र्व हो गया। दुकान पर $ref दिखाएँ।';
  }

  @override
  String get ordersSignIn => 'रिज़र्व करने के लिए साइन इन करें।';

  @override
  String get ordersSoldOutNow => 'माफ़ करें, यह अभी खत्म हो गया।';

  @override
  String get ordersEmpty => 'आपने अभी कुछ रिज़र्व नहीं किया है।';

  @override
  String ordersCollectBy(String date) {
    return '$date तक लें';
  }

  @override
  String get ordersCancel => 'रिज़र्वेशन रद्द करें';

  @override
  String get ordersStatePlaced => 'दुकान के जवाब का इंतज़ार';

  @override
  String get ordersStateAccepted => 'दुकान ने स्वीकार किया';

  @override
  String get ordersStateReady => 'लेने के लिए तैयार';

  @override
  String get ordersStateCollected => 'ले लिया';

  @override
  String get ordersStateDeclined => 'दुकान ने अस्वीकार किया';

  @override
  String get ordersStateCancelled => 'रद्द';

  @override
  String get ordersStateExpired => 'समय पर नहीं लिया';

  @override
  String get trackRecordingNotice => 'आपका रास्ता रिकॉर्ड हो रहा है';

  @override
  String get tripStartEntry => 'मछली पकड़ने की यात्रा शुरू करें';

  @override
  String get tripInProgress => 'यात्रा जारी है, खोलने के लिए टैप करें';

  @override
  String get tripTitle => 'यात्रा ट्रैकर';

  @override
  String get tripName => 'यात्रा का नाम';

  @override
  String get tripOfflineNote =>
      'ऑफ़लाइन काम करता है। GPS उपग्रहों से चलता है, इसलिए मोबाइल सिग्नल की ज़रूरत नहीं।';

  @override
  String get tripStartButton => 'यात्रा शुरू करें';

  @override
  String get tripPrivateNote =>
      'यह रास्ता और इसकी तस्वीरें सिर्फ़ आप देख सकते हैं। ये इसी फ़ोन में रहती हैं।';

  @override
  String get tripTimesNote =>
      'ट्रिप शुरू और ख़त्म होने का समय आपकी निजी डायरी में भी सहेजा जाता है। रास्ता नहीं।';

  @override
  String get tripEndConfirm => 'यह यात्रा समाप्त करें?';

  @override
  String get tripEndConfirmBody =>
      'रिकॉर्डिंग रुक जाएगी और यात्रा इस फ़ोन में सहेज ली जाएगी।';

  @override
  String get tripKeepGoing => 'रिकॉर्डिंग जारी रखें';

  @override
  String get tripEnd => 'यात्रा समाप्त करें';

  @override
  String get tripPhotoAdded => 'फ़ोटो जोड़ी गई और आपके रास्ते पर लगा दी गई';

  @override
  String get tripNotRecording => 'कोई यात्रा रिकॉर्ड नहीं हो रही';

  @override
  String get tripRecording => 'रिकॉर्डिंग';

  @override
  String get tripNoRoute => 'GPS मिलते ही आपका रास्ता यहाँ दिखेगा।';

  @override
  String get tripWaitingGps => 'GPS का इंतज़ार…';

  @override
  String get tripGpsOk => 'GPS';

  @override
  String get tripTime => 'समय';

  @override
  String get tripDistance => 'दूरी';

  @override
  String get tripPhotos => 'फ़ोटो';

  @override
  String get tripCatches => 'पकड़';

  @override
  String get tripAddPhoto => 'फ़ोटो जोड़ें';

  @override
  String get tripLogCatch => 'पकड़ दर्ज करें';

  @override
  String get tripSummaryTitle => 'यात्रा सारांश';

  @override
  String get tripNotFound => 'यह यात्रा अब इस फ़ोन में नहीं है।';

  @override
  String get tripDuration => 'अवधि';

  @override
  String get mapModeFishing => 'मछली पकड़ना';

  @override
  String get mapModeBoating => 'नौकायन';

  @override
  String get mapModeWeather => 'मौसम';

  @override
  String get mapMySpots => 'मेरी जगहें';

  @override
  String mapMySpotsNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n जगहें, सिर्फ़ आप देख सकते हैं',
      one: '1 जगह, सिर्फ़ आप देख सकते हैं',
      zero: 'अभी कोई जगह सेव नहीं है। जोड़ने के लिए मैप को दबाकर रखें।',
    );
    return '$_temp0';
  }

  @override
  String get mapWeatherHere => 'आपकी जगह का अभी का पूर्वानुमान।';

  @override
  String get mapWeatherNone =>
      'अभी पूर्वानुमान नहीं है। ऑनलाइन होने पर फिर कोशिश करें।';

  @override
  String get mapTide => 'ज्वार';

  @override
  String get mapSheetMore => 'ज़्यादा दिखाएँ';

  @override
  String get mapSheetLess => 'कम दिखाएँ';

  @override
  String get mapLayers => 'मानचित्र परतें';

  @override
  String get mapLayerDepth => 'गहराई छायांकन (GEBCO)';

  @override
  String get mapLayerDepthNote =>
      'वैश्विक मॉडल से समुद्र तल की गहराई। नेविगेशन के लिए नहीं: अपना साउंडर देखें।';

  @override
  String get mapLayerSeamarks => 'समुद्री चिह्न और बोया (OpenSeaMap)';

  @override
  String get mapOffline => 'ऑफ़लाइन मानचित्र';

  @override
  String get mapOfflineTitle => 'इस क्षेत्र को ऑफ़लाइन उपयोग के लिए सहेजें';

  @override
  String get mapOfflineHint =>
      'मानचित्र को उस क्षेत्र पर ले जाएँ और ज़ूम करें जहाँ आप मछली पकड़ेंगे, फिर डाउनलोड करें। और क्षेत्रों के लिए दोहराएँ।';

  @override
  String mapOfflineInfo(String tiles, String zoom) {
    return '$tiles मानचित्र टाइलें, ज़ूम $zoom तक विवरण';
  }

  @override
  String get mapOfflineTooBig =>
      'यह क्षेत्र एक डाउनलोड के लिए बहुत बड़ा है। ज़ूम करें और हिस्सों में सहेजें।';

  @override
  String get mapOfflineDownload => 'क्षेत्र डाउनलोड करें';

  @override
  String mapOfflineProgress(String done, String total) {
    return '$total में से $done डाउनलोड हो रहे हैं';
  }

  @override
  String get mapOfflineDone =>
      'क्षेत्र सहेजा गया। यहाँ मानचित्र बिना कनेक्शन के काम करेगा।';

  @override
  String get mapOfflineFailed =>
      'कुछ मानचित्र टाइलें डाउनलोड नहीं हो सकीं। कनेक्शन के साथ फिर से कोशिश करें।';

  @override
  String mapOfflineAreas(String count) {
    return 'इस फ़ोन पर सहेजे गए क्षेत्र: $count';
  }

  @override
  String get mapOfflineDelete => 'ऑफ़लाइन मानचित्र हटाएँ';

  @override
  String get mapOfflineUnavailable =>
      'ऑफ़लाइन मानचित्र के लिए नया मानचित्र चाहिए। कनेक्शन के साथ एक बार मानचित्र खोलें।';

  @override
  String get navSpeed => 'गति';

  @override
  String get navCourse => 'दिशा';

  @override
  String get navPosition => 'स्थिति';

  @override
  String get navNoFix => 'GPS की प्रतीक्षा…';

  @override
  String navTo(String name) {
    return '$name तक';
  }

  @override
  String get navNavigateHere => 'यहाँ तक रास्ता';

  @override
  String get navStop => 'रास्ता दिखाना बंद करें';

  @override
  String get navTripStart => 'यात्रा की शुरुआत';

  @override
  String get navBackToStart => 'शुरुआत पर वापस';

  @override
  String get trackStart => 'रास्ता रिकॉर्ड करें';

  @override
  String get trackStop => 'रिकॉर्डिंग रोकें';

  @override
  String get trackSaved => 'रास्ता इस फ़ोन पर सहेजा गया';

  @override
  String get tracksTitle => 'रास्ते और निशान';

  @override
  String get tracksPrivateNote =>
      'रास्ते और निशान इसी फ़ोन पर रहते हैं। आपके साझा किए बिना कोई और उन्हें नहीं देखता।';

  @override
  String get tracksEmpty =>
      'अभी कोई रास्ता नहीं। निकलते समय मानचित्र पर \'रास्ता रिकॉर्ड करें\' दबाएँ।';

  @override
  String get trackShow => 'मानचित्र पर दिखाएँ';

  @override
  String get trackExport => 'GPX निर्यात करें';

  @override
  String get trackDelete => 'हटाएँ';

  @override
  String get trackUnfinished => 'अधूरा';

  @override
  String get waypointMark => 'जगह चिह्नित करें';

  @override
  String get waypointMarked => 'जगह इस फ़ोन पर चिह्नित की गई';

  @override
  String waypointDefaultName(String number) {
    return 'निशान $number';
  }

  @override
  String get waypointsTitle => 'निशान';

  @override
  String get waypointsEmpty =>
      'अभी कोई निशान नहीं। जहाँ हैं वह जगह सहेजने के लिए मानचित्र पर \'जगह चिह्नित करें\' दबाएँ, सिग्नल न हो तब भी।';

  @override
  String get copiedToClipboard => 'कॉपी किया गया';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosTitle => 'मेरी लोकेशन साझा करें';

  @override
  String sosPositionAt(String time) {
    return '$time पर स्थिति';
  }

  @override
  String get sosShare => 'लोकेशन साझा करें';

  @override
  String get sosSms => 'SMS से भेजें';

  @override
  String get sosWhatsApp => 'WhatsApp पर भेजें';

  @override
  String sosCall(String number, String service) {
    return '$number पर कॉल करें · $service';
  }

  @override
  String get sosPolice => 'पुलिस';

  @override
  String get sosCoastGuard => 'तटरक्षक बल';

  @override
  String get sosEmergency => 'आपातकालीन सेवा';

  @override
  String get sosNationalGuard => 'नेशनल गार्ड समुद्री बचाव';

  @override
  String get sosVhf =>
      'समुद्र में फ़ोन सिग्नल नहीं? VHF चैनल 16 का उपयोग करें: तीन बार MAYDAY, अपनी नाव का नाम और यह स्थिति बोलें।';

  @override
  String sosMessage(String position, String link) {
    return 'मुझे समुद्र में मदद चाहिए। मेरी स्थिति: $position $link';
  }

  @override
  String get sosNoPosition =>
      'स्थिति अभी पता नहीं। लोकेशन चालू करें और GPS की प्रतीक्षा करें।';

  @override
  String get seaStateTitle => 'समुद्र';

  @override
  String seaState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'calm': 'शांत',
      'smooth': 'सौम्य',
      'slight': 'हल्की लहरें',
      'moderate': 'मध्यम',
      'rough': 'उग्र',
      'veryRough': 'बहुत उग्र',
      'other': 'अत्यधिक',
    });
    return '$_temp0';
  }

  @override
  String get tideRising => 'चढ़ रहा है';

  @override
  String get tideFalling => 'उतर रहा है';

  @override
  String get trackDistance => 'यात्रा';

  @override
  String get logSectionCatch => 'पकड़';

  @override
  String get logSectionTackle => 'उपकरण और तरीका';

  @override
  String get logSectionWater => 'पानी';

  @override
  String get logSectionWeather => 'पकड़ते समय मौसम';

  @override
  String get logBaitLure => 'चारा या ल्योर';

  @override
  String baitPreset(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'liveBait': 'जीवित चारा',
      'squid': 'स्क्विड',
      'sardine': 'सार्डिन',
      'prawn': 'झींगा',
      'jig': 'जिग',
      'popper': 'पॉपर',
      'softPlastic': 'सॉफ्ट प्लास्टिक',
      'spoon': 'स्पून',
      'other': 'ट्रोलिंग ल्योर',
    });
    return '$_temp0';
  }

  @override
  String get logHookSize => 'हुक का आकार';

  @override
  String get logHookHint => 'जैसे 4/0';

  @override
  String get logTechnique => 'तकनीक';

  @override
  String technique(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'trolling': 'ट्रोलिंग',
      'jigging': 'जिगिंग',
      'bottom': 'तल पर मछली पकड़ना',
      'popping': 'पॉपिंग',
      'casting': 'कास्टिंग',
      'liveBait': 'जीवित चारा',
      'handline': 'हाथ की डोरी',
      'spinning': 'स्पिनिंग',
      'fly': 'फ्लाई',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String get logDepthM => 'पानी की गहराई (मी)';

  @override
  String get logWaterTempC => 'पानी का तापमान (°C)';

  @override
  String get logTideState => 'ज्वार';

  @override
  String tideState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'rising': 'चढ़ता ज्वार',
      'falling': 'उतरता ज्वार',
      'high': 'उच्च ज्वार',
      'other': 'निम्न ज्वार',
    });
    return '$_temp0';
  }

  @override
  String get logWeatherAuto =>
      'लाइव पूर्वानुमान से भरा गया। जो गलत हो उसे बदलें।';

  @override
  String get logWeatherNone =>
      'इस समय का लाइव पूर्वानुमान नहीं है। जो याद हो वह भरें।';

  @override
  String get logWeatherClear => 'मौसम हटाएँ';

  @override
  String get logWeatherFill => 'पूर्वानुमान से भरें';

  @override
  String get tabPlan => 'योजना';

  @override
  String get plannerTitle => 'फ़िशिंग प्लानर';

  @override
  String get planPlaceTitle => 'किस जगह के लिए';

  @override
  String get planMyLocation => 'मेरी जगह';

  @override
  String get planPublicPlaces => 'सार्वजनिक जगहें';

  @override
  String get planChangePlace => 'जगह बदलें';

  @override
  String get planPrevWeek => 'पिछले दिन';

  @override
  String get planNextWeek => 'अगले दिन';

  @override
  String get planPickDate => 'तारीख चुनें';

  @override
  String get planNoData => 'डेटा नहीं';

  @override
  String planDayUnavailable(int days) {
    return 'इस दिन का पूर्वानुमान अभी नहीं है। पूर्वानुमान लगभग $days दिन आगे तक मिलता है, लहरों का इससे कम।';
  }

  @override
  String get planOffline =>
      'पूर्वानुमान अभी उपलब्ध नहीं है (ऑफ़लाइन या बंद)। नीचे चाँद के समय आपके फ़ोन पर निकाले गए हैं।';

  @override
  String get planLive => 'लाइव';

  @override
  String get planForecastBadge => 'पूर्वानुमान';

  @override
  String get planUnknown => 'अज्ञात';

  @override
  String get planTideNotThisDay =>
      'इस दिन के ज्वार के समय उपलब्ध नहीं हैं। ज्वार मॉडल एक सप्ताह से थोड़ा अधिक समय तक ही है।';

  @override
  String get planCompare => 'दिनों की तुलना';

  @override
  String get planDetails => 'दिन का विवरण';

  @override
  String get planWarning =>
      'चेतावनी लागू है। जाने की योजना से पहले आधिकारिक चेतावनी देखें।';

  @override
  String get planWindowsNote =>
      'फ़ीडिंग समय चाँद पर आधारित अनुमान हैं, मछली की गारंटी नहीं।';

  @override
  String get planChecklistForDay => 'इस दिन की चेकलिस्ट';

  @override
  String planTripNote(String date, String place) {
    return '$date की यात्रा · $place';
  }

  @override
  String planDaySemantics(String day, String details) {
    return '$day. $details';
  }

  @override
  String get planCompareNote =>
      'हर दिन की सबसे तेज़ हवा और ऊँची लहरें। बारिश सबसे अधिक संभावना।';

  @override
  String get planCustomise => 'यहाँ क्या दिखे, चुनें';

  @override
  String get planCustomiseNote =>
      'कार्ड चालू या बंद करें, और क्रम बदलने के लिए खींचें। यह इसी फ़ोन पर सहेजा जाता है। ज्वार का चित्र, सुरक्षा चेतावनियाँ और मछली पकड़ने के नियम हमेशा दिखते हैं।';

  @override
  String get planCustomiseReset => 'सामान्य क्रम पर लौटें';

  @override
  String get planCardDays => '7 दिन की पट्टी';

  @override
  String get planCardTrip => 'यात्रा और चेकलिस्ट';

  @override
  String get planCardOutlook => 'दिन का सारांश';

  @override
  String get planCardForecast => 'विस्तृत पूर्वानुमान';

  @override
  String get planNoTideData => 'ज्वार का डेटा नहीं है';

  @override
  String get planTideUp => 'ज्वार चढ़ रहा है';

  @override
  String get planTideDown => 'ज्वार उतर रहा है';

  @override
  String planHourNow(String time) {
    return 'अभी, $time';
  }

  @override
  String planHourAt(String time) {
    return '$time पर';
  }

  @override
  String planInMinutes(int minutes) {
    return '$minutes मिनट में';
  }

  @override
  String planInHours(int hours, int minutes) {
    return '$hours घंटे $minutes मिनट में';
  }

  @override
  String get planFeeding => 'भोजन समय';

  @override
  String planFeedingNext(String time) {
    return 'अगला $time';
  }

  @override
  String get planFeedingNone => 'इस दिन और नहीं';

  @override
  String get planScrubHint => 'कोई भी घंटा देखने के लिए उँगली खिसकाएँ।';

  @override
  String get planTimeOfDay => 'दिन का समय';

  @override
  String get planStripWaves => 'हर दिन की सबसे ऊँची लहरें, फ़ुट में';

  @override
  String get planStripWind => 'हर दिन की सबसे तेज़ हवा, km/h में';

  @override
  String get planRainShort => 'बारिश';

  @override
  String get planTemp => 'तापमान';

  @override
  String get planSourceLine => 'इस जगह का पूर्वानुमान';

  @override
  String get checklistStart => 'यात्रा चेकलिस्ट शुरू करें';

  @override
  String get checklistTitle => 'यात्रा चेकलिस्ट';

  @override
  String get checklistPickIntro =>
      'इस यात्रा के लिए सूची चुनें। सामान रखते हुए टिक करते जाएँ।';

  @override
  String get checklistNoteHint => 'कहाँ जा रहे हैं? (वैकल्पिक)';

  @override
  String checklistItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चीज़ें',
      one: '1 चीज़',
    );
    return '$_temp0';
  }

  @override
  String checklistProgress(int done, int total) {
    return '$total में से $done तैयार';
  }

  @override
  String get checklistHeadOut => 'चलें';

  @override
  String checklistHeadedOut(String when) {
    return '$when को निकले';
  }

  @override
  String get checklistSafeTrip => 'सुरक्षित यात्रा करें, अच्छी पकड़ हो!';

  @override
  String get checklistRecent => 'यात्रा चेकलिस्ट';

  @override
  String get checklistEmpty =>
      'अभी कोई चेकलिस्ट नहीं। अगली यात्रा से पहले एक शुरू करें।';

  @override
  String get checklistSignIn => 'यात्रा चेकलिस्ट के लिए साइन इन करें';

  @override
  String get checklistSignInBody =>
      'आपकी चेकलिस्ट आपके खाते में सहेजी जाती हैं और सिर्फ़ आप उन्हें देख सकते हैं।';

  @override
  String get checklistDelete => 'चेकलिस्ट हटाएँ';

  @override
  String get regulationsTitle => 'मछली पकड़ने के नियम';

  @override
  String get regulationsIntro =>
      'जहाँ आप मछली पकड़ते हैं वहाँ के मौसम, आकार सीमा, उपकरण नियम और लाइसेंस। आधिकारिक सूचना भी ज़रूर देखें।';

  @override
  String regulationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'season': 'मौसम',
      'size_limit': 'आकार सीमा',
      'bag_limit': 'संख्या सीमा',
      'gear_restriction': 'उपकरण नियम',
      'licence': 'लाइसेंस',
      'other': 'सामान्य',
    });
    return '$_temp0';
  }

  @override
  String get regulationsAll => 'सभी';

  @override
  String get regulationsAllRegions => 'सभी क्षेत्र';

  @override
  String get regulationsEmpty => 'अभी दिखाने को कोई नियम नहीं।';

  @override
  String regulationsFrom(String date) {
    return '$date से';
  }

  @override
  String regulationsBetween(String from, String until) {
    return '$from से $until तक';
  }

  @override
  String get regulationsIndicative => 'अस्थायी: पुष्टि करें';

  @override
  String get regulationsInForce => 'अभी लागू';

  @override
  String get regulationsInForceNow => 'अभी लागू नियम';

  @override
  String regulationsNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नए नियम',
      one: 'नया नियम',
    );
    return '$_temp0';
  }

  @override
  String get regulationsSeeAll => 'नियम देखने के लिए टैप करें';

  @override
  String get regulationsGotIt => 'समझ गया';

  @override
  String get regulationsSeen => 'देख लिया';

  @override
  String get regulationsDisclaimer =>
      'सिर्फ़ मार्गदर्शन, क़ानूनी सलाह नहीं। नियम बदलते हैं: मत्स्य विभाग की आधिकारिक सूचना ही मान्य है।';

  @override
  String get groupsRetry => 'फिर कोशिश करें';

  @override
  String get groupsInviteNew => 'नया कोड बनाएँ';

  @override
  String get groupsTitle => 'मेरे समूह';

  @override
  String get groupsTileSubtitle =>
      'मछली पकड़ने वाले दोस्तों के साथ यात्राएँ तय करें';

  @override
  String get groupsSignIn => 'समूह इस्तेमाल करने के लिए साइन इन करें';

  @override
  String get groupsSignInBody =>
      'समूह निजी होते हैं। सिर्फ़ समूह के लोग ही उसे देख सकते हैं।';

  @override
  String get groupsEmpty => 'अभी कोई समूह नहीं';

  @override
  String get groupsEmptyBody =>
      'जिनके साथ आप मछली पकड़ते हैं उनके लिए निजी समूह बनाएँ, या कोड से किसी समूह में जुड़ें।';

  @override
  String get groupsCreate => 'समूह बनाएँ';

  @override
  String get groupsJoin => 'कोड से जुड़ें';

  @override
  String groupsMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग',
      one: '1 व्यक्ति',
    );
    return '$_temp0';
  }

  @override
  String get groupsArchived => 'संग्रहीत';

  @override
  String get groupsRemovedName => 'हटाया गया समूह';

  @override
  String get groupsRemovedBody => 'एक मॉडरेटर ने यह समूह हटा दिया है।';

  @override
  String get groupsName => 'समूह का नाम';

  @override
  String get groupsNameShort => 'कम से कम 2 अक्षर लिखें।';

  @override
  String get groupsAbout => 'समूह के बारे में (ज़रूरी नहीं)';

  @override
  String get groupsMyName => 'इस समूह में आपका नाम';

  @override
  String get groupsNameNeeded => 'एक नाम लिखें।';

  @override
  String get groupsCurrency => 'मुद्रा';

  @override
  String get groupsEdit => 'समूह बदलें';

  @override
  String get groupsTrips => 'यात्राएँ';

  @override
  String get groupsPastTrips => 'बीती और रद्द की गई यात्राएँ';

  @override
  String get groupsNoTrips => 'अभी कोई यात्रा तय नहीं हुई है।';

  @override
  String get groupsPlanTrip => 'यात्रा तय करें';

  @override
  String get groupsEditTrip => 'यात्रा बदलें';

  @override
  String get groupsTripName => 'यात्रा का नाम';

  @override
  String get groupsTripStart => 'शुरू';

  @override
  String get groupsTripEnd => 'समाप्त';

  @override
  String get groupsTripNoEnd => 'तय नहीं';

  @override
  String get groupsTripClearEnd => 'समाप्ति समय हटाएँ';

  @override
  String get groupsTripEndEarly =>
      'यात्रा शुरू होने के बाद, 31 दिन के अंदर खत्म होनी चाहिए।';

  @override
  String groupsTripZone(String zone) {
    return 'समय $zone के अनुसार है।';
  }

  @override
  String get groupsTripWho => 'कौन आ रहा है';

  @override
  String get groupsTripWhoNeeded => 'कम से कम एक व्यक्ति चुनें।';

  @override
  String groupsTripBy(String name) {
    return '$name ने तय की';
  }

  @override
  String get groupsTripCancel => 'यात्रा रद्द करें';

  @override
  String get groupsTripCancelAsk => 'यह यात्रा रद्द करें?';

  @override
  String get groupsTripCancelBody => 'समूह के सभी लोगों को यह रद्द दिखेगी।';

  @override
  String get groupsTripKeep => 'रहने दें';

  @override
  String get groupsTripCancelled => 'रद्द';

  @override
  String get groupsPeople => 'लोग';

  @override
  String get groupsEarlierPeople => 'अब समूह में नहीं';

  @override
  String groupsYou(String name) {
    return '$name (आप)';
  }

  @override
  String get groupsAdmin => 'एडमिन';

  @override
  String get groupsNoAccount => 'नाम से जोड़ा गया, खाता नहीं';

  @override
  String get groupsFormer => 'पूर्व सदस्य';

  @override
  String get groupsLeft => 'छोड़ दिया';

  @override
  String get groupsRemoved => 'हटाया गया';

  @override
  String get groupsAddNamed => 'नाम से दोस्त जोड़ें';

  @override
  String get groupsAddNamedBody =>
      'जिस दोस्त के पास ऐप नहीं है उसके लिए। वे बाद में कोड से अपनी जगह ले सकते हैं।';

  @override
  String get groupsFriendName => 'दोस्त का नाम';

  @override
  String get groupsAdd => 'जोड़ें';

  @override
  String get groupsInvite => 'लोगों को बुलाएँ';

  @override
  String groupsInviteFor(String name) {
    return '$name के लिए निमंत्रण';
  }

  @override
  String get groupsInviteBody =>
      'Koooi में मेरे समूह खोलें, \"कोड से जुड़ें\" चुनें, फिर इसे लिखें या स्कैन करें।';

  @override
  String groupsInviteUntil(String date) {
    return '$date तक काम करेगा।';
  }

  @override
  String get groupsInviteOnce => 'सिर्फ़ एक व्यक्ति के लिए। एक बार काम करेगा।';

  @override
  String get groupsInviteReplaces =>
      'नया कोड बनाने पर आपका पुराना कोड बंद हो जाता है।';

  @override
  String groupsInviteShare(String group, String code) {
    return 'Koooi पर \"$group\" में जुड़ें। मेरे समूह खोलें, कोड से जुड़ें चुनें और $code लिखें';
  }

  @override
  String get groupsCode => 'निमंत्रण कोड';

  @override
  String get groupsCodeCheck => 'आगे बढ़ें';

  @override
  String get groupsScan => 'QR कोड स्कैन करें';

  @override
  String get groupsScanHint =>
      'कैमरा अपने दोस्त के फ़ोन पर दिख रहे कोड की ओर करें।';

  @override
  String get groupsScanFailed =>
      'कैमरा इस्तेमाल नहीं हो सकता। फ़ोन की सेटिंग में अनुमति दें, या कोड लिखें।';

  @override
  String get groupsCodeBad => 'यह कोड काम नहीं करता। नया कोड माँगें।';

  @override
  String groupsPlaceHeld(String name) {
    return 'आप $name के लिए रखी जगह ले रहे हैं।';
  }

  @override
  String get groupsAlreadyIn => 'आप पहले से इस समूह में हैं।';

  @override
  String get groupsOpen => 'समूह खोलें';

  @override
  String get groupsJoinNow => 'समूह में जुड़ें';

  @override
  String get groupsMenu => 'समूह के विकल्प';

  @override
  String groupsPersonMenu(String name) {
    return '$name के विकल्प';
  }

  @override
  String get groupsRename => 'नाम बदलें';

  @override
  String get groupsMakeAdmin => 'एडमिन बनाएँ';

  @override
  String get groupsStopAdmin => 'एडमिन से हटाएँ';

  @override
  String get groupsGiveCode => 'उन्हें कोड दें';

  @override
  String get groupsRemove => 'समूह से हटाएँ';

  @override
  String groupsRemoveAsk(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get groupsRemoveBody =>
      'उन्हें यह समूह अब नहीं दिखेगा। जिन यात्राओं में वे जुड़े थे वे वैसी ही रहेंगी।';

  @override
  String get groupsBlocked => 'ब्लॉक किया गया। वे इस समूह में बने रहेंगे।';

  @override
  String get groupsArchive => 'समूह संग्रहीत करें';

  @override
  String get groupsUnarchive => 'संग्रह से वापस लाएँ';

  @override
  String get groupsArchivedNote =>
      'यह समूह संग्रहीत है। कुछ बदला नहीं जा सकता।';

  @override
  String get groupsLeave => 'समूह छोड़ें';

  @override
  String get groupsLeaveAsk => 'यह समूह छोड़ें?';

  @override
  String get groupsLeaveBody =>
      'यह आपको अब नहीं दिखेगा। वापस आने के लिए कोड चाहिए।';

  @override
  String get groupsReport => 'समूह की शिकायत करें';

  @override
  String get groupsErrorNotFound => 'यह अब उपलब्ध नहीं है।';

  @override
  String get groupsErrorNotAllowed => 'आप इस समूह में ऐसा नहीं कर सकते।';

  @override
  String get groupsErrorName => 'समूह में किसी का यही नाम पहले से है।';

  @override
  String get groupsErrorLimit => 'सीमा पूरी हो गई है। बाद में फिर कोशिश करें।';

  @override
  String get groupsErrorChanged =>
      'किसी और ने यह यात्रा अभी बदली है। यह सबसे नई जानकारी है।';

  @override
  String get groupsErrorClosed => 'इसे अब बदला नहीं जा सकता, या समूह बंद हैं।';

  @override
  String get groupsErrorInvalid => 'जो लिखा है उसे जाँचें और फिर कोशिश करें।';

  @override
  String get spendTitle => 'खर्च';

  @override
  String get spendGeneral => 'सामान्य खर्च';

  @override
  String get spendGeneralBody => 'जो खर्च किसी एक यात्रा के नहीं हैं';

  @override
  String get spendAdd => 'खर्च जोड़ें';

  @override
  String get spendEdit => 'खर्च बदलें';

  @override
  String get spendEmpty => 'अभी कोई खर्च नहीं';

  @override
  String get spendEmptyBody =>
      'किसी ने जो चुकाया वह जोड़ें। किसे किसको देना है, यह Koooi बताएगा।';

  @override
  String get spendTotal => 'कुल खर्च';

  @override
  String get spendMyShare => 'आपका हिस्सा';

  @override
  String spendYouGet(String amount) {
    return 'आपको $amount वापस मिलेंगे';
  }

  @override
  String spendYouOwe(String amount) {
    return 'आपको $amount देने हैं';
  }

  @override
  String get spendEven => 'आपका हिसाब बराबर है';

  @override
  String spendGets(String amount) {
    return '$amount वापस मिलेंगे';
  }

  @override
  String spendOwes(String amount) {
    return '$amount देने हैं';
  }

  @override
  String get spendIsEven => 'हिसाब बराबर';

  @override
  String get spendBalances => 'हिसाब';

  @override
  String spendPaidShare(String paid, String share) {
    return 'चुकाया $paid, हिस्सा $share';
  }

  @override
  String get spendPlan => 'कौन किसे देगा';

  @override
  String get spendPlanWhy =>
      'सब हिसाब बराबर करने के लिए ये सबसे कम भुगतान हैं, इसलिए हो सकता है आपको ऐसे व्यक्ति को देना पड़े जिससे आपने उधार नहीं लिया। सारे खर्च जुड़ने तक ये बदल सकते हैं।';

  @override
  String get spendPlanWhyLarge =>
      'ये भुगतान सब हिसाब बराबर कर देते हैं। इतने लोगों में इससे कम भुगतान भी हो सकते हैं। सारे खर्च जुड़ने तक ये बदल सकते हैं।';

  @override
  String spendPays(String from, String to) {
    return '$from, $to को देंगे';
  }

  @override
  String spendYouPay(String to) {
    return 'आप $to को देंगे';
  }

  @override
  String spendPaysYou(String from) {
    return '$from आपको देंगे';
  }

  @override
  String get spendEachShare => 'हर व्यक्ति का हिस्सा';

  @override
  String get spendClose => 'खर्च बंद करें';

  @override
  String get spendCloseAsk => 'ये खर्च बंद करें?';

  @override
  String spendClosePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भुगतानों से सब बराबर हो जाएगा।',
      one: 'एक भुगतान से सब बराबर हो जाएगा।',
      zero: 'किसी को कुछ नहीं देना है।',
    );
    return '$_temp0';
  }

  @override
  String get spendCloseBody =>
      'इसके बाद कोई खर्च जोड़ या बदल नहीं सकेगा। आयोजक या एडमिन इन्हें फिर खोल सकते हैं।';

  @override
  String get spendCloseBlocked =>
      'पहले हर असहमति सुलझाएँ और इंतज़ार में रखे हर भुगतान का जवाब दें।';

  @override
  String get spendReopen => 'खर्च फिर खोलें';

  @override
  String get spendReopenBody =>
      'पक्के किए गए भुगतान बने रहेंगे और गिने जाएँगे। दोबारा बंद करने पर तय होगा कि किसे किसको देना है।';

  @override
  String get spendReopenReason => 'क्यों?';

  @override
  String get spendSettled => 'सबका हिसाब बराबर है।';

  @override
  String get spendLeftGroup =>
      'आप यह समूह छोड़ चुके हैं। आपको सिर्फ़ अपना हिस्सा दिखता है।';

  @override
  String get spendPastTitle => 'छोड़े हुए समूहों में बाकी हिसाब';

  @override
  String get spendPlanKept =>
      'सब हिसाब बराबर करने के लिए ये सबसे कम भुगतान हैं, इसलिए हो सकता है आपको ऐसे व्यक्ति को देना पड़े जिससे आपने उधार नहीं लिया।';

  @override
  String get spendPlanKeptLarge =>
      'ये भुगतान सब हिसाब बराबर कर देते हैं। इतने लोगों में इससे कम भुगतान भी हो सकते हैं।';

  @override
  String get spendPaid => 'चुका दिया';

  @override
  String spendPaidPart(String amount) {
    return '$amount चुकाए';
  }

  @override
  String spendPendingPart(String amount) {
    return '$amount इंतज़ार में';
  }

  @override
  String spendLeftPart(String amount) {
    return '$amount बाकी';
  }

  @override
  String get spendRecord => 'भुगतान दर्ज करने के लिए टैप करें';

  @override
  String get spendRecordTitle => 'भुगतान दर्ज करें';

  @override
  String get spendRecordWaits =>
      'जिसे पैसे मिलते हैं वही इसे पक्का करता है। तब तक यह गिना नहीं जाता।';

  @override
  String get spendRecordCounts => 'यह तुरंत गिना जाएगा।';

  @override
  String spendTooMuch(String amount) {
    return 'ज़्यादा से ज़्यादा $amount देने बाकी हैं।';
  }

  @override
  String get spendHow => 'कैसे';

  @override
  String get spendPayNote => 'नोट या संदर्भ (ज़रूरी नहीं)';

  @override
  String get spendCash => 'नकद';

  @override
  String get spendBank => 'बैंक ट्रांसफ़र';

  @override
  String get spendApp => 'पेमेंट ऐप';

  @override
  String get spendOtherWay => 'अन्य';

  @override
  String get spendRecorded => 'दर्ज भुगतान';

  @override
  String get spendStPending => 'पक्का होने का इंतज़ार';

  @override
  String get spendStConfirmed => 'पक्का हुआ';

  @override
  String get spendStDisputed => 'नहीं मिला';

  @override
  String get spendStCancelled => 'वापस लिया';

  @override
  String get spendStReversed => 'रद्द किया';

  @override
  String spendPaySays(String name, String amount) {
    return '$name का कहना है कि आपको $amount दे दिए हैं।';
  }

  @override
  String spendPaySaysTo(String from, String amount, String to) {
    return 'क्या $to को $from से $amount मिले?';
  }

  @override
  String get spendPayAnswer => 'जवाब दें';

  @override
  String get spendPayGotIt => 'हाँ, मिल गया';

  @override
  String get spendPayNotGot => 'नहीं, नहीं मिला';

  @override
  String get spendPayNotGotBody =>
      'भुगतान करने वाले को आपका कारण दिखेगा। पैसा आ जाए तो आप बाद में भी पक्का कर सकते हैं।';

  @override
  String get spendPayReverse => 'पक्का करना रद्द करें';

  @override
  String get spendPayReverseBody =>
      'यह रकम फिर से देनी होगी। कारण सबको इतिहास में दिखेगा।';

  @override
  String get spendPayCancel => 'वापस लें';

  @override
  String spendPayReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String get spendHistory => 'इतिहास';

  @override
  String get spendHistoryMore => 'पुराने दिखाएँ';

  @override
  String get spendHiAdded => 'खर्च जोड़ा';

  @override
  String get spendHiChanged => 'खर्च बदला';

  @override
  String get spendHiDeleted => 'खर्च हटाया';

  @override
  String get spendHiFlag => 'असहमति जताई';

  @override
  String get spendHiFlagDone => 'असहमति सुलझी';

  @override
  String get spendHiClosed => 'खर्च बंद किए';

  @override
  String get spendHiReopened => 'खर्च फिर खोले';

  @override
  String get spendHiPayRecorded => 'भुगतान दर्ज हुआ';

  @override
  String get spendHiPayConfirmed => 'भुगतान पक्का हुआ';

  @override
  String get spendHiPayDisputed => 'भुगतान नहीं मिला';

  @override
  String get spendHiPayCancelled => 'भुगतान वापस लिया';

  @override
  String get spendHiPayReversed => 'पुष्टि रद्द हुई';

  @override
  String get spendMeet => 'मिलने की जगह';

  @override
  String get spendMeetField => 'मिलने की जगह (ज़रूरी नहीं)';

  @override
  String get spendMeetHint => 'यह सिर्फ़ इस समूह को दिखेगा।';

  @override
  String get spendComing => 'कौन आ रहा है';

  @override
  String get spendComingYou => 'क्या आप आ रहे हैं?';

  @override
  String get spendGoing => 'आ रहे हैं';

  @override
  String get spendMaybe => 'शायद';

  @override
  String get spendDeclined => 'नहीं आ रहे';

  @override
  String get spendNoAnswer => 'अभी जवाब नहीं';

  @override
  String get spendAnswerFor => 'बिना खाते वाले दोस्तों की ओर से जवाब दें';

  @override
  String get spendBring => 'क्या लाना है';

  @override
  String get spendBringAdd => 'लाने की चीज़ जोड़ें';

  @override
  String get spendBringWhat => 'क्या';

  @override
  String get spendBringWho => 'कौन लाएगा?';

  @override
  String get spendBringNobody => 'अभी कोई नहीं';

  @override
  String get spendSplitSave => 'यह बँटवारा सेव करें';

  @override
  String get spendSplitName => 'नाम';

  @override
  String get spendSplitSaved => 'सेव किए बँटवारे';

  @override
  String spendSplitDelete(String name) {
    return 'सेव किया बँटवारा “$name” हटाएँ?';
  }

  @override
  String get spendSplitDeleteBody => 'पहले से जुड़े खर्च नहीं बदलेंगे।';

  @override
  String get spendSearch => 'खर्च खोजें';

  @override
  String get spendSearchNone => 'कुछ नहीं मिला।';

  @override
  String get spendExport => 'स्प्रेडशीट के रूप में निकालें';

  @override
  String get spendList => 'सभी खर्च';

  @override
  String spendNewest(int count) {
    return 'सबसे नए $count खर्च दिख रहे हैं। हिसाब में सभी शामिल हैं।';
  }

  @override
  String spendPaidBy(String names) {
    return '$names ने चुकाया';
  }

  @override
  String spendBackTo(String names) {
    return '$names को वापस मिला';
  }

  @override
  String get spendOffline =>
      'कनेक्शन नहीं है। यह आपके फ़ोन पर रखी आख़िरी कॉपी है।';

  @override
  String get spendClosed => 'ये खर्च बंद कर दिए गए हैं।';

  @override
  String get spendWaiting => 'भेजे जाने का इंतज़ार';

  @override
  String get spendWaitingBody => 'इस फ़ोन पर सेव है। अभी हिसाब में शामिल नहीं।';

  @override
  String spendRefused(String reason) {
    return 'नहीं जुड़ा: $reason';
  }

  @override
  String get spendKept =>
      'कनेक्शन नहीं है। फ़ोन पर सेव किया, बाद में भेजा जाएगा।';

  @override
  String get spendKindExpense => 'खर्च';

  @override
  String get spendKindRefund => 'पैसा वापस';

  @override
  String get spendWhat => 'किसलिए';

  @override
  String get spendWhatNeeded => 'बताएँ कि यह किसलिए था।';

  @override
  String spendAmount(String currency) {
    return 'रकम ($currency)';
  }

  @override
  String spendAmountBad(String example) {
    return '$example जैसी रकम लिखें।';
  }

  @override
  String get spendDate => 'तारीख';

  @override
  String get spendCategory => 'श्रेणी';

  @override
  String get spendCatBoat => 'नाव';

  @override
  String get spendCatFuel => 'ईंधन';

  @override
  String get spendCatBait => 'चारा';

  @override
  String get spendCatTackle => 'टैकल';

  @override
  String get spendCatFood => 'खाना-पीना';

  @override
  String get spendCatIce => 'बर्फ़';

  @override
  String get spendCatTransport => 'आना-जाना';

  @override
  String get spendCatStay => 'ठहरना';

  @override
  String get spendCatPermits => 'परमिट';

  @override
  String get spendCatOther => 'अन्य';

  @override
  String get spendWhoPaid => 'किसने चुकाया';

  @override
  String get spendWhoGot => 'पैसा किसे वापस मिला';

  @override
  String get spendSeveral => 'कई लोग';

  @override
  String get spendPayersBad => 'सबका चुकाया हुआ जोड़ रकम के बराबर होना चाहिए।';

  @override
  String get spendSplit => 'कैसे बाँटें';

  @override
  String get spendEqual => 'बराबर';

  @override
  String get spendExact => 'रकम';

  @override
  String get spendPercent => 'प्रतिशत';

  @override
  String get spendShares => 'हिस्से';

  @override
  String spendSplitBadExact(String amount) {
    return 'रकमों का जोड़ कुल के बराबर होना चाहिए। बाकी: $amount';
  }

  @override
  String get spendSplitBadPercent => 'प्रतिशत का जोड़ 100 होना चाहिए।';

  @override
  String get spendSplitBadShares =>
      'हर व्यक्ति के लिए हिस्सों की पूरी संख्या लिखें।';

  @override
  String get spendNote => 'नोट (ज़रूरी नहीं)';

  @override
  String spendAddedBy(String name) {
    return '$name ने जोड़ा';
  }

  @override
  String get spendDeleteAsk => 'यह खर्च हटाएँ?';

  @override
  String get spendDeleteBody => 'इसमें शामिल सभी का हिसाब बदल जाएगा।';

  @override
  String get spendFlag => 'यह सही नहीं है';

  @override
  String get spendFlagBody =>
      'आपका कारण सबको दिखेगा। जब तक यह सुलझ न जाए, खर्च बंद नहीं किए जा सकते।';

  @override
  String get spendFlagReason => 'क्या गलत है?';

  @override
  String get spendFlagSend => 'भेजें';

  @override
  String spendFlagBy(String name, String reason) {
    return '$name सहमत नहीं: $reason';
  }

  @override
  String get spendFlagged => 'कोई सहमत नहीं है';

  @override
  String get spendFlagTakeBack => 'अब ठीक है';

  @override
  String get spendFlagSettle => 'सुलझाएँ';

  @override
  String get spendFlagSettleReason => 'कैसे सुलझा?';

  @override
  String get spendReasonShort => 'कम से कम 3 अक्षर लिखें।';

  @override
  String get spendLeaveOpen => 'इस समूह में आपका हिसाब अभी बाकी है।';

  @override
  String get spendTripLeft =>
      'इस व्यक्ति के यात्रा में खर्च हैं, इसलिए इन्हें हटाया नहीं जा सकता।';

  @override
  String get spendErrorChanged =>
      'किसी और ने इसे अभी बदला है। यह सबसे नई जानकारी है।';

  @override
  String get spendNoCard =>
      'Koooi सिर्फ़ हिसाब रखता है। पैसे ऐप के बाहर एक-दूसरे को दें।';

  @override
  String get gearTitle => 'मेरा गियर';

  @override
  String get gearTileSubtitle => 'टैकल, लाइन और देखभाल';

  @override
  String get gearTabGear => 'गियर';

  @override
  String get gearTabUpkeep => 'देखभाल';

  @override
  String gearBoxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'मेरा टैकल बॉक्स · $count चीज़ें',
      one: 'मेरा टैकल बॉक्स · 1 चीज़',
    );
    return '$_temp0';
  }

  @override
  String get gearScan => 'गियर स्कैन करें';

  @override
  String get gearAdd => 'गियर जोड़ें';

  @override
  String get gearEmptyTitle => 'आपका टैकल बॉक्स खाली है';

  @override
  String get gearEmptyBody =>
      'लाइन और देखभाल पर नज़र रखने के लिए रील, रॉड या ल्योर जोड़ें.';

  @override
  String get gearUnavailable => 'गियर सूची रखने के लिए खाता और कनेक्शन चाहिए.';

  @override
  String get gearLoadFailed =>
      'आपका गियर लोड नहीं हो सका. फिर से कोशिश करने के लिए नीचे खींचें.';

  @override
  String get gearCatReel => 'रील';

  @override
  String get gearCatRod => 'रॉड';

  @override
  String get gearCatLure => 'ल्योर';

  @override
  String get gearCatLine => 'लाइन';

  @override
  String get gearCatHook => 'हुक';

  @override
  String get gearCatNet => 'जाल';

  @override
  String get gearCatBoat => 'नावें';

  @override
  String get gearCatOther => 'अन्य';

  @override
  String get gearOneReel => 'रील';

  @override
  String get gearOneRod => 'रॉड';

  @override
  String get gearOneLure => 'ल्योर';

  @override
  String get gearOneLine => 'लाइन';

  @override
  String get gearOneHook => 'हुक';

  @override
  String get gearOneNet => 'जाल';

  @override
  String get gearOneBoat => 'नाव';

  @override
  String get gearOneOther => 'अन्य गियर';

  @override
  String get gearStatusOverdue => 'समय निकल गया';

  @override
  String get gearStatusSoon => 'जल्द करना है';

  @override
  String get gearStatusOk => 'ठीक है';

  @override
  String get gearLineOverdue => 'लाइन बदलें';

  @override
  String get gearLineSoon => 'लाइन जल्द बदलनी है';

  @override
  String get gearLineOk => 'लाइन ठीक है';

  @override
  String get gearName => 'नाम';

  @override
  String get gearCategory => 'प्रकार';

  @override
  String get gearBrand => 'ब्रांड';

  @override
  String get gearModel => 'मॉडल';

  @override
  String get gearSeries => 'साइज़ / सीरीज़';

  @override
  String get gearPurchased => 'खरीद की तारीख';

  @override
  String get gearPricePaid => 'चुकाई गई कीमत';

  @override
  String get gearNotes => 'नोट्स';

  @override
  String get gearSpecs => 'विवरण';

  @override
  String get gearAddSpec => 'विवरण जोड़ें';

  @override
  String get gearSpecName => 'विवरण';

  @override
  String get gearSpecValue => 'मान';

  @override
  String get gearSpecRemove => 'हटाएँ';

  @override
  String get specGearRatio => 'गियर अनुपात';

  @override
  String get specLineCapacity => 'लाइन क्षमता';

  @override
  String get specLength => 'लंबाई';

  @override
  String get specPower => 'पावर';

  @override
  String get specAction => 'एक्शन';

  @override
  String get specWeight => 'वज़न';

  @override
  String get specBearings => 'बेयरिंग';

  @override
  String get specMaxDrag => 'अधिकतम ड्रैग';

  @override
  String get specLureWeight => 'ल्योर वज़न';

  @override
  String get specLineStrength => 'लाइन की ताकत';

  @override
  String get gearCurrentLine => 'मौजूदा लाइन';

  @override
  String get gearChangedToday => 'आज बदली';

  @override
  String get gearSpooled => 'लपेटी गई';

  @override
  String get gearLineHealth => 'लाइन की हालत';

  @override
  String gearLineUsed(int pct) {
    return '$pct% इस्तेमाल';
  }

  @override
  String gearLineSessions(int sessions, int months, int interval) {
    return 'पिछली बार बदलने के बाद $sessions ट्रिप · हर $months महीने या $interval ट्रिप में बदलें';
  }

  @override
  String get gearNoLine => 'अभी तक कोई लाइन दर्ज नहीं';

  @override
  String get gearLogLine => 'लाइन दर्ज करें';

  @override
  String gearLineSheetTitle(String name) {
    return '$name पर नई लाइन';
  }

  @override
  String get gearLineType => 'लाइन का प्रकार';

  @override
  String get gearLineBrand => 'लाइन ब्रांड';

  @override
  String get gearLineStrength => 'क्षमता (lb)';

  @override
  String get gearSpoolDate => 'लपेटने की तारीख';

  @override
  String get lineTypeBraid => 'ब्रेड';

  @override
  String get lineTypeMono => 'मोनो';

  @override
  String get lineTypeFluoro => 'फ्लोरोकार्बन';

  @override
  String gearUpkeepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'देखभाल के $count काम',
      one: 'देखभाल का 1 काम',
      zero: 'देखभाल का कोई काम नहीं',
    );
    return '$_temp0';
  }

  @override
  String get gearAddTask => 'देखभाल का काम जोड़ें';

  @override
  String get gearTaskName => 'काम';

  @override
  String get gearTaskHint => 'उदाहरण: साफ़ करें और ग्रीस लगाएँ';

  @override
  String get gearEveryDays => 'कितने दिनों में';

  @override
  String get gearEverySessions => 'कितनी ट्रिप में';

  @override
  String get gearTaskNeedsName => 'काम का नाम लिखें.';

  @override
  String get gearTaskNeedsInterval => 'दिन, ट्रिप या दोनों भरें.';

  @override
  String get gearFilterAll => 'सभी';

  @override
  String get gearFilterOk => 'अद्यतन';

  @override
  String get gearDueToday => 'आज';

  @override
  String gearDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनों में',
      one: '1 दिन में',
    );
    return '$_temp0';
  }

  @override
  String gearOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन देर',
      one: '1 दिन देर',
    );
    return '$_temp0';
  }

  @override
  String gearTripsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ट्रिप बाकी',
      one: '1 ट्रिप बाकी',
      zero: 'अभी करना है',
    );
    return '$_temp0';
  }

  @override
  String gearEveryDaysText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count दिन',
      one: 'हर दिन',
    );
    return '$_temp0';
  }

  @override
  String gearEveryTripsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count ट्रिप',
      one: 'हर ट्रिप',
    );
    return '$_temp0';
  }

  @override
  String gearLastDone(String date) {
    return 'पिछली बार $date';
  }

  @override
  String get gearNeverDone => 'अभी तक नहीं किया';

  @override
  String gearTripsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'तब से $count ट्रिप',
      one: 'तब से 1 ट्रिप',
    );
    return '$_temp0';
  }

  @override
  String get gearReplaceLine => 'मछली पकड़ने की लाइन बदलें';

  @override
  String get gearMarkDone => 'हो गया';

  @override
  String get gearUpkeepEmptyTitle => 'अभी कोई देखभाल नहीं';

  @override
  String get gearUpkeepEmptyBody =>
      'कोई गियर खोलें और काम जोड़ें, जैसे हर 3 महीने में रील साफ़ करना.';

  @override
  String get gearScanHint => 'गियर को फ्रेम के बीच में रखें';

  @override
  String get gearScanLabel => 'रील, रॉड या उसके डिब्बे पर कैमरा रखें';

  @override
  String get gearScanTake => 'फ़ोटो लें';

  @override
  String get gearScanGallery => 'फ़ोटो चुनें';

  @override
  String get gearAnalysing => 'आपका गियर पहचाना जा रहा है…';

  @override
  String get gearAnalysingSub => 'लेबल पढ़ा जा रहा है';

  @override
  String get gearReviewTitle => 'जाँचें और सेव करें';

  @override
  String get gearAiIdentified => 'AI ने पहचाना';

  @override
  String get gearAiFilled => 'AI ने भरा: जाँचें और बदलें';

  @override
  String get gearAiMark => 'AI';

  @override
  String get gearFillYourself => 'खुद भरें';

  @override
  String gearConfidence(int pct) {
    return '$pct% निश्चित';
  }

  @override
  String get gearScanAgain => 'फिर से स्कैन करें';

  @override
  String get gearSaveToList => 'मेरे गियर में सेव करें';

  @override
  String get gearScanOff => 'गियर स्कैन अभी उपलब्ध नहीं है. विवरण खुद भरें.';

  @override
  String get gearScanQuota => 'आज के स्कैन पूरे हो गए. कल फिर कोशिश करें.';

  @override
  String get gearScanFailed =>
      'गियर पढ़ा नहीं जा सका. साफ़ फ़ोटो लें या खुद जोड़ें.';

  @override
  String get gearScanNothing => 'पढ़ने लायक कुछ नहीं मिला. विवरण खुद भरें.';

  @override
  String get gearFormNew => 'गियर जोड़ें';

  @override
  String get gearFormEdit => 'गियर बदलें';

  @override
  String get gearNameRequired => 'इसका नाम लिखें.';

  @override
  String get gearPriceInvalid => 'कीमत संख्या में लिखें.';

  @override
  String get gearEdit => 'बदलें';

  @override
  String get gearDelete => 'गियर हटाएँ';

  @override
  String gearDeleteConfirm(String name) {
    return '$name हटाएँ? इसकी लाइन का इतिहास और देखभाल भी हट जाएगी.';
  }

  @override
  String get gearSaveFailed =>
      'सेव नहीं हो सका. कनेक्शन जाँचें और फिर कोशिश करें.';

  @override
  String get gearPickDate => 'तारीख चुनें';

  @override
  String get tripShareTitle => 'यह यात्रा साझा करें';

  @override
  String get tripShareCommunity => 'कम्युनिटी में पोस्ट करें';

  @override
  String get tripShareApps => 'तस्वीरों के साथ साझा करें';

  @override
  String get tripShareIntro =>
      'कम्युनिटी पोस्ट में अभी सिर्फ़ लिखा हुआ जाता है। तस्वीरें WhatsApp जैसे दूसरे ऐप से भेजें। आपका रास्ता कभी शामिल नहीं होता।';

  @override
  String get tripShareNote =>
      'सिर्फ़ यह लिखा हुआ और ज़िला पोस्ट होगा। आपका रास्ता, तस्वीरें और सटीक स्थान इसी फ़ोन में रहेंगे।';

  @override
  String tripShareText(String duration, String distance, String catches) {
    return 'मेरी मछली पकड़ने की यात्रा: $duration घंटे, $distance, पकड़: $catches.';
  }

  @override
  String get tripLast => 'आपकी पिछली यात्रा';

  @override
  String get tripAll => 'सभी यात्राएँ';

  @override
  String get tripInterrupted => 'यह यात्रा समाप्त नहीं की गई';

  @override
  String get tripInterruptedBody =>
      'रिकॉर्डिंग के दौरान Koooi बंद हो गया। तब तक का सब कुछ सुरक्षित है। जारी रखें, या यात्रा को पूरी हुई मानकर सहेजें।';

  @override
  String get tripResume => 'रिकॉर्डिंग जारी रखें';

  @override
  String get tripFinish => 'पूरी हुई मानकर सहेजें';

  @override
  String get tripGpsWeak => 'GPS कमज़ोर है, अभी रिकॉर्ड नहीं हो रहा';

  @override
  String get seaTitle => 'लहरें और स्वेल';

  @override
  String get waveHeight => 'लहर की ऊँचाई';

  @override
  String forecastElsewhere(String place) {
    return 'आपका स्थान उपलब्ध नहीं है। ये जानकारी $place की है।';
  }

  @override
  String forecastFor(String place) {
    return '$place का पूर्वानुमान';
  }

  @override
  String forecastNear(String place) {
    return '$place के पास का पूर्वानुमान';
  }

  @override
  String get placeDubai => 'दुबई';

  @override
  String get placeKochi => 'कोच्चि';

  @override
  String get videoCreate => 'वीडियो स्टोरी बनाएँ';

  @override
  String get videoTitle => 'वीडियो स्टोरी';

  @override
  String get videoTripTitle => 'मेरी मछली पकड़ने की यात्रा';

  @override
  String get videoMadeWith => 'Koooi से बनाया गया';

  @override
  String get videoLoadingMap => 'आपके रास्ते का नक्शा लोड हो रहा है…';

  @override
  String get videoNoMap =>
      'आपके रास्ते का नक्शा लोड नहीं हो सका। इंटरनेट से जुड़कर फिर कोशिश करें। आपकी यात्रा इस फ़ोन में सुरक्षित है।';

  @override
  String get videoRetry => 'फिर कोशिश करें';

  @override
  String get videoTooShort =>
      'यह यात्रा वीडियो के लिए बहुत छोटी है। शुरुआत और अंत के आसपास का हिस्सा हमेशा छोड़ा जाता है।';

  @override
  String get videoLength => 'लंबाई';

  @override
  String get videoPhotos => 'वीडियो की तस्वीरें';

  @override
  String get videoPrivacy =>
      'वीडियो इसी फ़ोन पर बनता है और आपके साझा करने पर ही बाहर जाता है। इसमें आपके रास्ते का आकार, तट और तस्वीरों का समय दिखता है, इसलिए लोग इलाका पहचान सकते हैं। पहले और आखिरी 300 मीटर, जगहों के नाम और निर्देशांक नहीं दिखते।';

  @override
  String get videoMake => 'वीडियो बनाएँ और साझा करें';

  @override
  String get videoShareAgain => 'वीडियो साझा करें';

  @override
  String get videoFailed =>
      'वीडियो नहीं बन सका। देखें कि फ़ोन में जगह खाली है, फिर कोशिश करें।';

  @override
  String get videoPreview => 'वीडियो की झलक। चलाने या रोकने के लिए टैप करें।';

  @override
  String videoSeconds(String seconds) {
    return '$seconds से.';
  }

  @override
  String videoPhotosFit(String count) {
    return 'हटाने के लिए तस्वीर पर टैप करें। इस लंबाई में $count की जगह है; पहले पकड़, पूरी यात्रा में फैली हुई।';
  }

  @override
  String videoMaking(String percent) {
    return 'वीडियो बन रहा है: $percent. Koooi खुला रखें।';
  }

  @override
  String get pushOpen => 'खोलें';

  @override
  String inboxUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपठित सूचनाएँ',
      one: '1 अपठित सूचना',
    );
    return '$_temp0';
  }

  @override
  String inboxTideWindow(String start, String end) {
    return 'कल मछली पकड़ने का अच्छा समय, $start से $end तक: ज्वार पलटता है और हवा व लहरें शांत रहती हैं।';
  }

  @override
  String inboxGearLine(String gear) {
    return '$gear की लाइन';
  }

  @override
  String inboxGearDue(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'गियर के $count काम ध्यान माँगते हैं: $names',
      one: 'गियर का 1 काम ध्यान माँगता है: $names',
    );
    return '$_temp0';
  }

  @override
  String inboxEventTomorrow(String club, String time) {
    return '$club: कल $time बजे इवेंट।';
  }

  @override
  String get inboxEventTomorrowAny => 'क्लब का एक इवेंट कल शुरू होगा।';

  @override
  String inboxAdvisoryDanger(String title) {
    return 'सुरक्षा चेतावनी: $title';
  }

  @override
  String inboxAdvisoryCaution(String title) {
    return 'सुरक्षा सूचना: $title';
  }

  @override
  String get inboxPushNote =>
      'यही स्विच तय करते हैं कि इस फ़ोन पर कौन-सी सूचनाएँ आएँ।';

  @override
  String get inboxPrefTides => 'मछली पकड़ने का अच्छा समय (एक शाम पहले)';

  @override
  String get inboxPrefGear => 'गियर का बकाया रखरखाव';

  @override
  String get inboxPrefClubs => 'क्लब इवेंट (एक दिन पहले)';

  @override
  String get inboxPrefAdvisories => 'मेरे इलाक़े की सुरक्षा सूचनाएँ';

  @override
  String get diaryCollection => 'संग्रह';

  @override
  String collectionProgress(int caught, int total) {
    return '$total में से $caught मछलियाँ पकड़ीं';
  }

  @override
  String get collectionEverywhere => 'हर जगह';

  @override
  String get collectionAll => 'सभी';

  @override
  String get collectionCaught => 'पकड़ी हुई';

  @override
  String get collectionNotCaught => 'अभी नहीं पकड़ी';

  @override
  String get collectionSearch => 'मछली खोजें';

  @override
  String get collectionNoMatch => 'कोई मछली नहीं मिली.';

  @override
  String collectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार पकड़ी',
      one: '1 बार पकड़ी',
    );
    return '$_temp0';
  }

  @override
  String collectionNoPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count कैच में जगह नहीं है, इसलिए वे केवल हर जगह में गिने जाते हैं.',
      one: '1 कैच में जगह नहीं है, इसलिए वह केवल हर जगह में गिना जाता है.',
    );
    return '$_temp0';
  }

  @override
  String get collectionFirst => 'पहली बार';

  @override
  String get collectionLatest => 'पिछली बार';

  @override
  String get collectionLongest => 'सबसे लंबी';

  @override
  String get collectionHeaviest => 'सबसे भारी';

  @override
  String get collectionLivesIn => 'रहने की जगह';

  @override
  String get collectionRelease => 'यह मछली दबाव में है। कृपया इसे छोड़ दें।';

  @override
  String get collectionSaved => 'ऑफ़लाइन. यह पिछली बार लोड हुआ संग्रह है.';

  @override
  String get collectionFailed => 'संग्रह लोड नहीं हुआ';

  @override
  String get collectionFailedBody => 'कनेक्शन जाँचें और फिर कोशिश करें.';

  @override
  String get collectionSignIn => 'मछली संग्रह शुरू करने के लिए साइन इन करें';

  @override
  String get collectionSignInBody =>
      'आपकी पकड़ी हर किस्म की मछली एक कार्ड भरती है. इसे सिर्फ़ आप देख सकते हैं.';

  @override
  String get recordsTitle => 'व्यक्तिगत रिकॉर्ड';

  @override
  String get recordsOwn => 'आपके दर्ज किए माप के अनुसार.';

  @override
  String get recordsEmpty =>
      'मछली दर्ज करते समय लंबाई या वज़न जोड़ें, आपके रिकॉर्ड यहाँ दिखेंगे.';

  @override
  String get recordsWaiting =>
      'इस मछली का नया कैच सिंक होने का इंतज़ार कर रहा है.';

  @override
  String get recordsSaved => 'ऑफ़लाइन. ये पिछली बार लोड हुए रिकॉर्ड हैं.';

  @override
  String get recordsFailed => 'रिकॉर्ड लोड नहीं हुए.';

  @override
  String get recordsNotOnPhone =>
      'यह कैच अभी इस फ़ोन पर नहीं है. देखने के लिए डायरी सिंक करें.';
}
