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
  String get setupTitle => 'നിങ്ങളുടെ പ്രൊഫൈൽ സജ്ജമാക്കുക';

  @override
  String get setupIntro =>
      'നിങ്ങളെക്കുറിച്ച് കുറച്ച് പറയൂ. ഇത് പിന്നീട് മാറ്റാം.';

  @override
  String get displayName => 'പ്രദർശന നാമം';

  @override
  String get homeDistrict => 'സ്വന്തം ജില്ല';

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
  String get signInToLog => 'നിങ്ങളുടെ മീനുകൾ രേഖപ്പെടുത്താൻ സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get signInToLogBody =>
      'നിങ്ങളുടെ മീൻ ഡയറി സ്വകാര്യമാണ്, അത് നിങ്ങളുടെ അക്കൗണ്ടിൽ സൂക്ഷിക്കും.';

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
  String get errorDistrictRequired => 'നിങ്ങളുടെ ജില്ല തിരഞ്ഞെടുക്കുക.';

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
  String get moonApproximate => 'ഏകദേശ സമയം, നിങ്ങളുടെ ഫോണിൽ കണക്കാക്കിയത്.';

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
  String get tideUnavailable =>
      'ഉൾനാടൻ ജലാശയങ്ങൾക്ക് വേലിയേറ്റ വിവരം ലഭ്യമല്ല.';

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
}
