import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ml.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('hi'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Koooi'**
  String get appTitle;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tabMap;

  /// No description provided for @tabLogCatch.
  ///
  /// In en, this message translates to:
  /// **'Log catch'**
  String get tabLogCatch;

  /// No description provided for @tabCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get tabCommunity;

  /// No description provided for @tabShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get tabShops;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This part of Koooi is being built.'**
  String get comingSoonBody;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageMalayalam.
  ///
  /// In en, this message translates to:
  /// **'മലയാളം'**
  String get languageMalayalam;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get accountTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInIntro.
  ///
  /// In en, this message translates to:
  /// **'We will email you a code. New to Koooi? The same code creates your account.'**
  String get signInIntro;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}. It expires in one hour.'**
  String codeSentTo(String email);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get verifyCode;

  /// No description provided for @useDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useDifferentEmail;

  /// No description provided for @signInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not available yet. We are still setting up accounts.'**
  String get signInUnavailable;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get setupTitle;

  /// No description provided for @setupIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about you. You can change this later.'**
  String get setupIntro;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @homeDistrict.
  ///
  /// In en, this message translates to:
  /// **'Home district'**
  String get homeDistrict;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms of use and the privacy notice.'**
  String get acceptTerms;

  /// No description provided for @confirmAdult.
  ///
  /// In en, this message translates to:
  /// **'I confirm I am 18 or older.'**
  String get confirmAdult;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @profilePrivate.
  ///
  /// In en, this message translates to:
  /// **'Your profile is private. Only you can see it.'**
  String get profilePrivate;

  /// No description provided for @signInToLog.
  ///
  /// In en, this message translates to:
  /// **'Sign in to log your catches'**
  String get signInToLog;

  /// No description provided for @signInToLogBody.
  ///
  /// In en, this message translates to:
  /// **'Your catch diary is private and saved to your account.'**
  String get signInToLogBody;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired. Check the latest email and try again.'**
  String get errorInvalidCode;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get errorTooMany;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name (up to 60 characters).'**
  String get errorNameRequired;

  /// No description provided for @errorDistrictRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your home district.'**
  String get errorDistrictRequired;

  /// No description provided for @errorTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms of use and the privacy notice.'**
  String get errorTermsRequired;

  /// No description provided for @errorAdultRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you are 18 or older.'**
  String get errorAdultRequired;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @sampleData.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get sampleData;

  /// No description provided for @prototypeNotice.
  ///
  /// In en, this message translates to:
  /// **'Prototype: everything here is sample data. Nothing is saved to your account.'**
  String get prototypeNotice;

  /// No description provided for @habitatFreshwater.
  ///
  /// In en, this message translates to:
  /// **'Freshwater'**
  String get habitatFreshwater;

  /// No description provided for @habitatBrackish.
  ///
  /// In en, this message translates to:
  /// **'Brackish'**
  String get habitatBrackish;

  /// No description provided for @habitatMarine.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get habitatMarine;

  /// No description provided for @waterBackwater.
  ///
  /// In en, this message translates to:
  /// **'Backwater'**
  String get waterBackwater;

  /// No description provided for @waterRiver.
  ///
  /// In en, this message translates to:
  /// **'River'**
  String get waterRiver;

  /// No description provided for @waterSea.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get waterSea;

  /// No description provided for @waterReservoir.
  ///
  /// In en, this message translates to:
  /// **'Reservoir'**
  String get waterReservoir;

  /// No description provided for @waterPond.
  ///
  /// In en, this message translates to:
  /// **'Pond or canal'**
  String get waterPond;

  /// No description provided for @moonNew.
  ///
  /// In en, this message translates to:
  /// **'New moon'**
  String get moonNew;

  /// No description provided for @moonWaxingCrescent.
  ///
  /// In en, this message translates to:
  /// **'Waxing crescent'**
  String get moonWaxingCrescent;

  /// No description provided for @moonFirstQuarter.
  ///
  /// In en, this message translates to:
  /// **'First quarter'**
  String get moonFirstQuarter;

  /// No description provided for @moonWaxingGibbous.
  ///
  /// In en, this message translates to:
  /// **'Waxing gibbous'**
  String get moonWaxingGibbous;

  /// No description provided for @moonFull.
  ///
  /// In en, this message translates to:
  /// **'Full moon'**
  String get moonFull;

  /// No description provided for @moonWaningGibbous.
  ///
  /// In en, this message translates to:
  /// **'Waning gibbous'**
  String get moonWaningGibbous;

  /// No description provided for @moonLastQuarter.
  ///
  /// In en, this message translates to:
  /// **'Last quarter'**
  String get moonLastQuarter;

  /// No description provided for @moonWaningCrescent.
  ///
  /// In en, this message translates to:
  /// **'Waning crescent'**
  String get moonWaningCrescent;

  /// No description provided for @advisoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Advisory'**
  String get advisoryLabel;

  /// No description provided for @advisorySource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source} · until {date}'**
  String advisorySource(String source, String date);

  /// No description provided for @moonCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Moon and feeding windows'**
  String get moonCardTitle;

  /// No description provided for @moonLit.
  ///
  /// In en, this message translates to:
  /// **'{percent} lit'**
  String moonLit(String percent);

  /// No description provided for @windowMajor.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get windowMajor;

  /// No description provided for @windowMinor.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get windowMinor;

  /// No description provided for @windowNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get windowNow;

  /// No description provided for @moonApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate times, worked out on your phone.'**
  String get moonApproximate;

  /// No description provided for @weatherCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weatherCardTitle;

  /// No description provided for @weatherWind.
  ///
  /// In en, this message translates to:
  /// **'Wind {speed} km/h {direction}'**
  String weatherWind(String speed, String direction);

  /// No description provided for @weatherRain.
  ///
  /// In en, this message translates to:
  /// **'Rain chance {percent}'**
  String weatherRain(String percent);

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherPartlyCloudy;

  /// No description provided for @updatedMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {minutes} min ago'**
  String updatedMinutesAgo(int minutes);

  /// No description provided for @staleWarning.
  ///
  /// In en, this message translates to:
  /// **'May be out of date. Check again before you go.'**
  String get staleWarning;

  /// No description provided for @tideCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Tides'**
  String get tideCardTitle;

  /// No description provided for @tideHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get tideHigh;

  /// No description provided for @tideLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get tideLow;

  /// No description provided for @tideStation.
  ///
  /// In en, this message translates to:
  /// **'Station: {name}'**
  String tideStation(String name);

  /// No description provided for @tideUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Tide data is not available for inland waters.'**
  String get tideUnavailable;

  /// No description provided for @savedSpots.
  ///
  /// In en, this message translates to:
  /// **'Your spots'**
  String get savedSpots;

  /// No description provided for @privateSpot.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get privateSpot;

  /// No description provided for @logCatchCta.
  ///
  /// In en, this message translates to:
  /// **'Log a catch'**
  String get logCatchCta;

  /// No description provided for @nearDistrict.
  ///
  /// In en, this message translates to:
  /// **'Near {district}'**
  String nearDistrict(String district);

  /// No description provided for @diary.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get diary;

  /// No description provided for @mapSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places in Malayalam or English'**
  String get mapSearchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @layerShops.
  ///
  /// In en, this message translates to:
  /// **'Shops nearby'**
  String get layerShops;

  /// No description provided for @mapNoResults.
  ///
  /// In en, this message translates to:
  /// **'No places match. Try another name or filter.'**
  String get mapNoResults;

  /// No description provided for @mapShowList.
  ///
  /// In en, this message translates to:
  /// **'Show list'**
  String get mapShowList;

  /// No description provided for @mapShowMap.
  ///
  /// In en, this message translates to:
  /// **'Show map'**
  String get mapShowMap;

  /// No description provided for @mapSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Sample outline map. Real map tiles come in the next phase.'**
  String get mapSampleNote;

  /// No description provided for @openSpot.
  ///
  /// In en, this message translates to:
  /// **'Open place'**
  String get openSpot;

  /// No description provided for @spotAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get spotAccess;

  /// No description provided for @spotSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source} · checked {date}'**
  String spotSource(String source, String date);

  /// No description provided for @spotRecentCatches.
  ///
  /// In en, this message translates to:
  /// **'Recent public catches here'**
  String get spotRecentCatches;

  /// No description provided for @spotNoCatches.
  ///
  /// In en, this message translates to:
  /// **'No public catches yet.'**
  String get spotNoCatches;

  /// No description provided for @spotSave.
  ///
  /// In en, this message translates to:
  /// **'Save privately'**
  String get spotSave;

  /// No description provided for @spotSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your private spots'**
  String get spotSaved;

  /// No description provided for @spotSuggestCorrection.
  ///
  /// In en, this message translates to:
  /// **'Suggest a correction'**
  String get spotSuggestCorrection;

  /// No description provided for @correctionSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. In the full app this goes to our team for review.'**
  String get correctionSent;

  /// No description provided for @spotPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this spot. Its exact location is never shared.'**
  String get spotPrivateNote;

  /// No description provided for @spotLocalityNote.
  ///
  /// In en, this message translates to:
  /// **'Public places are shown at locality level.'**
  String get spotLocalityNote;

  /// No description provided for @spotShopNearby.
  ///
  /// In en, this message translates to:
  /// **'Tackle shop nearby'**
  String get spotShopNearby;

  /// No description provided for @spotNotFound.
  ///
  /// In en, this message translates to:
  /// **'This place is not available.'**
  String get spotNotFound;

  /// No description provided for @released.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get released;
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
      <String>['ar', 'en', 'hi', 'ml'].contains(locale.languageCode);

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
    case 'hi':
      return AppLocalizationsHi();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
