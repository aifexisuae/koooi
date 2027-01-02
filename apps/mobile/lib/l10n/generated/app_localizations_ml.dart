// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'Koooi';

  @override
  String get tabToday => 'ഇന്ന്';

  @override
  String get tabMap => 'മാപ്പ്';

  @override
  String get tabLogCatch => 'മീൻ ചേർക്കുക';

  @override
  String get tabCommunity => 'കൂട്ടായ്മ';

  @override
  String get tabShops => 'കടകൾ';

  @override
  String get comingSoon => 'ഉടൻ വരുന്നു';

  @override
  String get comingSoonBody => 'Koooi-യുടെ ഈ ഭാഗം നിർമ്മാണത്തിലാണ്.';

  @override
  String get language => 'ഭാഷ';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageArabic => 'العربية';

  @override
  String get account => 'അക്കൗണ്ട്';

  @override
  String get accountTitle => 'നിങ്ങളുടെ അക്കൗണ്ട്';

  @override
  String get signInTitle => 'സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get signInIntro =>
      'ഞങ്ങൾ നിങ്ങൾക്ക് ഒരു കോഡ് ഇമെയിൽ ചെയ്യും. Koooi-യിൽ പുതിയതാണോ? അതേ കോഡ് നിങ്ങളുടെ അക്കൗണ്ട് തുടങ്ങും.';

  @override
  String get emailLabel => 'ഇമെയിൽ വിലാസം';

  @override
  String get sendCode => 'കോഡ് അയയ്ക്കുക';

  @override
  String codeSentTo(String email) {
    return '$email എന്ന വിലാസത്തിലേക്ക് ഞങ്ങൾ ഒരു കോഡ് അയച്ചു. ഇത് ഒരു മണിക്കൂറിനുള്ളിൽ കാലഹരണപ്പെടും.';
  }

  @override
  String get codeLabel => 'കോഡ്';

  @override
  String get verifyCode => 'സൈൻ ഇൻ';

  @override
  String get useDifferentEmail => 'മറ്റൊരു ഇമെയിൽ ഉപയോഗിക്കുക';

  @override
  String get signInUnavailable =>
      'സൈൻ ഇൻ ഇതുവരെ ലഭ്യമല്ല. അക്കൗണ്ടുകൾ സജ്ജമാക്കിക്കൊണ്ടിരിക്കുകയാണ്.';

  @override
  String get continueWithGoogle => 'Google ഉപയോഗിച്ച് തുടരുക';

  @override
  String get signInOr => 'അല്ലെങ്കിൽ';

  @override
  String get errorGoogle => 'Google സൈൻ ഇൻ പൂർത്തിയായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get setupTitle => 'നിങ്ങളുടെ പ്രൊഫൈൽ സജ്ജമാക്കുക';

  @override
  String get setupIntro =>
      'നിങ്ങളെക്കുറിച്ച് കുറച്ച് പറയൂ. ഇത് പിന്നീട് മാറ്റാം.';

  @override
  String get displayName => 'പ്രദർശന നാമം';

  @override
  String get homeLocation => 'സ്വന്തം സ്ഥലം';

  @override
  String get homeFromHere =>
      'നിങ്ങളുടെ ഇപ്പോഴത്തെ ലൊക്കേഷനിൽ നിന്ന്. മാറ്റാൻ ടാപ്പ് ചെയ്യുക.';

  @override
  String get homePrivacy =>
      'ലോകത്തിലെ ഏത് പട്ടണവും. പട്ടണം മാത്രമേ സൂക്ഷിക്കൂ, കൃത്യമായ സ്ഥാനം ഒരിക്കലുമില്ല.';

  @override
  String get homeUseHere => 'എന്റെ ഇപ്പോഴത്തെ ലൊക്കേഷൻ ഉപയോഗിക്കുക';

  @override
  String get homeSearch => 'പട്ടണമോ നഗരമോ തിരയുക';

  @override
  String get homeSearchHint => 'പട്ടണം, നഗരം അല്ലെങ്കിൽ പ്രദേശം';

  @override
  String get homeSearchNone =>
      'സ്ഥലങ്ങളൊന്നും കണ്ടെത്തിയില്ല. അക്ഷരത്തെറ്റ് പരിശോധിക്കുക, അല്ലെങ്കിൽ അടുത്തുള്ള നഗരം തിരയുക.';

  @override
  String get homeSearchFailed =>
      'തിരയൽ ഇപ്പോൾ പ്രവർത്തിക്കുന്നില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get homeLocationOff =>
      'Koooi-യ്ക്ക് ലൊക്കേഷൻ ഓഫാണ്. ഫോണിന്റെ ക്രമീകരണങ്ങളിൽ ഓണാക്കുക, അല്ലെങ്കിൽ താഴെ തിരയുക.';

  @override
  String get homeHereFailed =>
      'നിങ്ങൾ ഉള്ള പട്ടണം കണ്ടെത്താനായില്ല. താഴെ തിരയുക.';

  @override
  String get homeOpenSettings => 'ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get appLanguage => 'ആപ്പ് ഭാഷ';

  @override
  String get acceptTerms =>
      'ഉപയോഗ നിബന്ധനകളും സ്വകാര്യതാ അറിയിപ്പും ഞാൻ അംഗീകരിക്കുന്നു.';

  @override
  String get confirmAdult =>
      'എനിക്ക് 18 വയസ്സോ അതിൽ കൂടുതലോ ഉണ്ടെന്ന് ഞാൻ സ്ഥിരീകരിക്കുന്നു.';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get saved => 'സേവ് ചെയ്തു.';

  @override
  String signedInAs(String email) {
    return '$email ആയി സൈൻ ഇൻ ചെയ്തിരിക്കുന്നു';
  }

  @override
  String get signOut => 'സൈൻ ഔട്ട്';

  @override
  String get profilePrivate =>
      'നിങ്ങളുടെ പ്രൊഫൈൽ സ്വകാര്യമാണ്. നിങ്ങൾക്ക് മാത്രമേ കാണാനാകൂ.';

  @override
  String get welcomeHeadline => 'ഓരോ യാത്രയിലും മികച്ച മീൻപിടിത്തം';

  @override
  String get welcomeTagline =>
      'പിടിച്ച മീൻ ഏതെന്നും മീൻ കൊത്തുന്ന സമയവും അറിയൂ. ഓരോ യാത്രയുടെയും സ്വകാര്യ ഡയറി സൂക്ഷിക്കൂ.';

  @override
  String get exploreAsGuest => 'അതിഥിയായി കാണുക';

  @override
  String get groupProfile => 'പ്രൊഫൈൽ';

  @override
  String get groupMore => 'കൂടുതൽ';

  @override
  String get privateProfileShort => 'സ്വകാര്യ പ്രൊഫൈൽ';

  @override
  String get signInToLog => 'നിങ്ങളുടെ മീനുകൾ രേഖപ്പെടുത്താൻ സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get signInToLogBody =>
      'നിങ്ങളുടെ മീൻ ഡയറി സ്വകാര്യമാണ്, അത് നിങ്ങളുടെ അക്കൗണ്ടിൽ സൂക്ഷിക്കും.';

  @override
  String get signInToCommunity => 'കമ്മ്യൂണിറ്റിയിൽ ചേരാൻ സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get signInToCommunityBody =>
      'അടുത്തുള്ള ചൂണ്ടക്കാരുടെ പോസ്റ്റുകൾ കാണുക, നിങ്ങളുടെ മീൻപിടിത്തം പങ്കിടുക, മറ്റുള്ളവരെ ഫോളോ ചെയ്യുക.';

  @override
  String get errorInvalidEmail => 'ശരിയായ ഇമെയിൽ വിലാസം നൽകുക.';

  @override
  String get errorInvalidCode =>
      'കോഡ് തെറ്റാണ് അല്ലെങ്കിൽ കാലഹരണപ്പെട്ടു. ഏറ്റവും പുതിയ ഇമെയിൽ നോക്കി വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get errorTooMany =>
      'ശ്രമങ്ങൾ കൂടുതലായി. കുറച്ച് മിനിറ്റ് കഴിഞ്ഞ് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get errorNameRequired => 'ഒരു പ്രദർശന നാമം നൽകുക (60 അക്ഷരങ്ങൾ വരെ).';

  @override
  String get errorHomeRequired => 'നിങ്ങളുടെ സ്വന്തം സ്ഥലം തിരഞ്ഞെടുക്കുക.';

  @override
  String get errorTermsRequired =>
      'ഉപയോഗ നിബന്ധനകളും സ്വകാര്യതാ അറിയിപ്പും അംഗീകരിക്കുക.';

  @override
  String get errorAdultRequired =>
      'നിങ്ങൾക്ക് 18 വയസ്സോ അതിൽ കൂടുതലോ ഉണ്ടെന്ന് സ്ഥിരീകരിക്കുക.';

  @override
  String get errorGeneric => 'എന്തോ പിശക് സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get sampleData => 'സാമ്പിൾ ഡാറ്റ';

  @override
  String get prototypeNotice =>
      'പ്രോട്ടോടൈപ്പ്: ഇവിടെയുള്ളതെല്ലാം സാമ്പിൾ ഡാറ്റയാണ്. ഒന്നും നിങ്ങളുടെ അക്കൗണ്ടിൽ സേവ് ചെയ്യുന്നില്ല.';

  @override
  String get habitatFreshwater => 'ശുദ്ധജലം';

  @override
  String get habitatBrackish => 'ഓരുജലം';

  @override
  String get habitatMarine => 'കടൽ';

  @override
  String get waterBackwater => 'കായൽ';

  @override
  String get waterRiver => 'പുഴ';

  @override
  String get waterSea => 'കടൽ';

  @override
  String get waterReservoir => 'ജലസംഭരണി';

  @override
  String get waterPond => 'കുളം അല്ലെങ്കിൽ തോട്';

  @override
  String get moonNew => 'അമാവാസി';

  @override
  String get moonWaxingCrescent => 'വളരുന്ന ചന്ദ്രക്കല';

  @override
  String get moonFirstQuarter => 'ശുക്ലപക്ഷ അഷ്ടമി';

  @override
  String get moonWaxingGibbous => 'വളരുന്ന ചന്ദ്രൻ';

  @override
  String get moonFull => 'പൗർണ്ണമി';

  @override
  String get moonWaningGibbous => 'കുറയുന്ന ചന്ദ്രൻ';

  @override
  String get moonLastQuarter => 'കൃഷ്ണപക്ഷ അഷ്ടമി';

  @override
  String get moonWaningCrescent => 'കുറയുന്ന ചന്ദ്രക്കല';

  @override
  String get advisoryLabel => 'മുന്നറിയിപ്പ്';

  @override
  String advisorySource(String source, String date) {
    return 'ഉറവിടം: $source · $date വരെ';
  }

  @override
  String get moonCardTitle => 'ചന്ദ്രനും തീറ്റ സമയവും';

  @override
  String moonLit(String percent) {
    return '$percent പ്രകാശിതം';
  }

  @override
  String get windowMajor => 'പ്രധാനം';

  @override
  String get windowMinor => 'ചെറുത്';

  @override
  String get windowNow => 'ഇപ്പോൾ';

  @override
  String get nextWindowTitle => 'അടുത്ത തീറ്റ സമയം';

  @override
  String get windowOnNowTitle => 'ഇപ്പോൾ തീറ്റ സമയം';

  @override
  String windowStartsAt(String time) {
    return '$time-ന് തുടങ്ങും';
  }

  @override
  String windowUntil(String time) {
    return '$time വരെ';
  }

  @override
  String get moonApproximate =>
      'നിങ്ങളുടെ സ്ഥലത്തേക്കുള്ള സമയം, ഫോണിൽ തന്നെ കണക്കാക്കിയത്. ആസൂത്രണത്തിനുള്ള സൂചന മാത്രം, മീൻ കിട്ടുമെന്ന പ്രവചനമല്ല.';

  @override
  String get weatherCardTitle => 'കാലാവസ്ഥ';

  @override
  String weatherWind(String speed, String direction) {
    return 'കാറ്റ് $speed കി.മീ/മണിക്കൂർ $direction';
  }

  @override
  String weatherRain(String percent) {
    return 'മഴ സാധ്യത $percent';
  }

  @override
  String get weatherPartlyCloudy => 'ഭാഗികമായി മേഘാവൃതം';

  @override
  String updatedMinutesAgo(int minutes) {
    return '$minutes മിനിറ്റ് മുമ്പ് പുതുക്കി';
  }

  @override
  String get staleWarning =>
      'പഴയതായിരിക്കാം. പോകുന്നതിന് മുമ്പ് വീണ്ടും നോക്കുക.';

  @override
  String get tideCardTitle => 'വേലിയേറ്റം';

  @override
  String get tideHigh => 'വേലിയേറ്റം';

  @override
  String get tideLow => 'വേലിയിറക്കം';

  @override
  String tideStation(String name) {
    return 'സ്റ്റേഷൻ: $name';
  }

  @override
  String get rangeNote =>
      'കാറ്റും തിരമാലയും പല പ്രവചനങ്ങളിലെ ഏറ്റവും കുറഞ്ഞതു മുതൽ കൂടിയതു വരെ കാണിക്കുന്നു. കൂടിയതിന് തയ്യാറെടുക്കുക; കടൽ അതിലും പ്രക്ഷുബ്ധമാകാം.';

  @override
  String get tideUnavailable => 'ഈ സ്ഥലത്തിന് വേലിയേറ്റ വിവരം ലഭ്യമല്ല.';

  @override
  String get savedSpots => 'നിങ്ങളുടെ സ്ഥലങ്ങൾ';

  @override
  String get privateSpot => 'സ്വകാര്യം';

  @override
  String get logCatchCta => 'മീൻ രേഖപ്പെടുത്തുക';

  @override
  String nearDistrict(String district) {
    return '$district സമീപം';
  }

  @override
  String get nearYou => 'നിങ്ങളുടെ അടുത്ത്';

  @override
  String get locationFinding => 'നിങ്ങളുടെ സ്ഥലം കണ്ടെത്തുന്നു…';

  @override
  String get locationNotFound =>
      'സ്ഥാനം കണ്ടെത്തിയില്ല · വീണ്ടും ശ്രമിക്കാൻ തൊടുക';

  @override
  String get locationOffTap => 'ലൊക്കേഷൻ ഓഫാണ് · അനുവദിക്കാൻ ടാപ്പ് ചെയ്യുക';

  @override
  String get diary => 'ഡയറി';

  @override
  String get mapSearchHint => 'സ്ഥലങ്ങൾ മലയാളത്തിലോ ഇംഗ്ലീഷിലോ തിരയുക';

  @override
  String get filterAll => 'എല്ലാം';

  @override
  String get layerShops => 'സമീപത്തെ കടകൾ';

  @override
  String get mapNoResults =>
      'പൊരുത്തപ്പെടുന്ന സ്ഥലങ്ങളില്ല. മറ്റൊരു പേരോ ഫിൽട്ടറോ ശ്രമിക്കുക.';

  @override
  String get mapShowList => 'പട്ടിക കാണിക്കുക';

  @override
  String get mapShowMap => 'മാപ്പ് കാണിക്കുക';

  @override
  String get mapSampleNote =>
      'സാമ്പിൾ രൂപരേഖ മാപ്പ്. യഥാർത്ഥ മാപ്പ് അടുത്ത ഘട്ടത്തിൽ.';

  @override
  String get openSpot => 'സ്ഥലം തുറക്കുക';

  @override
  String get spotAccess => 'എത്തിച്ചേരൽ';

  @override
  String spotSource(String source, String date) {
    return 'ഉറവിടം: $source · $date-ന് പരിശോധിച്ചു';
  }

  @override
  String get spotRecentCatches => 'ഇവിടെ അടുത്തിടെ പങ്കുവച്ച മീനുകൾ';

  @override
  String get spotNoCatches => 'ഇതുവരെ പങ്കുവച്ച മീനുകളില്ല.';

  @override
  String get spotSave => 'സ്വകാര്യമായി സേവ് ചെയ്യുക';

  @override
  String get spotSaved => 'നിങ്ങളുടെ സ്വകാര്യ സ്ഥലങ്ങളിൽ സേവ് ചെയ്തു';

  @override
  String get spotSuggestCorrection => 'തിരുത്ത് നിർദ്ദേശിക്കുക';

  @override
  String get correctionSent =>
      'നന്ദി. പൂർണ്ണ ആപ്പിൽ ഇത് ഞങ്ങളുടെ ടീമിന്റെ പരിശോധനയ്ക്ക് പോകും.';

  @override
  String get spotPrivateNote =>
      'ഈ സ്ഥലം നിങ്ങൾക്ക് മാത്രമേ കാണാനാകൂ. കൃത്യമായ സ്ഥാനം ഒരിക്കലും പങ്കുവയ്ക്കില്ല.';

  @override
  String get spotLocalityNote =>
      'പൊതു സ്ഥലങ്ങൾ പ്രദേശ തലത്തിലാണ് കാണിക്കുന്നത്.';

  @override
  String get spotShopNearby => 'സമീപത്ത് ചൂണ്ട കട';

  @override
  String get spotNotFound => 'ഈ സ്ഥലം ലഭ്യമല്ല.';

  @override
  String get released => 'തിരികെ വിട്ടു';

  @override
  String get logStepPhoto => 'ഫോട്ടോ ചേർക്കുക';

  @override
  String get logTakePhoto => 'ഫോട്ടോ എടുക്കുക';

  @override
  String get logChooseGallery => 'ഗാലറിയിൽ നിന്ന് തിരഞ്ഞെടുക്കുക';

  @override
  String get logNoPhoto => 'ഫോട്ടോ ഇല്ലാതെ രേഖപ്പെടുത്തുക';

  @override
  String get logPhotoSampleNote =>
      'നിങ്ങളുടെ ഫോട്ടോ ഫോണിലും ഡയറിയിലും സ്വകാര്യമായി തുടരും. മത്സ്യ നിർദ്ദേശങ്ങൾ ഇപ്പോൾ സാമ്പിളുകളാണ്.';

  @override
  String get logPhotoAiNote =>
      'നിങ്ങളുടെ ഫോട്ടോ ഡയറിയിൽ സ്വകാര്യമായി തുടരും. മീൻ ഏതെന്ന് നിർദ്ദേശിക്കാൻ അത് ഒരു AI സേവനത്തിലേക്ക് അയയ്ക്കും.';

  @override
  String get fishIdOff =>
      'മീൻ നിർദ്ദേശങ്ങൾ ഇപ്പോൾ ലഭ്യമല്ല. ഇനം സ്വയം തിരഞ്ഞെടുക്കുക.';

  @override
  String get fishIdQuota =>
      'ഇന്നത്തെ മീൻ നിർദ്ദേശങ്ങൾ തീർന്നു. ഇനം സ്വയം തിരഞ്ഞെടുക്കുക.';

  @override
  String get fishIdFailed =>
      'ഫോട്ടോ പരിശോധിക്കാനായില്ല. ഇനം സ്വയം തിരഞ്ഞെടുക്കുക, അല്ലെങ്കിൽ വീണ്ടും തുടങ്ങുക.';

  @override
  String get fishIdNone =>
      'ഞങ്ങളുടെ മീൻ പട്ടികയിൽ ചേരുന്നതൊന്നും കണ്ടെത്തിയില്ല. ഇനം സ്വയം തിരഞ്ഞെടുക്കുക.';

  @override
  String get logPhotoFailed =>
      'ക്യാമറയോ ഫോട്ടോകളോ തുറക്കാനായില്ല. ആപ്പിന്റെ അനുമതികൾ പരിശോധിക്കുക.';

  @override
  String get logIdentifying => 'നിങ്ങളുടെ ഫോട്ടോ പരിശോധിക്കുന്നു…';

  @override
  String get logSuggestions => 'ഇത് ഏത് മീനാണ്?';

  @override
  String get logAiDisclaimer =>
      'ഇവ നിർദ്ദേശങ്ങൾ മാത്രമാണ്. മീൻ ഏതെന്ന് നിങ്ങൾ തീരുമാനിക്കുക.';

  @override
  String logConfidence(String percent) {
    return '$percent സാമ്യം';
  }

  @override
  String get logNoneOfThese => 'ഇവയൊന്നുമല്ല, ഞാൻ തിരഞ്ഞെടുക്കാം';

  @override
  String get logPickSpecies => 'മീൻ ഇനം തിരഞ്ഞെടുക്കുക';

  @override
  String get logUnknownSpecies => 'എനിക്കറിയില്ല';

  @override
  String get suggestSpeciesTitle => 'ഒരു മീൻ നിർദ്ദേശിക്കുക';

  @override
  String get suggestSpeciesHint =>
      'പട്ടികയിൽ ഇല്ലേ? ഞങ്ങളുടെ ക്യൂറേറ്റർമാരെ അറിയിക്കുക.';

  @override
  String get suggestSpeciesName => 'മീനിന്റെ പേര്';

  @override
  String get suggestSpeciesSend => 'അയയ്ക്കുക';

  @override
  String get suggestSpeciesThanks => 'നന്ദി. ഒരു ക്യൂറേറ്റർ ഇത് പരിശോധിക്കും.';

  @override
  String get logDetails => 'മീനിന്റെ വിവരങ്ങൾ';

  @override
  String get logChange => 'മാറ്റുക';

  @override
  String get logWhen => 'എപ്പോൾ';

  @override
  String get logWhere => 'എവിടെ';

  @override
  String get logWeightKg => 'ഭാരം (കി.ഗ്രാം)';

  @override
  String get logLengthCm => 'നീളം (സെ.മീ)';

  @override
  String get logBait => 'ഇര അല്ലെങ്കിൽ ലൂർ';

  @override
  String get logNote => 'കഥ അല്ലെങ്കിൽ കുറിപ്പ്';

  @override
  String get logReleased => 'ഈ മീനിനെ തിരികെ വിട്ടു';

  @override
  String get logKeepPrivate => 'സ്വകാര്യമായി സൂക്ഷിക്കുക';

  @override
  String get logKeepPrivateHelp =>
      'നിങ്ങൾക്ക് മാത്രം കാണാം. പിന്നീട് സുരക്ഷിതമായ കാർഡ് പങ്കുവയ്ക്കാം.';

  @override
  String get logSaveDraft => 'ഡയറിയിൽ സേവ് ചെയ്യുക';

  @override
  String get logSavedOnPhone =>
      'ഈ ഫോണിൽ സേവ് ചെയ്തു. അക്കൗണ്ടുകൾ സജീവമാകുമ്പോൾ സിങ്ക് ചെയ്യും.';

  @override
  String get logInvalidNumber => 'ഒരു സംഖ്യ നൽകുക, ഉദാ. 1.5';

  @override
  String get logStartOver => 'വീണ്ടും തുടങ്ങുക';

  @override
  String get unknownSpecies => 'തിരിച്ചറിയാത്ത മീൻ';

  @override
  String get diaryCatches => 'മീനുകൾ';

  @override
  String get diaryAnalytics => 'വിശകലനം';

  @override
  String get diaryOnThisPhone => 'ഈ ഫോണിൽ';

  @override
  String get liveConditionsTitle => 'ഇപ്പോഴത്തെ സാഹചര്യം';

  @override
  String get liveAir => 'വായു';

  @override
  String get liveWind => 'കാറ്റ്';

  @override
  String get liveRain => 'മഴ സാധ്യത';

  @override
  String get liveWaves => 'തിരമാല';

  @override
  String get liveSea => 'കടൽ';

  @override
  String get liveSunrise => 'സൂര്യോദയം';

  @override
  String get liveSunset => 'സൂര്യാസ്തമയം';

  @override
  String get mapSaveSpotTitle => 'ഈ സ്ഥലം സേവ് ചെയ്യുക';

  @override
  String get mapSpotName => 'സ്ഥലത്തിന്റെ പേര്';

  @override
  String get mapSpotPrivateNote =>
      'സ്വകാര്യം. കൃത്യമായ സ്ഥലം നിങ്ങൾക്ക് മാത്രമേ കാണാനാകൂ.';

  @override
  String get mapSaveSpot => 'സ്ഥലം സേവ് ചെയ്യുക';

  @override
  String get mapSpotSaved => 'സ്ഥലം സേവ് ചെയ്തു.';

  @override
  String get mapMyLocation => 'എന്റെ സ്ഥലം';

  @override
  String get mapSpotNotSaved =>
      'സ്ഥലം സേവ് ചെയ്യാനായില്ല. ഓൺലൈനാകുമ്പോൾ വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get mapSignInToSave => 'സ്വന്തം സ്ഥലങ്ങൾ സേവ് ചെയ്യാൻ സൈൻ ഇൻ ചെയ്യുക.';

  @override
  String get logSavedSyncing =>
      'സേവ് ചെയ്തു. ഓൺലൈനാകുമ്പോൾ നിങ്ങളുടെ അക്കൗണ്ടിലേക്ക് സിങ്ക് ചെയ്യും.';

  @override
  String get logNoSpot => 'സേവ് ചെയ്ത സ്ഥലമില്ല';

  @override
  String get logUseArea => 'എന്റെ ഏകദേശ പ്രദേശം ഉപയോഗിക്കുക';

  @override
  String get logUseAreaHelp =>
      'ഏകദേശം 11 കി.മീ. ആയി ചുരുക്കിയത്, ജില്ല കണ്ടെത്താൻ മാത്രം. കൃത്യമായ സ്ഥാനം ഈ ഫോണിൽ തന്നെ.';

  @override
  String get logSaveCatch => 'മീൻപിടിത്തം സേവ് ചെയ്യുക';

  @override
  String get diarySynced => 'സിങ്ക് ചെയ്തു';

  @override
  String get diaryWaitingToSync => 'സിങ്കിനായി കാത്തിരിക്കുന്നു';

  @override
  String get diarySyncNow => 'ഇപ്പോൾ സിങ്ക് ചെയ്യുക';

  @override
  String get diarySyncOffline => 'ഓഫ്‌ലൈൻ. പിന്നീട് സിങ്ക് ചെയ്യും';

  @override
  String get diaryEmptySignedIn =>
      'ഇതുവരെ മീൻപിടിത്തങ്ങളില്ല. ആദ്യത്തേത് രേഖപ്പെടുത്തൂ, അത് ഇവിടെ കാണാം.';

  @override
  String get diaryEmpty => 'ഇതുവരെ മീനുകളില്ല. ആദ്യത്തേത് രേഖപ്പെടുത്തൂ!';

  @override
  String get diaryDeleteDraft => 'ഈ ഡ്രാഫ്റ്റ് ഇല്ലാതാക്കണോ?';

  @override
  String get diaryDeleteBody =>
      'ഇത് ഈ ഫോണിൽ മാത്രമാണ്, അതിനാൽ തിരികെ ലഭിക്കില്ല.';

  @override
  String get delete => 'ഇല്ലാതാക്കുക';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get share => 'പങ്കുവയ്ക്കുക';

  @override
  String get statCatches => 'മീനുകൾ';

  @override
  String get statSpecies => 'ഇനങ്ങൾ';

  @override
  String get statReleased => 'തിരികെ വിട്ടവ';

  @override
  String get statBySpecies => 'ഇനം തിരിച്ച്';

  @override
  String get statByMoon => 'ചന്ദ്രന്റെ ഘട്ടം തിരിച്ച്';

  @override
  String get statPersonalBests => 'വ്യക്തിഗത മികച്ചവ';

  @override
  String get statByTime => 'സമയം തിരിച്ച്';

  @override
  String get statBySpot => 'സ്ഥലം തിരിച്ച്';

  @override
  String get timeDawn => 'പുലർച്ച (4–8)';

  @override
  String get timeDay => 'പകൽ (8–4)';

  @override
  String get timeDusk => 'സന്ധ്യ (4–8)';

  @override
  String get timeNight => 'രാത്രി (8–4)';

  @override
  String statZeroTrips(int count) {
    return 'മീൻ കിട്ടാത്ത $count യാത്രകളും കണക്കിലുണ്ട്.';
  }

  @override
  String get shareTitle => 'പങ്കുവയ്ക്കൽ പ്രിവ്യൂ';

  @override
  String get shareWhatPublic => 'പൊതുവായി കാണുന്നത്';

  @override
  String get sharePublicPhoto => 'ഫോട്ടോ, ഇനം, തീയതി';

  @override
  String sharePublicDistrict(String district) {
    return 'ജില്ല മാത്രം: $district';
  }

  @override
  String get sharePrivateSpot => 'കൃത്യമായ സ്ഥലവും GPS-ഉം സ്വകാര്യം';

  @override
  String get sharePrivateNotes => 'നിങ്ങളുടെ കുറിപ്പുകൾ സ്വകാര്യം';

  @override
  String get shareMapBlurred => 'മാപ്പ് ജില്ലാ തലത്തിൽ മങ്ങിച്ചു';

  @override
  String get shareCopyCaption => 'അടിക്കുറിപ്പ് പകർത്തുക';

  @override
  String get shareCaptionCopied => 'അടിക്കുറിപ്പ് പകർത്തി';

  @override
  String shareCaption(String species, String district, String date) {
    return '$date-ന് $district-ൽ പിടിച്ച $species. Koooi-യിൽ രേഖപ്പെടുത്തിയത്.';
  }

  @override
  String get sharePublish => 'കൂട്ടായ്മയിൽ പ്രസിദ്ധീകരിക്കുക';

  @override
  String get sharePublishPrototype =>
      'പ്രോട്ടോടൈപ്പ്: ഒന്നും പ്രസിദ്ധീകരിച്ചിട്ടില്ല.';

  @override
  String get shareNeedsSync =>
      'ഈ മീൻ സിങ്ക് ആകുന്നതുവരെ കാത്തിരുന്ന് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get sharePublicDistrictAuto => 'ജില്ല മാത്രം, Koooi കണ്ടെത്തുന്നത്';

  @override
  String get sharePublicSpecies => 'ഇനം, ദിവസം, വലിപ്പം';

  @override
  String get feedAll => 'എല്ലാം';

  @override
  String get feedNearMe => 'എന്റെ അടുത്ത്';

  @override
  String get feedCatches => 'മീനുകൾ';

  @override
  String get feedQuestions => 'ചോദ്യങ്ങൾ';

  @override
  String get clubsAndEvents => 'ക്ലബ്ബുകളും പരിപാടികളും';

  @override
  String get postReact => 'ഇഷ്ടം';

  @override
  String postComments(int count) {
    return '$count കമന്റുകൾ';
  }

  @override
  String get postReport => 'റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String postBlock(String name) {
    return '$name-നെ ബ്ലോക്ക് ചെയ്യുക';
  }

  @override
  String get postReportTitle => 'എന്തുകൊണ്ടാണ് റിപ്പോർട്ട് ചെയ്യുന്നത്?';

  @override
  String get reportSpam => 'സ്പാം അല്ലെങ്കിൽ വിൽപ്പന';

  @override
  String get reportUnsafe =>
      'സുരക്ഷിതമല്ലാത്ത അല്ലെങ്കിൽ നിയമവിരുദ്ധ മീൻപിടിത്തം';

  @override
  String get reportAbuse => 'അധിക്ഷേപം അല്ലെങ്കിൽ ഉപദ്രവം';

  @override
  String get reportSent =>
      'നന്ദി. പൂർണ്ണ ആപ്പിൽ മോഡറേറ്റർമാർ റിപ്പോർട്ടുകൾ പരിശോധിക്കും.';

  @override
  String blockedUser(String name) {
    return '$name-ന്റെ പോസ്റ്റുകൾ ഇനി കാണില്ല.';
  }

  @override
  String get undo => 'പഴയപടിയാക്കുക';

  @override
  String get newPost => 'പുതിയ പോസ്റ്റ്';

  @override
  String get newPostHint => 'ഒരു കഥ പങ്കുവയ്ക്കൂ അല്ലെങ്കിൽ ചോദ്യം ചോദിക്കൂ';

  @override
  String get postAction => 'പോസ്റ്റ് ചെയ്യുക';

  @override
  String get postPrototype => 'പ്രോട്ടോടൈപ്പ്: ഒന്നും പോസ്റ്റ് ചെയ്തിട്ടില്ല.';

  @override
  String get feedEmpty => 'ഇവിടെ ഇതുവരെ പോസ്റ്റുകളില്ല.';

  @override
  String eventEntries(int count) {
    return '$count എൻട്രികൾ';
  }

  @override
  String get eventRules => 'നിയമങ്ങൾ';

  @override
  String get eventEnter => 'ഈ പരിപാടിയിൽ ചേരുക';

  @override
  String get eventEnterPrototype =>
      'പ്രോട്ടോടൈപ്പ്: ക്ലബ് അക്കൗണ്ടുകൾ വരുമ്പോൾ എൻട്രി തുറക്കും.';

  @override
  String eventOrganiser(String club) {
    return 'സംഘാടകർ: $club';
  }

  @override
  String get shopsVerified => 'പരിശോധിച്ച കട';

  @override
  String get shopsPending => 'പരിശോധന ബാക്കി';

  @override
  String get shopsOffers => 'ഓഫറുകൾ';

  @override
  String get shopsList => 'കടകൾ';

  @override
  String shopHours(String hours) {
    return 'തുറക്കുന്ന സമയം $hours';
  }

  @override
  String get offerSponsored => 'സ്പോൺസർ ചെയ്തത്';

  @override
  String offerValidUntil(String date) {
    return '$date വരെ സാധുവാണ്';
  }

  @override
  String get offerExpired => 'കാലാവധി കഴിഞ്ഞു';

  @override
  String get offerTerms => 'നിബന്ധനകൾ';

  @override
  String get offerClaim => 'ഓഫർ നേടുക';

  @override
  String get offerShowAtCounter =>
      'ഈ കോഡ് കൗണ്ടറിൽ കാണിക്കുക. കട ഒരിക്കൽ മാത്രം സ്ഥിരീകരിക്കും.';

  @override
  String get offerSampleCode => 'സാമ്പിൾ കോഡ്. കടകളിൽ ഇത് പ്രവർത്തിക്കില്ല.';

  @override
  String get offerNotFound => 'ഈ ഓഫർ ലഭ്യമല്ല.';

  @override
  String get settings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get settingsColourTheme => 'നിറ തീം';

  @override
  String get settingsColourThemeHint =>
      'നിങ്ങൾക്ക് ഇഷ്ടമുള്ള നിറങ്ങൾ തിരഞ്ഞെടുക്കുക. ഈ ഉപകരണത്തിൽ സേവ് ചെയ്യും.';

  @override
  String get settingsDefaultTag => 'ഡിഫോൾട്ട്';

  @override
  String get themeOcean => 'കടൽ നീലയും സൂര്യപ്രകാശവും';

  @override
  String get themeElectric => 'ഇലക്ട്രിക് നീലയും പവിഴവും';

  @override
  String get themeIndigo => 'ഇൻഡിഗോയും പിങ്കും';

  @override
  String get themeNavy => 'നേവി നീലയും നാരങ്ങപ്പച്ചയും';

  @override
  String get themePremium => 'ഓഷ്യൻ പ്രീമിയം (ആഴക്കടലും ആമ്പറും)';

  @override
  String get liveHighTide => 'വേലിയേറ്റം';

  @override
  String get liveLowTide => 'വേലിയിറക്കം';

  @override
  String get liveTideNote =>
      'വേലിയേറ്റ സമയങ്ങൾ ഒരു പ്രവചന മാതൃകയാണ്, ഔദ്യോഗിക പട്ടികയല്ല.';

  @override
  String advisoryFor(String region) {
    return '$region അറിയിപ്പ്';
  }

  @override
  String get communityPost => 'കമ്മ്യൂണിറ്റിയിൽ പോസ്റ്റ് ചെയ്യുക';

  @override
  String get communityPosted => 'കമ്മ്യൂണിറ്റി ഫീഡിൽ പോസ്റ്റ് ചെയ്തു.';

  @override
  String get communityOff => 'കമ്മ്യൂണിറ്റി പോസ്റ്റുകൾ ഇതുവരെ തുറന്നിട്ടില്ല.';

  @override
  String get communityNeedsDistrict =>
      'ഈ മീനിന് ഇതുവരെ സ്ഥലമില്ല. ഒരു സ്ഥലം ചേർത്ത് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get communityAnonymous => 'ചൂണ്ടക്കാരൻ';

  @override
  String get communityBlockAuthor => 'ഈ ആളെ തടയുക';

  @override
  String get communityBlocked => 'തടഞ്ഞു. ഇനി അവരുടെ പോസ്റ്റുകൾ കാണില്ല.';

  @override
  String get communityCommentHint => 'ഒരു കമന്റ് എഴുതുക';

  @override
  String get communityCommentSend => 'അയയ്ക്കുക';

  @override
  String get communityComments => 'കമന്റുകൾ';

  @override
  String get communityDistrict => 'ജില്ല';

  @override
  String get communityFollow => 'പിന്തുടരുക';

  @override
  String get communityFollowed => 'പിന്തുടരുന്നു';

  @override
  String get communityNoComments => 'ഇതുവരെ കമന്റുകളില്ല.';

  @override
  String get communityReported => 'നന്ദി. ഒരു മോഡറേറ്റർ ഇത് പരിശോധിക്കും.';

  @override
  String get communityStoryPosted => 'നിങ്ങളുടെ കഥ പോസ്റ്റ് ചെയ്തു.';

  @override
  String get communityUnfollow => 'പിന്തുടരൽ നിർത്തുക';

  @override
  String get communityUnfollowed => 'പിന്തുടരൽ നിർത്തി';

  @override
  String get feedFollowing => 'പിന്തുടരുന്നവർ';

  @override
  String get feedStories => 'കഥകൾ';

  @override
  String get reportOther => 'മറ്റെന്തെങ്കിലും';

  @override
  String get reportPrivateInfo => 'സ്വകാര്യ വിവരങ്ങൾ പങ്കിടുന്നു';

  @override
  String get learnTitle => 'പഠിക്കാം';

  @override
  String get learnEmpty => 'ഇതുവരെ ലേഖനങ്ങളില്ല. ഉടൻ വീണ്ടും നോക്കൂ.';

  @override
  String get learnFallback =>
      'ഇതുവരെ നിങ്ങളുടെ ഭാഷയിലില്ല, അതിനാൽ ഇംഗ്ലീഷിൽ കാണിക്കുന്നു.';

  @override
  String get inboxTitle => 'അറിയിപ്പുകൾ';

  @override
  String get inboxEmpty =>
      'പുതിയതൊന്നുമില്ല. ആരെങ്കിലും കമന്റ് ചെയ്യുകയോ ലൈക്ക് ചെയ്യുകയോ പിന്തുടരുകയോ ചെയ്താൽ അറിയിക്കാം.';

  @override
  String get inboxMarkAll => 'എല്ലാം വായിച്ചതായി അടയാളപ്പെടുത്തുക';

  @override
  String get inboxComment => 'നിങ്ങളുടെ പോസ്റ്റിൽ ഒരാൾ കമന്റ് ചെയ്തു.';

  @override
  String inboxLike(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേർ നിങ്ങളുടെ പോസ്റ്റ് ലൈക്ക് ചെയ്തു.',
      one: 'ഒരാൾ നിങ്ങളുടെ പോസ്റ്റ് ലൈക്ക് ചെയ്തു.',
    );
    return '$_temp0';
  }

  @override
  String get inboxFollow => 'ഒരാൾ നിങ്ങളെ പിന്തുടരാൻ തുടങ്ങി.';

  @override
  String get inboxRemoved =>
      'നിങ്ങൾ പോസ്റ്റ് ചെയ്ത ഒന്ന് മോഡറേറ്റർ നീക്കം ചെയ്തു. കാരണം കാണാനോ അപ്പീൽ നൽകാനോ ടാപ്പ് ചെയ്യുക.';

  @override
  String get removalsTitle => 'മോഡറേറ്റർമാർ നീക്കം ചെയ്തവ';

  @override
  String get removalsIntro =>
      'ഈ പോസ്റ്റുകളോ കമന്റുകളോ നീക്കം ചെയ്തു. ഓരോന്നിനും 30 ദിവസത്തിനകം ഒരിക്കൽ അപ്പീൽ നൽകാം. മറ്റൊരു മോഡറേറ്റർ അത് പരിശോധിക്കും.';

  @override
  String get removalsEmpty => 'നിങ്ങളുടേതായ ഒന്നും നീക്കം ചെയ്തിട്ടില്ല.';

  @override
  String removalReason(String reason) {
    return 'കാരണം: $reason';
  }

  @override
  String get appealLabel => 'ഇത് തിരികെ വരേണ്ടത് എന്തുകൊണ്ട്?';

  @override
  String get appealButton => 'അപ്പീൽ അയയ്ക്കുക';

  @override
  String get appealSent => 'അപ്പീൽ അയച്ചു. തീരുമാനം ഇവിടെ കാണിക്കും.';

  @override
  String get appealFailed =>
      'അപ്പീൽ അയയ്ക്കാനായില്ല. കുറഞ്ഞത് 10 അക്ഷരങ്ങൾ എഴുതുക.';

  @override
  String get appealOpen => 'അപ്പീൽ പരിശോധനയിലാണ്';

  @override
  String get exportData => 'എന്റെ ഡാറ്റ ഡൗൺലോഡ് ചെയ്യുക';

  @override
  String get exportDataSubtitle =>
      'Koooi-ൽ നിങ്ങളെക്കുറിച്ചുള്ളതെല്ലാം ഒരു ഫയലായി';

  @override
  String get inboxAppealUpheld =>
      'നിങ്ങളുടെ അപ്പീൽ പരിശോധിച്ചു. നീക്കം ചെയ്തത് തുടരും.';

  @override
  String get inboxAppealOverturned =>
      'നിങ്ങളുടെ അപ്പീൽ അംഗീകരിച്ചു. പോസ്റ്റ് വീണ്ടും ദൃശ്യമാണ്.';

  @override
  String get inboxSettings => 'എന്തിനെക്കുറിച്ച് അറിയിക്കണം';

  @override
  String get inboxPrefSocial => 'കമന്റുകൾ, ലൈക്കുകൾ, പിന്തുടരലുകൾ';

  @override
  String get inboxPrefModeration =>
      'എന്റെ പോസ്റ്റുകളെക്കുറിച്ചുള്ള മോഡറേഷൻ തീരുമാനങ്ങൾ';

  @override
  String get inboxTicketReply =>
      'Koooi സഹായം നിങ്ങളുടെ ചോദ്യത്തിന് മറുപടി നൽകി. വായിക്കാൻ ടാപ്പ് ചെയ്യുക.';

  @override
  String get supportTitle => 'സഹായവും പിന്തുണയും';

  @override
  String get supportIntro =>
      'Koooi-യെക്കുറിച്ച് എന്തും ചോദിക്കൂ. ഞങ്ങൾ ഇവിടെ മറുപടി നൽകുകയും അറിയിപ്പുകളിൽ അറിയിക്കുകയും ചെയ്യും.';

  @override
  String get supportNew => 'സഹായം ചോദിക്കുക';

  @override
  String get supportCategory => 'വിഷയം';

  @override
  String get supportSubject => 'തലക്കെട്ട്';

  @override
  String get supportMessage => 'സന്ദേശം';

  @override
  String get supportPrivacyNote =>
      'പാസ്‌വേഡുകളോ കൃത്യമായ മീൻപിടുത്ത സ്ഥലങ്ങളോ പങ്കിടരുത്. ഞങ്ങളുടെ പിന്തുണാ ടീം നിങ്ങളുടെ പ്രദർശന നാമം മാത്രമേ കാണൂ.';

  @override
  String get supportSend => 'അയയ്ക്കുക';

  @override
  String get supportReply => 'മറുപടി ചേർക്കുക';

  @override
  String get supportClose => 'ഈ ടിക്കറ്റ് അടയ്ക്കുക';

  @override
  String get supportFromYou => 'നിങ്ങൾ';

  @override
  String get supportFromStaff => 'Koooi പിന്തുണ';

  @override
  String get supportFormError => 'തലക്കെട്ടും സന്ദേശവും പൂരിപ്പിക്കുക.';

  @override
  String get supportLimit =>
      'ഇന്ന് നിങ്ങൾ നിരവധി ടിക്കറ്റുകൾ തുറന്നു. നിലവിലുള്ള ഒന്നിൽ ചേർക്കുക.';

  @override
  String get supportEmpty => 'നിങ്ങൾ ഇതുവരെ ഒന്നും ചോദിച്ചിട്ടില്ല.';

  @override
  String get supportNotFound => 'ഈ ടിക്കറ്റ് ലഭ്യമല്ല.';

  @override
  String get supportOpenFailed =>
      'അയയ്ക്കാനായില്ല. വിഷയം (3 മുതൽ 120 അക്ഷരം) സന്ദേശം എന്നിവ പരിശോധിക്കുക.';

  @override
  String get supportCatAccount => 'എന്റെ അക്കൗണ്ട്';

  @override
  String get supportCatAppProblem => 'എന്തോ പ്രവർത്തിക്കുന്നില്ല';

  @override
  String get supportCatSafety => 'സുരക്ഷാ ആശങ്ക';

  @override
  String get supportCatPrivacy => 'സ്വകാര്യത അല്ലെങ്കിൽ എന്റെ ഡാറ്റ';

  @override
  String get supportCatOther => 'മറ്റെന്തെങ്കിലും';

  @override
  String get supportStateOpen => 'പിന്തുണയ്ക്കായി കാത്തിരിക്കുന്നു';

  @override
  String get supportStateAnswered => 'മറുപടി ലഭിച്ചു';

  @override
  String get supportStateClosed => 'അടച്ചു';

  @override
  String get groupLegal => 'നിയമപരം';

  @override
  String get legalPrivacy => 'സ്വകാര്യതാ അറിയിപ്പ്';

  @override
  String get legalTerms => 'ഉപയോഗ നിബന്ധനകൾ';

  @override
  String get legalCommunity => 'കമ്മ്യൂണിറ്റി നിയമങ്ങൾ';

  @override
  String get deleteAccount => 'അക്കൗണ്ട് ഇല്ലാതാക്കുക';

  @override
  String get deleteAccountSubtitle =>
      'നിങ്ങളുടെ ഡയറി, സ്ഥലങ്ങൾ, ഫോട്ടോകൾ എന്നിവ സ്ഥിരമായി നീക്കം ചെയ്യുന്നു';

  @override
  String get deleteAccountTitle => 'നിങ്ങളുടെ അക്കൗണ്ട് ഇല്ലാതാക്കണോ?';

  @override
  String get deleteAccountBody =>
      'ഇത് നിങ്ങളുടെ അക്കൗണ്ട്, ഡയറി, സ്ഥലങ്ങൾ, ഫോട്ടോകൾ, പങ്കിടൽ ലിങ്കുകൾ എന്നിവ സ്ഥിരമായി ഇല്ലാതാക്കും. ഇത് തിരിച്ചെടുക്കാനാവില്ല. സ്ഥിരീകരിക്കാൻ DELETE എന്ന് ടൈപ്പ് ചെയ്യുക.';

  @override
  String get deleteAccountTypeHint => 'DELETE എന്ന് ടൈപ്പ് ചെയ്യുക';

  @override
  String get deleteAccountConfirm => 'സ്ഥിരമായി ഇല്ലാതാക്കുക';

  @override
  String get deleteAccountDone => 'നിങ്ങളുടെ അക്കൗണ്ട് ഇല്ലാതാക്കി.';

  @override
  String get deleteAccountFailed => 'ഇല്ലാതാക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get deleteAccountStaff =>
      'സ്റ്റാഫ് അക്കൗണ്ടുകൾ ഒരു അഡ്മിനിസ്ട്രേറ്റർ ആണ് അടയ്ക്കുന്നത്.';

  @override
  String get liveNoOffers => 'ഇപ്പോൾ ലൈവ് ഓഫറുകളില്ല.';

  @override
  String get liveNoShops => 'ഇതുവരെ പരിശോധിച്ച കടകളില്ല.';

  @override
  String get myOffersTitle => 'എന്റെ ഓഫറുകൾ';

  @override
  String get myOffersEmpty =>
      'നിങ്ങൾ ഇതുവരെ ഓഫറുകളൊന്നും ക്ലെയിം ചെയ്തിട്ടില്ല.';

  @override
  String get claimSignIn => 'ഓഫറുകൾ ക്ലെയിം ചെയ്യാൻ സൈൻ ഇൻ ചെയ്യുക.';

  @override
  String get claimAlready =>
      'നിങ്ങൾ ഇതിനകം ഈ ഓഫർ ക്ലെയിം ചെയ്തു. എന്റെ ഓഫറുകളിൽ കാണാം.';

  @override
  String get claimUnavailable => 'ഈ ഓഫർ ഇപ്പോൾ ക്ലെയിം ചെയ്യാനാവില്ല.';

  @override
  String get claimCodeOnce =>
      'ഇപ്പോൾ തന്നെ സൂക്ഷിക്കുക. സുരക്ഷയ്ക്കായി ഇത് വീണ്ടും കാണിക്കില്ല; എന്റെ ഓഫറുകളിൽ നിന്ന് പുതിയ കോഡ് എടുക്കാം.';

  @override
  String get claimNewCode => 'പുതിയ കോഡ് എടുക്കുക';

  @override
  String get claimCancel => 'ക്ലെയിം റദ്ദാക്കുക';

  @override
  String get claimStateClaimed => 'ഉപയോഗിക്കാൻ തയ്യാർ';

  @override
  String get claimStateRedeemed => 'ഉപയോഗിച്ചു';

  @override
  String get claimStateExpired => 'കാലാവധി കഴിഞ്ഞു';

  @override
  String get claimStateCancelled => 'റദ്ദാക്കി';

  @override
  String get offerSoldOut => 'എല്ലാം ക്ലെയിം ചെയ്തു';

  @override
  String get offerTranslationMissing =>
      'കട ഇതുവരെ ഈ ഓഫർ വിവർത്തനം ചെയ്തിട്ടില്ല.';

  @override
  String claimUseBy(String date) {
    return '$date-നകം ഉപയോഗിക്കുക';
  }

  @override
  String claimCodeEnds(String hint) {
    return 'കോഡ് അവസാനം …$hint';
  }

  @override
  String offerPrice(String price) {
    return '₹$price';
  }

  @override
  String offerWasPrice(String price) {
    return 'മുമ്പ് ₹$price';
  }

  @override
  String get eventsNone => 'ഇപ്പോൾ തുറന്ന മത്സരങ്ങളില്ല.';

  @override
  String get eventsLoadFailed =>
      'മത്സരങ്ങൾ ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കാൻ താഴേക്ക് വലിക്കുക.';

  @override
  String get eventRegister => 'രജിസ്റ്റർ ചെയ്യുക';

  @override
  String get eventRegistered => 'നിങ്ങൾ രജിസ്റ്റർ ചെയ്തു.';

  @override
  String get eventJoinClub => 'ക്ലബ്ബിൽ ചേരുക';

  @override
  String get eventMembersOnly => 'ക്ലബ് അംഗങ്ങൾക്ക് മാത്രം';

  @override
  String get eventSignIn => 'പങ്കെടുക്കാൻ സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get eventNotOpenYet => 'മത്സരം ആരംഭിച്ചാൽ മീനുകൾ സമർപ്പിക്കാം.';

  @override
  String get eventClosed => 'എൻട്രികൾ അടച്ചു.';

  @override
  String get eventSubmitTitle => 'ഒരു മീൻ സമർപ്പിക്കുക';

  @override
  String get eventSubmitHelp =>
      'ഡയറിയിൽ നിന്ന് സിങ്ക് ചെയ്ത ഒരു മീൻ തിരഞ്ഞെടുക്കുക. സംഘാടകർ ഇനം, വലുപ്പം, സമയം, ഫോട്ടോകൾ കാണും; നിങ്ങളുടെ സ്ഥലമോ ഇരയോ ഒരിക്കലും കാണില്ല.';

  @override
  String get eventNoCatches =>
      'ആദ്യം ഡയറിയിൽ മീൻ രേഖപ്പെടുത്തുക. സിങ്ക് ആയാൽ ഇവിടെ കാണാം.';

  @override
  String get eventEntryOk => 'എൻട്രി സമർപ്പിച്ചു. സംഘാടകർ പരിശോധിക്കും.';

  @override
  String get eventErrRegister => 'ആദ്യം മത്സരത്തിന് രജിസ്റ്റർ ചെയ്യുക.';

  @override
  String get eventErrEligible =>
      'ഈ മീൻ മത്സര നിയമങ്ങൾ പാലിക്കുന്നില്ല (ഇനം, ജലാശയം, ഭാരം അല്ലെങ്കിൽ നീളം).';

  @override
  String get eventErrLimit => 'നിങ്ങളുടെ എല്ലാ എൻട്രികളും ഉപയോഗിച്ചു.';

  @override
  String get eventErrAlready => 'ആ മീൻ ഇതിനകം സമർപ്പിച്ചു.';

  @override
  String get eventErrMembers => 'ഈ മത്സരം ക്ലബ് അംഗങ്ങൾക്ക് മാത്രമാണ്.';

  @override
  String get eventErrFailed => 'എന്തോ പിഴവ് സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get eventMyEntries => 'നിങ്ങളുടെ എൻട്രികൾ';

  @override
  String get eventWithdraw => 'പിൻവലിക്കുക';

  @override
  String get eventStatePending => 'പരിശോധനയ്ക്ക് കാത്തിരിക്കുന്നു';

  @override
  String get eventStateAccepted => 'സ്വീകരിച്ചു';

  @override
  String get eventStateRejected => 'നിരസിച്ചു';

  @override
  String get eventStateWithdrawn => 'പിൻവലിച്ചു';

  @override
  String get eventResults => 'ഫലങ്ങൾ';

  @override
  String get eventYou => 'നിങ്ങൾ';

  @override
  String get eventAngler => 'ചൂണ്ടക്കാരൻ';

  @override
  String get eventScoringHeaviest => 'ഏറ്റവും ഭാരമുള്ള മീൻ ജയിക്കും';

  @override
  String get eventScoringLongest => 'ഏറ്റവും നീളമുള്ള മീൻ ജയിക്കും';

  @override
  String get eventScoringCount => 'ഏറ്റവും കൂടുതൽ മീൻ ജയിക്കും';

  @override
  String get eventAnySpecies => 'ഏത് ഇനവും';

  @override
  String get eventAnyWater => 'ഏത് ജലാശയവും';

  @override
  String get waterLake => 'തടാകം';

  @override
  String eventSponsored(String name) {
    return 'സ്പോൺസർ: $name';
  }

  @override
  String eventSubmitUntil(String time) {
    return 'എൻട്രികൾ അടയ്ക്കുന്നത് $time';
  }

  @override
  String eventMaxEntries(int count) {
    return 'ഒരാൾക്ക് $count എൻട്രികൾ വരെ';
  }

  @override
  String eventGrams(int value) {
    return '$value ഗ്രാം';
  }

  @override
  String eventMm(int value) {
    return '$value മി.മീ.';
  }

  @override
  String get skyMoonrise => 'ചന്ദ്രോദയം';

  @override
  String get skyMoonset => 'ചന്ദ്രാസ്തമയം';

  @override
  String get skyNone => 'ഇന്നില്ല';

  @override
  String get windowOverhead => 'ചന്ദ്രൻ നേരെ മുകളിൽ';

  @override
  String get windowUnderfoot => 'ചന്ദ്രൻ നേരെ താഴെ';

  @override
  String get windowRise => 'ചന്ദ്രോദയം';

  @override
  String get windowSet => 'ചന്ദ്രാസ്തമയം';

  @override
  String get forecastTitle => 'അടുത്ത ദിവസങ്ങൾ';

  @override
  String get forecastToday => 'ഇന്ന്';

  @override
  String get weatherClear => 'തെളിഞ്ഞ ആകാശം';

  @override
  String get weatherCloudy => 'മേഘാവൃതം';

  @override
  String get weatherFog => 'മൂടൽമഞ്ഞ്';

  @override
  String get weatherDrizzle => 'ചാറ്റൽമഴ';

  @override
  String get weatherRainy => 'മഴ';

  @override
  String get weatherStorm => 'ഇടിമിന്നലോടെ മഴ';

  @override
  String get liveWavePeriod => 'തിരയുടെ ഇടവേള';

  @override
  String liveWindFrom(String degrees) {
    return 'കാറ്റിന്റെ ദിശ $degrees°';
  }

  @override
  String get tideChartTitle => 'കടൽനിരപ്പ്, അടുത്ത രണ്ട് ദിവസം';

  @override
  String get hourlyTitle => 'മണിക്കൂർ തോറും';

  @override
  String get hourNow => 'ഇപ്പോൾ';

  @override
  String get swellTitle => 'സ്വെൽ (ദൂരെനിന്നുള്ള തിര)';

  @override
  String get swellHeight => 'സ്വെൽ ഉയരം';

  @override
  String get swellPeriod => 'ഇടവേള';

  @override
  String swellFrom(String degrees) {
    return 'ദിശ $degrees°';
  }

  @override
  String get swellNoData => 'ഇത്ര ദൂരേക്ക് സ്വെൽ പ്രവചനമില്ല';

  @override
  String get tideChartNow => 'ഇപ്പോൾ';

  @override
  String dataTime(String time) {
    return '$time-ലെ പ്രവചന വിവരം';
  }

  @override
  String officialAdvisories(String source) {
    return 'ഔദ്യോഗിക കടൽ മുന്നറിയിപ്പുകൾ ($source)';
  }

  @override
  String get officialAdvisoriesNote =>
      'പുറപ്പെടുംമുമ്പ് ഔദ്യോഗിക മുന്നറിയിപ്പുകൾ എപ്പോഴും നോക്കുക. എപ്പോൾ സുരക്ഷിതമാണെന്ന് Koooi പറയുന്നില്ല.';

  @override
  String get accessOpen => 'എല്ലാവർക്കും പ്രവേശനം';

  @override
  String get accessPermit => 'അനുമതി വേണം';

  @override
  String get accessRestricted => 'നിയന്ത്രിതം';

  @override
  String get accessClosed => 'അടച്ചിരിക്കുന്നു';

  @override
  String get placeDirections => 'വഴി';

  @override
  String get publicPlace => 'പൊതു സ്ഥലം';

  @override
  String get mapWaterType => 'ജലാശയ തരം';

  @override
  String get conditionsHere => 'ഇവിടത്തെ സാഹചര്യം';

  @override
  String get conditionsUnavailable => 'തത്സമയ സാഹചര്യം ഇപ്പോൾ ലഭ്യമല്ല.';

  @override
  String get spotDeleteTitle => 'ഈ സ്ഥലം നീക്കണോ?';

  @override
  String get spotDeleteBody =>
      'നിങ്ങളുടെ എല്ലാ ഉപകരണങ്ങളിലെയും മാപ്പിൽ നിന്ന് ഇത് മാറും.';

  @override
  String get spotDeleted => 'സ്ഥലം നീക്കി.';

  @override
  String get spotDeleteFailed =>
      'നീക്കാനായില്ല. ഓൺലൈനാകുമ്പോൾ വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get ordersProducts => 'ഉൽപ്പന്നങ്ങൾ';

  @override
  String get ordersMine => 'എന്റെ ഓർഡറുകൾ';

  @override
  String get ordersNoProducts => 'റിസർവ് ചെയ്യാൻ ഇതുവരെ ഉൽപ്പന്നങ്ങളില്ല.';

  @override
  String get ordersPayAtShop =>
      'ഇപ്പോൾ റിസർവ് ചെയ്യുക, വാങ്ങാൻ ചെല്ലുമ്പോൾ കടയിൽ പണം നൽകുക. ആപ്പിൽ പേയ്മെന്റില്ല.';

  @override
  String get ordersReserve => 'റിസർവ് ചെയ്യുക';

  @override
  String get ordersOutOfStock => 'സ്റ്റോക്കില്ല';

  @override
  String get ordersQuantity => 'എണ്ണം';

  @override
  String ordersConfirmTitle(String shop) {
    return '$shop-ൽ റിസർവ് ചെയ്യണോ?';
  }

  @override
  String ordersConfirmTotal(String amount) {
    return 'കടയിൽ നൽകേണ്ട ആകെ തുക: $amount';
  }

  @override
  String get ordersConfirm => 'റിസർവ് ചെയ്യുക';

  @override
  String get ordersBack => 'ഇപ്പോൾ വേണ്ട';

  @override
  String ordersPlaced(String ref) {
    return 'റിസർവ് ചെയ്തു. കടയിൽ $ref കാണിക്കുക.';
  }

  @override
  String get ordersSignIn => 'റിസർവ് ചെയ്യാൻ സൈൻ ഇൻ ചെയ്യുക.';

  @override
  String get ordersSoldOutNow => 'ക്ഷമിക്കണം, അത് ഇപ്പോൾ തീർന്നുപോയി.';

  @override
  String get ordersEmpty => 'നിങ്ങൾ ഇതുവരെ ഒന്നും റിസർവ് ചെയ്തിട്ടില്ല.';

  @override
  String ordersCollectBy(String date) {
    return '$date-നകം വാങ്ങുക';
  }

  @override
  String get ordersCancel => 'റിസർവേഷൻ റദ്ദാക്കുക';

  @override
  String get ordersStatePlaced => 'കടയുടെ മറുപടിക്കായി കാത്തിരിക്കുന്നു';

  @override
  String get ordersStateAccepted => 'കട സ്വീകരിച്ചു';

  @override
  String get ordersStateReady => 'വാങ്ങാൻ തയ്യാർ';

  @override
  String get ordersStateCollected => 'വാങ്ങി';

  @override
  String get ordersStateDeclined => 'കട നിരസിച്ചു';

  @override
  String get ordersStateCancelled => 'റദ്ദാക്കി';

  @override
  String get ordersStateExpired => 'സമയത്ത് വാങ്ങിയില്ല';

  @override
  String get trackRecordingNotice => 'നിങ്ങളുടെ യാത്രാവഴി റെക്കോർഡ് ചെയ്യുന്നു';

  @override
  String get tripStartEntry => 'മീൻപിടിത്ത യാത്ര തുടങ്ങുക';

  @override
  String get tripInProgress => 'യാത്ര നടക്കുന്നു, തുറക്കാൻ തൊടുക';

  @override
  String get tripTitle => 'യാത്ര ട്രാക്കർ';

  @override
  String get tripName => 'യാത്രയുടെ പേര്';

  @override
  String get tripOfflineNote =>
      'ഓഫ്‌ലൈനായി പ്രവർത്തിക്കും. ജിപിഎസ് ഉപഗ്രഹങ്ങൾ ഉപയോഗിക്കുന്നതിനാൽ മൊബൈൽ സിഗ്നൽ ആവശ്യമില്ല.';

  @override
  String get tripStartButton => 'യാത്ര തുടങ്ങുക';

  @override
  String get tripPrivateNote =>
      'ഈ റൂട്ടും ഫോട്ടോകളും നിങ്ങൾക്ക് മാത്രമേ കാണാനാകൂ. അവ ഈ ഫോണിൽ തന്നെ സൂക്ഷിക്കുന്നു.';

  @override
  String get tripTimesNote =>
      'യാത്ര തുടങ്ങിയതും അവസാനിച്ചതുമായ സമയവും നിങ്ങളുടെ സ്വകാര്യ ഡയറിയിൽ സൂക്ഷിക്കും. റൂട്ട് സൂക്ഷിക്കില്ല.';

  @override
  String get tripEndConfirm => 'ഈ യാത്ര അവസാനിപ്പിക്കണോ?';

  @override
  String get tripEndConfirmBody =>
      'റെക്കോർഡിംഗ് നിർത്തി യാത്ര ഈ ഫോണിൽ സേവ് ചെയ്യും.';

  @override
  String get tripKeepGoing => 'റെക്കോർഡിംഗ് തുടരുക';

  @override
  String get tripEnd => 'യാത്ര അവസാനിപ്പിക്കുക';

  @override
  String get tripPhotoAdded => 'ഫോട്ടോ ചേർത്തു, റൂട്ടിൽ അടയാളപ്പെടുത്തി';

  @override
  String get tripNotRecording => 'ഒരു യാത്രയും റെക്കോർഡ് ചെയ്യുന്നില്ല';

  @override
  String get tripRecording => 'റെക്കോർഡ് ചെയ്യുന്നു';

  @override
  String get tripNoRoute => 'ജിപിഎസ് ലഭിച്ചാൽ നിങ്ങളുടെ റൂട്ട് ഇവിടെ കാണാം.';

  @override
  String get tripWaitingGps => 'ജിപിഎസിനായി കാത്തിരിക്കുന്നു…';

  @override
  String get tripGpsOk => 'ജിപിഎസ്';

  @override
  String get tripTime => 'സമയം';

  @override
  String get tripDistance => 'ദൂരം';

  @override
  String get tripPhotos => 'ഫോട്ടോകൾ';

  @override
  String get tripCatches => 'മീനുകൾ';

  @override
  String get tripAddPhoto => 'ഫോട്ടോ ചേർക്കുക';

  @override
  String get tripLogCatch => 'മീൻ രേഖപ്പെടുത്തുക';

  @override
  String get tripSummaryTitle => 'യാത്രാ സംഗ്രഹം';

  @override
  String get tripNotFound => 'ഈ യാത്ര ഇപ്പോൾ ഈ ഫോണിൽ ഇല്ല.';

  @override
  String get tripDuration => 'ദൈർഘ്യം';

  @override
  String get mapModeFishing => 'മീൻപിടിത്തം';

  @override
  String get mapModeBoating => 'ബോട്ടിംഗ്';

  @override
  String get mapModeWeather => 'കാലാവസ്ഥ';

  @override
  String get mapMySpots => 'എന്റെ സ്ഥലങ്ങൾ';

  @override
  String mapMySpotsNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n സ്ഥലങ്ങൾ, നിങ്ങൾക്ക് മാത്രം കാണാം',
      one: '1 സ്ഥലം, നിങ്ങൾക്ക് മാത്രം കാണാം',
      zero: 'ഒന്നും സേവ് ചെയ്തിട്ടില്ല. ചേർക്കാൻ മാപ്പിൽ അമർത്തിപ്പിടിക്കുക.',
    );
    return '$_temp0';
  }

  @override
  String get mapWeatherHere => 'നിങ്ങളുടെ സ്ഥാനത്തെ ഇപ്പോഴത്തെ പ്രവചനം.';

  @override
  String get mapWeatherNone =>
      'ഇപ്പോൾ പ്രവചനം ലഭ്യമല്ല. ഓൺലൈനാകുമ്പോൾ വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get mapTide => 'വേലിയേറ്റം';

  @override
  String get mapSheetMore => 'കൂടുതൽ കാണിക്കുക';

  @override
  String get mapSheetLess => 'കുറച്ച് കാണിക്കുക';

  @override
  String get mapLayers => 'മാപ്പ് ലെയറുകൾ';

  @override
  String get mapLayerDepth => 'ആഴം ഷേഡിംഗ് (GEBCO)';

  @override
  String get mapLayerDepthNote =>
      'ആഗോള മോഡലിൽ നിന്നുള്ള കടലിന്റെ ആഴം. നാവിഗേഷന് ഉപയോഗിക്കരുത്: നിങ്ങളുടെ സൗണ്ടർ നോക്കുക.';

  @override
  String get mapLayerSeamarks => 'കടൽ അടയാളങ്ങളും ബോയകളും (OpenSeaMap)';

  @override
  String get mapOffline => 'ഓഫ്‌ലൈൻ മാപ്പ്';

  @override
  String get mapOfflineTitle => 'ഈ പ്രദേശം ഓഫ്‌ലൈനായി സേവ് ചെയ്യുക';

  @override
  String get mapOfflineHint =>
      'നിങ്ങൾ മീൻ പിടിക്കുന്ന പ്രദേശത്തേക്ക് മാപ്പ് നീക്കി സൂം ചെയ്യുക, എന്നിട്ട് ഡൗൺലോഡ് ചെയ്യുക. കൂടുതൽ പ്രദേശങ്ങൾക്ക് ആവർത്തിക്കുക.';

  @override
  String mapOfflineInfo(String tiles, String zoom) {
    return '$tiles മാപ്പ് ടൈലുകൾ, സൂം $zoom വരെ വിശദാംശം';
  }

  @override
  String get mapOfflineTooBig =>
      'ഒരു ഡൗൺലോഡിന് ഈ പ്രദേശം വളരെ വലുതാണ്. സൂം ചെയ്ത് ഭാഗങ്ങളായി സേവ് ചെയ്യുക.';

  @override
  String get mapOfflineDownload => 'പ്രദേശം ഡൗൺലോഡ് ചെയ്യുക';

  @override
  String mapOfflineProgress(String done, String total) {
    return '$total-ൽ $done ഡൗൺലോഡ് ചെയ്യുന്നു';
  }

  @override
  String get mapOfflineDone =>
      'പ്രദേശം സേവ് ചെയ്തു. കണക്ഷൻ ഇല്ലാതെയും ഇവിടെ മാപ്പ് പ്രവർത്തിക്കും.';

  @override
  String get mapOfflineFailed =>
      'ചില മാപ്പ് ടൈലുകൾ ഡൗൺലോഡ് ചെയ്യാനായില്ല. കണക്ഷനോടെ വീണ്ടും ശ്രമിക്കുക.';

  @override
  String mapOfflineAreas(String count) {
    return 'ഈ ഫോണിൽ സേവ് ചെയ്ത പ്രദേശങ്ങൾ: $count';
  }

  @override
  String get mapOfflineDelete => 'ഓഫ്‌ലൈൻ മാപ്പുകൾ ഇല്ലാതാക്കുക';

  @override
  String get mapOfflineUnavailable =>
      'ഓഫ്‌ലൈൻ മാപ്പിന് പുതിയ മാപ്പ് വേണം. കണക്ഷനോടെ ഒരിക്കൽ മാപ്പ് തുറക്കുക.';

  @override
  String get navSpeed => 'വേഗം';

  @override
  String get navCourse => 'ദിശ';

  @override
  String get navPosition => 'സ്ഥാനം';

  @override
  String get navNoFix => 'GPS-നായി കാത്തിരിക്കുന്നു…';

  @override
  String navTo(String name) {
    return '$name-ലേക്ക്';
  }

  @override
  String get navNavigateHere => 'ഇങ്ങോട്ട് വഴി കാണിക്കുക';

  @override
  String get navStop => 'വഴികാട്ടൽ നിർത്തുക';

  @override
  String get navTripStart => 'യാത്രയുടെ തുടക്കം';

  @override
  String get navBackToStart => 'തുടക്കത്തിലേക്ക് മടങ്ങുക';

  @override
  String get trackStart => 'വഴി റെക്കോർഡ് ചെയ്യുക';

  @override
  String get trackStop => 'റെക്കോർഡിംഗ് നിർത്തുക';

  @override
  String get trackSaved => 'യാത്രാവഴി ഈ ഫോണിൽ സേവ് ചെയ്തു';

  @override
  String get tracksTitle => 'യാത്രാവഴികളും അടയാളങ്ങളും';

  @override
  String get tracksPrivateNote =>
      'യാത്രാവഴികളും അടയാളങ്ങളും ഈ ഫോണിൽ മാത്രം. നിങ്ങൾ പങ്കിടാതെ മറ്റാരും കാണില്ല.';

  @override
  String get tracksEmpty =>
      'ഇതുവരെ യാത്രാവഴികളില്ല. പുറപ്പെടുമ്പോൾ മാപ്പിൽ \'വഴി റെക്കോർഡ് ചെയ്യുക\' അമർത്തുക.';

  @override
  String get trackShow => 'മാപ്പിൽ കാണിക്കുക';

  @override
  String get trackExport => 'GPX ആയി എക്സ്പോർട്ട് ചെയ്യുക';

  @override
  String get trackDelete => 'ഇല്ലാതാക്കുക';

  @override
  String get trackUnfinished => 'പൂർത്തിയായില്ല';

  @override
  String get waypointMark => 'സ്ഥലം അടയാളപ്പെടുത്തുക';

  @override
  String get waypointMarked => 'സ്ഥലം ഈ ഫോണിൽ അടയാളപ്പെടുത്തി';

  @override
  String waypointDefaultName(String number) {
    return 'അടയാളം $number';
  }

  @override
  String get waypointsTitle => 'അടയാളങ്ങൾ';

  @override
  String get waypointsEmpty =>
      'ഇതുവരെ അടയാളങ്ങളില്ല. സിഗ്നൽ ഇല്ലെങ്കിലും നിങ്ങൾ എവിടെയാണോ അത് സേവ് ചെയ്യാൻ മാപ്പിൽ \'സ്ഥലം അടയാളപ്പെടുത്തുക\' അമർത്തുക.';

  @override
  String get copiedToClipboard => 'പകർത്തി';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosTitle => 'എന്റെ സ്ഥാനം പങ്കിടുക';

  @override
  String sosPositionAt(String time) {
    return '$time-ലെ സ്ഥാനം';
  }

  @override
  String get sosShare => 'സ്ഥാനം പങ്കിടുക';

  @override
  String get sosSms => 'SMS ആയി അയയ്ക്കുക';

  @override
  String get sosWhatsApp => 'WhatsApp-ൽ അയയ്ക്കുക';

  @override
  String sosCall(String number, String service) {
    return '$number വിളിക്കുക · $service';
  }

  @override
  String get sosPolice => 'പോലീസ്';

  @override
  String get sosCoastGuard => 'കോസ്റ്റ് ഗാർഡ്';

  @override
  String get sosEmergency => 'അടിയന്തര സഹായം';

  @override
  String get sosNationalGuard => 'നാഷണൽ ഗാർഡ് കടൽ രക്ഷാപ്രവർത്തനം';

  @override
  String get sosVhf =>
      'കടലിൽ ഫോൺ സിഗ്നൽ ഇല്ലേ? VHF ചാനൽ 16 ഉപയോഗിക്കുക: MAYDAY മൂന്ന് തവണ, ബോട്ടിന്റെ പേര്, ഈ സ്ഥാനം എന്നിവ പറയുക.';

  @override
  String sosMessage(String position, String link) {
    return 'കടലിൽ എനിക്ക് സഹായം വേണം. എന്റെ സ്ഥാനം: $position $link';
  }

  @override
  String get sosNoPosition =>
      'സ്ഥാനം ഇതുവരെ അറിയില്ല. ലൊക്കേഷൻ ഓണാക്കി GPS-നായി കാത്തിരിക്കുക.';

  @override
  String get seaStateTitle => 'കടൽ';

  @override
  String seaState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'calm': 'ശാന്തം',
      'smooth': 'മിനുസം',
      'slight': 'നേരിയ തിര',
      'moderate': 'ഇടത്തരം',
      'rough': 'പ്രക്ഷുബ്ധം',
      'veryRough': 'വളരെ പ്രക്ഷുബ്ധം',
      'other': 'അതിശക്തം',
    });
    return '$_temp0';
  }

  @override
  String get tideRising => 'വേലിയേറ്റം';

  @override
  String get tideFalling => 'വേലിയിറക്കം';

  @override
  String get trackDistance => 'യാത്ര';

  @override
  String get logSectionCatch => 'മീൻ';

  @override
  String get logSectionTackle => 'ചൂണ്ടയും രീതിയും';

  @override
  String get logSectionWater => 'വെള്ളം';

  @override
  String get logSectionWeather => 'പിടിച്ചപ്പോഴുള്ള കാലാവസ്ഥ';

  @override
  String get logBaitLure => 'ഇര അല്ലെങ്കിൽ ലൂർ';

  @override
  String baitPreset(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'liveBait': 'ജീവനുള്ള ഇര',
      'squid': 'കണവ',
      'sardine': 'മത്തി',
      'prawn': 'ചെമ്മീൻ',
      'jig': 'ജിഗ്',
      'popper': 'പോപ്പർ',
      'softPlastic': 'സോഫ്റ്റ് പ്ലാസ്റ്റിക്',
      'spoon': 'സ്പൂൺ',
      'other': 'ട്രോളിംഗ് ലൂർ',
    });
    return '$_temp0';
  }

  @override
  String get logHookSize => 'ചൂണ്ടയുടെ വലിപ്പം';

  @override
  String get logHookHint => 'ഉദാ: 4/0';

  @override
  String get logTechnique => 'രീതി';

  @override
  String technique(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'trolling': 'ട്രോളിംഗ്',
      'jigging': 'ജിഗ്ഗിംഗ്',
      'bottom': 'അടിത്തട്ട് ചൂണ്ട',
      'popping': 'പോപ്പിംഗ്',
      'casting': 'കാസ്റ്റിംഗ്',
      'liveBait': 'ജീവനുള്ള ഇര',
      'handline': 'കൈച്ചൂണ്ട',
      'spinning': 'സ്പിന്നിംഗ്',
      'fly': 'ഫ്ലൈ',
      'other': 'മറ്റുള്ളവ',
    });
    return '$_temp0';
  }

  @override
  String get logDepthM => 'വെള്ളത്തിന്റെ ആഴം (മീ)';

  @override
  String get logWaterTempC => 'വെള്ളത്തിന്റെ താപനില (°C)';

  @override
  String get logTideState => 'വേലി';

  @override
  String tideState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'rising': 'വേലിയേറ്റം',
      'falling': 'വേലിയിറക്കം',
      'high': 'പൂർണ്ണ വേലി',
      'other': 'താഴ്ന്ന വേലി',
    });
    return '$_temp0';
  }

  @override
  String get logWeatherAuto =>
      'തത്സമയ പ്രവചനത്തിൽ നിന്ന് പൂരിപ്പിച്ചു. തെറ്റുള്ളത് മാറ്റുക.';

  @override
  String get logWeatherNone =>
      'ഈ സമയത്തിന് തത്സമയ പ്രവചനമില്ല. ഓർമ്മയുള്ളത് പൂരിപ്പിക്കുക.';

  @override
  String get logWeatherClear => 'കാലാവസ്ഥ മായ്ക്കുക';

  @override
  String get logWeatherFill => 'പ്രവചനത്തിൽ നിന്ന് പൂരിപ്പിക്കുക';

  @override
  String get tabPlan => 'പ്ലാൻ';

  @override
  String get plannerTitle => 'മീൻപിടിത്ത പ്ലാനർ';

  @override
  String get planPlaceTitle => 'ഏതു സ്ഥലത്തിന്';

  @override
  String get planMyLocation => 'എന്റെ സ്ഥലം';

  @override
  String get planPublicPlaces => 'പൊതു സ്ഥലങ്ങൾ';

  @override
  String get planChangePlace => 'സ്ഥലം മാറ്റുക';

  @override
  String get planPrevWeek => 'മുമ്പത്തെ ദിവസങ്ങൾ';

  @override
  String get planNextWeek => 'അടുത്ത ദിവസങ്ങൾ';

  @override
  String get planPickDate => 'തീയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get planNoData => 'വിവരമില്ല';

  @override
  String planDayUnavailable(int days) {
    return 'ഈ ദിവസത്തെ പ്രവചനം ഇതുവരെ ലഭ്യമല്ല. പ്രവചനം ഏകദേശം $days ദിവസം മുന്നോട്ട് വരെ, തിരമാല അതിലും കുറവ്.';
  }

  @override
  String get planOffline =>
      'പ്രവചനം ഇപ്പോൾ ലഭ്യമല്ല (ഓഫ്‌ലൈൻ അല്ലെങ്കിൽ ഓഫാണ്). താഴെയുള്ള ചന്ദ്ര സമയങ്ങൾ ഫോണിൽ തന്നെ കണക്കാക്കിയതാണ്.';

  @override
  String get planLive => 'തത്സമയം';

  @override
  String get planForecastBadge => 'പ്രവചനം';

  @override
  String get planUnknown => 'അറിയില്ല';

  @override
  String get planTideNotThisDay =>
      'ഈ ദിവസത്തെ വേലിയേറ്റ സമയം ലഭ്യമല്ല. വേലിയേറ്റ മാതൃക ഒരാഴ്ചയിൽ അല്പം കൂടുതൽ മാത്രം.';

  @override
  String get planCompare => 'ദിവസങ്ങൾ താരതമ്യം ചെയ്യുക';

  @override
  String get planDetails => 'ദിവസ വിവരങ്ങൾ';

  @override
  String get planWarning =>
      'മുന്നറിയിപ്പ് നിലവിലുണ്ട്. പോകാൻ പ്ലാൻ ചെയ്യുന്നതിനു മുമ്പ് ഔദ്യോഗിക മുന്നറിയിപ്പുകൾ പരിശോധിക്കുക.';

  @override
  String get planWindowsNote =>
      'തീറ്റ സമയം ചന്ദ്രനെ അടിസ്ഥാനമാക്കിയുള്ള ഏകദേശ കണക്കാണ്, മീൻ കിട്ടുമെന്ന ഉറപ്പല്ല.';

  @override
  String get planChecklistForDay => 'ഈ ദിവസത്തേക്കുള്ള ചെക്ക്‌ലിസ്റ്റ്';

  @override
  String planTripNote(String date, String place) {
    return '$date യാത്ര · $place';
  }

  @override
  String planDaySemantics(String day, String details) {
    return '$day. $details';
  }

  @override
  String get planCompareNote =>
      'ഓരോ ദിവസത്തെയും ഏറ്റവും കൂടിയ കാറ്റും തിരമാലയും. മഴ ഏറ്റവും കൂടിയ സാധ്യത.';

  @override
  String get planCustomise => 'കാർഡുകൾ തിരഞ്ഞെടുക്കുക';

  @override
  String get planCustomiseNote =>
      'കാർഡുകൾ ഓൺ അല്ലെങ്കിൽ ഓഫ് ചെയ്യുക, ക്രമം മാറ്റാൻ വലിച്ചുനീക്കുക. ഇത് ഈ ഫോണിൽ സൂക്ഷിക്കുന്നു. വേലിയേറ്റ ചിത്രവും സുരക്ഷാ മുന്നറിയിപ്പുകളും മീൻപിടിത്ത നിയമങ്ങളും എപ്പോഴും കാണിക്കും.';

  @override
  String get planCustomiseReset => 'പഴയ ക്രമത്തിലേക്ക് മടങ്ങുക';

  @override
  String get planCardDays => '7 ദിവസത്തെ പട്ടിക';

  @override
  String get planCardTrip => 'യാത്രയും ചെക്ക്‌ലിസ്റ്റും';

  @override
  String get planCardOutlook => 'ദിവസത്തിന്റെ ചുരുക്കം';

  @override
  String get planCardForecast => 'വിശദമായ പ്രവചനം';

  @override
  String get planNoTideData => 'വേലിയേറ്റ വിവരമില്ല';

  @override
  String get planTideUp => 'വെള്ളം കയറുന്നു';

  @override
  String get planTideDown => 'വെള്ളം ഇറങ്ങുന്നു';

  @override
  String planHourNow(String time) {
    return 'ഇപ്പോൾ, $time';
  }

  @override
  String planHourAt(String time) {
    return '$time-ന്';
  }

  @override
  String planInMinutes(int minutes) {
    return '$minutes മിനിറ്റിൽ';
  }

  @override
  String planInHours(int hours, int minutes) {
    return '$hours മണിക്കൂർ $minutes മിനിറ്റിൽ';
  }

  @override
  String get planFeeding => 'തീറ്റ സമയം';

  @override
  String planFeedingNext(String time) {
    return 'അടുത്തത് $time';
  }

  @override
  String get planFeedingNone => 'ഈ ദിവസം ഇനിയില്ല';

  @override
  String get planScrubHint => 'ഏതു മണിക്കൂറും കാണാൻ വിരൽ നീക്കുക.';

  @override
  String get planTimeOfDay => 'ദിവസത്തിലെ സമയം';

  @override
  String get planStripWaves => 'ഓരോ ദിവസത്തെയും ഏറ്റവും ഉയർന്ന തിരമാല, അടിയിൽ';

  @override
  String get planStripWind => 'ഓരോ ദിവസത്തെയും ഏറ്റവും ശക്തമായ കാറ്റ്, km/h-ൽ';

  @override
  String get planRainShort => 'മഴ';

  @override
  String get planTemp => 'താപനില';

  @override
  String get planSourceLine => 'ഈ സ്ഥലത്തെ പ്രവചനം';

  @override
  String get checklistStart => 'യാത്രാ ചെക്ക്‌ലിസ്റ്റ് തുടങ്ങുക';

  @override
  String get checklistTitle => 'യാത്രാ ചെക്ക്‌ലിസ്റ്റ്';

  @override
  String get checklistPickIntro =>
      'ഈ യാത്രയ്ക്കുള്ള ലിസ്റ്റ് തിരഞ്ഞെടുക്കുക. പാക്ക് ചെയ്യുമ്പോൾ ഓരോന്നും ടിക്ക് ചെയ്യുക.';

  @override
  String get checklistNoteHint => 'എവിടേക്കാണ് പോകുന്നത്? (ഐച്ഛികം)';

  @override
  String checklistItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഇനങ്ങൾ',
      one: '1 ഇനം',
    );
    return '$_temp0';
  }

  @override
  String checklistProgress(int done, int total) {
    return '$total-ൽ $done തയ്യാർ';
  }

  @override
  String get checklistHeadOut => 'പുറപ്പെടാം';

  @override
  String checklistHeadedOut(String when) {
    return '$when-ന് പുറപ്പെട്ടു';
  }

  @override
  String get checklistSafeTrip => 'സുരക്ഷിതമായ യാത്ര ആശംസിക്കുന്നു!';

  @override
  String get checklistRecent => 'യാത്രാ ചെക്ക്‌ലിസ്റ്റുകൾ';

  @override
  String get checklistEmpty =>
      'ഇതുവരെ ചെക്ക്‌ലിസ്റ്റുകളില്ല. അടുത്ത യാത്രയ്ക്ക് മുമ്പ് ഒന്ന് തുടങ്ങൂ.';

  @override
  String get checklistSignIn => 'യാത്രാ ചെക്ക്‌ലിസ്റ്റുകൾക്ക് സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get checklistSignInBody =>
      'നിങ്ങളുടെ ചെക്ക്‌ലിസ്റ്റുകൾ അക്കൗണ്ടിൽ സൂക്ഷിക്കും, നിങ്ങൾക്ക് മാത്രമേ കാണാനാകൂ.';

  @override
  String get checklistDelete => 'ചെക്ക്‌ലിസ്റ്റ് ഇല്ലാതാക്കുക';

  @override
  String get regulationsTitle => 'മത്സ്യബന്ധന നിയമങ്ങൾ';

  @override
  String get regulationsIntro =>
      'നിങ്ങൾ മീൻപിടിക്കുന്ന സ്ഥലത്തെ സീസണുകൾ, വലിപ്പ പരിധികൾ, ഉപകരണ നിയമങ്ങൾ, ലൈസൻസുകൾ. ഔദ്യോഗിക അറിയിപ്പും എപ്പോഴും പരിശോധിക്കുക.';

  @override
  String regulationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'season': 'സീസൺ',
      'size_limit': 'വലിപ്പ പരിധി',
      'bag_limit': 'എണ്ണ പരിധി',
      'gear_restriction': 'ഉപകരണ നിയമം',
      'licence': 'ലൈസൻസ്',
      'other': 'പൊതുവായത്',
    });
    return '$_temp0';
  }

  @override
  String get regulationsAll => 'എല്ലാം';

  @override
  String get regulationsAllRegions => 'എല്ലാ പ്രദേശങ്ങളും';

  @override
  String get regulationsEmpty => 'കാണിക്കാൻ നിയമങ്ങളൊന്നുമില്ല.';

  @override
  String regulationsFrom(String date) {
    return '$date മുതൽ';
  }

  @override
  String regulationsBetween(String from, String until) {
    return '$from മുതൽ $until വരെ';
  }

  @override
  String get regulationsIndicative => 'താൽക്കാലികം: ഉറപ്പാക്കുക';

  @override
  String get regulationsInForce => 'ഇപ്പോൾ പ്രാബല്യത്തിൽ';

  @override
  String get regulationsInForceNow => 'ഇപ്പോൾ പ്രാബല്യത്തിലുള്ള നിയമം';

  @override
  String regulationsNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പുതിയ മത്സ്യബന്ധന നിയമങ്ങൾ',
      one: 'പുതിയ മത്സ്യബന്ധന നിയമം',
    );
    return '$_temp0';
  }

  @override
  String get regulationsSeeAll => 'നിയമങ്ങൾ കാണാൻ ടാപ്പ് ചെയ്യുക';

  @override
  String get regulationsGotIt => 'മനസ്സിലായി';

  @override
  String get regulationsSeen => 'കണ്ടു';

  @override
  String get regulationsDisclaimer =>
      'ഒരു സൂചന മാത്രം, നിയമോപദേശമല്ല. നിയമങ്ങൾ മാറാം: ഫിഷറീസ് വകുപ്പിന്റെ ഔദ്യോഗിക അറിയിപ്പാണ് അന്തിമം.';

  @override
  String get groupsRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get groupsInviteNew => 'പുതിയ കോഡ് ഉണ്ടാക്കുക';

  @override
  String get groupsTitle => 'എന്റെ ഗ്രൂപ്പുകൾ';

  @override
  String get groupsTileSubtitle =>
      'മീൻപിടിത്ത കൂട്ടുകാരോടൊപ്പം യാത്രകൾ പ്ലാൻ ചെയ്യുക';

  @override
  String get groupsSignIn => 'ഗ്രൂപ്പുകൾ ഉപയോഗിക്കാൻ സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get groupsSignInBody =>
      'ഗ്രൂപ്പുകൾ സ്വകാര്യമാണ്. ഗ്രൂപ്പിലുള്ളവർക്ക് മാത്രമേ അത് കാണാനാകൂ.';

  @override
  String get groupsEmpty => 'ഇതുവരെ ഗ്രൂപ്പുകളില്ല';

  @override
  String get groupsEmptyBody =>
      'കൂടെ മീൻ പിടിക്കുന്നവർക്കായി ഒരു സ്വകാര്യ ഗ്രൂപ്പ് തുടങ്ങുക, അല്ലെങ്കിൽ കോഡ് ഉപയോഗിച്ച് ചേരുക.';

  @override
  String get groupsCreate => 'ഗ്രൂപ്പ് ഉണ്ടാക്കുക';

  @override
  String get groupsJoin => 'കോഡ് ഉപയോഗിച്ച് ചേരുക';

  @override
  String groupsMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേർ',
      one: 'ഒരാൾ',
    );
    return '$_temp0';
  }

  @override
  String get groupsArchived => 'ആർക്കൈവ് ചെയ്തത്';

  @override
  String get groupsRemovedName => 'നീക്കം ചെയ്ത ഗ്രൂപ്പ്';

  @override
  String get groupsRemovedBody => 'ഒരു മോഡറേറ്റർ ഈ ഗ്രൂപ്പ് നീക്കം ചെയ്തു.';

  @override
  String get groupsName => 'ഗ്രൂപ്പിന്റെ പേര്';

  @override
  String get groupsNameShort => 'കുറഞ്ഞത് 2 അക്ഷരങ്ങൾ നൽകുക.';

  @override
  String get groupsAbout => 'ഗ്രൂപ്പിനെക്കുറിച്ച് (നിർബന്ധമില്ല)';

  @override
  String get groupsMyName => 'ഈ ഗ്രൂപ്പിൽ നിങ്ങളുടെ പേര്';

  @override
  String get groupsNameNeeded => 'ഒരു പേര് നൽകുക.';

  @override
  String get groupsCurrency => 'കറൻസി';

  @override
  String get groupsEdit => 'ഗ്രൂപ്പ് തിരുത്തുക';

  @override
  String get groupsTrips => 'യാത്രകൾ';

  @override
  String get groupsPastTrips => 'കഴിഞ്ഞതും റദ്ദാക്കിയതുമായ യാത്രകൾ';

  @override
  String get groupsNoTrips => 'ഇതുവരെ യാത്രകളൊന്നും പ്ലാൻ ചെയ്തിട്ടില്ല.';

  @override
  String get groupsPlanTrip => 'യാത്ര പ്ലാൻ ചെയ്യുക';

  @override
  String get groupsEditTrip => 'യാത്ര തിരുത്തുക';

  @override
  String get groupsTripName => 'യാത്രയുടെ പേര്';

  @override
  String get groupsTripStart => 'തുടങ്ങുന്നത്';

  @override
  String get groupsTripEnd => 'അവസാനിക്കുന്നത്';

  @override
  String get groupsTripNoEnd => 'നൽകിയിട്ടില്ല';

  @override
  String get groupsTripClearEnd => 'അവസാന സമയം മായ്ക്കുക';

  @override
  String get groupsTripEndEarly =>
      'യാത്ര തുടങ്ങിയതിനു ശേഷം, 31 ദിവസത്തിനുള്ളിൽ അവസാനിക്കണം.';

  @override
  String groupsTripZone(String zone) {
    return 'സമയം $zone പ്രകാരം.';
  }

  @override
  String get groupsTripWho => 'ആരൊക്കെ വരുന്നു';

  @override
  String get groupsTripWhoNeeded => 'ഒരാളെയെങ്കിലും തിരഞ്ഞെടുക്കുക.';

  @override
  String groupsTripBy(String name) {
    return 'പ്ലാൻ ചെയ്തത്: $name';
  }

  @override
  String get groupsTripCancel => 'യാത്ര റദ്ദാക്കുക';

  @override
  String get groupsTripCancelAsk => 'ഈ യാത്ര റദ്ദാക്കണോ?';

  @override
  String get groupsTripCancelBody =>
      'ഗ്രൂപ്പിലെ എല്ലാവർക്കും ഇത് റദ്ദാക്കിയതായി കാണും.';

  @override
  String get groupsTripKeep => 'വേണ്ട';

  @override
  String get groupsTripCancelled => 'റദ്ദാക്കി';

  @override
  String get groupsPeople => 'ആളുകൾ';

  @override
  String get groupsEarlierPeople => 'ഇപ്പോൾ ഗ്രൂപ്പിലില്ലാത്തവർ';

  @override
  String groupsYou(String name) {
    return '$name (നിങ്ങൾ)';
  }

  @override
  String get groupsAdmin => 'അഡ്മിൻ';

  @override
  String get groupsNoAccount => 'പേര് നൽകി ചേർത്തത്, അക്കൗണ്ടില്ല';

  @override
  String get groupsFormer => 'മുൻ അംഗം';

  @override
  String get groupsLeft => 'വിട്ടുപോയി';

  @override
  String get groupsRemoved => 'നീക്കം ചെയ്തു';

  @override
  String get groupsAddNamed => 'പേര് നൽകി കൂട്ടുകാരെ ചേർക്കുക';

  @override
  String get groupsAddNamedBody =>
      'ആപ്പ് ഇല്ലാത്ത കൂട്ടുകാർക്ക്. പിന്നീട് ഒരു കോഡ് ഉപയോഗിച്ച് അവർക്ക് സ്വന്തം സ്ഥാനം ഏറ്റെടുക്കാം.';

  @override
  String get groupsFriendName => 'കൂട്ടുകാരുടെ പേര്';

  @override
  String get groupsAdd => 'ചേർക്കുക';

  @override
  String get groupsInvite => 'ആളുകളെ ക്ഷണിക്കുക';

  @override
  String groupsInviteFor(String name) {
    return '$name എന്നയാൾക്കുള്ള ക്ഷണം';
  }

  @override
  String get groupsInviteBody =>
      'Koooi-യിൽ എന്റെ ഗ്രൂപ്പുകൾ തുറന്ന് \"കോഡ് ഉപയോഗിച്ച് ചേരുക\" തിരഞ്ഞെടുത്ത് ഇത് ടൈപ്പ് ചെയ്യുകയോ സ്കാൻ ചെയ്യുകയോ ചെയ്യുക.';

  @override
  String groupsInviteUntil(String date) {
    return '$date വരെ പ്രവർത്തിക്കും.';
  }

  @override
  String get groupsInviteOnce =>
      'ഒരാൾക്ക് മാത്രം. ഒരു തവണ മാത്രം പ്രവർത്തിക്കും.';

  @override
  String get groupsInviteReplaces =>
      'പുതിയ കോഡ് ഉണ്ടാക്കിയാൽ പഴയത് പ്രവർത്തിക്കില്ല.';

  @override
  String groupsInviteShare(String group, String code) {
    return 'Koooi-യിൽ \"$group\" ഗ്രൂപ്പിൽ ചേരൂ. എന്റെ ഗ്രൂപ്പുകൾ തുറന്ന് കോഡ് ഉപയോഗിച്ച് ചേരുക തിരഞ്ഞെടുത്ത് $code നൽകുക';
  }

  @override
  String get groupsCode => 'ക്ഷണ കോഡ്';

  @override
  String get groupsCodeCheck => 'തുടരുക';

  @override
  String get groupsScan => 'QR കോഡ് സ്കാൻ ചെയ്യുക';

  @override
  String get groupsScanHint => 'കൂട്ടുകാരുടെ ഫോണിലെ കോഡിലേക്ക് ക്യാമറ ചൂണ്ടുക.';

  @override
  String get groupsScanFailed =>
      'ക്യാമറ ഉപയോഗിക്കാനാകുന്നില്ല. ഫോണിന്റെ സെറ്റിങ്സിൽ അനുവദിക്കുക, അല്ലെങ്കിൽ കോഡ് ടൈപ്പ് ചെയ്യുക.';

  @override
  String get groupsCodeBad => 'ഈ കോഡ് പ്രവർത്തിക്കുന്നില്ല. പുതിയത് ചോദിക്കുക.';

  @override
  String groupsPlaceHeld(String name) {
    return '$name എന്ന പേരിൽ കരുതിവെച്ച സ്ഥാനമാണ് നിങ്ങൾ ഏറ്റെടുക്കുന്നത്.';
  }

  @override
  String get groupsAlreadyIn => 'നിങ്ങൾ ഇതിനകം ഈ ഗ്രൂപ്പിലുണ്ട്.';

  @override
  String get groupsOpen => 'ഗ്രൂപ്പ് തുറക്കുക';

  @override
  String get groupsJoinNow => 'ഗ്രൂപ്പിൽ ചേരുക';

  @override
  String get groupsMenu => 'ഗ്രൂപ്പ് ഓപ്ഷനുകൾ';

  @override
  String groupsPersonMenu(String name) {
    return '$name: ഓപ്ഷനുകൾ';
  }

  @override
  String get groupsRename => 'പേര് മാറ്റുക';

  @override
  String get groupsMakeAdmin => 'അഡ്മിൻ ആക്കുക';

  @override
  String get groupsStopAdmin => 'അഡ്മിൻ സ്ഥാനം മാറ്റുക';

  @override
  String get groupsGiveCode => 'അവർക്ക് കോഡ് നൽകുക';

  @override
  String get groupsRemove => 'ഗ്രൂപ്പിൽ നിന്ന് നീക്കുക';

  @override
  String groupsRemoveAsk(String name) {
    return '$name എന്നയാളെ നീക്കണോ?';
  }

  @override
  String get groupsRemoveBody =>
      'അവർക്ക് ഇനി ഈ ഗ്രൂപ്പ് കാണാനാകില്ല. അവർ ചേർന്ന യാത്രകൾ അതേപടി തുടരും.';

  @override
  String get groupsBlocked => 'ബ്ലോക്ക് ചെയ്തു. അവർ ഈ ഗ്രൂപ്പിൽ തുടരും.';

  @override
  String get groupsArchive => 'ഗ്രൂപ്പ് ആർക്കൈവ് ചെയ്യുക';

  @override
  String get groupsUnarchive => 'ആർക്കൈവിൽ നിന്ന് തിരികെ കൊണ്ടുവരിക';

  @override
  String get groupsArchivedNote =>
      'ഈ ഗ്രൂപ്പ് ആർക്കൈവ് ചെയ്തതാണ്. ഒന്നും മാറ്റാനാകില്ല.';

  @override
  String get groupsLeave => 'ഗ്രൂപ്പ് വിടുക';

  @override
  String get groupsLeaveAsk => 'ഈ ഗ്രൂപ്പ് വിടണോ?';

  @override
  String get groupsLeaveBody =>
      'നിങ്ങൾക്ക് ഇനി ഇത് കാണാനാകില്ല. തിരികെ വരാൻ ഒരു കോഡ് വേണം.';

  @override
  String get groupsReport => 'ഗ്രൂപ്പ് റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get groupsErrorNotFound => 'ഇത് ഇപ്പോൾ ലഭ്യമല്ല.';

  @override
  String get groupsErrorNotAllowed =>
      'ഈ ഗ്രൂപ്പിൽ നിങ്ങൾക്ക് അത് ചെയ്യാനാകില്ല.';

  @override
  String get groupsErrorName => 'ഗ്രൂപ്പിൽ ഈ പേര് മറ്റൊരാൾക്കുണ്ട്.';

  @override
  String get groupsErrorLimit => 'പരിധി എത്തി. പിന്നീട് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get groupsErrorChanged =>
      'മറ്റൊരാൾ ഈ യാത്ര ഇപ്പോൾ മാറ്റി. ഏറ്റവും പുതിയത് ഇതാ.';

  @override
  String get groupsErrorClosed =>
      'ഇത് ഇനി മാറ്റാനാകില്ല, അല്ലെങ്കിൽ ഗ്രൂപ്പുകൾ ഓഫാണ്.';

  @override
  String get groupsErrorInvalid => 'നൽകിയത് പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get spendTitle => 'ചെലവുകൾ';

  @override
  String get spendGeneral => 'പൊതു ചെലവുകൾ';

  @override
  String get spendGeneralBody => 'ഒരു യാത്രയുടേതല്ലാത്ത ചെലവുകൾ';

  @override
  String get spendAdd => 'ചെലവ് ചേർക്കുക';

  @override
  String get spendEdit => 'ചെലവ് തിരുത്തുക';

  @override
  String get spendEmpty => 'ഇതുവരെ ചെലവുകളില്ല';

  @override
  String get spendEmptyBody =>
      'ആരെങ്കിലും നൽകിയ തുക ചേർക്കുക. ആര് ആർക്ക് നൽകണമെന്ന് Koooi കണക്കാക്കും.';

  @override
  String get spendTotal => 'ആകെ ചെലവ്';

  @override
  String get spendMyShare => 'നിങ്ങളുടെ വിഹിതം';

  @override
  String spendYouGet(String amount) {
    return 'നിങ്ങൾക്ക് $amount തിരികെ കിട്ടും';
  }

  @override
  String spendYouOwe(String amount) {
    return 'നിങ്ങൾ $amount നൽകണം';
  }

  @override
  String get spendEven => 'നിങ്ങൾക്ക് ബാക്കിയൊന്നുമില്ല';

  @override
  String spendGets(String amount) {
    return '$amount തിരികെ കിട്ടും';
  }

  @override
  String spendOwes(String amount) {
    return '$amount നൽകണം';
  }

  @override
  String get spendIsEven => 'ബാക്കിയില്ല';

  @override
  String get spendBalances => 'ബാക്കി കണക്ക്';

  @override
  String spendPaidShare(String paid, String share) {
    return 'നൽകിയത് $paid, വിഹിതം $share';
  }

  @override
  String get spendPlan => 'ആര് ആർക്ക് നൽകണം';

  @override
  String get spendPlanWhy =>
      'എല്ലാം തീർക്കാൻ വേണ്ട ഏറ്റവും കുറഞ്ഞ പണമടവുകളാണിവ. അതിനാൽ നിങ്ങൾ കടം വാങ്ങാത്ത ഒരാൾക്ക് നൽകേണ്ടിവരാം. എല്ലാ ചെലവുകളും ചേർക്കുന്നതുവരെ ഇത് മാറാം.';

  @override
  String get spendPlanWhyLarge =>
      'ഈ പണമടവുകൾ എല്ലാം തീർക്കും. ഇത്രയും പേരുള്ളപ്പോൾ ഇതിലും കുറച്ച് മതിയായേക്കാം. എല്ലാ ചെലവുകളും ചേർക്കുന്നതുവരെ ഇത് മാറാം.';

  @override
  String spendPays(String from, String to) {
    return '$from നൽകേണ്ടത്: $to';
  }

  @override
  String spendYouPay(String to) {
    return 'നിങ്ങൾ നൽകേണ്ടത്: $to';
  }

  @override
  String spendPaysYou(String from) {
    return '$from നിങ്ങൾക്ക് നൽകണം';
  }

  @override
  String get spendEachShare => 'ഓരോരുത്തരുടെയും വിഹിതം';

  @override
  String get spendClose => 'ചെലവുകൾ അവസാനിപ്പിക്കുക';

  @override
  String get spendCloseAsk => 'ഈ ചെലവുകൾ അവസാനിപ്പിക്കണോ?';

  @override
  String spendClosePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പണമടവുകളിൽ എല്ലാം തീരും.',
      one: 'ഒരു പണമടവിൽ എല്ലാം തീരും.',
      zero: 'ആരും ഒന്നും നൽകേണ്ടതില്ല.',
    );
    return '$_temp0';
  }

  @override
  String get spendCloseBody =>
      'ഇതിനുശേഷം ആർക്കും ചെലവുകൾ ചേർക്കാനോ മാറ്റാനോ കഴിയില്ല. സംഘാടകനോ അഡ്മിനോ വീണ്ടും തുറക്കാം.';

  @override
  String get spendCloseBlocked =>
      'ആദ്യം എല്ലാ വിയോജിപ്പുകളും പരിഹരിക്കുക, കാത്തിരിക്കുന്ന എല്ലാ പണമടവുകൾക്കും മറുപടി നൽകുക.';

  @override
  String get spendReopen => 'ചെലവുകൾ വീണ്ടും തുറക്കുക';

  @override
  String get spendReopenBody =>
      'സ്ഥിരീകരിച്ച പണമടവുകൾ നിലനിൽക്കും, കണക്കിൽ ഉൾപ്പെടും. വീണ്ടും അവസാനിപ്പിക്കുമ്പോൾ ആര് ആർക്ക് നൽകണമെന്ന് പുതുതായി കണക്കാക്കും.';

  @override
  String get spendReopenReason => 'എന്തുകൊണ്ട്?';

  @override
  String get spendSettled => 'എല്ലാവരുടെയും കണക്ക് തീർന്നു.';

  @override
  String get spendLeftGroup =>
      'നിങ്ങൾ ഈ ഗ്രൂപ്പ് വിട്ടു. നിങ്ങളുടെ ഭാഗം മാത്രമേ കാണൂ.';

  @override
  String get spendPastTitle => 'നിങ്ങൾ വിട്ട ഗ്രൂപ്പുകളിൽ ബാക്കിയുള്ള പണം';

  @override
  String get spendPlanKept =>
      'എല്ലാം തീർക്കാൻ വേണ്ട ഏറ്റവും കുറഞ്ഞ പണമടവുകളാണിവ. അതിനാൽ നിങ്ങൾ കടം വാങ്ങാത്ത ഒരാൾക്ക് നൽകേണ്ടിവരാം.';

  @override
  String get spendPlanKeptLarge =>
      'ഈ പണമടവുകൾ എല്ലാം തീർക്കും. ഇത്രയും പേരുള്ളപ്പോൾ ഇതിലും കുറച്ച് മതിയായേക്കാം.';

  @override
  String get spendPaid => 'നൽകി';

  @override
  String spendPaidPart(String amount) {
    return 'നൽകിയത് $amount';
  }

  @override
  String spendPendingPart(String amount) {
    return 'സ്ഥിരീകരണം കാത്ത് $amount';
  }

  @override
  String spendLeftPart(String amount) {
    return 'ബാക്കി $amount';
  }

  @override
  String get spendRecord => 'പണമടവ് രേഖപ്പെടുത്താൻ ടാപ്പ് ചെയ്യുക';

  @override
  String get spendRecordTitle => 'പണമടവ് രേഖപ്പെടുത്തുക';

  @override
  String get spendRecordWaits =>
      'പണം കിട്ടുന്നയാൾ സ്ഥിരീകരിക്കണം. അതുവരെ ഇത് കണക്കിൽ വരില്ല.';

  @override
  String get spendRecordCounts => 'ഇത് ഉടൻ കണക്കിൽ വരും.';

  @override
  String spendTooMuch(String amount) {
    return 'ഇനി പരമാവധി $amount മാത്രമേ നൽകാനുള്ളൂ.';
  }

  @override
  String get spendHow => 'എങ്ങനെ';

  @override
  String get spendPayNote => 'കുറിപ്പ് അല്ലെങ്കിൽ റഫറൻസ് (നിർബന്ധമില്ല)';

  @override
  String get spendCash => 'പണമായി';

  @override
  String get spendBank => 'ബാങ്ക് ട്രാൻസ്ഫർ';

  @override
  String get spendApp => 'പേയ്‌മെന്റ് ആപ്പ്';

  @override
  String get spendOtherWay => 'മറ്റുള്ളവ';

  @override
  String get spendRecorded => 'രേഖപ്പെടുത്തിയ പണമടവുകൾ';

  @override
  String get spendStPending => 'സ്ഥിരീകരണം കാത്തിരിക്കുന്നു';

  @override
  String get spendStConfirmed => 'സ്ഥിരീകരിച്ചു';

  @override
  String get spendStDisputed => 'കിട്ടിയിട്ടില്ല';

  @override
  String get spendStCancelled => 'പിൻവലിച്ചു';

  @override
  String get spendStReversed => 'റദ്ദാക്കി';

  @override
  String spendPaySays(String name, String amount) {
    return '$name നിങ്ങൾക്ക് $amount നൽകിയെന്ന് പറയുന്നു.';
  }

  @override
  String spendPaySaysTo(String from, String amount, String to) {
    return '$from നൽകിയ $amount $to എന്നയാൾക്ക് കിട്ടിയോ?';
  }

  @override
  String get spendPayAnswer => 'മറുപടി നൽകുക';

  @override
  String get spendPayGotIt => 'അതെ, കിട്ടി';

  @override
  String get spendPayNotGot => 'ഇല്ല, കിട്ടിയില്ല';

  @override
  String get spendPayNotGotBody =>
      'പണം നൽകിയയാൾ കാരണം കാണും. പണം വന്നാൽ പിന്നീടും സ്ഥിരീകരിക്കാം.';

  @override
  String get spendPayReverse => 'സ്ഥിരീകരണം റദ്ദാക്കുക';

  @override
  String get spendPayReverseBody =>
      'ഈ തുക വീണ്ടും നൽകാനുള്ളതാകും. കാരണം എല്ലാവർക്കും ചരിത്രത്തിൽ കാണാം.';

  @override
  String get spendPayCancel => 'പിൻവലിക്കുക';

  @override
  String spendPayReason(String reason) {
    return 'കാരണം: $reason';
  }

  @override
  String get spendHistory => 'ചരിത്രം';

  @override
  String get spendHistoryMore => 'പഴയവ കാണിക്കുക';

  @override
  String get spendHiAdded => 'ചെലവ് ചേർത്തു';

  @override
  String get spendHiChanged => 'ചെലവ് മാറ്റി';

  @override
  String get spendHiDeleted => 'ചെലവ് ഇല്ലാതാക്കി';

  @override
  String get spendHiFlag => 'വിയോജിപ്പ് അറിയിച്ചു';

  @override
  String get spendHiFlagDone => 'വിയോജിപ്പ് പരിഹരിച്ചു';

  @override
  String get spendHiClosed => 'ചെലവുകൾ അവസാനിപ്പിച്ചു';

  @override
  String get spendHiReopened => 'ചെലവുകൾ വീണ്ടും തുറന്നു';

  @override
  String get spendHiPayRecorded => 'പണമടവ് രേഖപ്പെടുത്തി';

  @override
  String get spendHiPayConfirmed => 'പണമടവ് സ്ഥിരീകരിച്ചു';

  @override
  String get spendHiPayDisputed => 'പണം കിട്ടിയില്ലെന്ന് അറിയിച്ചു';

  @override
  String get spendHiPayCancelled => 'പണമടവ് പിൻവലിച്ചു';

  @override
  String get spendHiPayReversed => 'സ്ഥിരീകരണം റദ്ദാക്കി';

  @override
  String get spendMeet => 'ഒത്തുകൂടുന്ന സ്ഥലം';

  @override
  String get spendMeetField => 'ഒത്തുകൂടുന്ന സ്ഥലം (നിർബന്ധമില്ല)';

  @override
  String get spendMeetHint => 'ഈ ഗ്രൂപ്പ് മാത്രമേ ഇത് കാണൂ.';

  @override
  String get spendComing => 'ആരൊക്കെ വരുന്നു';

  @override
  String get spendComingYou => 'നിങ്ങൾ വരുന്നുണ്ടോ?';

  @override
  String get spendGoing => 'വരും';

  @override
  String get spendMaybe => 'ഒരുപക്ഷേ';

  @override
  String get spendDeclined => 'വരില്ല';

  @override
  String get spendNoAnswer => 'ഇതുവരെ മറുപടിയില്ല';

  @override
  String get spendAnswerFor =>
      'അക്കൗണ്ടില്ലാത്ത സുഹൃത്തുക്കൾക്കായി മറുപടി നൽകുക';

  @override
  String get spendBring => 'കൊണ്ടുവരേണ്ടവ';

  @override
  String get spendBringAdd => 'കൊണ്ടുവരേണ്ടത് ചേർക്കുക';

  @override
  String get spendBringWhat => 'എന്ത്';

  @override
  String get spendBringWho => 'ആര് കൊണ്ടുവരും?';

  @override
  String get spendBringNobody => 'ഇതുവരെ ആരുമില്ല';

  @override
  String get spendSplitSave => 'ഈ പങ്കിടൽ സേവ് ചെയ്യുക';

  @override
  String get spendSplitName => 'പേര്';

  @override
  String get spendSplitSaved => 'സേവ് ചെയ്ത പങ്കിടലുകൾ';

  @override
  String spendSplitDelete(String name) {
    return '“$name” എന്ന പങ്കിടൽ ഇല്ലാതാക്കണോ?';
  }

  @override
  String get spendSplitDeleteBody => 'ഇതിനകം ചേർത്ത ചെലവുകൾ മാറില്ല.';

  @override
  String get spendSearch => 'ചെലവുകൾ തിരയുക';

  @override
  String get spendSearchNone => 'ഒന്നും കണ്ടെത്തിയില്ല.';

  @override
  String get spendExport => 'സ്പ്രെഡ്ഷീറ്റായി എക്സ്പോർട്ട് ചെയ്യുക';

  @override
  String get spendList => 'എല്ലാ ചെലവുകളും';

  @override
  String spendNewest(int count) {
    return 'ഏറ്റവും പുതിയ $count ചെലവുകൾ കാണിക്കുന്നു. കണക്കിൽ എല്ലാം ഉൾപ്പെടും.';
  }

  @override
  String spendPaidBy(String names) {
    return 'നൽകിയത്: $names';
  }

  @override
  String spendBackTo(String names) {
    return 'തിരികെ കിട്ടിയത്: $names';
  }

  @override
  String get spendOffline => 'കണക്ഷനില്ല. ഇത് ഫോണിലുള്ള അവസാന പകർപ്പാണ്.';

  @override
  String get spendClosed => 'ഈ ചെലവുകൾ അവസാനിപ്പിച്ചു.';

  @override
  String get spendWaiting => 'അയയ്ക്കാൻ കാത്തിരിക്കുന്നു';

  @override
  String get spendWaitingBody =>
      'ഈ ഫോണിൽ സേവ് ചെയ്തു. കണക്കിൽ ഇതുവരെ ചേർത്തിട്ടില്ല.';

  @override
  String spendRefused(String reason) {
    return 'ചേർത്തില്ല: $reason';
  }

  @override
  String get spendKept => 'കണക്ഷനില്ല. ഫോണിൽ സേവ് ചെയ്തു, പിന്നീട് അയയ്ക്കും.';

  @override
  String get spendKindExpense => 'ചെലവ്';

  @override
  String get spendKindRefund => 'തിരികെ കിട്ടിയത്';

  @override
  String get spendWhat => 'എന്തിന്';

  @override
  String get spendWhatNeeded => 'എന്തിനായിരുന്നു എന്ന് എഴുതുക.';

  @override
  String spendAmount(String currency) {
    return 'തുക ($currency)';
  }

  @override
  String spendAmountBad(String example) {
    return '$example പോലെ ഒരു തുക നൽകുക.';
  }

  @override
  String get spendDate => 'തീയതി';

  @override
  String get spendCategory => 'വിഭാഗം';

  @override
  String get spendCatBoat => 'ബോട്ട്';

  @override
  String get spendCatFuel => 'ഇന്ധനം';

  @override
  String get spendCatBait => 'ഇര';

  @override
  String get spendCatTackle => 'ടാക്കിൾ';

  @override
  String get spendCatFood => 'ഭക്ഷണവും പാനീയവും';

  @override
  String get spendCatIce => 'ഐസ്';

  @override
  String get spendCatTransport => 'യാത്രാച്ചെലവ്';

  @override
  String get spendCatStay => 'താമസം';

  @override
  String get spendCatPermits => 'അനുമതികൾ';

  @override
  String get spendCatOther => 'മറ്റുള്ളവ';

  @override
  String get spendWhoPaid => 'ആര് നൽകി';

  @override
  String get spendWhoGot => 'പണം തിരികെ കിട്ടിയത് ആർക്ക്';

  @override
  String get spendSeveral => 'പലർ';

  @override
  String get spendPayersBad => 'ഓരോരുത്തരും നൽകിയത് കൂട്ടിയാൽ ആകെ തുകയാകണം.';

  @override
  String get spendSplit => 'എങ്ങനെ പങ്കിടണം';

  @override
  String get spendEqual => 'തുല്യമായി';

  @override
  String get spendExact => 'തുകകൾ';

  @override
  String get spendPercent => 'ശതമാനം';

  @override
  String get spendShares => 'പങ്കുകൾ';

  @override
  String spendSplitBadExact(String amount) {
    return 'തുകകൾ കൂട്ടിയാൽ ആകെ തുകയാകണം. ബാക്കി: $amount';
  }

  @override
  String get spendSplitBadPercent => 'ശതമാനങ്ങൾ കൂട്ടിയാൽ 100 ആകണം.';

  @override
  String get spendSplitBadShares =>
      'ഓരോരുത്തർക്കും പങ്കുകളുടെ എണ്ണം പൂർണ്ണസംഖ്യയായി നൽകുക.';

  @override
  String get spendNote => 'കുറിപ്പ് (നിർബന്ധമില്ല)';

  @override
  String spendAddedBy(String name) {
    return 'ചേർത്തത്: $name';
  }

  @override
  String get spendDeleteAsk => 'ഈ ചെലവ് ഇല്ലാതാക്കണോ?';

  @override
  String get spendDeleteBody => 'ഇതിൽ ഉൾപ്പെട്ട എല്ലാവരുടെയും കണക്ക് മാറും.';

  @override
  String get spendFlag => 'ഇത് ശരിയല്ല';

  @override
  String get spendFlagBody =>
      'നിങ്ങളുടെ കാരണം എല്ലാവരും കാണും. ഇത് പരിഹരിക്കുന്നതുവരെ ചെലവുകൾ അവസാനിപ്പിക്കാനാകില്ല.';

  @override
  String get spendFlagReason => 'എന്താണ് തെറ്റ്?';

  @override
  String get spendFlagSend => 'അയയ്ക്കുക';

  @override
  String spendFlagBy(String name, String reason) {
    return '$name വിയോജിക്കുന്നു: $reason';
  }

  @override
  String get spendFlagged => 'ഒരാൾ വിയോജിക്കുന്നു';

  @override
  String get spendFlagTakeBack => 'ഇപ്പോൾ ശരിയായി';

  @override
  String get spendFlagSettle => 'പരിഹരിക്കുക';

  @override
  String get spendFlagSettleReason => 'എങ്ങനെ പരിഹരിച്ചു?';

  @override
  String get spendReasonShort => 'കുറഞ്ഞത് 3 അക്ഷരങ്ങൾ എഴുതുക.';

  @override
  String get spendLeaveOpen =>
      'ഈ ഗ്രൂപ്പിൽ നിങ്ങൾക്ക് ഇനിയും പണം തീർക്കാനുണ്ട്.';

  @override
  String get spendTripLeft =>
      'ഈ വ്യക്തിക്ക് യാത്രയിൽ ചെലവുകളുള്ളതിനാൽ ഒഴിവാക്കാനാകില്ല.';

  @override
  String get spendErrorChanged =>
      'മറ്റൊരാൾ ഇത് ഇപ്പോൾ മാറ്റി. ഏറ്റവും പുതിയത് ഇതാ.';

  @override
  String get spendNoCard =>
      'Koooi കണക്ക് സൂക്ഷിക്കുക മാത്രമേ ചെയ്യൂ. പണം ആപ്പിന് പുറത്ത് പരസ്പരം നൽകുക.';

  @override
  String get gearTitle => 'എന്റെ ഉപകരണങ്ങൾ';

  @override
  String get gearTileSubtitle => 'ടാക്കിൾ, ലൈൻ, പരിപാലനം';

  @override
  String get gearTabGear => 'ഉപകരണങ്ങൾ';

  @override
  String get gearTabUpkeep => 'പരിപാലനം';

  @override
  String gearBoxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'എന്റെ ടാക്കിൾ ബോക്സ് · $count ഇനങ്ങൾ',
      one: 'എന്റെ ടാക്കിൾ ബോക്സ് · 1 ഇനം',
    );
    return '$_temp0';
  }

  @override
  String get gearScan => 'ഉപകരണം സ്കാൻ ചെയ്യുക';

  @override
  String get gearAdd => 'ഉപകരണം ചേർക്കുക';

  @override
  String get gearEmptyTitle => 'നിങ്ങളുടെ ടാക്കിൾ ബോക്സ് ശൂന്യമാണ്';

  @override
  String get gearEmptyBody =>
      'ലൈനും പരിപാലനവും ശ്രദ്ധിക്കാൻ ഒരു റീൽ, റോഡ് അല്ലെങ്കിൽ ലൂർ ചേർക്കുക.';

  @override
  String get gearUnavailable =>
      'ഉപകരണ പട്ടിക സൂക്ഷിക്കാൻ അക്കൗണ്ടും കണക്ഷനും വേണം.';

  @override
  String get gearLoadFailed =>
      'നിങ്ങളുടെ ഉപകരണങ്ങൾ ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കാൻ താഴേക്ക് വലിക്കുക.';

  @override
  String get gearCatReel => 'റീലുകൾ';

  @override
  String get gearCatRod => 'റോഡുകൾ';

  @override
  String get gearCatLure => 'ലൂറുകൾ';

  @override
  String get gearCatLine => 'ലൈൻ';

  @override
  String get gearCatHook => 'ചൂണ്ടക്കൊളുത്തുകൾ';

  @override
  String get gearCatNet => 'വലകൾ';

  @override
  String get gearCatBoat => 'വള്ളങ്ങൾ';

  @override
  String get gearCatOther => 'മറ്റുള്ളവ';

  @override
  String get gearOneReel => 'റീൽ';

  @override
  String get gearOneRod => 'റോഡ്';

  @override
  String get gearOneLure => 'ലൂർ';

  @override
  String get gearOneLine => 'ലൈൻ';

  @override
  String get gearOneHook => 'ചൂണ്ടക്കൊളുത്ത്';

  @override
  String get gearOneNet => 'വല';

  @override
  String get gearOneBoat => 'വള്ളം';

  @override
  String get gearOneOther => 'മറ്റ് ഉപകരണം';

  @override
  String get gearStatusOverdue => 'സമയം കഴിഞ്ഞു';

  @override
  String get gearStatusSoon => 'ഉടൻ ചെയ്യണം';

  @override
  String get gearStatusOk => 'നല്ല നിലയിൽ';

  @override
  String get gearLineOverdue => 'ലൈൻ മാറ്റുക';

  @override
  String get gearLineSoon => 'ലൈൻ ഉടൻ മാറ്റണം';

  @override
  String get gearLineOk => 'ലൈൻ നല്ലത്';

  @override
  String get gearName => 'പേര്';

  @override
  String get gearCategory => 'തരം';

  @override
  String get gearBrand => 'ബ്രാൻഡ്';

  @override
  String get gearModel => 'മോഡൽ';

  @override
  String get gearSeries => 'വലിപ്പം / സീരീസ്';

  @override
  String get gearPurchased => 'വാങ്ങിയ തീയതി';

  @override
  String get gearPricePaid => 'നൽകിയ വില';

  @override
  String get gearNotes => 'കുറിപ്പുകൾ';

  @override
  String get gearSpecs => 'വിവരങ്ങൾ';

  @override
  String get gearAddSpec => 'വിവരം ചേർക്കുക';

  @override
  String get gearSpecName => 'വിവരം';

  @override
  String get gearSpecValue => 'മൂല്യം';

  @override
  String get gearSpecRemove => 'നീക്കുക';

  @override
  String get specGearRatio => 'ഗിയർ അനുപാതം';

  @override
  String get specLineCapacity => 'ലൈൻ ശേഷി';

  @override
  String get specLength => 'നീളം';

  @override
  String get specPower => 'ശക്തി';

  @override
  String get specAction => 'ആക്ഷൻ';

  @override
  String get specWeight => 'ഭാരം';

  @override
  String get specBearings => 'ബെയറിങ്ങുകൾ';

  @override
  String get specMaxDrag => 'പരമാവധി ഡ്രാഗ്';

  @override
  String get specLureWeight => 'ലൂർ ഭാരം';

  @override
  String get specLineStrength => 'ലൈൻ ബലം';

  @override
  String get gearCurrentLine => 'ഇപ്പോഴത്തെ ലൈൻ';

  @override
  String get gearChangedToday => 'ഇന്ന് മാറ്റി';

  @override
  String get gearSpooled => 'ചുറ്റിയത്';

  @override
  String get gearLineHealth => 'ലൈനിന്റെ നില';

  @override
  String gearLineUsed(int pct) {
    return '$pct% ഉപയോഗിച്ചു';
  }

  @override
  String gearLineSessions(int sessions, int months, int interval) {
    return 'അവസാനം മാറ്റിയ ശേഷം $sessions യാത്രകൾ · ഓരോ $months മാസത്തിലോ $interval യാത്രകളിലോ മാറ്റുക';
  }

  @override
  String get gearNoLine => 'ഇതുവരെ ലൈൻ രേഖപ്പെടുത്തിയില്ല';

  @override
  String get gearLogLine => 'ലൈൻ രേഖപ്പെടുത്തുക';

  @override
  String gearLineSheetTitle(String name) {
    return '$name -ൽ പുതിയ ലൈൻ';
  }

  @override
  String get gearLineType => 'ലൈൻ തരം';

  @override
  String get gearLineBrand => 'ലൈൻ ബ്രാൻഡ്';

  @override
  String get gearLineStrength => 'ബലം (lb)';

  @override
  String get gearSpoolDate => 'ചുറ്റിയ തീയതി';

  @override
  String get lineTypeBraid => 'ബ്രെയ്ഡ്';

  @override
  String get lineTypeMono => 'മോണോ';

  @override
  String get lineTypeFluoro => 'ഫ്ലൂറോകാർബൺ';

  @override
  String gearUpkeepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പരിപാലന ജോലികൾ',
      one: '1 പരിപാലന ജോലി',
      zero: 'പരിപാലന ജോലികളില്ല',
    );
    return '$_temp0';
  }

  @override
  String get gearAddTask => 'പരിപാലന ജോലി ചേർക്കുക';

  @override
  String get gearTaskName => 'ജോലി';

  @override
  String get gearTaskHint => 'ഉദാഹരണം: വൃത്തിയാക്കി ഗ്രീസ് ഇടുക';

  @override
  String get gearEveryDays => 'എത്ര ദിവസം കൂടുമ്പോൾ';

  @override
  String get gearEverySessions => 'എത്ര യാത്ര കൂടുമ്പോൾ';

  @override
  String get gearTaskNeedsName => 'ജോലിക്ക് പേര് നൽകുക.';

  @override
  String get gearTaskNeedsInterval => 'ദിവസമോ യാത്രകളോ രണ്ടും നൽകുക.';

  @override
  String get gearFilterAll => 'എല്ലാം';

  @override
  String get gearFilterOk => 'കൃത്യമാണ്';

  @override
  String get gearDueToday => 'ഇന്ന്';

  @override
  String gearDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസത്തിൽ',
      one: '1 ദിവസത്തിൽ',
    );
    return '$_temp0';
  }

  @override
  String gearOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം വൈകി',
      one: '1 ദിവസം വൈകി',
    );
    return '$_temp0';
  }

  @override
  String gearTripsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count യാത്രകൾ കൂടി',
      one: '1 യാത്ര കൂടി',
      zero: 'ഇപ്പോൾ ചെയ്യണം',
    );
    return '$_temp0';
  }

  @override
  String gearEveryDaysText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഓരോ $count ദിവസത്തിലും',
      one: 'ദിവസവും',
    );
    return '$_temp0';
  }

  @override
  String gearEveryTripsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഓരോ $count യാത്രയിലും',
      one: 'ഓരോ യാത്രയിലും',
    );
    return '$_temp0';
  }

  @override
  String gearLastDone(String date) {
    return 'അവസാനം ചെയ്തത് $date';
  }

  @override
  String get gearNeverDone => 'ഇതുവരെ ചെയ്തിട്ടില്ല';

  @override
  String gearTripsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'അതിന് ശേഷം $count യാത്രകൾ',
      one: 'അതിന് ശേഷം 1 യാത്ര',
    );
    return '$_temp0';
  }

  @override
  String get gearReplaceLine => 'ചൂണ്ടനൂൽ മാറ്റുക';

  @override
  String get gearMarkDone => 'ചെയ്തതായി രേഖപ്പെടുത്തുക';

  @override
  String get gearUpkeepEmptyTitle => 'ഇതുവരെ പരിപാലനമില്ല';

  @override
  String get gearUpkeepEmptyBody =>
      'ഒരു ഉപകരണം തുറന്ന് ജോലി ചേർക്കുക, ഉദാഹരണത്തിന് 3 മാസം കൂടുമ്പോൾ റീൽ വൃത്തിയാക്കൽ.';

  @override
  String get gearScanHint => 'ഉപകരണം ഫ്രെയിമിന്റെ നടുവിൽ വയ്ക്കുക';

  @override
  String get gearScanLabel =>
      'റീലിലേക്കോ റോഡിലേക്കോ അതിന്റെ പെട്ടിയിലേക്കോ ക്യാമറ തിരിക്കുക';

  @override
  String get gearScanTake => 'ഫോട്ടോ എടുക്കുക';

  @override
  String get gearScanGallery => 'ഫോട്ടോ തിരഞ്ഞെടുക്കുക';

  @override
  String get gearAnalysing => 'നിങ്ങളുടെ ഉപകരണം തിരിച്ചറിയുന്നു…';

  @override
  String get gearAnalysingSub => 'ലേബൽ വായിക്കുന്നു';

  @override
  String get gearReviewTitle => 'പരിശോധിച്ച് സേവ് ചെയ്യുക';

  @override
  String get gearAiIdentified => 'AI തിരിച്ചറിഞ്ഞത്';

  @override
  String get gearAiFilled => 'AI പൂരിപ്പിച്ചത്: പരിശോധിച്ച് തിരുത്തുക';

  @override
  String get gearAiMark => 'AI';

  @override
  String get gearFillYourself => 'നിങ്ങൾ തന്നെ പൂരിപ്പിക്കുക';

  @override
  String gearConfidence(int pct) {
    return '$pct% ഉറപ്പ്';
  }

  @override
  String get gearScanAgain => 'വീണ്ടും സ്കാൻ ചെയ്യുക';

  @override
  String get gearSaveToList => 'എന്റെ ഉപകരണങ്ങളിൽ സേവ് ചെയ്യുക';

  @override
  String get gearScanOff =>
      'ഇപ്പോൾ ഉപകരണ സ്കാൻ ലഭ്യമല്ല. വിവരങ്ങൾ സ്വയം ചേർക്കുക.';

  @override
  String get gearScanQuota =>
      'ഇന്നത്തെ സ്കാനുകൾ തീർന്നു. നാളെ വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get gearScanFailed =>
      'ഉപകരണം വായിക്കാനായില്ല. കൂടുതൽ വ്യക്തമായ ഫോട്ടോ എടുക്കുക അല്ലെങ്കിൽ സ്വയം ചേർക്കുക.';

  @override
  String get gearScanNothing =>
      'വായിക്കാവുന്നതൊന്നും കണ്ടില്ല. വിവരങ്ങൾ സ്വയം പൂരിപ്പിക്കുക.';

  @override
  String get gearFormNew => 'ഉപകരണം ചേർക്കുക';

  @override
  String get gearFormEdit => 'ഉപകരണം തിരുത്തുക';

  @override
  String get gearNameRequired => 'ഒരു പേര് നൽകുക.';

  @override
  String get gearPriceInvalid => 'വില ഒരു സംഖ്യയായി നൽകുക.';

  @override
  String get gearEdit => 'തിരുത്തുക';

  @override
  String get gearDelete => 'ഉപകരണം നീക്കം ചെയ്യുക';

  @override
  String gearDeleteConfirm(String name) {
    return '$name നീക്കം ചെയ്യണോ? അതിന്റെ ലൈൻ ചരിത്രവും പരിപാലനവും പോകും.';
  }

  @override
  String get gearSaveFailed =>
      'സേവ് ചെയ്യാനായില്ല. കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get gearPickDate => 'തീയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get tripShareTitle => 'ഈ യാത്ര പങ്കുവയ്ക്കുക';

  @override
  String get tripShareCommunity => 'കമ്മ്യൂണിറ്റിയിൽ പോസ്റ്റ് ചെയ്യുക';

  @override
  String get tripShareApps => 'ഫോട്ടോകളോടെ പങ്കുവയ്ക്കുക';

  @override
  String get tripShareIntro =>
      'കമ്മ്യൂണിറ്റി പോസ്റ്റിൽ ഇപ്പോൾ എഴുത്ത് മാത്രം. ഫോട്ടോകൾ വാട്സാപ്പ് പോലുള്ള മറ്റൊരു ആപ്പ് വഴി അയയ്ക്കാം. നിങ്ങളുടെ റൂട്ട് ഒരിക്കലും ഉൾപ്പെടുത്തില്ല.';

  @override
  String get tripShareNote =>
      'ഈ എഴുത്തും ജില്ലയും മാത്രമേ പോസ്റ്റ് ചെയ്യൂ. റൂട്ടും ഫോട്ടോകളും കൃത്യമായ സ്ഥാനവും ഈ ഫോണിൽ തന്നെ ഇരിക്കും.';

  @override
  String tripShareText(String duration, String distance, String catches) {
    return 'എന്റെ മീൻപിടിത്ത യാത്ര: $duration മണിക്കൂർ, $distance, മീനുകൾ: $catches.';
  }

  @override
  String get tripLast => 'നിങ്ങളുടെ അവസാന യാത്ര';

  @override
  String get tripAll => 'എല്ലാ യാത്രകളും';

  @override
  String get tripInterrupted => 'ഈ യാത്ര അവസാനിപ്പിച്ചിട്ടില്ല';

  @override
  String get tripInterruptedBody =>
      'റെക്കോർഡ് ചെയ്യുന്നതിനിടെ Koooi അടഞ്ഞു. അതുവരെ രേഖപ്പെടുത്തിയതെല്ലാം സുരക്ഷിതമാണ്. തുടരുക, അല്ലെങ്കിൽ യാത്ര പൂർത്തിയായതായി സേവ് ചെയ്യുക.';

  @override
  String get tripResume => 'റെക്കോർഡിംഗ് തുടരുക';

  @override
  String get tripFinish => 'പൂർത്തിയായതായി സേവ് ചെയ്യുക';

  @override
  String get tripGpsWeak => 'ജിപിഎസ് ദുർബലം, ഇപ്പോൾ റെക്കോർഡ് ചെയ്യുന്നില്ല';

  @override
  String get seaTitle => 'തിരമാലയും സ്വെല്ലും';

  @override
  String get waveHeight => 'തിരമാല ഉയരം';

  @override
  String forecastElsewhere(String place) {
    return 'നിങ്ങളുടെ സ്ഥാനം ലഭ്യമല്ല. ഈ വിവരങ്ങൾ $place എന്ന സ്ഥലത്തിന്റേതാണ്.';
  }

  @override
  String forecastFor(String place) {
    return '$place: കാലാവസ്ഥാ പ്രവചനം';
  }

  @override
  String forecastNear(String place) {
    return '$place സമീപത്തെ കാലാവസ്ഥാ പ്രവചനം';
  }

  @override
  String get placeDubai => 'ദുബായ്';

  @override
  String get placeKochi => 'കൊച്ചി';

  @override
  String get videoCreate => 'വീഡിയോ സ്റ്റോറി ഉണ്ടാക്കുക';

  @override
  String get videoTitle => 'വീഡിയോ സ്റ്റോറി';

  @override
  String get videoTripTitle => 'എന്റെ മീൻപിടിത്ത യാത്ര';

  @override
  String get videoMadeWith => 'Koooi ഉപയോഗിച്ച് നിർമ്മിച്ചത്';

  @override
  String get videoLoadingMap => 'നിങ്ങളുടെ റൂട്ടിന്റെ മാപ്പ് ലോഡ് ചെയ്യുന്നു…';

  @override
  String get videoNoMap =>
      'റൂട്ടിന്റെ മാപ്പ് ലോഡ് ചെയ്യാനായില്ല. ഇന്റർനെറ്റിൽ കണക്റ്റ് ചെയ്ത് വീണ്ടും ശ്രമിക്കുക. നിങ്ങളുടെ യാത്ര ഈ ഫോണിൽ സുരക്ഷിതമാണ്.';

  @override
  String get videoRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get videoTooShort =>
      'ഈ യാത്ര വീഡിയോയ്ക്ക് വളരെ ചെറുതാണ്. തുടക്കത്തിന്റെയും അവസാനത്തിന്റെയും ചുറ്റുമുള്ള ഭാഗം എപ്പോഴും ഒഴിവാക്കും.';

  @override
  String get videoLength => 'ദൈർഘ്യം';

  @override
  String get videoPhotos => 'വീഡിയോയിലെ ഫോട്ടോകൾ';

  @override
  String get videoPrivacy =>
      'വീഡിയോ ഈ ഫോണിൽ തന്നെ ഉണ്ടാക്കുന്നു; നിങ്ങൾ പങ്കുവയ്ക്കുമ്പോൾ മാത്രമേ പുറത്തുപോകൂ. റൂട്ടിന്റെ ആകൃതിയും തീരവും ഫോട്ടോകളുടെ സമയവും കാണിക്കുന്നതിനാൽ ആളുകൾ സ്ഥലം തിരിച്ചറിഞ്ഞേക്കാം. ആദ്യത്തെയും അവസാനത്തെയും 300 മീറ്ററും സ്ഥലപ്പേരുകളും കോർഡിനേറ്റുകളും ഒഴിവാക്കും.';

  @override
  String get videoMake => 'വീഡിയോ ഉണ്ടാക്കി പങ്കുവയ്ക്കുക';

  @override
  String get videoShareAgain => 'വീഡിയോ പങ്കുവയ്ക്കുക';

  @override
  String get videoFailed =>
      'വീഡിയോ ഉണ്ടാക്കാനായില്ല. ഫോണിൽ സ്ഥലമുണ്ടോ എന്ന് നോക്കി വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get videoPreview =>
      'വീഡിയോ പ്രിവ്യൂ. പ്ലേ ചെയ്യാനോ നിർത്താനോ ടാപ്പ് ചെയ്യുക.';

  @override
  String videoSeconds(String seconds) {
    return '$seconds സെ.';
  }

  @override
  String videoPhotosFit(String count) {
    return 'ഒഴിവാക്കാൻ ഫോട്ടോയിൽ ടാപ്പ് ചെയ്യുക. ഈ ദൈർഘ്യത്തിൽ $count എണ്ണം ചേരും; മീനുകൾ ആദ്യം, യാത്രയിലുടനീളം.';
  }

  @override
  String videoMaking(String percent) {
    return 'വീഡിയോ ഉണ്ടാക്കുന്നു: $percent. Koooi തുറന്നുവയ്ക്കുക.';
  }

  @override
  String get pushOpen => 'തുറക്കുക';

  @override
  String inboxUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'വായിക്കാത്ത $count അറിയിപ്പുകൾ',
      one: 'വായിക്കാത്ത ഒരു അറിയിപ്പ്',
    );
    return '$_temp0';
  }

  @override
  String inboxTideWindow(String start, String end) {
    return 'നാളെ മീൻപിടിക്കാൻ നല്ല സമയം, $start മുതൽ $end വരെ: വേലി തിരിയുന്നു, കാറ്റും തിരയും ശാന്തം.';
  }

  @override
  String inboxGearLine(String gear) {
    return '$gear-ലെ ലൈൻ';
  }

  @override
  String inboxGearDue(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഉപകരണ പരിപാലനങ്ങൾ ശ്രദ്ധിക്കണം: $names',
      one: 'ഒരു ഉപകരണ പരിപാലനം ശ്രദ്ധിക്കണം: $names',
    );
    return '$_temp0';
  }

  @override
  String inboxEventTomorrow(String club, String time) {
    return '$club: നാളെ $time-ന് ഇവന്റ്.';
  }

  @override
  String get inboxEventTomorrowAny => 'ഒരു ക്ലബ് ഇവന്റ് നാളെ തുടങ്ങും.';

  @override
  String inboxAdvisoryDanger(String title) {
    return 'സുരക്ഷാ മുന്നറിയിപ്പ്: $title';
  }

  @override
  String inboxAdvisoryCaution(String title) {
    return 'സുരക്ഷാ അറിയിപ്പ്: $title';
  }

  @override
  String get inboxPushNote =>
      'ഈ ഫോണിലേക്ക് അറിയിപ്പായി എന്ത് വരണമെന്നും ഈ സ്വിച്ചുകൾ തീരുമാനിക്കും.';

  @override
  String get inboxPrefTides => 'മീൻപിടിക്കാൻ നല്ല സമയം (തലേന്ന് വൈകുന്നേരം)';

  @override
  String get inboxPrefGear => 'സമയമായ ഉപകരണ പരിപാലനം';

  @override
  String get inboxPrefClubs => 'ക്ലബ് ഇവന്റുകൾ (തലേന്ന്)';

  @override
  String get inboxPrefAdvisories => 'എന്റെ പ്രദേശത്തെ സുരക്ഷാ അറിയിപ്പുകൾ';

  @override
  String get diaryCollection => 'ശേഖരം';

  @override
  String collectionProgress(int caught, int total) {
    return '$total മീനുകളിൽ $caught എണ്ണം പിടിച്ചു';
  }

  @override
  String get collectionEverywhere => 'എല്ലായിടവും';

  @override
  String get collectionAll => 'എല്ലാം';

  @override
  String get collectionCaught => 'പിടിച്ചവ';

  @override
  String get collectionNotCaught => 'ഇതുവരെ പിടിച്ചിട്ടില്ല';

  @override
  String get collectionSearch => 'മീൻ തിരയുക';

  @override
  String get collectionNoMatch => 'യോജിക്കുന്ന മീനില്ല.';

  @override
  String collectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count തവണ പിടിച്ചു',
      one: '1 തവണ പിടിച്ചു',
    );
    return '$_temp0';
  }

  @override
  String collectionNoPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count മീൻപിടിത്തങ്ങൾക്ക് സ്ഥലമില്ല, അതിനാൽ അവ എല്ലായിടവും എന്നതിൽ മാത്രം കണക്കാക്കുന്നു.',
      one: '1 മീൻപിടിത്തത്തിന് സ്ഥലമില്ല, അതിനാൽ അത് എല്ലായിടവും എന്നതിൽ മാത്രം കണക്കാക്കുന്നു.',
    );
    return '$_temp0';
  }

  @override
  String get collectionFirst => 'ആദ്യം പിടിച്ചത്';

  @override
  String get collectionLatest => 'അവസാനം പിടിച്ചത്';

  @override
  String get collectionLongest => 'ഏറ്റവും നീളം';

  @override
  String get collectionHeaviest => 'ഏറ്റവും ഭാരം';

  @override
  String get collectionLivesIn => 'ജീവിക്കുന്നത്';

  @override
  String get collectionRelease => 'ഈ മീൻ ഭീഷണിയിലാണ്. ദയവായി തിരികെ വിടുക.';

  @override
  String get collectionSaved => 'ഓഫ്‌ലൈൻ. അവസാനം ലോഡ് ചെയ്ത ശേഖരമാണിത്.';

  @override
  String get collectionFailed => 'ശേഖരം ലോഡ് ചെയ്യാനായില്ല';

  @override
  String get collectionFailedBody => 'കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get collectionSignIn => 'മീൻ ശേഖരം തുടങ്ങാൻ സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get collectionSignInBody =>
      'നിങ്ങൾ പിടിക്കുന്ന ഓരോ ഇനം മീനും ഒരു കാർഡ് നിറയ്ക്കും. അത് നിങ്ങൾക്ക് മാത്രമേ കാണാനാകൂ.';

  @override
  String get recordsTitle => 'വ്യക്തിഗത റെക്കോർഡുകൾ';

  @override
  String get recordsOwn => 'നിങ്ങൾ നൽകിയ അളവുകളിൽ നിന്ന്.';

  @override
  String get recordsEmpty =>
      'മീൻ രേഖപ്പെടുത്തുമ്പോൾ നീളമോ ഭാരമോ ചേർക്കുക, നിങ്ങളുടെ റെക്കോർഡുകൾ ഇവിടെ കാണാം.';

  @override
  String get recordsWaiting =>
      'ഈ മീനിന്റെ പുതിയൊരു രേഖ സിങ്ക് ചെയ്യാൻ കാത്തിരിക്കുന്നു.';

  @override
  String get recordsSaved => 'ഓഫ്‌ലൈൻ. അവസാനം ലോഡ് ചെയ്ത റെക്കോർഡുകളാണിവ.';

  @override
  String get recordsFailed => 'റെക്കോർഡുകൾ ലോഡ് ചെയ്യാനായില്ല.';

  @override
  String get recordsNotOnPhone =>
      'ഈ മീൻപിടിത്തം ഇതുവരെ ഈ ഫോണിലില്ല. കാണാൻ ഡയറി സിങ്ക് ചെയ്യുക.';
}
