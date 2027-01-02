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

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @signInOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get signInOr;

  /// No description provided for @errorGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in did not finish. Please try again.'**
  String get errorGoogle;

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

  /// No description provided for @homeLocation.
  ///
  /// In en, this message translates to:
  /// **'Home location'**
  String get homeLocation;

  /// No description provided for @homeFromHere.
  ///
  /// In en, this message translates to:
  /// **'From your current location. Tap to change it.'**
  String get homeFromHere;

  /// No description provided for @homePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Any town in the world. Only the town is saved, never your exact position.'**
  String get homePrivacy;

  /// No description provided for @homeUseHere.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get homeUseHere;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for a town or city'**
  String get homeSearch;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Town, city or area'**
  String get homeSearchHint;

  /// No description provided for @homeSearchNone.
  ///
  /// In en, this message translates to:
  /// **'No places found. Check the spelling or try a nearby city.'**
  String get homeSearchNone;

  /// No description provided for @homeSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search isn\'t working right now. Please try again.'**
  String get homeSearchFailed;

  /// No description provided for @homeLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off for Koooi. Turn it on in your phone\'s settings, or search below.'**
  String get homeLocationOff;

  /// No description provided for @homeHereFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find the town you are in. Search for it below.'**
  String get homeHereFailed;

  /// No description provided for @homeOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get homeOpenSettings;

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

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Fish smarter, every trip'**
  String get welcomeHeadline;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Know what you caught, when fish bite, and keep a private diary of every trip.'**
  String get welcomeTagline;

  /// No description provided for @exploreAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Explore as guest'**
  String get exploreAsGuest;

  /// No description provided for @groupProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get groupProfile;

  /// No description provided for @groupMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get groupMore;

  /// No description provided for @privateProfileShort.
  ///
  /// In en, this message translates to:
  /// **'Private profile'**
  String get privateProfileShort;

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

  /// No description provided for @signInToCommunity.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join the community'**
  String get signInToCommunity;

  /// No description provided for @signInToCommunityBody.
  ///
  /// In en, this message translates to:
  /// **'See posts from anglers near you, share your catches and follow others.'**
  String get signInToCommunityBody;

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

  /// No description provided for @errorHomeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your home location.'**
  String get errorHomeRequired;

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

  /// No description provided for @nextWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Next feeding window'**
  String get nextWindowTitle;

  /// No description provided for @windowOnNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Feeding window now'**
  String get windowOnNowTitle;

  /// No description provided for @windowStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String windowStartsAt(String time);

  /// No description provided for @windowUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String windowUntil(String time);

  /// No description provided for @moonApproximate.
  ///
  /// In en, this message translates to:
  /// **'Times for your location, worked out on your phone. A planning guide, not a catch forecast.'**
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

  /// No description provided for @rangeNote.
  ///
  /// In en, this message translates to:
  /// **'Wind and waves show the lowest to highest of several forecasts. Plan for the highest, and expect it can still be rougher.'**
  String get rangeNote;

  /// No description provided for @tideUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Tide data is not available for this place.'**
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

  /// No description provided for @nearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYou;

  /// No description provided for @locationFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locationFinding;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Location not found · tap to retry'**
  String get locationNotFound;

  /// No description provided for @locationOffTap.
  ///
  /// In en, this message translates to:
  /// **'Location off · tap to allow'**
  String get locationOffTap;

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

  /// No description provided for @logStepPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get logStepPhoto;

  /// No description provided for @logTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get logTakePhoto;

  /// No description provided for @logChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get logChooseGallery;

  /// No description provided for @logNoPhoto.
  ///
  /// In en, this message translates to:
  /// **'Log without a photo'**
  String get logNoPhoto;

  /// No description provided for @logPhotoSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Your photo stays private on your phone and in your diary. Fish suggestions are samples for now.'**
  String get logPhotoSampleNote;

  /// No description provided for @logPhotoAiNote.
  ///
  /// In en, this message translates to:
  /// **'Your photo stays private in your diary. To suggest the fish, it is sent to an AI service.'**
  String get logPhotoAiNote;

  /// No description provided for @fishIdOff.
  ///
  /// In en, this message translates to:
  /// **'Fish suggestions are not available right now. Choose the species yourself.'**
  String get fishIdOff;

  /// No description provided for @fishIdQuota.
  ///
  /// In en, this message translates to:
  /// **'You have used today\'s fish suggestions. Choose the species yourself.'**
  String get fishIdQuota;

  /// No description provided for @fishIdFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check the photo. Choose the species yourself, or start over to try again.'**
  String get fishIdFailed;

  /// No description provided for @fishIdNone.
  ///
  /// In en, this message translates to:
  /// **'No match in our fish list. Choose the species yourself.'**
  String get fishIdNone;

  /// No description provided for @logPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera or photos. Check the app\'s permissions.'**
  String get logPhotoFailed;

  /// No description provided for @logIdentifying.
  ///
  /// In en, this message translates to:
  /// **'Looking at your photo…'**
  String get logIdentifying;

  /// No description provided for @logSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Which fish is it?'**
  String get logSuggestions;

  /// No description provided for @logAiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These are suggestions, not a verdict. You choose the species.'**
  String get logAiDisclaimer;

  /// No description provided for @logConfidence.
  ///
  /// In en, this message translates to:
  /// **'{percent} match'**
  String logConfidence(String percent);

  /// No description provided for @logNoneOfThese.
  ///
  /// In en, this message translates to:
  /// **'None of these, choose myself'**
  String get logNoneOfThese;

  /// No description provided for @logPickSpecies.
  ///
  /// In en, this message translates to:
  /// **'Choose the species'**
  String get logPickSpecies;

  /// No description provided for @logUnknownSpecies.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get logUnknownSpecies;

  /// No description provided for @suggestSpeciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest a fish'**
  String get suggestSpeciesTitle;

  /// No description provided for @suggestSpeciesHint.
  ///
  /// In en, this message translates to:
  /// **'Not in the list? Tell our curators.'**
  String get suggestSpeciesHint;

  /// No description provided for @suggestSpeciesName.
  ///
  /// In en, this message translates to:
  /// **'Fish name'**
  String get suggestSpeciesName;

  /// No description provided for @suggestSpeciesSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get suggestSpeciesSend;

  /// No description provided for @suggestSpeciesThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks. A curator will review it.'**
  String get suggestSpeciesThanks;

  /// No description provided for @logDetails.
  ///
  /// In en, this message translates to:
  /// **'Catch details'**
  String get logDetails;

  /// No description provided for @logChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get logChange;

  /// No description provided for @logWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get logWhen;

  /// No description provided for @logWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get logWhere;

  /// No description provided for @logWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get logWeightKg;

  /// No description provided for @logLengthCm.
  ///
  /// In en, this message translates to:
  /// **'Length (cm)'**
  String get logLengthCm;

  /// No description provided for @logBait.
  ///
  /// In en, this message translates to:
  /// **'Bait or lure'**
  String get logBait;

  /// No description provided for @logNote.
  ///
  /// In en, this message translates to:
  /// **'Story or notes'**
  String get logNote;

  /// No description provided for @logReleased.
  ///
  /// In en, this message translates to:
  /// **'I released this fish'**
  String get logReleased;

  /// No description provided for @logKeepPrivate.
  ///
  /// In en, this message translates to:
  /// **'Keep private'**
  String get logKeepPrivate;

  /// No description provided for @logKeepPrivateHelp.
  ///
  /// In en, this message translates to:
  /// **'Only you see it. You can share a safe card later.'**
  String get logKeepPrivateHelp;

  /// No description provided for @logSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save to diary'**
  String get logSaveDraft;

  /// No description provided for @logSavedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will sync when accounts are live.'**
  String get logSavedOnPhone;

  /// No description provided for @logInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, for example 1.5'**
  String get logInvalidNumber;

  /// No description provided for @logStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get logStartOver;

  /// No description provided for @unknownSpecies.
  ///
  /// In en, this message translates to:
  /// **'Unidentified fish'**
  String get unknownSpecies;

  /// No description provided for @diaryCatches.
  ///
  /// In en, this message translates to:
  /// **'Catches'**
  String get diaryCatches;

  /// No description provided for @diaryAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get diaryAnalytics;

  /// No description provided for @diaryOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get diaryOnThisPhone;

  /// No description provided for @liveConditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conditions now'**
  String get liveConditionsTitle;

  /// No description provided for @liveAir.
  ///
  /// In en, this message translates to:
  /// **'Air'**
  String get liveAir;

  /// No description provided for @liveWind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get liveWind;

  /// No description provided for @liveRain.
  ///
  /// In en, this message translates to:
  /// **'Rain chance'**
  String get liveRain;

  /// No description provided for @liveWaves.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get liveWaves;

  /// No description provided for @liveSea.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get liveSea;

  /// No description provided for @liveSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get liveSunrise;

  /// No description provided for @liveSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get liveSunset;

  /// No description provided for @mapSaveSpotTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this spot'**
  String get mapSaveSpotTitle;

  /// No description provided for @mapSpotName.
  ///
  /// In en, this message translates to:
  /// **'Spot name'**
  String get mapSpotName;

  /// No description provided for @mapSpotPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Private. Only you can see the exact place.'**
  String get mapSpotPrivateNote;

  /// No description provided for @mapSaveSpot.
  ///
  /// In en, this message translates to:
  /// **'Save spot'**
  String get mapSaveSpot;

  /// No description provided for @mapSpotSaved.
  ///
  /// In en, this message translates to:
  /// **'Spot saved.'**
  String get mapSpotSaved;

  /// No description provided for @mapMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapMyLocation;

  /// No description provided for @mapSpotNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not save the spot. Try again when online.'**
  String get mapSpotNotSaved;

  /// No description provided for @mapSignInToSave.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your own spots.'**
  String get mapSignInToSave;

  /// No description provided for @logSavedSyncing.
  ///
  /// In en, this message translates to:
  /// **'Saved. Your catch syncs to your account when you are online.'**
  String get logSavedSyncing;

  /// No description provided for @logNoSpot.
  ///
  /// In en, this message translates to:
  /// **'No saved spot'**
  String get logNoSpot;

  /// No description provided for @logUseArea.
  ///
  /// In en, this message translates to:
  /// **'Use my rough area'**
  String get logUseArea;

  /// No description provided for @logUseAreaHelp.
  ///
  /// In en, this message translates to:
  /// **'Rounded to about 11 km, only to find the district. Your exact position stays on this phone.'**
  String get logUseAreaHelp;

  /// No description provided for @logSaveCatch.
  ///
  /// In en, this message translates to:
  /// **'Save catch'**
  String get logSaveCatch;

  /// No description provided for @diarySynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get diarySynced;

  /// No description provided for @diaryWaitingToSync.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get diaryWaitingToSync;

  /// No description provided for @diarySyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get diarySyncNow;

  /// No description provided for @diarySyncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline. Will sync later'**
  String get diarySyncOffline;

  /// No description provided for @diaryEmptySignedIn.
  ///
  /// In en, this message translates to:
  /// **'No catches yet. Log your first catch and it will appear here.'**
  String get diaryEmptySignedIn;

  /// No description provided for @diaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No catches yet. Log your first one!'**
  String get diaryEmpty;

  /// No description provided for @diaryDeleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Delete this draft?'**
  String get diaryDeleteDraft;

  /// No description provided for @diaryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It is only on this phone, so it cannot be recovered.'**
  String get diaryDeleteBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @statCatches.
  ///
  /// In en, this message translates to:
  /// **'Catches'**
  String get statCatches;

  /// No description provided for @statSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get statSpecies;

  /// No description provided for @statReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get statReleased;

  /// No description provided for @statBySpecies.
  ///
  /// In en, this message translates to:
  /// **'Catches by species'**
  String get statBySpecies;

  /// No description provided for @statByMoon.
  ///
  /// In en, this message translates to:
  /// **'Catches by moon phase'**
  String get statByMoon;

  /// No description provided for @statPersonalBests.
  ///
  /// In en, this message translates to:
  /// **'Personal bests'**
  String get statPersonalBests;

  /// No description provided for @statByTime.
  ///
  /// In en, this message translates to:
  /// **'Catches by time of day'**
  String get statByTime;

  /// No description provided for @statBySpot.
  ///
  /// In en, this message translates to:
  /// **'Catches by spot'**
  String get statBySpot;

  /// No description provided for @timeDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn (4–8 am)'**
  String get timeDawn;

  /// No description provided for @timeDay.
  ///
  /// In en, this message translates to:
  /// **'Day (8 am–4 pm)'**
  String get timeDay;

  /// No description provided for @timeDusk.
  ///
  /// In en, this message translates to:
  /// **'Dusk (4–8 pm)'**
  String get timeDusk;

  /// No description provided for @timeNight.
  ///
  /// In en, this message translates to:
  /// **'Night (8 pm–4 am)'**
  String get timeNight;

  /// No description provided for @statZeroTrips.
  ///
  /// In en, this message translates to:
  /// **'{count} trips with no catch are counted too.'**
  String statZeroTrips(int count);

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share preview'**
  String get shareTitle;

  /// No description provided for @shareWhatPublic.
  ///
  /// In en, this message translates to:
  /// **'What becomes public'**
  String get shareWhatPublic;

  /// No description provided for @sharePublicPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo, species and date'**
  String get sharePublicPhoto;

  /// No description provided for @sharePublicDistrict.
  ///
  /// In en, this message translates to:
  /// **'District only: {district}'**
  String sharePublicDistrict(String district);

  /// No description provided for @sharePrivateSpot.
  ///
  /// In en, this message translates to:
  /// **'Exact spot and GPS stay private'**
  String get sharePrivateSpot;

  /// No description provided for @sharePrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'Your notes stay private'**
  String get sharePrivateNotes;

  /// No description provided for @shareMapBlurred.
  ///
  /// In en, this message translates to:
  /// **'Map blurred to district'**
  String get shareMapBlurred;

  /// No description provided for @shareCopyCaption.
  ///
  /// In en, this message translates to:
  /// **'Copy caption'**
  String get shareCopyCaption;

  /// No description provided for @shareCaptionCopied.
  ///
  /// In en, this message translates to:
  /// **'Caption copied'**
  String get shareCaptionCopied;

  /// No description provided for @shareCaption.
  ///
  /// In en, this message translates to:
  /// **'{species} caught in {district} on {date}. Logged with Koooi.'**
  String shareCaption(String species, String district, String date);

  /// No description provided for @sharePublish.
  ///
  /// In en, this message translates to:
  /// **'Publish to community'**
  String get sharePublish;

  /// No description provided for @sharePublishPrototype.
  ///
  /// In en, this message translates to:
  /// **'Prototype: nothing was published.'**
  String get sharePublishPrototype;

  /// No description provided for @shareNeedsSync.
  ///
  /// In en, this message translates to:
  /// **'Wait until this catch has synced, then try again.'**
  String get shareNeedsSync;

  /// No description provided for @sharePublicDistrictAuto.
  ///
  /// In en, this message translates to:
  /// **'District only, worked out by Koooi'**
  String get sharePublicDistrictAuto;

  /// No description provided for @sharePublicSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species, day and size'**
  String get sharePublicSpecies;

  /// No description provided for @feedAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedAll;

  /// No description provided for @feedNearMe.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get feedNearMe;

  /// No description provided for @feedCatches.
  ///
  /// In en, this message translates to:
  /// **'Catches'**
  String get feedCatches;

  /// No description provided for @feedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get feedQuestions;

  /// No description provided for @clubsAndEvents.
  ///
  /// In en, this message translates to:
  /// **'Clubs and events'**
  String get clubsAndEvents;

  /// No description provided for @postReact.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get postReact;

  /// No description provided for @postComments.
  ///
  /// In en, this message translates to:
  /// **'{count} comments'**
  String postComments(int count);

  /// No description provided for @postReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get postReport;

  /// No description provided for @postBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String postBlock(String name);

  /// No description provided for @postReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get postReportTitle;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or selling'**
  String get reportSpam;

  /// No description provided for @reportUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Unsafe or illegal fishing'**
  String get reportUnsafe;

  /// No description provided for @reportAbuse.
  ///
  /// In en, this message translates to:
  /// **'Abuse or harassment'**
  String get reportAbuse;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Moderators review reports in the full app.'**
  String get reportSent;

  /// No description provided for @blockedUser.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see posts from {name}.'**
  String blockedUser(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @newPost.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get newPost;

  /// No description provided for @newPostHint.
  ///
  /// In en, this message translates to:
  /// **'Share a story or ask a question'**
  String get newPostHint;

  /// No description provided for @postAction.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postAction;

  /// No description provided for @postPrototype.
  ///
  /// In en, this message translates to:
  /// **'Prototype: nothing was posted.'**
  String get postPrototype;

  /// No description provided for @feedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No posts here yet.'**
  String get feedEmpty;

  /// No description provided for @eventEntries.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String eventEntries(int count);

  /// No description provided for @eventRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get eventRules;

  /// No description provided for @eventEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter this event'**
  String get eventEnter;

  /// No description provided for @eventEnterPrototype.
  ///
  /// In en, this message translates to:
  /// **'Prototype: entries open with club accounts.'**
  String get eventEnterPrototype;

  /// No description provided for @eventOrganiser.
  ///
  /// In en, this message translates to:
  /// **'Organised by {club}'**
  String eventOrganiser(String club);

  /// No description provided for @shopsVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified shop'**
  String get shopsVerified;

  /// No description provided for @shopsPending.
  ///
  /// In en, this message translates to:
  /// **'Verification pending'**
  String get shopsPending;

  /// No description provided for @shopsOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get shopsOffers;

  /// No description provided for @shopsList.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get shopsList;

  /// No description provided for @shopHours.
  ///
  /// In en, this message translates to:
  /// **'Open {hours}'**
  String shopHours(String hours);

  /// No description provided for @offerSponsored.
  ///
  /// In en, this message translates to:
  /// **'Sponsored'**
  String get offerSponsored;

  /// No description provided for @offerValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String offerValidUntil(String date);

  /// No description provided for @offerExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get offerExpired;

  /// No description provided for @offerTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get offerTerms;

  /// No description provided for @offerClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim offer'**
  String get offerClaim;

  /// No description provided for @offerShowAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Show this code at the counter. The shop confirms it once.'**
  String get offerShowAtCounter;

  /// No description provided for @offerSampleCode.
  ///
  /// In en, this message translates to:
  /// **'Sample code. It will not work in shops.'**
  String get offerSampleCode;

  /// No description provided for @offerNotFound.
  ///
  /// In en, this message translates to:
  /// **'This offer is not available.'**
  String get offerNotFound;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsColourTheme.
  ///
  /// In en, this message translates to:
  /// **'Colour theme'**
  String get settingsColourTheme;

  /// No description provided for @settingsColourThemeHint.
  ///
  /// In en, this message translates to:
  /// **'Pick your favourite colours. Saved on this device.'**
  String get settingsColourThemeHint;

  /// No description provided for @settingsDefaultTag.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsDefaultTag;

  /// No description provided for @themeOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean blue and sunshine'**
  String get themeOcean;

  /// No description provided for @themeElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric blue and coral'**
  String get themeElectric;

  /// No description provided for @themeIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo and pink'**
  String get themeIndigo;

  /// No description provided for @themeNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy and lime'**
  String get themeNavy;

  /// No description provided for @themePremium.
  ///
  /// In en, this message translates to:
  /// **'Ocean premium (deep sea and amber)'**
  String get themePremium;

  /// No description provided for @liveHighTide.
  ///
  /// In en, this message translates to:
  /// **'High tide'**
  String get liveHighTide;

  /// No description provided for @liveLowTide.
  ///
  /// In en, this message translates to:
  /// **'Low tide'**
  String get liveLowTide;

  /// No description provided for @liveTideNote.
  ///
  /// In en, this message translates to:
  /// **'Tide times are a forecast model, not an official tide table.'**
  String get liveTideNote;

  /// No description provided for @advisoryFor.
  ///
  /// In en, this message translates to:
  /// **'Notice for {region}'**
  String advisoryFor(String region);

  /// No description provided for @communityPost.
  ///
  /// In en, this message translates to:
  /// **'Post to community'**
  String get communityPost;

  /// No description provided for @communityPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted to the community feed.'**
  String get communityPosted;

  /// No description provided for @communityOff.
  ///
  /// In en, this message translates to:
  /// **'Community posts are not open yet.'**
  String get communityOff;

  /// No description provided for @communityNeedsDistrict.
  ///
  /// In en, this message translates to:
  /// **'This catch has no place yet. Add a spot to it, then try again.'**
  String get communityNeedsDistrict;

  /// No description provided for @communityAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Angler'**
  String get communityAnonymous;

  /// No description provided for @communityBlockAuthor.
  ///
  /// In en, this message translates to:
  /// **'Block this person'**
  String get communityBlockAuthor;

  /// No description provided for @communityBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked. You won\'t see their posts.'**
  String get communityBlocked;

  /// No description provided for @communityCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get communityCommentHint;

  /// No description provided for @communityCommentSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get communityCommentSend;

  /// No description provided for @communityComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get communityComments;

  /// No description provided for @communityDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get communityDistrict;

  /// No description provided for @communityFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get communityFollow;

  /// No description provided for @communityFollowed.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get communityFollowed;

  /// No description provided for @communityNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get communityNoComments;

  /// No description provided for @communityReported.
  ///
  /// In en, this message translates to:
  /// **'Thanks. A moderator will look at it.'**
  String get communityReported;

  /// No description provided for @communityStoryPosted.
  ///
  /// In en, this message translates to:
  /// **'Your story is posted.'**
  String get communityStoryPosted;

  /// No description provided for @communityUnfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get communityUnfollow;

  /// No description provided for @communityUnfollowed.
  ///
  /// In en, this message translates to:
  /// **'Unfollowed'**
  String get communityUnfollowed;

  /// No description provided for @feedFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get feedFollowing;

  /// No description provided for @feedStories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get feedStories;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportPrivateInfo.
  ///
  /// In en, this message translates to:
  /// **'Shares private information'**
  String get reportPrivateInfo;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learnTitle;

  /// No description provided for @learnEmpty.
  ///
  /// In en, this message translates to:
  /// **'No articles yet. Check back soon.'**
  String get learnEmpty;

  /// No description provided for @learnFallback.
  ///
  /// In en, this message translates to:
  /// **'Not in your language yet, so shown in English.'**
  String get learnFallback;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get inboxTitle;

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing new. We\'ll tell you when someone comments, likes or follows.'**
  String get inboxEmpty;

  /// No description provided for @inboxMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get inboxMarkAll;

  /// No description provided for @inboxComment.
  ///
  /// In en, this message translates to:
  /// **'Someone commented on your post.'**
  String get inboxComment;

  /// No description provided for @inboxLike.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Someone liked your post.} other{{count} people liked your post.}}'**
  String inboxLike(int count);

  /// No description provided for @inboxFollow.
  ///
  /// In en, this message translates to:
  /// **'Someone started following you.'**
  String get inboxFollow;

  /// No description provided for @inboxRemoved.
  ///
  /// In en, this message translates to:
  /// **'A moderator removed something you posted. Tap to see why or appeal.'**
  String get inboxRemoved;

  /// No description provided for @removalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Removed by moderators'**
  String get removalsTitle;

  /// No description provided for @removalsIntro.
  ///
  /// In en, this message translates to:
  /// **'These posts or comments were removed. You can appeal each one once, within 30 days. A different moderator reviews it.'**
  String get removalsIntro;

  /// No description provided for @removalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing of yours has been removed.'**
  String get removalsEmpty;

  /// No description provided for @removalReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String removalReason(String reason);

  /// No description provided for @appealLabel.
  ///
  /// In en, this message translates to:
  /// **'Why should it come back?'**
  String get appealLabel;

  /// No description provided for @appealButton.
  ///
  /// In en, this message translates to:
  /// **'Send appeal'**
  String get appealButton;

  /// No description provided for @appealSent.
  ///
  /// In en, this message translates to:
  /// **'Appeal sent. We\'ll show the decision here.'**
  String get appealSent;

  /// No description provided for @appealFailed.
  ///
  /// In en, this message translates to:
  /// **'The appeal could not be sent. Write at least 10 characters.'**
  String get appealFailed;

  /// No description provided for @appealOpen.
  ///
  /// In en, this message translates to:
  /// **'Appeal under review'**
  String get appealOpen;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get exportData;

  /// No description provided for @exportDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything Koooi holds about you, as a file'**
  String get exportDataSubtitle;

  /// No description provided for @inboxAppealUpheld.
  ///
  /// In en, this message translates to:
  /// **'Your appeal was reviewed. The removal stands.'**
  String get inboxAppealUpheld;

  /// No description provided for @inboxAppealOverturned.
  ///
  /// In en, this message translates to:
  /// **'Your appeal was accepted. Your post is visible again.'**
  String get inboxAppealOverturned;

  /// No description provided for @inboxSettings.
  ///
  /// In en, this message translates to:
  /// **'What to tell me about'**
  String get inboxSettings;

  /// No description provided for @inboxPrefSocial.
  ///
  /// In en, this message translates to:
  /// **'Comments, likes and follows'**
  String get inboxPrefSocial;

  /// No description provided for @inboxPrefModeration.
  ///
  /// In en, this message translates to:
  /// **'Moderation decisions about my posts'**
  String get inboxPrefModeration;

  /// No description provided for @inboxTicketReply.
  ///
  /// In en, this message translates to:
  /// **'Koooi support answered your question. Tap to read it.'**
  String get inboxTicketReply;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get supportTitle;

  /// No description provided for @supportIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask us anything about Koooi. We reply here and tell you in your notifications.'**
  String get supportIntro;

  /// No description provided for @supportNew.
  ///
  /// In en, this message translates to:
  /// **'Ask for help'**
  String get supportNew;

  /// No description provided for @supportCategory.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get supportCategory;

  /// No description provided for @supportSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get supportSubject;

  /// No description provided for @supportMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get supportMessage;

  /// No description provided for @supportPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Don\'t share passwords or exact fishing spots. Our support team sees your display name only.'**
  String get supportPrivacyNote;

  /// No description provided for @supportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportSend;

  /// No description provided for @supportReply.
  ///
  /// In en, this message translates to:
  /// **'Add a reply'**
  String get supportReply;

  /// No description provided for @supportClose.
  ///
  /// In en, this message translates to:
  /// **'Close this ticket'**
  String get supportClose;

  /// No description provided for @supportFromYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get supportFromYou;

  /// No description provided for @supportFromStaff.
  ///
  /// In en, this message translates to:
  /// **'Koooi support'**
  String get supportFromStaff;

  /// No description provided for @supportFormError.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the subject and message.'**
  String get supportFormError;

  /// No description provided for @supportLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve opened several tickets today. Please add to an existing one.'**
  String get supportLimit;

  /// No description provided for @supportEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t asked anything yet.'**
  String get supportEmpty;

  /// No description provided for @supportNotFound.
  ///
  /// In en, this message translates to:
  /// **'This ticket isn\'t available.'**
  String get supportNotFound;

  /// No description provided for @supportOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Check the subject (3 to 120 characters) and message.'**
  String get supportOpenFailed;

  /// No description provided for @supportCatAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get supportCatAccount;

  /// No description provided for @supportCatAppProblem.
  ///
  /// In en, this message translates to:
  /// **'Something isn\'t working'**
  String get supportCatAppProblem;

  /// No description provided for @supportCatSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety concern'**
  String get supportCatSafety;

  /// No description provided for @supportCatPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy or my data'**
  String get supportCatPrivacy;

  /// No description provided for @supportCatOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get supportCatOther;

  /// No description provided for @supportStateOpen.
  ///
  /// In en, this message translates to:
  /// **'Waiting for support'**
  String get supportStateOpen;

  /// No description provided for @supportStateAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get supportStateAnswered;

  /// No description provided for @supportStateClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get supportStateClosed;

  /// No description provided for @groupLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get groupLegal;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTerms;

  /// No description provided for @legalCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community rules'**
  String get legalCommunity;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes your diary, spots and photos for good'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, diary, spots, photos and share links. It cannot be undone. Type DELETE to confirm.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE'**
  String get deleteAccountTypeHint;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not delete. Please try again.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts are closed by an administrator.'**
  String get deleteAccountStaff;

  /// No description provided for @liveNoOffers.
  ///
  /// In en, this message translates to:
  /// **'No live offers right now.'**
  String get liveNoOffers;

  /// No description provided for @liveNoShops.
  ///
  /// In en, this message translates to:
  /// **'No verified shops yet.'**
  String get liveNoShops;

  /// No description provided for @myOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'My offers'**
  String get myOffersTitle;

  /// No description provided for @myOffersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t claimed any offers yet.'**
  String get myOffersEmpty;

  /// No description provided for @claimSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to claim offers.'**
  String get claimSignIn;

  /// No description provided for @claimAlready.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already claimed this offer. Find it in My offers.'**
  String get claimAlready;

  /// No description provided for @claimUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This offer can\'t be claimed right now.'**
  String get claimUnavailable;

  /// No description provided for @claimCodeOnce.
  ///
  /// In en, this message translates to:
  /// **'Save this now. For safety we can\'t show it again, but you can get a new code from My offers.'**
  String get claimCodeOnce;

  /// No description provided for @claimNewCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get claimNewCode;

  /// No description provided for @claimCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel claim'**
  String get claimCancel;

  /// No description provided for @claimStateClaimed.
  ///
  /// In en, this message translates to:
  /// **'Ready to use'**
  String get claimStateClaimed;

  /// No description provided for @claimStateRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get claimStateRedeemed;

  /// No description provided for @claimStateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get claimStateExpired;

  /// No description provided for @claimStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get claimStateCancelled;

  /// No description provided for @offerSoldOut.
  ///
  /// In en, this message translates to:
  /// **'All claimed'**
  String get offerSoldOut;

  /// No description provided for @offerTranslationMissing.
  ///
  /// In en, this message translates to:
  /// **'The shop hasn\'t translated this offer yet.'**
  String get offerTranslationMissing;

  /// No description provided for @claimUseBy.
  ///
  /// In en, this message translates to:
  /// **'Use by {date}'**
  String claimUseBy(String date);

  /// No description provided for @claimCodeEnds.
  ///
  /// In en, this message translates to:
  /// **'Code ends …{hint}'**
  String claimCodeEnds(String hint);

  /// No description provided for @offerPrice.
  ///
  /// In en, this message translates to:
  /// **'₹{price}'**
  String offerPrice(String price);

  /// No description provided for @offerWasPrice.
  ///
  /// In en, this message translates to:
  /// **'was ₹{price}'**
  String offerWasPrice(String price);

  /// No description provided for @eventsNone.
  ///
  /// In en, this message translates to:
  /// **'No open events right now.'**
  String get eventsNone;

  /// No description provided for @eventsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load events. Pull to try again.'**
  String get eventsLoadFailed;

  /// No description provided for @eventRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get eventRegister;

  /// No description provided for @eventRegistered.
  ///
  /// In en, this message translates to:
  /// **'You\'re registered.'**
  String get eventRegistered;

  /// No description provided for @eventJoinClub.
  ///
  /// In en, this message translates to:
  /// **'Join the club'**
  String get eventJoinClub;

  /// No description provided for @eventMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'Club members only'**
  String get eventMembersOnly;

  /// No description provided for @eventSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to take part'**
  String get eventSignIn;

  /// No description provided for @eventNotOpenYet.
  ///
  /// In en, this message translates to:
  /// **'You can enter catches once the event starts.'**
  String get eventNotOpenYet;

  /// No description provided for @eventClosed.
  ///
  /// In en, this message translates to:
  /// **'Entries are closed.'**
  String get eventClosed;

  /// No description provided for @eventSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a catch'**
  String get eventSubmitTitle;

  /// No description provided for @eventSubmitHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a synced catch from your diary. Organisers see the species, size, time and photos, never your spot or bait.'**
  String get eventSubmitHelp;

  /// No description provided for @eventNoCatches.
  ///
  /// In en, this message translates to:
  /// **'Log the catch in your diary first. It shows here once synced.'**
  String get eventNoCatches;

  /// No description provided for @eventEntryOk.
  ///
  /// In en, this message translates to:
  /// **'Entry submitted. The organisers will review it.'**
  String get eventEntryOk;

  /// No description provided for @eventErrRegister.
  ///
  /// In en, this message translates to:
  /// **'Register for the event first.'**
  String get eventErrRegister;

  /// No description provided for @eventErrEligible.
  ///
  /// In en, this message translates to:
  /// **'This catch doesn\'t meet the event rules (species, water, weight or length).'**
  String get eventErrEligible;

  /// No description provided for @eventErrLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used all your entries.'**
  String get eventErrLimit;

  /// No description provided for @eventErrAlready.
  ///
  /// In en, this message translates to:
  /// **'That catch is already entered.'**
  String get eventErrAlready;

  /// No description provided for @eventErrMembers.
  ///
  /// In en, this message translates to:
  /// **'This event is for club members only.'**
  String get eventErrMembers;

  /// No description provided for @eventErrFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get eventErrFailed;

  /// No description provided for @eventMyEntries.
  ///
  /// In en, this message translates to:
  /// **'Your entries'**
  String get eventMyEntries;

  /// No description provided for @eventWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get eventWithdraw;

  /// No description provided for @eventStatePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for review'**
  String get eventStatePending;

  /// No description provided for @eventStateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get eventStateAccepted;

  /// No description provided for @eventStateRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get eventStateRejected;

  /// No description provided for @eventStateWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get eventStateWithdrawn;

  /// No description provided for @eventResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get eventResults;

  /// No description provided for @eventYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get eventYou;

  /// No description provided for @eventAngler.
  ///
  /// In en, this message translates to:
  /// **'Angler'**
  String get eventAngler;

  /// No description provided for @eventScoringHeaviest.
  ///
  /// In en, this message translates to:
  /// **'Heaviest fish wins'**
  String get eventScoringHeaviest;

  /// No description provided for @eventScoringLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest fish wins'**
  String get eventScoringLongest;

  /// No description provided for @eventScoringCount.
  ///
  /// In en, this message translates to:
  /// **'Most fish wins'**
  String get eventScoringCount;

  /// No description provided for @eventAnySpecies.
  ///
  /// In en, this message translates to:
  /// **'Any species'**
  String get eventAnySpecies;

  /// No description provided for @eventAnyWater.
  ///
  /// In en, this message translates to:
  /// **'Any water'**
  String get eventAnyWater;

  /// No description provided for @waterLake.
  ///
  /// In en, this message translates to:
  /// **'Lake'**
  String get waterLake;

  /// No description provided for @eventSponsored.
  ///
  /// In en, this message translates to:
  /// **'Sponsored by {name}'**
  String eventSponsored(String name);

  /// No description provided for @eventSubmitUntil.
  ///
  /// In en, this message translates to:
  /// **'Entries close {time}'**
  String eventSubmitUntil(String time);

  /// No description provided for @eventMaxEntries.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} entries per angler'**
  String eventMaxEntries(int count);

  /// No description provided for @eventGrams.
  ///
  /// In en, this message translates to:
  /// **'{value} g'**
  String eventGrams(int value);

  /// No description provided for @eventMm.
  ///
  /// In en, this message translates to:
  /// **'{value} mm'**
  String eventMm(int value);

  /// No description provided for @skyMoonrise.
  ///
  /// In en, this message translates to:
  /// **'Moonrise'**
  String get skyMoonrise;

  /// No description provided for @skyMoonset.
  ///
  /// In en, this message translates to:
  /// **'Moonset'**
  String get skyMoonset;

  /// No description provided for @skyNone.
  ///
  /// In en, this message translates to:
  /// **'None today'**
  String get skyNone;

  /// No description provided for @windowOverhead.
  ///
  /// In en, this message translates to:
  /// **'Moon overhead'**
  String get windowOverhead;

  /// No description provided for @windowUnderfoot.
  ///
  /// In en, this message translates to:
  /// **'Moon underfoot'**
  String get windowUnderfoot;

  /// No description provided for @windowRise.
  ///
  /// In en, this message translates to:
  /// **'Moonrise'**
  String get windowRise;

  /// No description provided for @windowSet.
  ///
  /// In en, this message translates to:
  /// **'Moonset'**
  String get windowSet;

  /// No description provided for @forecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Next days'**
  String get forecastTitle;

  /// No description provided for @forecastToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get forecastToday;

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get weatherClear;

  /// No description provided for @weatherCloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get weatherCloudy;

  /// No description provided for @weatherFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get weatherFog;

  /// No description provided for @weatherDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get weatherDrizzle;

  /// No description provided for @weatherRainy.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherRainy;

  /// No description provided for @weatherStorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get weatherStorm;

  /// No description provided for @liveWavePeriod.
  ///
  /// In en, this message translates to:
  /// **'Wave period'**
  String get liveWavePeriod;

  /// No description provided for @liveWindFrom.
  ///
  /// In en, this message translates to:
  /// **'Wind from {degrees}°'**
  String liveWindFrom(String degrees);

  /// No description provided for @tideChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Sea level, next two days'**
  String get tideChartTitle;

  /// No description provided for @hourlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Hour by hour'**
  String get hourlyTitle;

  /// No description provided for @hourNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get hourNow;

  /// No description provided for @swellTitle.
  ///
  /// In en, this message translates to:
  /// **'Swell'**
  String get swellTitle;

  /// No description provided for @swellHeight.
  ///
  /// In en, this message translates to:
  /// **'Swell height'**
  String get swellHeight;

  /// No description provided for @swellPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get swellPeriod;

  /// No description provided for @swellFrom.
  ///
  /// In en, this message translates to:
  /// **'From {degrees}°'**
  String swellFrom(String degrees);

  /// No description provided for @swellNoData.
  ///
  /// In en, this message translates to:
  /// **'No swell forecast this far ahead'**
  String get swellNoData;

  /// No description provided for @tideChartNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get tideChartNow;

  /// No description provided for @dataTime.
  ///
  /// In en, this message translates to:
  /// **'Forecast data from {time}'**
  String dataTime(String time);

  /// No description provided for @officialAdvisories.
  ///
  /// In en, this message translates to:
  /// **'Official sea warnings ({source})'**
  String officialAdvisories(String source);

  /// No description provided for @officialAdvisoriesNote.
  ///
  /// In en, this message translates to:
  /// **'Always check official warnings before going out. Koooi does not say when it is safe.'**
  String get officialAdvisoriesNote;

  /// No description provided for @accessOpen.
  ///
  /// In en, this message translates to:
  /// **'Open access'**
  String get accessOpen;

  /// No description provided for @accessPermit.
  ///
  /// In en, this message translates to:
  /// **'Permit needed'**
  String get accessPermit;

  /// No description provided for @accessRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get accessRestricted;

  /// No description provided for @accessClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get accessClosed;

  /// No description provided for @placeDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get placeDirections;

  /// No description provided for @publicPlace.
  ///
  /// In en, this message translates to:
  /// **'Public place'**
  String get publicPlace;

  /// No description provided for @mapWaterType.
  ///
  /// In en, this message translates to:
  /// **'Water type'**
  String get mapWaterType;

  /// No description provided for @conditionsHere.
  ///
  /// In en, this message translates to:
  /// **'Conditions here'**
  String get conditionsHere;

  /// No description provided for @conditionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live conditions are not available right now.'**
  String get conditionsUnavailable;

  /// No description provided for @spotDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this spot?'**
  String get spotDeleteTitle;

  /// No description provided for @spotDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from your map on all your devices.'**
  String get spotDeleteBody;

  /// No description provided for @spotDeleted.
  ///
  /// In en, this message translates to:
  /// **'Spot deleted.'**
  String get spotDeleted;

  /// No description provided for @spotDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Try again when online.'**
  String get spotDeleteFailed;

  /// No description provided for @ordersProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get ordersProducts;

  /// No description provided for @ordersMine.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get ordersMine;

  /// No description provided for @ordersNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products to reserve yet.'**
  String get ordersNoProducts;

  /// No description provided for @ordersPayAtShop.
  ///
  /// In en, this message translates to:
  /// **'Reserve now, pay at the shop when you collect. No payment in the app.'**
  String get ordersPayAtShop;

  /// No description provided for @ordersReserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get ordersReserve;

  /// No description provided for @ordersOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get ordersOutOfStock;

  /// No description provided for @ordersQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get ordersQuantity;

  /// No description provided for @ordersConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reserve at {shop}?'**
  String ordersConfirmTitle(String shop);

  /// No description provided for @ordersConfirmTotal.
  ///
  /// In en, this message translates to:
  /// **'Total to pay at the shop: {amount}'**
  String ordersConfirmTotal(String amount);

  /// No description provided for @ordersConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get ordersConfirm;

  /// No description provided for @ordersBack.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get ordersBack;

  /// No description provided for @ordersPlaced.
  ///
  /// In en, this message translates to:
  /// **'Reserved. Show {ref} at the shop.'**
  String ordersPlaced(String ref);

  /// No description provided for @ordersSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to reserve.'**
  String get ordersSignIn;

  /// No description provided for @ordersSoldOutNow.
  ///
  /// In en, this message translates to:
  /// **'Sorry, that just sold out.'**
  String get ordersSoldOutNow;

  /// No description provided for @ordersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t reserved anything yet.'**
  String get ordersEmpty;

  /// No description provided for @ordersCollectBy.
  ///
  /// In en, this message translates to:
  /// **'Collect by {date}'**
  String ordersCollectBy(String date);

  /// No description provided for @ordersCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel reservation'**
  String get ordersCancel;

  /// No description provided for @ordersStatePlaced.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the shop'**
  String get ordersStatePlaced;

  /// No description provided for @ordersStateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted by the shop'**
  String get ordersStateAccepted;

  /// No description provided for @ordersStateReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to collect'**
  String get ordersStateReady;

  /// No description provided for @ordersStateCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get ordersStateCollected;

  /// No description provided for @ordersStateDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined by the shop'**
  String get ordersStateDeclined;

  /// No description provided for @ordersStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersStateCancelled;

  /// No description provided for @ordersStateExpired.
  ///
  /// In en, this message translates to:
  /// **'Not collected in time'**
  String get ordersStateExpired;

  /// No description provided for @trackRecordingNotice.
  ///
  /// In en, this message translates to:
  /// **'Recording your track'**
  String get trackRecordingNotice;

  /// No description provided for @tripStartEntry.
  ///
  /// In en, this message translates to:
  /// **'Start fishing trip'**
  String get tripStartEntry;

  /// No description provided for @tripInProgress.
  ///
  /// In en, this message translates to:
  /// **'Trip in progress, tap to open'**
  String get tripInProgress;

  /// No description provided for @tripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip tracker'**
  String get tripTitle;

  /// No description provided for @tripName.
  ///
  /// In en, this message translates to:
  /// **'Trip name'**
  String get tripName;

  /// No description provided for @tripOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Works offline. GPS uses satellites, so no mobile signal is needed.'**
  String get tripOfflineNote;

  /// No description provided for @tripStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get tripStartButton;

  /// No description provided for @tripPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this route and its photos. They are kept on this phone.'**
  String get tripPrivateNote;

  /// No description provided for @tripTimesNote.
  ///
  /// In en, this message translates to:
  /// **'The trip\'s start and end times are also saved to your private diary. The route isn\'t.'**
  String get tripTimesNote;

  /// No description provided for @tripEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End this trip?'**
  String get tripEndConfirm;

  /// No description provided for @tripEndConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Recording stops and the trip is saved on this phone.'**
  String get tripEndConfirmBody;

  /// No description provided for @tripKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep recording'**
  String get tripKeepGoing;

  /// No description provided for @tripEnd.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get tripEnd;

  /// No description provided for @tripPhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added and pinned to your route'**
  String get tripPhotoAdded;

  /// No description provided for @tripNotRecording.
  ///
  /// In en, this message translates to:
  /// **'No trip is recording'**
  String get tripNotRecording;

  /// No description provided for @tripRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get tripRecording;

  /// No description provided for @tripNoRoute.
  ///
  /// In en, this message translates to:
  /// **'Your route appears here once the phone has a GPS fix.'**
  String get tripNoRoute;

  /// No description provided for @tripWaitingGps.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS…'**
  String get tripWaitingGps;

  /// No description provided for @tripGpsOk.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get tripGpsOk;

  /// No description provided for @tripTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get tripTime;

  /// No description provided for @tripDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get tripDistance;

  /// No description provided for @tripPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get tripPhotos;

  /// No description provided for @tripCatches.
  ///
  /// In en, this message translates to:
  /// **'Catches'**
  String get tripCatches;

  /// No description provided for @tripAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get tripAddPhoto;

  /// No description provided for @tripLogCatch.
  ///
  /// In en, this message translates to:
  /// **'Log catch'**
  String get tripLogCatch;

  /// No description provided for @tripSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip summary'**
  String get tripSummaryTitle;

  /// No description provided for @tripNotFound.
  ///
  /// In en, this message translates to:
  /// **'This trip is no longer on this phone.'**
  String get tripNotFound;

  /// No description provided for @tripDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get tripDuration;

  /// No description provided for @mapModeFishing.
  ///
  /// In en, this message translates to:
  /// **'Fishing'**
  String get mapModeFishing;

  /// No description provided for @mapModeBoating.
  ///
  /// In en, this message translates to:
  /// **'Boating'**
  String get mapModeBoating;

  /// No description provided for @mapModeWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get mapModeWeather;

  /// No description provided for @mapMySpots.
  ///
  /// In en, this message translates to:
  /// **'My spots'**
  String get mapMySpots;

  /// No description provided for @mapMySpotsNote.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{None saved yet. Press and hold the map to add one.} one{1 place, only you can see it} other{{n} places, only you can see them}}'**
  String mapMySpotsNote(int n);

  /// No description provided for @mapWeatherHere.
  ///
  /// In en, this message translates to:
  /// **'Forecast for your position now.'**
  String get mapWeatherHere;

  /// No description provided for @mapWeatherNone.
  ///
  /// In en, this message translates to:
  /// **'No forecast right now. Try again when online.'**
  String get mapWeatherNone;

  /// No description provided for @mapTide.
  ///
  /// In en, this message translates to:
  /// **'Tide'**
  String get mapTide;

  /// No description provided for @mapSheetMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get mapSheetMore;

  /// No description provided for @mapSheetLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get mapSheetLess;

  /// No description provided for @mapLayers.
  ///
  /// In en, this message translates to:
  /// **'Map layers'**
  String get mapLayers;

  /// No description provided for @mapLayerDepth.
  ///
  /// In en, this message translates to:
  /// **'Depth shading (GEBCO)'**
  String get mapLayerDepth;

  /// No description provided for @mapLayerDepthNote.
  ///
  /// In en, this message translates to:
  /// **'Seabed depth from a global model. Not for navigation: check your sounder.'**
  String get mapLayerDepthNote;

  /// No description provided for @mapLayerSeamarks.
  ///
  /// In en, this message translates to:
  /// **'Sea marks and buoys (OpenSeaMap)'**
  String get mapLayerSeamarks;

  /// No description provided for @mapOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline map'**
  String get mapOffline;

  /// No description provided for @mapOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this area for offline use'**
  String get mapOfflineTitle;

  /// No description provided for @mapOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Move and zoom the map to the area you will fish, then download it. Repeat for more areas.'**
  String get mapOfflineHint;

  /// No description provided for @mapOfflineInfo.
  ///
  /// In en, this message translates to:
  /// **'{tiles} map tiles, detail up to zoom {zoom}'**
  String mapOfflineInfo(String tiles, String zoom);

  /// No description provided for @mapOfflineTooBig.
  ///
  /// In en, this message translates to:
  /// **'This area is too large for one download. Zoom in and save it in parts.'**
  String get mapOfflineTooBig;

  /// No description provided for @mapOfflineDownload.
  ///
  /// In en, this message translates to:
  /// **'Download area'**
  String get mapOfflineDownload;

  /// No description provided for @mapOfflineProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading {done} of {total}'**
  String mapOfflineProgress(String done, String total);

  /// No description provided for @mapOfflineDone.
  ///
  /// In en, this message translates to:
  /// **'Area saved. The map works here without a connection.'**
  String get mapOfflineDone;

  /// No description provided for @mapOfflineFailed.
  ///
  /// In en, this message translates to:
  /// **'Some map tiles could not be downloaded. Try again with a connection.'**
  String get mapOfflineFailed;

  /// No description provided for @mapOfflineAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas saved on this phone: {count}'**
  String mapOfflineAreas(String count);

  /// No description provided for @mapOfflineDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete offline maps'**
  String get mapOfflineDelete;

  /// No description provided for @mapOfflineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Offline maps need the new map. Open the map once with a connection.'**
  String get mapOfflineUnavailable;

  /// No description provided for @navSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get navSpeed;

  /// No description provided for @navCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get navCourse;

  /// No description provided for @navPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get navPosition;

  /// No description provided for @navNoFix.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS…'**
  String get navNoFix;

  /// No description provided for @navTo.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String navTo(String name);

  /// No description provided for @navNavigateHere.
  ///
  /// In en, this message translates to:
  /// **'Navigate here'**
  String get navNavigateHere;

  /// No description provided for @navStop.
  ///
  /// In en, this message translates to:
  /// **'Stop navigating'**
  String get navStop;

  /// No description provided for @navTripStart.
  ///
  /// In en, this message translates to:
  /// **'Trip start'**
  String get navTripStart;

  /// No description provided for @navBackToStart.
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get navBackToStart;

  /// No description provided for @trackStart.
  ///
  /// In en, this message translates to:
  /// **'Record track'**
  String get trackStart;

  /// No description provided for @trackStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get trackStop;

  /// No description provided for @trackSaved.
  ///
  /// In en, this message translates to:
  /// **'Track saved on this phone'**
  String get trackSaved;

  /// No description provided for @tracksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracks and marks'**
  String get tracksTitle;

  /// No description provided for @tracksPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Tracks and marks stay on this phone. Nobody else sees them unless you share them.'**
  String get tracksPrivateNote;

  /// No description provided for @tracksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tracks yet. Tap Record track on the map when you head out.'**
  String get tracksEmpty;

  /// No description provided for @trackShow.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get trackShow;

  /// No description provided for @trackExport.
  ///
  /// In en, this message translates to:
  /// **'Export GPX'**
  String get trackExport;

  /// No description provided for @trackDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get trackDelete;

  /// No description provided for @trackUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Not finished'**
  String get trackUnfinished;

  /// No description provided for @waypointMark.
  ///
  /// In en, this message translates to:
  /// **'Mark spot'**
  String get waypointMark;

  /// No description provided for @waypointMarked.
  ///
  /// In en, this message translates to:
  /// **'Spot marked on this phone'**
  String get waypointMarked;

  /// No description provided for @waypointDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Mark {number}'**
  String waypointDefaultName(String number);

  /// No description provided for @waypointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get waypointsTitle;

  /// No description provided for @waypointsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No marks yet. Tap Mark spot on the map to save where you are, even without signal.'**
  String get waypointsEmpty;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedToClipboard;

  /// No description provided for @sosButton.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosButton;

  /// No description provided for @sosTitle.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get sosTitle;

  /// No description provided for @sosPositionAt.
  ///
  /// In en, this message translates to:
  /// **'Position at {time}'**
  String sosPositionAt(String time);

  /// No description provided for @sosShare.
  ///
  /// In en, this message translates to:
  /// **'Share location'**
  String get sosShare;

  /// No description provided for @sosSms.
  ///
  /// In en, this message translates to:
  /// **'Send by SMS'**
  String get sosSms;

  /// No description provided for @sosWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sosWhatsApp;

  /// No description provided for @sosCall.
  ///
  /// In en, this message translates to:
  /// **'Call {number} · {service}'**
  String sosCall(String number, String service);

  /// No description provided for @sosPolice.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get sosPolice;

  /// No description provided for @sosCoastGuard.
  ///
  /// In en, this message translates to:
  /// **'Coast Guard'**
  String get sosCoastGuard;

  /// No description provided for @sosEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get sosEmergency;

  /// No description provided for @sosNationalGuard.
  ///
  /// In en, this message translates to:
  /// **'National Guard sea rescue'**
  String get sosNationalGuard;

  /// No description provided for @sosVhf.
  ///
  /// In en, this message translates to:
  /// **'No phone signal offshore? Use VHF channel 16: say MAYDAY three times, your boat\'s name, and this position.'**
  String get sosVhf;

  /// No description provided for @sosMessage.
  ///
  /// In en, this message translates to:
  /// **'I need help at sea. My position: {position} {link}'**
  String sosMessage(String position, String link);

  /// No description provided for @sosNoPosition.
  ///
  /// In en, this message translates to:
  /// **'Position not known yet. Turn on location and wait for GPS.'**
  String get sosNoPosition;

  /// No description provided for @seaStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get seaStateTitle;

  /// No description provided for @seaState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, calm{Calm} smooth{Smooth} slight{Slight} moderate{Moderate} rough{Rough} veryRough{Very rough} other{High}}'**
  String seaState(String state);

  /// No description provided for @tideRising.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get tideRising;

  /// No description provided for @tideFalling.
  ///
  /// In en, this message translates to:
  /// **'Falling'**
  String get tideFalling;

  /// No description provided for @trackDistance.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get trackDistance;

  /// No description provided for @logSectionCatch.
  ///
  /// In en, this message translates to:
  /// **'Catch'**
  String get logSectionCatch;

  /// No description provided for @logSectionTackle.
  ///
  /// In en, this message translates to:
  /// **'Tackle and method'**
  String get logSectionTackle;

  /// No description provided for @logSectionWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get logSectionWater;

  /// No description provided for @logSectionWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather when caught'**
  String get logSectionWeather;

  /// No description provided for @logBaitLure.
  ///
  /// In en, this message translates to:
  /// **'Bait or lure'**
  String get logBaitLure;

  /// No description provided for @baitPreset.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, liveBait{Live bait} squid{Squid} sardine{Sardine} prawn{Prawn} jig{Jig} popper{Popper} softPlastic{Soft plastic} spoon{Spoon} other{Trolling lure}}'**
  String baitPreset(String kind);

  /// No description provided for @logHookSize.
  ///
  /// In en, this message translates to:
  /// **'Hook size'**
  String get logHookSize;

  /// No description provided for @logHookHint.
  ///
  /// In en, this message translates to:
  /// **'For example 4/0'**
  String get logHookHint;

  /// No description provided for @logTechnique.
  ///
  /// In en, this message translates to:
  /// **'Technique'**
  String get logTechnique;

  /// No description provided for @technique.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, trolling{Trolling} jigging{Jigging} bottom{Bottom fishing} popping{Popping} casting{Casting} liveBait{Live baiting} handline{Handline} spinning{Spinning} fly{Fly} other{Other}}'**
  String technique(String kind);

  /// No description provided for @logDepthM.
  ///
  /// In en, this message translates to:
  /// **'Water depth (m)'**
  String get logDepthM;

  /// No description provided for @logWaterTempC.
  ///
  /// In en, this message translates to:
  /// **'Water temperature (°C)'**
  String get logWaterTempC;

  /// No description provided for @logTideState.
  ///
  /// In en, this message translates to:
  /// **'Tide'**
  String get logTideState;

  /// No description provided for @tideState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, rising{Rising} falling{Falling} high{High} other{Low}}'**
  String tideState(String state);

  /// No description provided for @logWeatherAuto.
  ///
  /// In en, this message translates to:
  /// **'Filled in from the live forecast. Change anything that is wrong.'**
  String get logWeatherAuto;

  /// No description provided for @logWeatherNone.
  ///
  /// In en, this message translates to:
  /// **'No live forecast for this time. Fill in what you remember.'**
  String get logWeatherNone;

  /// No description provided for @logWeatherClear.
  ///
  /// In en, this message translates to:
  /// **'Clear weather'**
  String get logWeatherClear;

  /// No description provided for @logWeatherFill.
  ///
  /// In en, this message translates to:
  /// **'Fill from forecast'**
  String get logWeatherFill;

  /// No description provided for @tabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Fishing Planner'**
  String get plannerTitle;

  /// No description provided for @planPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan for'**
  String get planPlaceTitle;

  /// No description provided for @planMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get planMyLocation;

  /// No description provided for @planPublicPlaces.
  ///
  /// In en, this message translates to:
  /// **'Public places'**
  String get planPublicPlaces;

  /// No description provided for @planChangePlace.
  ///
  /// In en, this message translates to:
  /// **'Change place'**
  String get planChangePlace;

  /// No description provided for @planPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Earlier days'**
  String get planPrevWeek;

  /// No description provided for @planNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Later days'**
  String get planNextWeek;

  /// No description provided for @planPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get planPickDate;

  /// No description provided for @planNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get planNoData;

  /// No description provided for @planDayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No forecast for this day yet. Forecasts reach about {days} days ahead, and waves fewer.'**
  String planDayUnavailable(int days);

  /// No description provided for @planOffline.
  ///
  /// In en, this message translates to:
  /// **'Forecast not available right now (offline or switched off). Moon times below are worked out on your phone.'**
  String get planOffline;

  /// No description provided for @planLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get planLive;

  /// No description provided for @planForecastBadge.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get planForecastBadge;

  /// No description provided for @planUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get planUnknown;

  /// No description provided for @planTideNotThisDay.
  ///
  /// In en, this message translates to:
  /// **'Tide times are not available for this day. The tide model covers a little over a week.'**
  String get planTideNotThisDay;

  /// No description provided for @planCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare days'**
  String get planCompare;

  /// No description provided for @planDetails.
  ///
  /// In en, this message translates to:
  /// **'Day details'**
  String get planDetails;

  /// No description provided for @planWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning in force. Check official warnings before you plan to go out.'**
  String get planWarning;

  /// No description provided for @planWindowsNote.
  ///
  /// In en, this message translates to:
  /// **'Feeding windows are estimates from the moon, not a promise of fish.'**
  String get planWindowsNote;

  /// No description provided for @planChecklistForDay.
  ///
  /// In en, this message translates to:
  /// **'Checklist for this day'**
  String get planChecklistForDay;

  /// No description provided for @planTripNote.
  ///
  /// In en, this message translates to:
  /// **'Trip on {date} · {place}'**
  String planTripNote(String date, String place);

  /// No description provided for @planDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'{day}. {details}'**
  String planDaySemantics(String day, String details);

  /// No description provided for @planCompareNote.
  ///
  /// In en, this message translates to:
  /// **'Highest wind and waves of each day. Rain is the highest chance.'**
  String get planCompareNote;

  /// No description provided for @planCustomise.
  ///
  /// In en, this message translates to:
  /// **'Choose what shows here'**
  String get planCustomise;

  /// No description provided for @planCustomiseNote.
  ///
  /// In en, this message translates to:
  /// **'Turn cards on or off, and drag them to change the order. This is saved on this phone. The tide picture, safety warnings and fishing rules always show.'**
  String get planCustomiseNote;

  /// No description provided for @planCustomiseReset.
  ///
  /// In en, this message translates to:
  /// **'Back to the usual layout'**
  String get planCustomiseReset;

  /// No description provided for @planCardDays.
  ///
  /// In en, this message translates to:
  /// **'7-day strip'**
  String get planCardDays;

  /// No description provided for @planCardTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip and checklist'**
  String get planCardTrip;

  /// No description provided for @planCardOutlook.
  ///
  /// In en, this message translates to:
  /// **'Day summary'**
  String get planCardOutlook;

  /// No description provided for @planCardForecast.
  ///
  /// In en, this message translates to:
  /// **'Detailed forecast'**
  String get planCardForecast;

  /// No description provided for @planNoTideData.
  ///
  /// In en, this message translates to:
  /// **'No tide data'**
  String get planNoTideData;

  /// No description provided for @planTideUp.
  ///
  /// In en, this message translates to:
  /// **'Rising tide'**
  String get planTideUp;

  /// No description provided for @planTideDown.
  ///
  /// In en, this message translates to:
  /// **'Falling tide'**
  String get planTideDown;

  /// No description provided for @planHourNow.
  ///
  /// In en, this message translates to:
  /// **'Now, {time}'**
  String planHourNow(String time);

  /// No description provided for @planHourAt.
  ///
  /// In en, this message translates to:
  /// **'At {time}'**
  String planHourAt(String time);

  /// No description provided for @planInMinutes.
  ///
  /// In en, this message translates to:
  /// **'In {minutes} min'**
  String planInMinutes(int minutes);

  /// No description provided for @planInHours.
  ///
  /// In en, this message translates to:
  /// **'In {hours} h {minutes} min'**
  String planInHours(int hours, int minutes);

  /// No description provided for @planFeeding.
  ///
  /// In en, this message translates to:
  /// **'Feeding'**
  String get planFeeding;

  /// No description provided for @planFeedingNext.
  ///
  /// In en, this message translates to:
  /// **'Next at {time}'**
  String planFeedingNext(String time);

  /// No description provided for @planFeedingNone.
  ///
  /// In en, this message translates to:
  /// **'None left this day'**
  String get planFeedingNone;

  /// No description provided for @planScrubHint.
  ///
  /// In en, this message translates to:
  /// **'Slide across to check any hour.'**
  String get planScrubHint;

  /// No description provided for @planTimeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get planTimeOfDay;

  /// No description provided for @planStripWaves.
  ///
  /// In en, this message translates to:
  /// **'Highest waves each day, in feet'**
  String get planStripWaves;

  /// No description provided for @planStripWind.
  ///
  /// In en, this message translates to:
  /// **'Strongest wind each day, in km/h'**
  String get planStripWind;

  /// No description provided for @planRainShort.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get planRainShort;

  /// No description provided for @planTemp.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get planTemp;

  /// No description provided for @planSourceLine.
  ///
  /// In en, this message translates to:
  /// **'Forecast for this place'**
  String get planSourceLine;

  /// No description provided for @checklistStart.
  ///
  /// In en, this message translates to:
  /// **'Start trip checklist'**
  String get checklistStart;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip checklist'**
  String get checklistTitle;

  /// No description provided for @checklistPickIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a list for this trip. Tick things off as you pack.'**
  String get checklistPickIntro;

  /// No description provided for @checklistNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Where are you going? (optional)'**
  String get checklistNoteHint;

  /// No description provided for @checklistItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String checklistItemCount(int count);

  /// No description provided for @checklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} ready'**
  String checklistProgress(int done, int total);

  /// No description provided for @checklistHeadOut.
  ///
  /// In en, this message translates to:
  /// **'Head out'**
  String get checklistHeadOut;

  /// No description provided for @checklistHeadedOut.
  ///
  /// In en, this message translates to:
  /// **'Headed out {when}'**
  String checklistHeadedOut(String when);

  /// No description provided for @checklistSafeTrip.
  ///
  /// In en, this message translates to:
  /// **'Have a safe trip. Tight lines!'**
  String get checklistSafeTrip;

  /// No description provided for @checklistRecent.
  ///
  /// In en, this message translates to:
  /// **'Trip checklists'**
  String get checklistRecent;

  /// No description provided for @checklistEmpty.
  ///
  /// In en, this message translates to:
  /// **'No checklists yet. Start one before your next trip.'**
  String get checklistEmpty;

  /// No description provided for @checklistSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use trip checklists'**
  String get checklistSignIn;

  /// No description provided for @checklistSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Your checklists are saved to your account and only you can see them.'**
  String get checklistSignInBody;

  /// No description provided for @checklistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete checklist'**
  String get checklistDelete;

  /// No description provided for @regulationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fishing rules'**
  String get regulationsTitle;

  /// No description provided for @regulationsIntro.
  ///
  /// In en, this message translates to:
  /// **'Seasons, size limits, gear rules and licences for where you fish. Always check the official notice too.'**
  String get regulationsIntro;

  /// No description provided for @regulationCategory.
  ///
  /// In en, this message translates to:
  /// **'{category, select, season{Season} size_limit{Size limit} bag_limit{Bag limit} gear_restriction{Gear rule} licence{Licence} other{General}}'**
  String regulationCategory(String category);

  /// No description provided for @regulationsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get regulationsAll;

  /// No description provided for @regulationsAllRegions.
  ///
  /// In en, this message translates to:
  /// **'All regions'**
  String get regulationsAllRegions;

  /// No description provided for @regulationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rules to show yet.'**
  String get regulationsEmpty;

  /// No description provided for @regulationsFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String regulationsFrom(String date);

  /// No description provided for @regulationsBetween.
  ///
  /// In en, this message translates to:
  /// **'{from} to {until}'**
  String regulationsBetween(String from, String until);

  /// No description provided for @regulationsIndicative.
  ///
  /// In en, this message translates to:
  /// **'Placeholder: verify'**
  String get regulationsIndicative;

  /// No description provided for @regulationsInForce.
  ///
  /// In en, this message translates to:
  /// **'In force now'**
  String get regulationsInForce;

  /// No description provided for @regulationsInForceNow.
  ///
  /// In en, this message translates to:
  /// **'Fishing rule in force now'**
  String get regulationsInForceNow;

  /// No description provided for @regulationsNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{New fishing rule} other{{count} new fishing rules}}'**
  String regulationsNew(int count);

  /// No description provided for @regulationsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'Tap to see the rules'**
  String get regulationsSeeAll;

  /// No description provided for @regulationsGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get regulationsGotIt;

  /// No description provided for @regulationsSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get regulationsSeen;

  /// No description provided for @regulationsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'A guide only, not legal advice. Rules change: the official notice from the fisheries department always wins.'**
  String get regulationsDisclaimer;

  /// No description provided for @groupsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get groupsRetry;

  /// No description provided for @groupsInviteNew.
  ///
  /// In en, this message translates to:
  /// **'Make a new code'**
  String get groupsInviteNew;

  /// No description provided for @groupsTitle.
  ///
  /// In en, this message translates to:
  /// **'My groups'**
  String get groupsTitle;

  /// No description provided for @groupsTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan trips with your fishing friends'**
  String get groupsTileSubtitle;

  /// No description provided for @groupsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use groups'**
  String get groupsSignIn;

  /// No description provided for @groupsSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Groups are private. Only the people in a group can see it.'**
  String get groupsSignInBody;

  /// No description provided for @groupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get groupsEmpty;

  /// No description provided for @groupsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a private group for the people you fish with, or join one with a code.'**
  String get groupsEmptyBody;

  /// No description provided for @groupsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a group'**
  String get groupsCreate;

  /// No description provided for @groupsJoin.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get groupsJoin;

  /// No description provided for @groupsMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String groupsMemberCount(int count);

  /// No description provided for @groupsArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get groupsArchived;

  /// No description provided for @groupsRemovedName.
  ///
  /// In en, this message translates to:
  /// **'Removed group'**
  String get groupsRemovedName;

  /// No description provided for @groupsRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'A moderator removed this group.'**
  String get groupsRemovedBody;

  /// No description provided for @groupsName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupsName;

  /// No description provided for @groupsNameShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 2 characters.'**
  String get groupsNameShort;

  /// No description provided for @groupsAbout.
  ///
  /// In en, this message translates to:
  /// **'About the group (optional)'**
  String get groupsAbout;

  /// No description provided for @groupsMyName.
  ///
  /// In en, this message translates to:
  /// **'Your name in this group'**
  String get groupsMyName;

  /// No description provided for @groupsNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get groupsNameNeeded;

  /// No description provided for @groupsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get groupsCurrency;

  /// No description provided for @groupsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get groupsEdit;

  /// No description provided for @groupsTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get groupsTrips;

  /// No description provided for @groupsPastTrips.
  ///
  /// In en, this message translates to:
  /// **'Past and cancelled trips'**
  String get groupsPastTrips;

  /// No description provided for @groupsNoTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips planned yet.'**
  String get groupsNoTrips;

  /// No description provided for @groupsPlanTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get groupsPlanTrip;

  /// No description provided for @groupsEditTrip.
  ///
  /// In en, this message translates to:
  /// **'Edit trip'**
  String get groupsEditTrip;

  /// No description provided for @groupsTripName.
  ///
  /// In en, this message translates to:
  /// **'Trip name'**
  String get groupsTripName;

  /// No description provided for @groupsTripStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get groupsTripStart;

  /// No description provided for @groupsTripEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get groupsTripEnd;

  /// No description provided for @groupsTripNoEnd.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get groupsTripNoEnd;

  /// No description provided for @groupsTripClearEnd.
  ///
  /// In en, this message translates to:
  /// **'Clear the end time'**
  String get groupsTripClearEnd;

  /// No description provided for @groupsTripEndEarly.
  ///
  /// In en, this message translates to:
  /// **'The trip must end after it starts, within 31 days.'**
  String get groupsTripEndEarly;

  /// No description provided for @groupsTripZone.
  ///
  /// In en, this message translates to:
  /// **'Times are for {zone}.'**
  String groupsTripZone(String zone);

  /// No description provided for @groupsTripWho.
  ///
  /// In en, this message translates to:
  /// **'Who is coming'**
  String get groupsTripWho;

  /// No description provided for @groupsTripWhoNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one person.'**
  String get groupsTripWhoNeeded;

  /// No description provided for @groupsTripBy.
  ///
  /// In en, this message translates to:
  /// **'Planned by {name}'**
  String groupsTripBy(String name);

  /// No description provided for @groupsTripCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip'**
  String get groupsTripCancel;

  /// No description provided for @groupsTripCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this trip?'**
  String get groupsTripCancelAsk;

  /// No description provided for @groupsTripCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone in the group will see it as cancelled.'**
  String get groupsTripCancelBody;

  /// No description provided for @groupsTripKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get groupsTripKeep;

  /// No description provided for @groupsTripCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get groupsTripCancelled;

  /// No description provided for @groupsPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get groupsPeople;

  /// No description provided for @groupsEarlierPeople.
  ///
  /// In en, this message translates to:
  /// **'No longer in the group'**
  String get groupsEarlierPeople;

  /// No description provided for @groupsYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String groupsYou(String name);

  /// No description provided for @groupsAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get groupsAdmin;

  /// No description provided for @groupsNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Added by name, no account'**
  String get groupsNoAccount;

  /// No description provided for @groupsFormer.
  ///
  /// In en, this message translates to:
  /// **'Former member'**
  String get groupsFormer;

  /// No description provided for @groupsLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get groupsLeft;

  /// No description provided for @groupsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get groupsRemoved;

  /// No description provided for @groupsAddNamed.
  ///
  /// In en, this message translates to:
  /// **'Add a friend by name'**
  String get groupsAddNamed;

  /// No description provided for @groupsAddNamedBody.
  ///
  /// In en, this message translates to:
  /// **'For a friend without the app. They can take their place later with a code.'**
  String get groupsAddNamedBody;

  /// No description provided for @groupsFriendName.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s name'**
  String get groupsFriendName;

  /// No description provided for @groupsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get groupsAdd;

  /// No description provided for @groupsInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get groupsInvite;

  /// No description provided for @groupsInviteFor.
  ///
  /// In en, this message translates to:
  /// **'Invite for {name}'**
  String groupsInviteFor(String name);

  /// No description provided for @groupsInviteBody.
  ///
  /// In en, this message translates to:
  /// **'In Koooi, open My groups, choose \"Join with a code\", then type or scan this.'**
  String get groupsInviteBody;

  /// No description provided for @groupsInviteUntil.
  ///
  /// In en, this message translates to:
  /// **'Works until {date}.'**
  String groupsInviteUntil(String date);

  /// No description provided for @groupsInviteOnce.
  ///
  /// In en, this message translates to:
  /// **'For one person only. Works once.'**
  String get groupsInviteOnce;

  /// No description provided for @groupsInviteReplaces.
  ///
  /// In en, this message translates to:
  /// **'Making a new code stops your earlier one.'**
  String get groupsInviteReplaces;

  /// No description provided for @groupsInviteShare.
  ///
  /// In en, this message translates to:
  /// **'Join \"{group}\" on Koooi. Open My groups, choose Join with a code, and enter {code}'**
  String groupsInviteShare(String group, String code);

  /// No description provided for @groupsCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get groupsCode;

  /// No description provided for @groupsCodeCheck.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get groupsCodeCheck;

  /// No description provided for @groupsScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get groupsScan;

  /// No description provided for @groupsScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the code on your friend\'s phone.'**
  String get groupsScanHint;

  /// No description provided for @groupsScanFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera can\'t be used. Allow it in your phone\'s settings, or type the code.'**
  String get groupsScanFailed;

  /// No description provided for @groupsCodeBad.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t work. Ask for a new one.'**
  String get groupsCodeBad;

  /// No description provided for @groupsPlaceHeld.
  ///
  /// In en, this message translates to:
  /// **'You are taking the place kept for {name}.'**
  String groupsPlaceHeld(String name);

  /// No description provided for @groupsAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'You are already in this group.'**
  String get groupsAlreadyIn;

  /// No description provided for @groupsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open group'**
  String get groupsOpen;

  /// No description provided for @groupsJoinNow.
  ///
  /// In en, this message translates to:
  /// **'Join group'**
  String get groupsJoinNow;

  /// No description provided for @groupsMenu.
  ///
  /// In en, this message translates to:
  /// **'Group options'**
  String get groupsMenu;

  /// No description provided for @groupsPersonMenu.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String groupsPersonMenu(String name);

  /// No description provided for @groupsRename.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get groupsRename;

  /// No description provided for @groupsMakeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get groupsMakeAdmin;

  /// No description provided for @groupsStopAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove as admin'**
  String get groupsStopAdmin;

  /// No description provided for @groupsGiveCode.
  ///
  /// In en, this message translates to:
  /// **'Give them a code'**
  String get groupsGiveCode;

  /// No description provided for @groupsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get groupsRemove;

  /// No description provided for @groupsRemoveAsk.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String groupsRemoveAsk(String name);

  /// No description provided for @groupsRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'They will no longer see this group. Trips they joined stay as they are.'**
  String get groupsRemoveBody;

  /// No description provided for @groupsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked. They still stay in this group.'**
  String get groupsBlocked;

  /// No description provided for @groupsArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive group'**
  String get groupsArchive;

  /// No description provided for @groupsUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Bring back from archive'**
  String get groupsUnarchive;

  /// No description provided for @groupsArchivedNote.
  ///
  /// In en, this message translates to:
  /// **'This group is archived. Nothing can be changed.'**
  String get groupsArchivedNote;

  /// No description provided for @groupsLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get groupsLeave;

  /// No description provided for @groupsLeaveAsk.
  ///
  /// In en, this message translates to:
  /// **'Leave this group?'**
  String get groupsLeaveAsk;

  /// No description provided for @groupsLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see it any more. You need a code to come back.'**
  String get groupsLeaveBody;

  /// No description provided for @groupsReport.
  ///
  /// In en, this message translates to:
  /// **'Report group'**
  String get groupsReport;

  /// No description provided for @groupsErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This is no longer there.'**
  String get groupsErrorNotFound;

  /// No description provided for @groupsErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do that in this group.'**
  String get groupsErrorNotAllowed;

  /// No description provided for @groupsErrorName.
  ///
  /// In en, this message translates to:
  /// **'Someone in the group already has this name.'**
  String get groupsErrorName;

  /// No description provided for @groupsErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'The limit has been reached. Try again later.'**
  String get groupsErrorLimit;

  /// No description provided for @groupsErrorChanged.
  ///
  /// In en, this message translates to:
  /// **'Someone else just changed this trip. Here is the latest version.'**
  String get groupsErrorChanged;

  /// No description provided for @groupsErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be changed any more, or groups are switched off.'**
  String get groupsErrorClosed;

  /// No description provided for @groupsErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check what you entered and try again.'**
  String get groupsErrorInvalid;

  /// No description provided for @spendTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get spendTitle;

  /// No description provided for @spendGeneral.
  ///
  /// In en, this message translates to:
  /// **'General expenses'**
  String get spendGeneral;

  /// No description provided for @spendGeneralBody.
  ///
  /// In en, this message translates to:
  /// **'Costs that don\'t belong to one trip'**
  String get spendGeneralBody;

  /// No description provided for @spendAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an expense'**
  String get spendAdd;

  /// No description provided for @spendEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get spendEdit;

  /// No description provided for @spendEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get spendEmpty;

  /// No description provided for @spendEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add what someone paid, and Koooi works out who owes whom.'**
  String get spendEmptyBody;

  /// No description provided for @spendTotal.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get spendTotal;

  /// No description provided for @spendMyShare.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get spendMyShare;

  /// No description provided for @spendYouGet.
  ///
  /// In en, this message translates to:
  /// **'You get back {amount}'**
  String spendYouGet(String amount);

  /// No description provided for @spendYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String spendYouOwe(String amount);

  /// No description provided for @spendEven.
  ///
  /// In en, this message translates to:
  /// **'You are settled up'**
  String get spendEven;

  /// No description provided for @spendGets.
  ///
  /// In en, this message translates to:
  /// **'gets back {amount}'**
  String spendGets(String amount);

  /// No description provided for @spendOwes.
  ///
  /// In en, this message translates to:
  /// **'owes {amount}'**
  String spendOwes(String amount);

  /// No description provided for @spendIsEven.
  ///
  /// In en, this message translates to:
  /// **'settled up'**
  String get spendIsEven;

  /// No description provided for @spendBalances.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get spendBalances;

  /// No description provided for @spendPaidShare.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid}, share {share}'**
  String spendPaidShare(String paid, String share);

  /// No description provided for @spendPlan.
  ///
  /// In en, this message translates to:
  /// **'Who pays whom'**
  String get spendPlan;

  /// No description provided for @spendPlanWhy.
  ///
  /// In en, this message translates to:
  /// **'These are the fewest payments that settle everything, so you may pay someone you never borrowed from. They can change until all expenses are in.'**
  String get spendPlanWhy;

  /// No description provided for @spendPlanWhyLarge.
  ///
  /// In en, this message translates to:
  /// **'These payments settle everything. With this many people there may be a shorter way. They can change until all expenses are in.'**
  String get spendPlanWhyLarge;

  /// No description provided for @spendPays.
  ///
  /// In en, this message translates to:
  /// **'{from} pays {to}'**
  String spendPays(String from, String to);

  /// No description provided for @spendYouPay.
  ///
  /// In en, this message translates to:
  /// **'You pay {to}'**
  String spendYouPay(String to);

  /// No description provided for @spendPaysYou.
  ///
  /// In en, this message translates to:
  /// **'{from} pays you'**
  String spendPaysYou(String from);

  /// No description provided for @spendEachShare.
  ///
  /// In en, this message translates to:
  /// **'Each person\'s share'**
  String get spendEachShare;

  /// No description provided for @spendClose.
  ///
  /// In en, this message translates to:
  /// **'Close the expenses'**
  String get spendClose;

  /// No description provided for @spendCloseAsk.
  ///
  /// In en, this message translates to:
  /// **'Close these expenses?'**
  String get spendCloseAsk;

  /// No description provided for @spendClosePayments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody has to pay anything.} =1{One payment settles everything.} other{{count} payments settle everything.}}'**
  String spendClosePayments(int count);

  /// No description provided for @spendCloseBody.
  ///
  /// In en, this message translates to:
  /// **'After this nobody can add or change expenses. The organiser or an admin can reopen them.'**
  String get spendCloseBody;

  /// No description provided for @spendCloseBlocked.
  ///
  /// In en, this message translates to:
  /// **'First settle every disagreement and answer every payment that is waiting.'**
  String get spendCloseBlocked;

  /// No description provided for @spendReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen the expenses'**
  String get spendReopen;

  /// No description provided for @spendReopenBody.
  ///
  /// In en, this message translates to:
  /// **'Confirmed payments stay and count. Who pays whom is worked out again when you close.'**
  String get spendReopenBody;

  /// No description provided for @spendReopenReason.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get spendReopenReason;

  /// No description provided for @spendSettled.
  ///
  /// In en, this message translates to:
  /// **'Everyone is settled up.'**
  String get spendSettled;

  /// No description provided for @spendLeftGroup.
  ///
  /// In en, this message translates to:
  /// **'You left this group. You only see your own part.'**
  String get spendLeftGroup;

  /// No description provided for @spendPastTitle.
  ///
  /// In en, this message translates to:
  /// **'Money open in groups you left'**
  String get spendPastTitle;

  /// No description provided for @spendPlanKept.
  ///
  /// In en, this message translates to:
  /// **'These are the fewest payments that settle everything, so you may pay someone you never borrowed from.'**
  String get spendPlanKept;

  /// No description provided for @spendPlanKeptLarge.
  ///
  /// In en, this message translates to:
  /// **'These payments settle everything. With this many people there may be a shorter way.'**
  String get spendPlanKeptLarge;

  /// No description provided for @spendPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get spendPaid;

  /// No description provided for @spendPaidPart.
  ///
  /// In en, this message translates to:
  /// **'paid {amount}'**
  String spendPaidPart(String amount);

  /// No description provided for @spendPendingPart.
  ///
  /// In en, this message translates to:
  /// **'waiting {amount}'**
  String spendPendingPart(String amount);

  /// No description provided for @spendLeftPart.
  ///
  /// In en, this message translates to:
  /// **'left {amount}'**
  String spendLeftPart(String amount);

  /// No description provided for @spendRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to record a payment'**
  String get spendRecord;

  /// No description provided for @spendRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a payment'**
  String get spendRecordTitle;

  /// No description provided for @spendRecordWaits.
  ///
  /// In en, this message translates to:
  /// **'The person who receives it confirms it. Until then it doesn\'t count.'**
  String get spendRecordWaits;

  /// No description provided for @spendRecordCounts.
  ///
  /// In en, this message translates to:
  /// **'This counts straight away.'**
  String get spendRecordCounts;

  /// No description provided for @spendTooMuch.
  ///
  /// In en, this message translates to:
  /// **'At most {amount} is left to pay.'**
  String spendTooMuch(String amount);

  /// No description provided for @spendHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get spendHow;

  /// No description provided for @spendPayNote.
  ///
  /// In en, this message translates to:
  /// **'Note or reference (optional)'**
  String get spendPayNote;

  /// No description provided for @spendCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get spendCash;

  /// No description provided for @spendBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get spendBank;

  /// No description provided for @spendApp.
  ///
  /// In en, this message translates to:
  /// **'Payment app'**
  String get spendApp;

  /// No description provided for @spendOtherWay.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get spendOtherWay;

  /// No description provided for @spendRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded payments'**
  String get spendRecorded;

  /// No description provided for @spendStPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get spendStPending;

  /// No description provided for @spendStConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get spendStConfirmed;

  /// No description provided for @spendStDisputed.
  ///
  /// In en, this message translates to:
  /// **'Not received'**
  String get spendStDisputed;

  /// No description provided for @spendStCancelled.
  ///
  /// In en, this message translates to:
  /// **'Taken back'**
  String get spendStCancelled;

  /// No description provided for @spendStReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get spendStReversed;

  /// No description provided for @spendPaySays.
  ///
  /// In en, this message translates to:
  /// **'{name} says they paid you {amount}.'**
  String spendPaySays(String name, String amount);

  /// No description provided for @spendPaySaysTo.
  ///
  /// In en, this message translates to:
  /// **'Did {to} get {amount} from {from}?'**
  String spendPaySaysTo(String from, String amount, String to);

  /// No description provided for @spendPayAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get spendPayAnswer;

  /// No description provided for @spendPayGotIt.
  ///
  /// In en, this message translates to:
  /// **'Yes, it was received'**
  String get spendPayGotIt;

  /// No description provided for @spendPayNotGot.
  ///
  /// In en, this message translates to:
  /// **'No, not received'**
  String get spendPayNotGot;

  /// No description provided for @spendPayNotGotBody.
  ///
  /// In en, this message translates to:
  /// **'The payer sees your reason. You can still confirm it if the money arrives.'**
  String get spendPayNotGotBody;

  /// No description provided for @spendPayReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse the confirmation'**
  String get spendPayReverse;

  /// No description provided for @spendPayReverseBody.
  ///
  /// In en, this message translates to:
  /// **'The amount is owed again. Everyone sees the reason in the history.'**
  String get spendPayReverseBody;

  /// No description provided for @spendPayCancel.
  ///
  /// In en, this message translates to:
  /// **'Take it back'**
  String get spendPayCancel;

  /// No description provided for @spendPayReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String spendPayReason(String reason);

  /// No description provided for @spendHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get spendHistory;

  /// No description provided for @spendHistoryMore.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get spendHistoryMore;

  /// No description provided for @spendHiAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added'**
  String get spendHiAdded;

  /// No description provided for @spendHiChanged.
  ///
  /// In en, this message translates to:
  /// **'Expense changed'**
  String get spendHiChanged;

  /// No description provided for @spendHiDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get spendHiDeleted;

  /// No description provided for @spendHiFlag.
  ///
  /// In en, this message translates to:
  /// **'Disagreement raised'**
  String get spendHiFlag;

  /// No description provided for @spendHiFlagDone.
  ///
  /// In en, this message translates to:
  /// **'Disagreement settled'**
  String get spendHiFlagDone;

  /// No description provided for @spendHiClosed.
  ///
  /// In en, this message translates to:
  /// **'Expenses closed'**
  String get spendHiClosed;

  /// No description provided for @spendHiReopened.
  ///
  /// In en, this message translates to:
  /// **'Expenses reopened'**
  String get spendHiReopened;

  /// No description provided for @spendHiPayRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get spendHiPayRecorded;

  /// No description provided for @spendHiPayConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get spendHiPayConfirmed;

  /// No description provided for @spendHiPayDisputed.
  ///
  /// In en, this message translates to:
  /// **'Payment not received'**
  String get spendHiPayDisputed;

  /// No description provided for @spendHiPayCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment taken back'**
  String get spendHiPayCancelled;

  /// No description provided for @spendHiPayReversed.
  ///
  /// In en, this message translates to:
  /// **'Confirmation reversed'**
  String get spendHiPayReversed;

  /// No description provided for @spendMeet.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get spendMeet;

  /// No description provided for @spendMeetField.
  ///
  /// In en, this message translates to:
  /// **'Meeting point (optional)'**
  String get spendMeetField;

  /// No description provided for @spendMeetHint.
  ///
  /// In en, this message translates to:
  /// **'Only this group sees it.'**
  String get spendMeetHint;

  /// No description provided for @spendComing.
  ///
  /// In en, this message translates to:
  /// **'Who is coming'**
  String get spendComing;

  /// No description provided for @spendComingYou.
  ///
  /// In en, this message translates to:
  /// **'Are you coming?'**
  String get spendComingYou;

  /// No description provided for @spendGoing.
  ///
  /// In en, this message translates to:
  /// **'Coming'**
  String get spendGoing;

  /// No description provided for @spendMaybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get spendMaybe;

  /// No description provided for @spendDeclined.
  ///
  /// In en, this message translates to:
  /// **'Not coming'**
  String get spendDeclined;

  /// No description provided for @spendNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer yet'**
  String get spendNoAnswer;

  /// No description provided for @spendAnswerFor.
  ///
  /// In en, this message translates to:
  /// **'Answer for friends without an account'**
  String get spendAnswerFor;

  /// No description provided for @spendBring.
  ///
  /// In en, this message translates to:
  /// **'What to bring'**
  String get spendBring;

  /// No description provided for @spendBringAdd.
  ///
  /// In en, this message translates to:
  /// **'Add something to bring'**
  String get spendBringAdd;

  /// No description provided for @spendBringWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get spendBringWhat;

  /// No description provided for @spendBringWho.
  ///
  /// In en, this message translates to:
  /// **'Who brings it?'**
  String get spendBringWho;

  /// No description provided for @spendBringNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get spendBringNobody;

  /// No description provided for @spendSplitSave.
  ///
  /// In en, this message translates to:
  /// **'Save this split'**
  String get spendSplitSave;

  /// No description provided for @spendSplitName.
  ///
  /// In en, this message translates to:
  /// **'Name, like “boat owner double”'**
  String get spendSplitName;

  /// No description provided for @spendSplitSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved splits'**
  String get spendSplitSaved;

  /// No description provided for @spendSplitDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved split “{name}”?'**
  String spendSplitDelete(String name);

  /// No description provided for @spendSplitDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Expenses already added don\'t change.'**
  String get spendSplitDeleteBody;

  /// No description provided for @spendSearch.
  ///
  /// In en, this message translates to:
  /// **'Search expenses'**
  String get spendSearch;

  /// No description provided for @spendSearchNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get spendSearchNone;

  /// No description provided for @spendExport.
  ///
  /// In en, this message translates to:
  /// **'Export as a spreadsheet'**
  String get spendExport;

  /// No description provided for @spendList.
  ///
  /// In en, this message translates to:
  /// **'All expenses'**
  String get spendList;

  /// No description provided for @spendNewest.
  ///
  /// In en, this message translates to:
  /// **'Showing the newest {count} expenses. Balances include all of them.'**
  String spendNewest(int count);

  /// No description provided for @spendPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by {names}'**
  String spendPaidBy(String names);

  /// No description provided for @spendBackTo.
  ///
  /// In en, this message translates to:
  /// **'Money back to {names}'**
  String spendBackTo(String names);

  /// No description provided for @spendOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. This is the last copy on your phone.'**
  String get spendOffline;

  /// No description provided for @spendClosed.
  ///
  /// In en, this message translates to:
  /// **'These expenses are closed.'**
  String get spendClosed;

  /// No description provided for @spendWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get spendWaiting;

  /// No description provided for @spendWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. Not in the balances yet.'**
  String get spendWaitingBody;

  /// No description provided for @spendRefused.
  ///
  /// In en, this message translates to:
  /// **'Not added: {reason}'**
  String spendRefused(String reason);

  /// No description provided for @spendKept.
  ///
  /// In en, this message translates to:
  /// **'No connection. Saved on this phone and sent later.'**
  String get spendKept;

  /// No description provided for @spendKindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get spendKindExpense;

  /// No description provided for @spendKindRefund.
  ///
  /// In en, this message translates to:
  /// **'Money back'**
  String get spendKindRefund;

  /// No description provided for @spendWhat.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get spendWhat;

  /// No description provided for @spendWhatNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say what it was for.'**
  String get spendWhatNeeded;

  /// No description provided for @spendAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String spendAmount(String currency);

  /// No description provided for @spendAmountBad.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like {example}.'**
  String spendAmountBad(String example);

  /// No description provided for @spendDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get spendDate;

  /// No description provided for @spendCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get spendCategory;

  /// No description provided for @spendCatBoat.
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get spendCatBoat;

  /// No description provided for @spendCatFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get spendCatFuel;

  /// No description provided for @spendCatBait.
  ///
  /// In en, this message translates to:
  /// **'Bait'**
  String get spendCatBait;

  /// No description provided for @spendCatTackle.
  ///
  /// In en, this message translates to:
  /// **'Tackle'**
  String get spendCatTackle;

  /// No description provided for @spendCatFood.
  ///
  /// In en, this message translates to:
  /// **'Food and drink'**
  String get spendCatFood;

  /// No description provided for @spendCatIce.
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get spendCatIce;

  /// No description provided for @spendCatTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get spendCatTransport;

  /// No description provided for @spendCatStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get spendCatStay;

  /// No description provided for @spendCatPermits.
  ///
  /// In en, this message translates to:
  /// **'Permits'**
  String get spendCatPermits;

  /// No description provided for @spendCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get spendCatOther;

  /// No description provided for @spendWhoPaid.
  ///
  /// In en, this message translates to:
  /// **'Who paid'**
  String get spendWhoPaid;

  /// No description provided for @spendWhoGot.
  ///
  /// In en, this message translates to:
  /// **'Who got the money back'**
  String get spendWhoGot;

  /// No description provided for @spendSeveral.
  ///
  /// In en, this message translates to:
  /// **'Several people'**
  String get spendSeveral;

  /// No description provided for @spendPayersBad.
  ///
  /// In en, this message translates to:
  /// **'What people paid must add up to the amount.'**
  String get spendPayersBad;

  /// No description provided for @spendSplit.
  ///
  /// In en, this message translates to:
  /// **'How to share it'**
  String get spendSplit;

  /// No description provided for @spendEqual.
  ///
  /// In en, this message translates to:
  /// **'Equally'**
  String get spendEqual;

  /// No description provided for @spendExact.
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get spendExact;

  /// No description provided for @spendPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get spendPercent;

  /// No description provided for @spendShares.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get spendShares;

  /// No description provided for @spendSplitBadExact.
  ///
  /// In en, this message translates to:
  /// **'The amounts must add up to the total. Left: {amount}'**
  String spendSplitBadExact(String amount);

  /// No description provided for @spendSplitBadPercent.
  ///
  /// In en, this message translates to:
  /// **'The percentages must add up to 100.'**
  String get spendSplitBadPercent;

  /// No description provided for @spendSplitBadShares.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of parts for each person.'**
  String get spendSplitBadShares;

  /// No description provided for @spendNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get spendNote;

  /// No description provided for @spendAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String spendAddedBy(String name);

  /// No description provided for @spendDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get spendDeleteAsk;

  /// No description provided for @spendDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The balances change for everyone it includes.'**
  String get spendDeleteBody;

  /// No description provided for @spendFlag.
  ///
  /// In en, this message translates to:
  /// **'This is not right'**
  String get spendFlag;

  /// No description provided for @spendFlagBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone will see your reason. The expenses can\'t be closed until it is settled.'**
  String get spendFlagBody;

  /// No description provided for @spendFlagReason.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get spendFlagReason;

  /// No description provided for @spendFlagSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get spendFlagSend;

  /// No description provided for @spendFlagBy.
  ///
  /// In en, this message translates to:
  /// **'{name} disagrees: {reason}'**
  String spendFlagBy(String name, String reason);

  /// No description provided for @spendFlagged.
  ///
  /// In en, this message translates to:
  /// **'Someone disagrees'**
  String get spendFlagged;

  /// No description provided for @spendFlagTakeBack.
  ///
  /// In en, this message translates to:
  /// **'It\'s fine now'**
  String get spendFlagTakeBack;

  /// No description provided for @spendFlagSettle.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get spendFlagSettle;

  /// No description provided for @spendFlagSettleReason.
  ///
  /// In en, this message translates to:
  /// **'How was it settled?'**
  String get spendFlagSettleReason;

  /// No description provided for @spendReasonShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 3 characters.'**
  String get spendReasonShort;

  /// No description provided for @spendLeaveOpen.
  ///
  /// In en, this message translates to:
  /// **'You still have money to settle in this group.'**
  String get spendLeaveOpen;

  /// No description provided for @spendTripLeft.
  ///
  /// In en, this message translates to:
  /// **'This person has expenses on the trip and can\'t be taken off it.'**
  String get spendTripLeft;

  /// No description provided for @spendErrorChanged.
  ///
  /// In en, this message translates to:
  /// **'Someone else just changed this. Here is the latest version.'**
  String get spendErrorChanged;

  /// No description provided for @spendNoCard.
  ///
  /// In en, this message translates to:
  /// **'Koooi only keeps the count. Pay each other outside the app.'**
  String get spendNoCard;

  /// No description provided for @gearTitle.
  ///
  /// In en, this message translates to:
  /// **'My gear'**
  String get gearTitle;

  /// No description provided for @gearTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tackle, line and upkeep'**
  String get gearTileSubtitle;

  /// No description provided for @gearTabGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get gearTabGear;

  /// No description provided for @gearTabUpkeep.
  ///
  /// In en, this message translates to:
  /// **'Upkeep'**
  String get gearTabUpkeep;

  /// No description provided for @gearBoxCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{My tackle box · 1 item} other{My tackle box · {count} items}}'**
  String gearBoxCount(int count);

  /// No description provided for @gearScan.
  ///
  /// In en, this message translates to:
  /// **'Scan gear'**
  String get gearScan;

  /// No description provided for @gearAdd.
  ///
  /// In en, this message translates to:
  /// **'Add gear'**
  String get gearAdd;

  /// No description provided for @gearEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your tackle box is empty'**
  String get gearEmptyTitle;

  /// No description provided for @gearEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a reel, rod or lure to keep track of its line and upkeep.'**
  String get gearEmptyBody;

  /// No description provided for @gearUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Keeping a gear list needs an account and a connection.'**
  String get gearUnavailable;

  /// No description provided for @gearLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your gear. Pull down to try again.'**
  String get gearLoadFailed;

  /// No description provided for @gearCatReel.
  ///
  /// In en, this message translates to:
  /// **'Reels'**
  String get gearCatReel;

  /// No description provided for @gearCatRod.
  ///
  /// In en, this message translates to:
  /// **'Rods'**
  String get gearCatRod;

  /// No description provided for @gearCatLure.
  ///
  /// In en, this message translates to:
  /// **'Lures'**
  String get gearCatLure;

  /// No description provided for @gearCatLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get gearCatLine;

  /// No description provided for @gearCatHook.
  ///
  /// In en, this message translates to:
  /// **'Hooks'**
  String get gearCatHook;

  /// No description provided for @gearCatNet.
  ///
  /// In en, this message translates to:
  /// **'Nets'**
  String get gearCatNet;

  /// No description provided for @gearCatBoat.
  ///
  /// In en, this message translates to:
  /// **'Boats'**
  String get gearCatBoat;

  /// No description provided for @gearCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get gearCatOther;

  /// No description provided for @gearOneReel.
  ///
  /// In en, this message translates to:
  /// **'Reel'**
  String get gearOneReel;

  /// No description provided for @gearOneRod.
  ///
  /// In en, this message translates to:
  /// **'Rod'**
  String get gearOneRod;

  /// No description provided for @gearOneLure.
  ///
  /// In en, this message translates to:
  /// **'Lure'**
  String get gearOneLure;

  /// No description provided for @gearOneLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get gearOneLine;

  /// No description provided for @gearOneHook.
  ///
  /// In en, this message translates to:
  /// **'Hooks'**
  String get gearOneHook;

  /// No description provided for @gearOneNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get gearOneNet;

  /// No description provided for @gearOneBoat.
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get gearOneBoat;

  /// No description provided for @gearOneOther.
  ///
  /// In en, this message translates to:
  /// **'Other gear'**
  String get gearOneOther;

  /// No description provided for @gearStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get gearStatusOverdue;

  /// No description provided for @gearStatusSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get gearStatusSoon;

  /// No description provided for @gearStatusOk.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get gearStatusOk;

  /// No description provided for @gearLineOverdue.
  ///
  /// In en, this message translates to:
  /// **'Replace line'**
  String get gearLineOverdue;

  /// No description provided for @gearLineSoon.
  ///
  /// In en, this message translates to:
  /// **'Line due soon'**
  String get gearLineSoon;

  /// No description provided for @gearLineOk.
  ///
  /// In en, this message translates to:
  /// **'Line OK'**
  String get gearLineOk;

  /// No description provided for @gearName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get gearName;

  /// No description provided for @gearCategory.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get gearCategory;

  /// No description provided for @gearBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get gearBrand;

  /// No description provided for @gearModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get gearModel;

  /// No description provided for @gearSeries.
  ///
  /// In en, this message translates to:
  /// **'Size / series'**
  String get gearSeries;

  /// No description provided for @gearPurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get gearPurchased;

  /// No description provided for @gearPricePaid.
  ///
  /// In en, this message translates to:
  /// **'Price paid'**
  String get gearPricePaid;

  /// No description provided for @gearNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get gearNotes;

  /// No description provided for @gearSpecs.
  ///
  /// In en, this message translates to:
  /// **'Specs'**
  String get gearSpecs;

  /// No description provided for @gearAddSpec.
  ///
  /// In en, this message translates to:
  /// **'Add spec'**
  String get gearAddSpec;

  /// No description provided for @gearSpecName.
  ///
  /// In en, this message translates to:
  /// **'Spec'**
  String get gearSpecName;

  /// No description provided for @gearSpecValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get gearSpecValue;

  /// No description provided for @gearSpecRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get gearSpecRemove;

  /// No description provided for @specGearRatio.
  ///
  /// In en, this message translates to:
  /// **'Gear ratio'**
  String get specGearRatio;

  /// No description provided for @specLineCapacity.
  ///
  /// In en, this message translates to:
  /// **'Line capacity'**
  String get specLineCapacity;

  /// No description provided for @specLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get specLength;

  /// No description provided for @specPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get specPower;

  /// No description provided for @specAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get specAction;

  /// No description provided for @specWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get specWeight;

  /// No description provided for @specBearings.
  ///
  /// In en, this message translates to:
  /// **'Bearings'**
  String get specBearings;

  /// No description provided for @specMaxDrag.
  ///
  /// In en, this message translates to:
  /// **'Max drag'**
  String get specMaxDrag;

  /// No description provided for @specLureWeight.
  ///
  /// In en, this message translates to:
  /// **'Lure weight'**
  String get specLureWeight;

  /// No description provided for @specLineStrength.
  ///
  /// In en, this message translates to:
  /// **'Line strength'**
  String get specLineStrength;

  /// No description provided for @gearCurrentLine.
  ///
  /// In en, this message translates to:
  /// **'Current line'**
  String get gearCurrentLine;

  /// No description provided for @gearChangedToday.
  ///
  /// In en, this message translates to:
  /// **'Changed today'**
  String get gearChangedToday;

  /// No description provided for @gearSpooled.
  ///
  /// In en, this message translates to:
  /// **'Spooled'**
  String get gearSpooled;

  /// No description provided for @gearLineHealth.
  ///
  /// In en, this message translates to:
  /// **'Line health'**
  String get gearLineHealth;

  /// No description provided for @gearLineUsed.
  ///
  /// In en, this message translates to:
  /// **'{pct}% used'**
  String gearLineUsed(int pct);

  /// No description provided for @gearLineSessions.
  ///
  /// In en, this message translates to:
  /// **'{sessions} sessions since the last change · replace every {months} months or {interval} sessions'**
  String gearLineSessions(int sessions, int months, int interval);

  /// No description provided for @gearNoLine.
  ///
  /// In en, this message translates to:
  /// **'No line logged yet'**
  String get gearNoLine;

  /// No description provided for @gearLogLine.
  ///
  /// In en, this message translates to:
  /// **'Log line'**
  String get gearLogLine;

  /// No description provided for @gearLineSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'New line on {name}'**
  String gearLineSheetTitle(String name);

  /// No description provided for @gearLineType.
  ///
  /// In en, this message translates to:
  /// **'Line type'**
  String get gearLineType;

  /// No description provided for @gearLineBrand.
  ///
  /// In en, this message translates to:
  /// **'Line brand'**
  String get gearLineBrand;

  /// No description provided for @gearLineStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength (lb)'**
  String get gearLineStrength;

  /// No description provided for @gearSpoolDate.
  ///
  /// In en, this message translates to:
  /// **'Spooled on'**
  String get gearSpoolDate;

  /// No description provided for @lineTypeBraid.
  ///
  /// In en, this message translates to:
  /// **'Braid'**
  String get lineTypeBraid;

  /// No description provided for @lineTypeMono.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get lineTypeMono;

  /// No description provided for @lineTypeFluoro.
  ///
  /// In en, this message translates to:
  /// **'Fluorocarbon'**
  String get lineTypeFluoro;

  /// No description provided for @gearUpkeepCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No upkeep tasks} =1{1 upkeep task} other{{count} upkeep tasks}}'**
  String gearUpkeepCount(int count);

  /// No description provided for @gearAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add upkeep task'**
  String get gearAddTask;

  /// No description provided for @gearTaskName.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get gearTaskName;

  /// No description provided for @gearTaskHint.
  ///
  /// In en, this message translates to:
  /// **'For example: clean and grease'**
  String get gearTaskHint;

  /// No description provided for @gearEveryDays.
  ///
  /// In en, this message translates to:
  /// **'Every how many days'**
  String get gearEveryDays;

  /// No description provided for @gearEverySessions.
  ///
  /// In en, this message translates to:
  /// **'Every how many trips'**
  String get gearEverySessions;

  /// No description provided for @gearTaskNeedsName.
  ///
  /// In en, this message translates to:
  /// **'Name the task.'**
  String get gearTaskNeedsName;

  /// No description provided for @gearTaskNeedsInterval.
  ///
  /// In en, this message translates to:
  /// **'Set days, trips or both.'**
  String get gearTaskNeedsInterval;

  /// No description provided for @gearFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get gearFilterAll;

  /// No description provided for @gearFilterOk.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get gearFilterOk;

  /// No description provided for @gearDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get gearDueToday;

  /// No description provided for @gearDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String gearDueInDays(int count);

  /// No description provided for @gearOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day late} other{{count} days late}}'**
  String gearOverdueDays(int count);

  /// No description provided for @gearTripsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Due now} =1{1 trip left} other{{count} trips left}}'**
  String gearTripsLeft(int count);

  /// No description provided for @gearEveryDaysText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String gearEveryDaysText(int count);

  /// No description provided for @gearEveryTripsText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{every trip} other{every {count} trips}}'**
  String gearEveryTripsText(int count);

  /// No description provided for @gearLastDone.
  ///
  /// In en, this message translates to:
  /// **'Last done {date}'**
  String gearLastDone(String date);

  /// No description provided for @gearNeverDone.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get gearNeverDone;

  /// No description provided for @gearTripsDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip since} other{{count} trips since}}'**
  String gearTripsDone(int count);

  /// No description provided for @gearReplaceLine.
  ///
  /// In en, this message translates to:
  /// **'Replace fishing line'**
  String get gearReplaceLine;

  /// No description provided for @gearMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get gearMarkDone;

  /// No description provided for @gearUpkeepEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No upkeep yet'**
  String get gearUpkeepEmptyTitle;

  /// No description provided for @gearUpkeepEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open a gear item and add a task, like cleaning a reel every 3 months.'**
  String get gearUpkeepEmptyBody;

  /// No description provided for @gearScanHint.
  ///
  /// In en, this message translates to:
  /// **'Centre your gear in the frame'**
  String get gearScanHint;

  /// No description provided for @gearScanLabel.
  ///
  /// In en, this message translates to:
  /// **'Point at the reel, rod or its box'**
  String get gearScanLabel;

  /// No description provided for @gearScanTake.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get gearScanTake;

  /// No description provided for @gearScanGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get gearScanGallery;

  /// No description provided for @gearAnalysing.
  ///
  /// In en, this message translates to:
  /// **'Identifying your gear…'**
  String get gearAnalysing;

  /// No description provided for @gearAnalysingSub.
  ///
  /// In en, this message translates to:
  /// **'Reading the label'**
  String get gearAnalysingSub;

  /// No description provided for @gearReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review and save'**
  String get gearReviewTitle;

  /// No description provided for @gearAiIdentified.
  ///
  /// In en, this message translates to:
  /// **'AI identified'**
  String get gearAiIdentified;

  /// No description provided for @gearAiFilled.
  ///
  /// In en, this message translates to:
  /// **'Filled in by AI: check and edit'**
  String get gearAiFilled;

  /// No description provided for @gearAiMark.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get gearAiMark;

  /// No description provided for @gearFillYourself.
  ///
  /// In en, this message translates to:
  /// **'Fill in yourself'**
  String get gearFillYourself;

  /// No description provided for @gearConfidence.
  ///
  /// In en, this message translates to:
  /// **'{pct}% sure'**
  String gearConfidence(int pct);

  /// No description provided for @gearScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get gearScanAgain;

  /// No description provided for @gearSaveToList.
  ///
  /// In en, this message translates to:
  /// **'Save to my gear'**
  String get gearSaveToList;

  /// No description provided for @gearScanOff.
  ///
  /// In en, this message translates to:
  /// **'Gear scan is not available right now. Add the details yourself.'**
  String get gearScanOff;

  /// No description provided for @gearScanQuota.
  ///
  /// In en, this message translates to:
  /// **'You have used today\'s scans. Try again tomorrow.'**
  String get gearScanQuota;

  /// No description provided for @gearScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the gear. Try a clearer photo or add it yourself.'**
  String get gearScanFailed;

  /// No description provided for @gearScanNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing readable found. Fill in the details yourself.'**
  String get gearScanNothing;

  /// No description provided for @gearFormNew.
  ///
  /// In en, this message translates to:
  /// **'Add gear'**
  String get gearFormNew;

  /// No description provided for @gearFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit gear'**
  String get gearFormEdit;

  /// No description provided for @gearNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get gearNameRequired;

  /// No description provided for @gearPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the price as a number.'**
  String get gearPriceInvalid;

  /// No description provided for @gearEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get gearEdit;

  /// No description provided for @gearDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete gear'**
  String get gearDelete;

  /// No description provided for @gearDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Its line history and upkeep go too.'**
  String gearDeleteConfirm(String name);

  /// No description provided for @gearSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get gearSaveFailed;

  /// No description provided for @gearPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get gearPickDate;

  /// No description provided for @tripShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share this trip'**
  String get tripShareTitle;

  /// No description provided for @tripShareCommunity.
  ///
  /// In en, this message translates to:
  /// **'Post to Community'**
  String get tripShareCommunity;

  /// No description provided for @tripShareApps.
  ///
  /// In en, this message translates to:
  /// **'Share with photos'**
  String get tripShareApps;

  /// No description provided for @tripShareIntro.
  ///
  /// In en, this message translates to:
  /// **'Community posts are text only for now. Share with photos sends them through another app, such as WhatsApp. Your route is never included.'**
  String get tripShareIntro;

  /// No description provided for @tripShareNote.
  ///
  /// In en, this message translates to:
  /// **'Only this text and the district are posted. Your route, photos and exact position stay on this phone.'**
  String get tripShareNote;

  /// No description provided for @tripShareText.
  ///
  /// In en, this message translates to:
  /// **'My fishing trip: {duration} h, {distance}, catches: {catches}.'**
  String tripShareText(String duration, String distance, String catches);

  /// No description provided for @tripLast.
  ///
  /// In en, this message translates to:
  /// **'Your last trip'**
  String get tripLast;

  /// No description provided for @tripAll.
  ///
  /// In en, this message translates to:
  /// **'All trips'**
  String get tripAll;

  /// No description provided for @tripInterrupted.
  ///
  /// In en, this message translates to:
  /// **'This trip was not ended'**
  String get tripInterrupted;

  /// No description provided for @tripInterruptedBody.
  ///
  /// In en, this message translates to:
  /// **'Koooi was closed while it was recording. Everything recorded until then is safe. Carry on, or save the trip as finished.'**
  String get tripInterruptedBody;

  /// No description provided for @tripResume.
  ///
  /// In en, this message translates to:
  /// **'Carry on recording'**
  String get tripResume;

  /// No description provided for @tripFinish.
  ///
  /// In en, this message translates to:
  /// **'Save as finished'**
  String get tripFinish;

  /// No description provided for @tripGpsWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak GPS, not recording yet'**
  String get tripGpsWeak;

  /// No description provided for @seaTitle.
  ///
  /// In en, this message translates to:
  /// **'Waves and swell'**
  String get seaTitle;

  /// No description provided for @waveHeight.
  ///
  /// In en, this message translates to:
  /// **'Wave height'**
  String get waveHeight;

  /// No description provided for @forecastElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Your position isn\'t available. These readings are for {place}.'**
  String forecastElsewhere(String place);

  /// No description provided for @forecastFor.
  ///
  /// In en, this message translates to:
  /// **'Forecast for {place}'**
  String forecastFor(String place);

  /// No description provided for @forecastNear.
  ///
  /// In en, this message translates to:
  /// **'Forecast near {place}'**
  String forecastNear(String place);

  /// No description provided for @placeDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get placeDubai;

  /// No description provided for @placeKochi.
  ///
  /// In en, this message translates to:
  /// **'Kochi'**
  String get placeKochi;

  /// No description provided for @videoCreate.
  ///
  /// In en, this message translates to:
  /// **'Create video story'**
  String get videoCreate;

  /// No description provided for @videoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video story'**
  String get videoTitle;

  /// No description provided for @videoTripTitle.
  ///
  /// In en, this message translates to:
  /// **'My fishing trip'**
  String get videoTripTitle;

  /// No description provided for @videoMadeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with Koooi'**
  String get videoMadeWith;

  /// No description provided for @videoLoadingMap.
  ///
  /// In en, this message translates to:
  /// **'Loading the map for your route…'**
  String get videoLoadingMap;

  /// No description provided for @videoNoMap.
  ///
  /// In en, this message translates to:
  /// **'The map for your route could not be loaded. Connect to the internet and try again. Your trip is safe on this phone.'**
  String get videoNoMap;

  /// No description provided for @videoRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get videoRetry;

  /// No description provided for @videoTooShort.
  ///
  /// In en, this message translates to:
  /// **'This trip is too short for a video. The area around the start and end is always left out.'**
  String get videoTooShort;

  /// No description provided for @videoLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get videoLength;

  /// No description provided for @videoPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos in the video'**
  String get videoPhotos;

  /// No description provided for @videoPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The video is made on this phone and only shared when you share it. It shows the shape of your route, the coastline and the times of your photos, so people may recognise the area. The first and last 300 m, place names and coordinates are left out.'**
  String get videoPrivacy;

  /// No description provided for @videoMake.
  ///
  /// In en, this message translates to:
  /// **'Make and share video'**
  String get videoMake;

  /// No description provided for @videoShareAgain.
  ///
  /// In en, this message translates to:
  /// **'Share video'**
  String get videoShareAgain;

  /// No description provided for @videoFailed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be made. Check that the phone has free space and try again.'**
  String get videoFailed;

  /// No description provided for @videoPreview.
  ///
  /// In en, this message translates to:
  /// **'Video preview. Tap to play or pause.'**
  String get videoPreview;

  /// No description provided for @videoSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String videoSeconds(String seconds);

  /// No description provided for @videoPhotosFit.
  ///
  /// In en, this message translates to:
  /// **'Tap a photo to leave it out. This length has room for {count}, catches first, spread over the trip.'**
  String videoPhotosFit(String count);

  /// No description provided for @videoMaking.
  ///
  /// In en, this message translates to:
  /// **'Making your video: {percent}. Keep Koooi open.'**
  String videoMaking(String percent);

  /// No description provided for @pushOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pushOpen;

  /// No description provided for @inboxUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread notification} other{{count} unread notifications}}'**
  String inboxUnread(int count);

  /// No description provided for @inboxTideWindow.
  ///
  /// In en, this message translates to:
  /// **'Good fishing window tomorrow, {start} to {end}: the tide turns while wind and swell stay calm.'**
  String inboxTideWindow(String start, String end);

  /// No description provided for @inboxGearLine.
  ///
  /// In en, this message translates to:
  /// **'Line on {gear}'**
  String inboxGearLine(String gear);

  /// No description provided for @inboxGearDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 gear task needs attention: {names}} other{{count} gear tasks need attention: {names}}}'**
  String inboxGearDue(int count, String names);

  /// No description provided for @inboxEventTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{club} has an event tomorrow at {time}.'**
  String inboxEventTomorrow(String club, String time);

  /// No description provided for @inboxEventTomorrowAny.
  ///
  /// In en, this message translates to:
  /// **'A club event starts tomorrow.'**
  String get inboxEventTomorrowAny;

  /// No description provided for @inboxAdvisoryDanger.
  ///
  /// In en, this message translates to:
  /// **'Safety warning: {title}'**
  String inboxAdvisoryDanger(String title);

  /// No description provided for @inboxAdvisoryCaution.
  ///
  /// In en, this message translates to:
  /// **'Safety notice: {title}'**
  String inboxAdvisoryCaution(String title);

  /// No description provided for @inboxPushNote.
  ///
  /// In en, this message translates to:
  /// **'These switches also decide what reaches this phone as a notification.'**
  String get inboxPushNote;

  /// No description provided for @inboxPrefTides.
  ///
  /// In en, this message translates to:
  /// **'Good fishing windows (the evening before)'**
  String get inboxPrefTides;

  /// No description provided for @inboxPrefGear.
  ///
  /// In en, this message translates to:
  /// **'Gear upkeep that is due'**
  String get inboxPrefGear;

  /// No description provided for @inboxPrefClubs.
  ///
  /// In en, this message translates to:
  /// **'Club events (the day before)'**
  String get inboxPrefClubs;

  /// No description provided for @inboxPrefAdvisories.
  ///
  /// In en, this message translates to:
  /// **'Safety notices for my area'**
  String get inboxPrefAdvisories;

  /// No description provided for @diaryCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get diaryCollection;

  /// No description provided for @collectionProgress.
  ///
  /// In en, this message translates to:
  /// **'{caught} of {total} fish caught'**
  String collectionProgress(int caught, int total);

  /// No description provided for @collectionEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Everywhere'**
  String get collectionEverywhere;

  /// No description provided for @collectionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get collectionAll;

  /// No description provided for @collectionCaught.
  ///
  /// In en, this message translates to:
  /// **'Caught'**
  String get collectionCaught;

  /// No description provided for @collectionNotCaught.
  ///
  /// In en, this message translates to:
  /// **'Not caught yet'**
  String get collectionNotCaught;

  /// No description provided for @collectionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search fish'**
  String get collectionSearch;

  /// No description provided for @collectionNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No fish match.'**
  String get collectionNoMatch;

  /// No description provided for @collectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 catch} other{{count} catches}}'**
  String collectionCount(int count);

  /// No description provided for @collectionNoPlace.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 catch has no place, so it counts only under Everywhere.} other{{count} catches have no place, so they count only under Everywhere.}}'**
  String collectionNoPlace(int count);

  /// No description provided for @collectionFirst.
  ///
  /// In en, this message translates to:
  /// **'First catch'**
  String get collectionFirst;

  /// No description provided for @collectionLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest catch'**
  String get collectionLatest;

  /// No description provided for @collectionLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get collectionLongest;

  /// No description provided for @collectionHeaviest.
  ///
  /// In en, this message translates to:
  /// **'Heaviest'**
  String get collectionHeaviest;

  /// No description provided for @collectionLivesIn.
  ///
  /// In en, this message translates to:
  /// **'Lives in'**
  String get collectionLivesIn;

  /// No description provided for @collectionRelease.
  ///
  /// In en, this message translates to:
  /// **'This fish is under pressure. Please release it.'**
  String get collectionRelease;

  /// No description provided for @collectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline. This is your collection from the last time it loaded.'**
  String get collectionSaved;

  /// No description provided for @collectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your collection'**
  String get collectionFailed;

  /// No description provided for @collectionFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get collectionFailedBody;

  /// No description provided for @collectionSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start your fish collection'**
  String get collectionSignIn;

  /// No description provided for @collectionSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Every kind of fish you catch fills a card. Only you can see it.'**
  String get collectionSignInBody;

  /// No description provided for @recordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal records'**
  String get recordsTitle;

  /// No description provided for @recordsOwn.
  ///
  /// In en, this message translates to:
  /// **'From the sizes you entered yourself.'**
  String get recordsOwn;

  /// No description provided for @recordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a length or weight when you log a fish, and your records appear here.'**
  String get recordsEmpty;

  /// No description provided for @recordsWaiting.
  ///
  /// In en, this message translates to:
  /// **'A new catch of this fish is waiting to sync.'**
  String get recordsWaiting;

  /// No description provided for @recordsSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline. These are your records from the last time they loaded.'**
  String get recordsSaved;

  /// No description provided for @recordsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your records.'**
  String get recordsFailed;

  /// No description provided for @recordsNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'This catch isn\'t on this phone yet. Sync your diary to see it.'**
  String get recordsNotOnPhone;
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
