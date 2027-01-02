// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Koooi';

  @override
  String get tabToday => 'Today';

  @override
  String get tabMap => 'Map';

  @override
  String get tabLogCatch => 'Log catch';

  @override
  String get tabCommunity => 'Community';

  @override
  String get tabShops => 'Shops';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonBody => 'This part of Koooi is being built.';

  @override
  String get language => 'Language';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageArabic => 'العربية';

  @override
  String get account => 'Account';

  @override
  String get accountTitle => 'Your account';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInIntro =>
      'We will email you a code. New to Koooi? The same code creates your account.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get sendCode => 'Send code';

  @override
  String codeSentTo(String email) {
    return 'We sent a code to $email. It expires in one hour.';
  }

  @override
  String get codeLabel => 'Code';

  @override
  String get verifyCode => 'Sign in';

  @override
  String get useDifferentEmail => 'Use a different email';

  @override
  String get signInUnavailable =>
      'Sign-in is not available yet. We are still setting up accounts.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get signInOr => 'or';

  @override
  String get errorGoogle => 'Google sign-in did not finish. Please try again.';

  @override
  String get setupTitle => 'Set up your profile';

  @override
  String get setupIntro =>
      'Tell us a little about you. You can change this later.';

  @override
  String get displayName => 'Display name';

  @override
  String get homeLocation => 'Home location';

  @override
  String get homeFromHere => 'From your current location. Tap to change it.';

  @override
  String get homePrivacy =>
      'Any town in the world. Only the town is saved, never your exact position.';

  @override
  String get homeUseHere => 'Use my current location';

  @override
  String get homeSearch => 'Search for a town or city';

  @override
  String get homeSearchHint => 'Town, city or area';

  @override
  String get homeSearchNone =>
      'No places found. Check the spelling or try a nearby city.';

  @override
  String get homeSearchFailed =>
      'Search isn\'t working right now. Please try again.';

  @override
  String get homeLocationOff =>
      'Location is off for Koooi. Turn it on in your phone\'s settings, or search below.';

  @override
  String get homeHereFailed =>
      'We couldn\'t find the town you are in. Search for it below.';

  @override
  String get homeOpenSettings => 'Open settings';

  @override
  String get appLanguage => 'App language';

  @override
  String get acceptTerms => 'I accept the terms of use and the privacy notice.';

  @override
  String get confirmAdult => 'I confirm I am 18 or older.';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved.';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get profilePrivate => 'Your profile is private. Only you can see it.';

  @override
  String get welcomeHeadline => 'Fish smarter, every trip';

  @override
  String get welcomeTagline =>
      'Know what you caught, when fish bite, and keep a private diary of every trip.';

  @override
  String get exploreAsGuest => 'Explore as guest';

  @override
  String get groupProfile => 'Profile';

  @override
  String get groupMore => 'More';

  @override
  String get privateProfileShort => 'Private profile';

  @override
  String get signInToLog => 'Sign in to log your catches';

  @override
  String get signInToLogBody =>
      'Your catch diary is private and saved to your account.';

  @override
  String get signInToCommunity => 'Sign in to join the community';

  @override
  String get signInToCommunityBody =>
      'See posts from anglers near you, share your catches and follow others.';

  @override
  String get errorInvalidEmail => 'Enter a valid email address.';

  @override
  String get errorInvalidCode =>
      'That code is wrong or has expired. Check the latest email and try again.';

  @override
  String get errorTooMany =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get errorNameRequired => 'Enter a display name (up to 60 characters).';

  @override
  String get errorHomeRequired => 'Choose your home location.';

  @override
  String get errorTermsRequired =>
      'Please accept the terms of use and the privacy notice.';

  @override
  String get errorAdultRequired => 'Please confirm you are 18 or older.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get sampleData => 'Sample data';

  @override
  String get prototypeNotice =>
      'Prototype: everything here is sample data. Nothing is saved to your account.';

  @override
  String get habitatFreshwater => 'Freshwater';

  @override
  String get habitatBrackish => 'Brackish';

  @override
  String get habitatMarine => 'Sea';

  @override
  String get waterBackwater => 'Backwater';

  @override
  String get waterRiver => 'River';

  @override
  String get waterSea => 'Sea';

  @override
  String get waterReservoir => 'Reservoir';

  @override
  String get waterPond => 'Pond or canal';

  @override
  String get moonNew => 'New moon';

  @override
  String get moonWaxingCrescent => 'Waxing crescent';

  @override
  String get moonFirstQuarter => 'First quarter';

  @override
  String get moonWaxingGibbous => 'Waxing gibbous';

  @override
  String get moonFull => 'Full moon';

  @override
  String get moonWaningGibbous => 'Waning gibbous';

  @override
  String get moonLastQuarter => 'Last quarter';

  @override
  String get moonWaningCrescent => 'Waning crescent';

  @override
  String get advisoryLabel => 'Advisory';

  @override
  String advisorySource(String source, String date) {
    return 'Source: $source · until $date';
  }

  @override
  String get moonCardTitle => 'Moon and feeding windows';

  @override
  String moonLit(String percent) {
    return '$percent lit';
  }

  @override
  String get windowMajor => 'Major';

  @override
  String get windowMinor => 'Minor';

  @override
  String get windowNow => 'Now';

  @override
  String get nextWindowTitle => 'Next feeding window';

  @override
  String get windowOnNowTitle => 'Feeding window now';

  @override
  String windowStartsAt(String time) {
    return 'Starts at $time';
  }

  @override
  String windowUntil(String time) {
    return 'Until $time';
  }

  @override
  String get moonApproximate =>
      'Times for your location, worked out on your phone. A planning guide, not a catch forecast.';

  @override
  String get weatherCardTitle => 'Weather';

  @override
  String weatherWind(String speed, String direction) {
    return 'Wind $speed km/h $direction';
  }

  @override
  String weatherRain(String percent) {
    return 'Rain chance $percent';
  }

  @override
  String get weatherPartlyCloudy => 'Partly cloudy';

  @override
  String updatedMinutesAgo(int minutes) {
    return 'Updated $minutes min ago';
  }

  @override
  String get staleWarning => 'May be out of date. Check again before you go.';

  @override
  String get tideCardTitle => 'Tides';

  @override
  String get tideHigh => 'High';

  @override
  String get tideLow => 'Low';

  @override
  String tideStation(String name) {
    return 'Station: $name';
  }

  @override
  String get rangeNote =>
      'Wind and waves show the lowest to highest of several forecasts. Plan for the highest, and expect it can still be rougher.';

  @override
  String get tideUnavailable => 'Tide data is not available for this place.';

  @override
  String get savedSpots => 'Your spots';

  @override
  String get privateSpot => 'Private';

  @override
  String get logCatchCta => 'Log a catch';

  @override
  String nearDistrict(String district) {
    return 'Near $district';
  }

  @override
  String get nearYou => 'Near you';

  @override
  String get locationFinding => 'Finding your location…';

  @override
  String get locationNotFound => 'Location not found · tap to retry';

  @override
  String get locationOffTap => 'Location off · tap to allow';

  @override
  String get diary => 'Diary';

  @override
  String get mapSearchHint => 'Search places in Malayalam or English';

  @override
  String get filterAll => 'All';

  @override
  String get layerShops => 'Shops nearby';

  @override
  String get mapNoResults => 'No places match. Try another name or filter.';

  @override
  String get mapShowList => 'Show list';

  @override
  String get mapShowMap => 'Show map';

  @override
  String get mapSampleNote =>
      'Sample outline map. Real map tiles come in the next phase.';

  @override
  String get openSpot => 'Open place';

  @override
  String get spotAccess => 'Access';

  @override
  String spotSource(String source, String date) {
    return 'Source: $source · checked $date';
  }

  @override
  String get spotRecentCatches => 'Recent public catches here';

  @override
  String get spotNoCatches => 'No public catches yet.';

  @override
  String get spotSave => 'Save privately';

  @override
  String get spotSaved => 'Saved to your private spots';

  @override
  String get spotSuggestCorrection => 'Suggest a correction';

  @override
  String get correctionSent =>
      'Thanks. In the full app this goes to our team for review.';

  @override
  String get spotPrivateNote =>
      'Only you can see this spot. Its exact location is never shared.';

  @override
  String get spotLocalityNote => 'Public places are shown at locality level.';

  @override
  String get spotShopNearby => 'Tackle shop nearby';

  @override
  String get spotNotFound => 'This place is not available.';

  @override
  String get released => 'Released';

  @override
  String get logStepPhoto => 'Add a photo';

  @override
  String get logTakePhoto => 'Take photo';

  @override
  String get logChooseGallery => 'Choose from gallery';

  @override
  String get logNoPhoto => 'Log without a photo';

  @override
  String get logPhotoSampleNote =>
      'Your photo stays private on your phone and in your diary. Fish suggestions are samples for now.';

  @override
  String get logPhotoAiNote =>
      'Your photo stays private in your diary. To suggest the fish, it is sent to an AI service.';

  @override
  String get fishIdOff =>
      'Fish suggestions are not available right now. Choose the species yourself.';

  @override
  String get fishIdQuota =>
      'You have used today\'s fish suggestions. Choose the species yourself.';

  @override
  String get fishIdFailed =>
      'Could not check the photo. Choose the species yourself, or start over to try again.';

  @override
  String get fishIdNone =>
      'No match in our fish list. Choose the species yourself.';

  @override
  String get logPhotoFailed =>
      'Couldn\'t open the camera or photos. Check the app\'s permissions.';

  @override
  String get logIdentifying => 'Looking at your photo…';

  @override
  String get logSuggestions => 'Which fish is it?';

  @override
  String get logAiDisclaimer =>
      'These are suggestions, not a verdict. You choose the species.';

  @override
  String logConfidence(String percent) {
    return '$percent match';
  }

  @override
  String get logNoneOfThese => 'None of these, choose myself';

  @override
  String get logPickSpecies => 'Choose the species';

  @override
  String get logUnknownSpecies => 'I don\'t know';

  @override
  String get suggestSpeciesTitle => 'Suggest a fish';

  @override
  String get suggestSpeciesHint => 'Not in the list? Tell our curators.';

  @override
  String get suggestSpeciesName => 'Fish name';

  @override
  String get suggestSpeciesSend => 'Send';

  @override
  String get suggestSpeciesThanks => 'Thanks. A curator will review it.';

  @override
  String get logDetails => 'Catch details';

  @override
  String get logChange => 'Change';

  @override
  String get logWhen => 'When';

  @override
  String get logWhere => 'Where';

  @override
  String get logWeightKg => 'Weight (kg)';

  @override
  String get logLengthCm => 'Length (cm)';

  @override
  String get logBait => 'Bait or lure';

  @override
  String get logNote => 'Story or notes';

  @override
  String get logReleased => 'I released this fish';

  @override
  String get logKeepPrivate => 'Keep private';

  @override
  String get logKeepPrivateHelp =>
      'Only you see it. You can share a safe card later.';

  @override
  String get logSaveDraft => 'Save to diary';

  @override
  String get logSavedOnPhone =>
      'Saved on this phone. It will sync when accounts are live.';

  @override
  String get logInvalidNumber => 'Enter a number, for example 1.5';

  @override
  String get logStartOver => 'Start over';

  @override
  String get unknownSpecies => 'Unidentified fish';

  @override
  String get diaryCatches => 'Catches';

  @override
  String get diaryAnalytics => 'Analytics';

  @override
  String get diaryOnThisPhone => 'On this phone';

  @override
  String get liveConditionsTitle => 'Conditions now';

  @override
  String get liveAir => 'Air';

  @override
  String get liveWind => 'Wind';

  @override
  String get liveRain => 'Rain chance';

  @override
  String get liveWaves => 'Waves';

  @override
  String get liveSea => 'Sea';

  @override
  String get liveSunrise => 'Sunrise';

  @override
  String get liveSunset => 'Sunset';

  @override
  String get mapSaveSpotTitle => 'Save this spot';

  @override
  String get mapSpotName => 'Spot name';

  @override
  String get mapSpotPrivateNote => 'Private. Only you can see the exact place.';

  @override
  String get mapSaveSpot => 'Save spot';

  @override
  String get mapSpotSaved => 'Spot saved.';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapSpotNotSaved =>
      'Could not save the spot. Try again when online.';

  @override
  String get mapSignInToSave => 'Sign in to save your own spots.';

  @override
  String get logSavedSyncing =>
      'Saved. Your catch syncs to your account when you are online.';

  @override
  String get logNoSpot => 'No saved spot';

  @override
  String get logUseArea => 'Use my rough area';

  @override
  String get logUseAreaHelp =>
      'Rounded to about 11 km, only to find the district. Your exact position stays on this phone.';

  @override
  String get logSaveCatch => 'Save catch';

  @override
  String get diarySynced => 'Synced';

  @override
  String get diaryWaitingToSync => 'Waiting to sync';

  @override
  String get diarySyncNow => 'Sync now';

  @override
  String get diarySyncOffline => 'Offline. Will sync later';

  @override
  String get diaryEmptySignedIn =>
      'No catches yet. Log your first catch and it will appear here.';

  @override
  String get diaryEmpty => 'No catches yet. Log your first one!';

  @override
  String get diaryDeleteDraft => 'Delete this draft?';

  @override
  String get diaryDeleteBody =>
      'It is only on this phone, so it cannot be recovered.';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get share => 'Share';

  @override
  String get statCatches => 'Catches';

  @override
  String get statSpecies => 'Species';

  @override
  String get statReleased => 'Released';

  @override
  String get statBySpecies => 'Catches by species';

  @override
  String get statByMoon => 'Catches by moon phase';

  @override
  String get statPersonalBests => 'Personal bests';

  @override
  String get statByTime => 'Catches by time of day';

  @override
  String get statBySpot => 'Catches by spot';

  @override
  String get timeDawn => 'Dawn (4–8 am)';

  @override
  String get timeDay => 'Day (8 am–4 pm)';

  @override
  String get timeDusk => 'Dusk (4–8 pm)';

  @override
  String get timeNight => 'Night (8 pm–4 am)';

  @override
  String statZeroTrips(int count) {
    return '$count trips with no catch are counted too.';
  }

  @override
  String get shareTitle => 'Share preview';

  @override
  String get shareWhatPublic => 'What becomes public';

  @override
  String get sharePublicPhoto => 'Photo, species and date';

  @override
  String sharePublicDistrict(String district) {
    return 'District only: $district';
  }

  @override
  String get sharePrivateSpot => 'Exact spot and GPS stay private';

  @override
  String get sharePrivateNotes => 'Your notes stay private';

  @override
  String get shareMapBlurred => 'Map blurred to district';

  @override
  String get shareCopyCaption => 'Copy caption';

  @override
  String get shareCaptionCopied => 'Caption copied';

  @override
  String shareCaption(String species, String district, String date) {
    return '$species caught in $district on $date. Logged with Koooi.';
  }

  @override
  String get sharePublish => 'Publish to community';

  @override
  String get sharePublishPrototype => 'Prototype: nothing was published.';

  @override
  String get shareNeedsSync =>
      'Wait until this catch has synced, then try again.';

  @override
  String get sharePublicDistrictAuto => 'District only, worked out by Koooi';

  @override
  String get sharePublicSpecies => 'Species, day and size';

  @override
  String get feedAll => 'All';

  @override
  String get feedNearMe => 'Near me';

  @override
  String get feedCatches => 'Catches';

  @override
  String get feedQuestions => 'Questions';

  @override
  String get clubsAndEvents => 'Clubs and events';

  @override
  String get postReact => 'Like';

  @override
  String postComments(int count) {
    return '$count comments';
  }

  @override
  String get postReport => 'Report';

  @override
  String postBlock(String name) {
    return 'Block $name';
  }

  @override
  String get postReportTitle => 'Why are you reporting this?';

  @override
  String get reportSpam => 'Spam or selling';

  @override
  String get reportUnsafe => 'Unsafe or illegal fishing';

  @override
  String get reportAbuse => 'Abuse or harassment';

  @override
  String get reportSent => 'Thanks. Moderators review reports in the full app.';

  @override
  String blockedUser(String name) {
    return 'You won\'t see posts from $name.';
  }

  @override
  String get undo => 'Undo';

  @override
  String get newPost => 'New post';

  @override
  String get newPostHint => 'Share a story or ask a question';

  @override
  String get postAction => 'Post';

  @override
  String get postPrototype => 'Prototype: nothing was posted.';

  @override
  String get feedEmpty => 'No posts here yet.';

  @override
  String eventEntries(int count) {
    return '$count entries';
  }

  @override
  String get eventRules => 'Rules';

  @override
  String get eventEnter => 'Enter this event';

  @override
  String get eventEnterPrototype =>
      'Prototype: entries open with club accounts.';

  @override
  String eventOrganiser(String club) {
    return 'Organised by $club';
  }

  @override
  String get shopsVerified => 'Verified shop';

  @override
  String get shopsPending => 'Verification pending';

  @override
  String get shopsOffers => 'Offers';

  @override
  String get shopsList => 'Shops';

  @override
  String shopHours(String hours) {
    return 'Open $hours';
  }

  @override
  String get offerSponsored => 'Sponsored';

  @override
  String offerValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get offerExpired => 'Expired';

  @override
  String get offerTerms => 'Terms';

  @override
  String get offerClaim => 'Claim offer';

  @override
  String get offerShowAtCounter =>
      'Show this code at the counter. The shop confirms it once.';

  @override
  String get offerSampleCode => 'Sample code. It will not work in shops.';

  @override
  String get offerNotFound => 'This offer is not available.';

  @override
  String get settings => 'Settings';

  @override
  String get settingsColourTheme => 'Colour theme';

  @override
  String get settingsColourThemeHint =>
      'Pick your favourite colours. Saved on this device.';

  @override
  String get settingsDefaultTag => 'Default';

  @override
  String get themeOcean => 'Ocean blue and sunshine';

  @override
  String get themeElectric => 'Electric blue and coral';

  @override
  String get themeIndigo => 'Indigo and pink';

  @override
  String get themeNavy => 'Navy and lime';

  @override
  String get themePremium => 'Ocean premium (deep sea and amber)';

  @override
  String get liveHighTide => 'High tide';

  @override
  String get liveLowTide => 'Low tide';

  @override
  String get liveTideNote =>
      'Tide times are a forecast model, not an official tide table.';

  @override
  String advisoryFor(String region) {
    return 'Notice for $region';
  }

  @override
  String get communityPost => 'Post to community';

  @override
  String get communityPosted => 'Posted to the community feed.';

  @override
  String get communityOff => 'Community posts are not open yet.';

  @override
  String get communityNeedsDistrict =>
      'This catch has no place yet. Add a spot to it, then try again.';

  @override
  String get communityAnonymous => 'Angler';

  @override
  String get communityBlockAuthor => 'Block this person';

  @override
  String get communityBlocked => 'Blocked. You won\'t see their posts.';

  @override
  String get communityCommentHint => 'Write a comment';

  @override
  String get communityCommentSend => 'Send';

  @override
  String get communityComments => 'Comments';

  @override
  String get communityDistrict => 'District';

  @override
  String get communityFollow => 'Follow';

  @override
  String get communityFollowed => 'Following';

  @override
  String get communityNoComments => 'No comments yet.';

  @override
  String get communityReported => 'Thanks. A moderator will look at it.';

  @override
  String get communityStoryPosted => 'Your story is posted.';

  @override
  String get communityUnfollow => 'Unfollow';

  @override
  String get communityUnfollowed => 'Unfollowed';

  @override
  String get feedFollowing => 'Following';

  @override
  String get feedStories => 'Stories';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportPrivateInfo => 'Shares private information';

  @override
  String get learnTitle => 'Learn';

  @override
  String get learnEmpty => 'No articles yet. Check back soon.';

  @override
  String get learnFallback => 'Not in your language yet, so shown in English.';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxEmpty =>
      'Nothing new. We\'ll tell you when someone comments, likes or follows.';

  @override
  String get inboxMarkAll => 'Mark all as read';

  @override
  String get inboxComment => 'Someone commented on your post.';

  @override
  String inboxLike(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people liked your post.',
      one: 'Someone liked your post.',
    );
    return '$_temp0';
  }

  @override
  String get inboxFollow => 'Someone started following you.';

  @override
  String get inboxRemoved =>
      'A moderator removed something you posted. Tap to see why or appeal.';

  @override
  String get removalsTitle => 'Removed by moderators';

  @override
  String get removalsIntro =>
      'These posts or comments were removed. You can appeal each one once, within 30 days. A different moderator reviews it.';

  @override
  String get removalsEmpty => 'Nothing of yours has been removed.';

  @override
  String removalReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get appealLabel => 'Why should it come back?';

  @override
  String get appealButton => 'Send appeal';

  @override
  String get appealSent => 'Appeal sent. We\'ll show the decision here.';

  @override
  String get appealFailed =>
      'The appeal could not be sent. Write at least 10 characters.';

  @override
  String get appealOpen => 'Appeal under review';

  @override
  String get exportData => 'Download my data';

  @override
  String get exportDataSubtitle =>
      'Everything Koooi holds about you, as a file';

  @override
  String get inboxAppealUpheld =>
      'Your appeal was reviewed. The removal stands.';

  @override
  String get inboxAppealOverturned =>
      'Your appeal was accepted. Your post is visible again.';

  @override
  String get inboxSettings => 'What to tell me about';

  @override
  String get inboxPrefSocial => 'Comments, likes and follows';

  @override
  String get inboxPrefModeration => 'Moderation decisions about my posts';

  @override
  String get inboxTicketReply =>
      'Koooi support answered your question. Tap to read it.';

  @override
  String get supportTitle => 'Help and support';

  @override
  String get supportIntro =>
      'Ask us anything about Koooi. We reply here and tell you in your notifications.';

  @override
  String get supportNew => 'Ask for help';

  @override
  String get supportCategory => 'Topic';

  @override
  String get supportSubject => 'Subject';

  @override
  String get supportMessage => 'Message';

  @override
  String get supportPrivacyNote =>
      'Don\'t share passwords or exact fishing spots. Our support team sees your display name only.';

  @override
  String get supportSend => 'Send';

  @override
  String get supportReply => 'Add a reply';

  @override
  String get supportClose => 'Close this ticket';

  @override
  String get supportFromYou => 'You';

  @override
  String get supportFromStaff => 'Koooi support';

  @override
  String get supportFormError => 'Please fill in the subject and message.';

  @override
  String get supportLimit =>
      'You\'ve opened several tickets today. Please add to an existing one.';

  @override
  String get supportEmpty => 'You haven\'t asked anything yet.';

  @override
  String get supportNotFound => 'This ticket isn\'t available.';

  @override
  String get supportOpenFailed =>
      'Couldn\'t send. Check the subject (3 to 120 characters) and message.';

  @override
  String get supportCatAccount => 'My account';

  @override
  String get supportCatAppProblem => 'Something isn\'t working';

  @override
  String get supportCatSafety => 'Safety concern';

  @override
  String get supportCatPrivacy => 'Privacy or my data';

  @override
  String get supportCatOther => 'Something else';

  @override
  String get supportStateOpen => 'Waiting for support';

  @override
  String get supportStateAnswered => 'Answered';

  @override
  String get supportStateClosed => 'Closed';

  @override
  String get groupLegal => 'Legal';

  @override
  String get legalPrivacy => 'Privacy notice';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalCommunity => 'Community rules';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Removes your diary, spots and photos for good';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'This permanently deletes your account, diary, spots, photos and share links. It cannot be undone. Type DELETE to confirm.';

  @override
  String get deleteAccountTypeHint => 'Type DELETE';

  @override
  String get deleteAccountConfirm => 'Delete for good';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get deleteAccountFailed => 'That did not delete. Please try again.';

  @override
  String get deleteAccountStaff =>
      'Staff accounts are closed by an administrator.';

  @override
  String get liveNoOffers => 'No live offers right now.';

  @override
  String get liveNoShops => 'No verified shops yet.';

  @override
  String get myOffersTitle => 'My offers';

  @override
  String get myOffersEmpty => 'You haven\'t claimed any offers yet.';

  @override
  String get claimSignIn => 'Sign in to claim offers.';

  @override
  String get claimAlready =>
      'You\'ve already claimed this offer. Find it in My offers.';

  @override
  String get claimUnavailable => 'This offer can\'t be claimed right now.';

  @override
  String get claimCodeOnce =>
      'Save this now. For safety we can\'t show it again, but you can get a new code from My offers.';

  @override
  String get claimNewCode => 'Get a new code';

  @override
  String get claimCancel => 'Cancel claim';

  @override
  String get claimStateClaimed => 'Ready to use';

  @override
  String get claimStateRedeemed => 'Used';

  @override
  String get claimStateExpired => 'Expired';

  @override
  String get claimStateCancelled => 'Cancelled';

  @override
  String get offerSoldOut => 'All claimed';

  @override
  String get offerTranslationMissing =>
      'The shop hasn\'t translated this offer yet.';

  @override
  String claimUseBy(String date) {
    return 'Use by $date';
  }

  @override
  String claimCodeEnds(String hint) {
    return 'Code ends …$hint';
  }

  @override
  String offerPrice(String price) {
    return '₹$price';
  }

  @override
  String offerWasPrice(String price) {
    return 'was ₹$price';
  }

  @override
  String get eventsNone => 'No open events right now.';

  @override
  String get eventsLoadFailed => 'Couldn\'t load events. Pull to try again.';

  @override
  String get eventRegister => 'Register';

  @override
  String get eventRegistered => 'You\'re registered.';

  @override
  String get eventJoinClub => 'Join the club';

  @override
  String get eventMembersOnly => 'Club members only';

  @override
  String get eventSignIn => 'Sign in to take part';

  @override
  String get eventNotOpenYet => 'You can enter catches once the event starts.';

  @override
  String get eventClosed => 'Entries are closed.';

  @override
  String get eventSubmitTitle => 'Enter a catch';

  @override
  String get eventSubmitHelp =>
      'Choose a synced catch from your diary. Organisers see the species, size, time and photos, never your spot or bait.';

  @override
  String get eventNoCatches =>
      'Log the catch in your diary first. It shows here once synced.';

  @override
  String get eventEntryOk => 'Entry submitted. The organisers will review it.';

  @override
  String get eventErrRegister => 'Register for the event first.';

  @override
  String get eventErrEligible =>
      'This catch doesn\'t meet the event rules (species, water, weight or length).';

  @override
  String get eventErrLimit => 'You\'ve used all your entries.';

  @override
  String get eventErrAlready => 'That catch is already entered.';

  @override
  String get eventErrMembers => 'This event is for club members only.';

  @override
  String get eventErrFailed => 'Something went wrong. Please try again.';

  @override
  String get eventMyEntries => 'Your entries';

  @override
  String get eventWithdraw => 'Withdraw';

  @override
  String get eventStatePending => 'Waiting for review';

  @override
  String get eventStateAccepted => 'Accepted';

  @override
  String get eventStateRejected => 'Rejected';

  @override
  String get eventStateWithdrawn => 'Withdrawn';

  @override
  String get eventResults => 'Results';

  @override
  String get eventYou => 'You';

  @override
  String get eventAngler => 'Angler';

  @override
  String get eventScoringHeaviest => 'Heaviest fish wins';

  @override
  String get eventScoringLongest => 'Longest fish wins';

  @override
  String get eventScoringCount => 'Most fish wins';

  @override
  String get eventAnySpecies => 'Any species';

  @override
  String get eventAnyWater => 'Any water';

  @override
  String get waterLake => 'Lake';

  @override
  String eventSponsored(String name) {
    return 'Sponsored by $name';
  }

  @override
  String eventSubmitUntil(String time) {
    return 'Entries close $time';
  }

  @override
  String eventMaxEntries(int count) {
    return 'Up to $count entries per angler';
  }

  @override
  String eventGrams(int value) {
    return '$value g';
  }

  @override
  String eventMm(int value) {
    return '$value mm';
  }

  @override
  String get skyMoonrise => 'Moonrise';

  @override
  String get skyMoonset => 'Moonset';

  @override
  String get skyNone => 'None today';

  @override
  String get windowOverhead => 'Moon overhead';

  @override
  String get windowUnderfoot => 'Moon underfoot';

  @override
  String get windowRise => 'Moonrise';

  @override
  String get windowSet => 'Moonset';

  @override
  String get forecastTitle => 'Next days';

  @override
  String get forecastToday => 'Today';

  @override
  String get weatherClear => 'Clear';

  @override
  String get weatherCloudy => 'Cloudy';

  @override
  String get weatherFog => 'Fog';

  @override
  String get weatherDrizzle => 'Drizzle';

  @override
  String get weatherRainy => 'Rain';

  @override
  String get weatherStorm => 'Thunderstorm';

  @override
  String get liveWavePeriod => 'Wave period';

  @override
  String liveWindFrom(String degrees) {
    return 'Wind from $degrees°';
  }

  @override
  String get tideChartTitle => 'Sea level, next two days';

  @override
  String get hourlyTitle => 'Hour by hour';

  @override
  String get hourNow => 'Now';

  @override
  String get swellTitle => 'Swell';

  @override
  String get swellHeight => 'Swell height';

  @override
  String get swellPeriod => 'Period';

  @override
  String swellFrom(String degrees) {
    return 'From $degrees°';
  }

  @override
  String get swellNoData => 'No swell forecast this far ahead';

  @override
  String get tideChartNow => 'Now';

  @override
  String dataTime(String time) {
    return 'Forecast data from $time';
  }

  @override
  String officialAdvisories(String source) {
    return 'Official sea warnings ($source)';
  }

  @override
  String get officialAdvisoriesNote =>
      'Always check official warnings before going out. Koooi does not say when it is safe.';

  @override
  String get accessOpen => 'Open access';

  @override
  String get accessPermit => 'Permit needed';

  @override
  String get accessRestricted => 'Restricted';

  @override
  String get accessClosed => 'Closed';

  @override
  String get placeDirections => 'Directions';

  @override
  String get publicPlace => 'Public place';

  @override
  String get mapWaterType => 'Water type';

  @override
  String get conditionsHere => 'Conditions here';

  @override
  String get conditionsUnavailable =>
      'Live conditions are not available right now.';

  @override
  String get spotDeleteTitle => 'Delete this spot?';

  @override
  String get spotDeleteBody =>
      'It disappears from your map on all your devices.';

  @override
  String get spotDeleted => 'Spot deleted.';

  @override
  String get spotDeleteFailed => 'Could not delete. Try again when online.';

  @override
  String get ordersProducts => 'Products';

  @override
  String get ordersMine => 'My orders';

  @override
  String get ordersNoProducts => 'No products to reserve yet.';

  @override
  String get ordersPayAtShop =>
      'Reserve now, pay at the shop when you collect. No payment in the app.';

  @override
  String get ordersReserve => 'Reserve';

  @override
  String get ordersOutOfStock => 'Out of stock';

  @override
  String get ordersQuantity => 'Quantity';

  @override
  String ordersConfirmTitle(String shop) {
    return 'Reserve at $shop?';
  }

  @override
  String ordersConfirmTotal(String amount) {
    return 'Total to pay at the shop: $amount';
  }

  @override
  String get ordersConfirm => 'Reserve';

  @override
  String get ordersBack => 'Not now';

  @override
  String ordersPlaced(String ref) {
    return 'Reserved. Show $ref at the shop.';
  }

  @override
  String get ordersSignIn => 'Sign in to reserve.';

  @override
  String get ordersSoldOutNow => 'Sorry, that just sold out.';

  @override
  String get ordersEmpty => 'You haven\'t reserved anything yet.';

  @override
  String ordersCollectBy(String date) {
    return 'Collect by $date';
  }

  @override
  String get ordersCancel => 'Cancel reservation';

  @override
  String get ordersStatePlaced => 'Waiting for the shop';

  @override
  String get ordersStateAccepted => 'Accepted by the shop';

  @override
  String get ordersStateReady => 'Ready to collect';

  @override
  String get ordersStateCollected => 'Collected';

  @override
  String get ordersStateDeclined => 'Declined by the shop';

  @override
  String get ordersStateCancelled => 'Cancelled';

  @override
  String get ordersStateExpired => 'Not collected in time';

  @override
  String get trackRecordingNotice => 'Recording your track';

  @override
  String get tripStartEntry => 'Start fishing trip';

  @override
  String get tripInProgress => 'Trip in progress, tap to open';

  @override
  String get tripTitle => 'Trip tracker';

  @override
  String get tripName => 'Trip name';

  @override
  String get tripOfflineNote =>
      'Works offline. GPS uses satellites, so no mobile signal is needed.';

  @override
  String get tripStartButton => 'Start trip';

  @override
  String get tripPrivateNote =>
      'Only you can see this route and its photos. They are kept on this phone.';

  @override
  String get tripTimesNote =>
      'The trip\'s start and end times are also saved to your private diary. The route isn\'t.';

  @override
  String get tripEndConfirm => 'End this trip?';

  @override
  String get tripEndConfirmBody =>
      'Recording stops and the trip is saved on this phone.';

  @override
  String get tripKeepGoing => 'Keep recording';

  @override
  String get tripEnd => 'End trip';

  @override
  String get tripPhotoAdded => 'Photo added and pinned to your route';

  @override
  String get tripNotRecording => 'No trip is recording';

  @override
  String get tripRecording => 'Recording';

  @override
  String get tripNoRoute =>
      'Your route appears here once the phone has a GPS fix.';

  @override
  String get tripWaitingGps => 'Waiting for GPS…';

  @override
  String get tripGpsOk => 'GPS';

  @override
  String get tripTime => 'Time';

  @override
  String get tripDistance => 'Distance';

  @override
  String get tripPhotos => 'Photos';

  @override
  String get tripCatches => 'Catches';

  @override
  String get tripAddPhoto => 'Add photo';

  @override
  String get tripLogCatch => 'Log catch';

  @override
  String get tripSummaryTitle => 'Trip summary';

  @override
  String get tripNotFound => 'This trip is no longer on this phone.';

  @override
  String get tripDuration => 'Duration';

  @override
  String get mapModeFishing => 'Fishing';

  @override
  String get mapModeBoating => 'Boating';

  @override
  String get mapModeWeather => 'Weather';

  @override
  String get mapMySpots => 'My spots';

  @override
  String mapMySpotsNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places, only you can see them',
      one: '1 place, only you can see it',
      zero: 'None saved yet. Press and hold the map to add one.',
    );
    return '$_temp0';
  }

  @override
  String get mapWeatherHere => 'Forecast for your position now.';

  @override
  String get mapWeatherNone => 'No forecast right now. Try again when online.';

  @override
  String get mapTide => 'Tide';

  @override
  String get mapSheetMore => 'Show more';

  @override
  String get mapSheetLess => 'Show less';

  @override
  String get mapLayers => 'Map layers';

  @override
  String get mapLayerDepth => 'Depth shading (GEBCO)';

  @override
  String get mapLayerDepthNote =>
      'Seabed depth from a global model. Not for navigation: check your sounder.';

  @override
  String get mapLayerSeamarks => 'Sea marks and buoys (OpenSeaMap)';

  @override
  String get mapOffline => 'Offline map';

  @override
  String get mapOfflineTitle => 'Save this area for offline use';

  @override
  String get mapOfflineHint =>
      'Move and zoom the map to the area you will fish, then download it. Repeat for more areas.';

  @override
  String mapOfflineInfo(String tiles, String zoom) {
    return '$tiles map tiles, detail up to zoom $zoom';
  }

  @override
  String get mapOfflineTooBig =>
      'This area is too large for one download. Zoom in and save it in parts.';

  @override
  String get mapOfflineDownload => 'Download area';

  @override
  String mapOfflineProgress(String done, String total) {
    return 'Downloading $done of $total';
  }

  @override
  String get mapOfflineDone =>
      'Area saved. The map works here without a connection.';

  @override
  String get mapOfflineFailed =>
      'Some map tiles could not be downloaded. Try again with a connection.';

  @override
  String mapOfflineAreas(String count) {
    return 'Areas saved on this phone: $count';
  }

  @override
  String get mapOfflineDelete => 'Delete offline maps';

  @override
  String get mapOfflineUnavailable =>
      'Offline maps need the new map. Open the map once with a connection.';

  @override
  String get navSpeed => 'Speed';

  @override
  String get navCourse => 'Course';

  @override
  String get navPosition => 'Position';

  @override
  String get navNoFix => 'Waiting for GPS…';

  @override
  String navTo(String name) {
    return 'To $name';
  }

  @override
  String get navNavigateHere => 'Navigate here';

  @override
  String get navStop => 'Stop navigating';

  @override
  String get navTripStart => 'Trip start';

  @override
  String get navBackToStart => 'Back to start';

  @override
  String get trackStart => 'Record track';

  @override
  String get trackStop => 'Stop recording';

  @override
  String get trackSaved => 'Track saved on this phone';

  @override
  String get tracksTitle => 'Tracks and marks';

  @override
  String get tracksPrivateNote =>
      'Tracks and marks stay on this phone. Nobody else sees them unless you share them.';

  @override
  String get tracksEmpty =>
      'No tracks yet. Tap Record track on the map when you head out.';

  @override
  String get trackShow => 'Show on map';

  @override
  String get trackExport => 'Export GPX';

  @override
  String get trackDelete => 'Delete';

  @override
  String get trackUnfinished => 'Not finished';

  @override
  String get waypointMark => 'Mark spot';

  @override
  String get waypointMarked => 'Spot marked on this phone';

  @override
  String waypointDefaultName(String number) {
    return 'Mark $number';
  }

  @override
  String get waypointsTitle => 'Marks';

  @override
  String get waypointsEmpty =>
      'No marks yet. Tap Mark spot on the map to save where you are, even without signal.';

  @override
  String get copiedToClipboard => 'Copied';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosTitle => 'Share my location';

  @override
  String sosPositionAt(String time) {
    return 'Position at $time';
  }

  @override
  String get sosShare => 'Share location';

  @override
  String get sosSms => 'Send by SMS';

  @override
  String get sosWhatsApp => 'Send on WhatsApp';

  @override
  String sosCall(String number, String service) {
    return 'Call $number · $service';
  }

  @override
  String get sosPolice => 'Police';

  @override
  String get sosCoastGuard => 'Coast Guard';

  @override
  String get sosEmergency => 'Emergency';

  @override
  String get sosNationalGuard => 'National Guard sea rescue';

  @override
  String get sosVhf =>
      'No phone signal offshore? Use VHF channel 16: say MAYDAY three times, your boat\'s name, and this position.';

  @override
  String sosMessage(String position, String link) {
    return 'I need help at sea. My position: $position $link';
  }

  @override
  String get sosNoPosition =>
      'Position not known yet. Turn on location and wait for GPS.';

  @override
  String get seaStateTitle => 'Sea';

  @override
  String seaState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'calm': 'Calm',
      'smooth': 'Smooth',
      'slight': 'Slight',
      'moderate': 'Moderate',
      'rough': 'Rough',
      'veryRough': 'Very rough',
      'other': 'High',
    });
    return '$_temp0';
  }

  @override
  String get tideRising => 'Rising';

  @override
  String get tideFalling => 'Falling';

  @override
  String get trackDistance => 'Trip';

  @override
  String get logSectionCatch => 'Catch';

  @override
  String get logSectionTackle => 'Tackle and method';

  @override
  String get logSectionWater => 'Water';

  @override
  String get logSectionWeather => 'Weather when caught';

  @override
  String get logBaitLure => 'Bait or lure';

  @override
  String baitPreset(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'liveBait': 'Live bait',
      'squid': 'Squid',
      'sardine': 'Sardine',
      'prawn': 'Prawn',
      'jig': 'Jig',
      'popper': 'Popper',
      'softPlastic': 'Soft plastic',
      'spoon': 'Spoon',
      'other': 'Trolling lure',
    });
    return '$_temp0';
  }

  @override
  String get logHookSize => 'Hook size';

  @override
  String get logHookHint => 'For example 4/0';

  @override
  String get logTechnique => 'Technique';

  @override
  String technique(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'trolling': 'Trolling',
      'jigging': 'Jigging',
      'bottom': 'Bottom fishing',
      'popping': 'Popping',
      'casting': 'Casting',
      'liveBait': 'Live baiting',
      'handline': 'Handline',
      'spinning': 'Spinning',
      'fly': 'Fly',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get logDepthM => 'Water depth (m)';

  @override
  String get logWaterTempC => 'Water temperature (°C)';

  @override
  String get logTideState => 'Tide';

  @override
  String tideState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'rising': 'Rising',
      'falling': 'Falling',
      'high': 'High',
      'other': 'Low',
    });
    return '$_temp0';
  }

  @override
  String get logWeatherAuto =>
      'Filled in from the live forecast. Change anything that is wrong.';

  @override
  String get logWeatherNone =>
      'No live forecast for this time. Fill in what you remember.';

  @override
  String get logWeatherClear => 'Clear weather';

  @override
  String get logWeatherFill => 'Fill from forecast';

  @override
  String get tabPlan => 'Plan';

  @override
  String get plannerTitle => 'Fishing Planner';

  @override
  String get planPlaceTitle => 'Plan for';

  @override
  String get planMyLocation => 'My location';

  @override
  String get planPublicPlaces => 'Public places';

  @override
  String get planChangePlace => 'Change place';

  @override
  String get planPrevWeek => 'Earlier days';

  @override
  String get planNextWeek => 'Later days';

  @override
  String get planPickDate => 'Pick a date';

  @override
  String get planNoData => 'No data';

  @override
  String planDayUnavailable(int days) {
    return 'No forecast for this day yet. Forecasts reach about $days days ahead, and waves fewer.';
  }

  @override
  String get planOffline =>
      'Forecast not available right now (offline or switched off). Moon times below are worked out on your phone.';

  @override
  String get planLive => 'Live';

  @override
  String get planForecastBadge => 'Forecast';

  @override
  String get planUnknown => 'Unknown';

  @override
  String get planTideNotThisDay =>
      'Tide times are not available for this day. The tide model covers a little over a week.';

  @override
  String get planCompare => 'Compare days';

  @override
  String get planDetails => 'Day details';

  @override
  String get planWarning =>
      'Warning in force. Check official warnings before you plan to go out.';

  @override
  String get planWindowsNote =>
      'Feeding windows are estimates from the moon, not a promise of fish.';

  @override
  String get planChecklistForDay => 'Checklist for this day';

  @override
  String planTripNote(String date, String place) {
    return 'Trip on $date · $place';
  }

  @override
  String planDaySemantics(String day, String details) {
    return '$day. $details';
  }

  @override
  String get planCompareNote =>
      'Highest wind and waves of each day. Rain is the highest chance.';

  @override
  String get planCustomise => 'Choose what shows here';

  @override
  String get planCustomiseNote =>
      'Turn cards on or off, and drag them to change the order. This is saved on this phone. The tide picture, safety warnings and fishing rules always show.';

  @override
  String get planCustomiseReset => 'Back to the usual layout';

  @override
  String get planCardDays => '7-day strip';

  @override
  String get planCardTrip => 'Trip and checklist';

  @override
  String get planCardOutlook => 'Day summary';

  @override
  String get planCardForecast => 'Detailed forecast';

  @override
  String get planNoTideData => 'No tide data';

  @override
  String get planTideUp => 'Rising tide';

  @override
  String get planTideDown => 'Falling tide';

  @override
  String planHourNow(String time) {
    return 'Now, $time';
  }

  @override
  String planHourAt(String time) {
    return 'At $time';
  }

  @override
  String planInMinutes(int minutes) {
    return 'In $minutes min';
  }

  @override
  String planInHours(int hours, int minutes) {
    return 'In $hours h $minutes min';
  }

  @override
  String get planFeeding => 'Feeding';

  @override
  String planFeedingNext(String time) {
    return 'Next at $time';
  }

  @override
  String get planFeedingNone => 'None left this day';

  @override
  String get planScrubHint => 'Slide across to check any hour.';

  @override
  String get planTimeOfDay => 'Time of day';

  @override
  String get planStripWaves => 'Highest waves each day, in feet';

  @override
  String get planStripWind => 'Strongest wind each day, in km/h';

  @override
  String get planRainShort => 'Rain';

  @override
  String get planTemp => 'Temperature';

  @override
  String get planSourceLine => 'Forecast for this place';

  @override
  String get checklistStart => 'Start trip checklist';

  @override
  String get checklistTitle => 'Trip checklist';

  @override
  String get checklistPickIntro =>
      'Pick a list for this trip. Tick things off as you pack.';

  @override
  String get checklistNoteHint => 'Where are you going? (optional)';

  @override
  String checklistItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String checklistProgress(int done, int total) {
    return '$done of $total ready';
  }

  @override
  String get checklistHeadOut => 'Head out';

  @override
  String checklistHeadedOut(String when) {
    return 'Headed out $when';
  }

  @override
  String get checklistSafeTrip => 'Have a safe trip. Tight lines!';

  @override
  String get checklistRecent => 'Trip checklists';

  @override
  String get checklistEmpty =>
      'No checklists yet. Start one before your next trip.';

  @override
  String get checklistSignIn => 'Sign in to use trip checklists';

  @override
  String get checklistSignInBody =>
      'Your checklists are saved to your account and only you can see them.';

  @override
  String get checklistDelete => 'Delete checklist';

  @override
  String get regulationsTitle => 'Fishing rules';

  @override
  String get regulationsIntro =>
      'Seasons, size limits, gear rules and licences for where you fish. Always check the official notice too.';

  @override
  String regulationCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'season': 'Season',
      'size_limit': 'Size limit',
      'bag_limit': 'Bag limit',
      'gear_restriction': 'Gear rule',
      'licence': 'Licence',
      'other': 'General',
    });
    return '$_temp0';
  }

  @override
  String get regulationsAll => 'All';

  @override
  String get regulationsAllRegions => 'All regions';

  @override
  String get regulationsEmpty => 'No rules to show yet.';

  @override
  String regulationsFrom(String date) {
    return 'From $date';
  }

  @override
  String regulationsBetween(String from, String until) {
    return '$from to $until';
  }

  @override
  String get regulationsIndicative => 'Placeholder: verify';

  @override
  String get regulationsInForce => 'In force now';

  @override
  String get regulationsInForceNow => 'Fishing rule in force now';

  @override
  String regulationsNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new fishing rules',
      one: 'New fishing rule',
    );
    return '$_temp0';
  }

  @override
  String get regulationsSeeAll => 'Tap to see the rules';

  @override
  String get regulationsGotIt => 'Got it';

  @override
  String get regulationsSeen => 'Seen';

  @override
  String get regulationsDisclaimer =>
      'A guide only, not legal advice. Rules change: the official notice from the fisheries department always wins.';

  @override
  String get groupsRetry => 'Try again';

  @override
  String get groupsInviteNew => 'Make a new code';

  @override
  String get groupsTitle => 'My groups';

  @override
  String get groupsTileSubtitle => 'Plan trips with your fishing friends';

  @override
  String get groupsSignIn => 'Sign in to use groups';

  @override
  String get groupsSignInBody =>
      'Groups are private. Only the people in a group can see it.';

  @override
  String get groupsEmpty => 'No groups yet';

  @override
  String get groupsEmptyBody =>
      'Start a private group for the people you fish with, or join one with a code.';

  @override
  String get groupsCreate => 'Create a group';

  @override
  String get groupsJoin => 'Join with a code';

  @override
  String groupsMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get groupsArchived => 'Archived';

  @override
  String get groupsRemovedName => 'Removed group';

  @override
  String get groupsRemovedBody => 'A moderator removed this group.';

  @override
  String get groupsName => 'Group name';

  @override
  String get groupsNameShort => 'Use at least 2 characters.';

  @override
  String get groupsAbout => 'About the group (optional)';

  @override
  String get groupsMyName => 'Your name in this group';

  @override
  String get groupsNameNeeded => 'Enter a name.';

  @override
  String get groupsCurrency => 'Currency';

  @override
  String get groupsEdit => 'Edit group';

  @override
  String get groupsTrips => 'Trips';

  @override
  String get groupsPastTrips => 'Past and cancelled trips';

  @override
  String get groupsNoTrips => 'No trips planned yet.';

  @override
  String get groupsPlanTrip => 'Plan a trip';

  @override
  String get groupsEditTrip => 'Edit trip';

  @override
  String get groupsTripName => 'Trip name';

  @override
  String get groupsTripStart => 'Starts';

  @override
  String get groupsTripEnd => 'Ends';

  @override
  String get groupsTripNoEnd => 'Not set';

  @override
  String get groupsTripClearEnd => 'Clear the end time';

  @override
  String get groupsTripEndEarly =>
      'The trip must end after it starts, within 31 days.';

  @override
  String groupsTripZone(String zone) {
    return 'Times are for $zone.';
  }

  @override
  String get groupsTripWho => 'Who is coming';

  @override
  String get groupsTripWhoNeeded => 'Choose at least one person.';

  @override
  String groupsTripBy(String name) {
    return 'Planned by $name';
  }

  @override
  String get groupsTripCancel => 'Cancel trip';

  @override
  String get groupsTripCancelAsk => 'Cancel this trip?';

  @override
  String get groupsTripCancelBody =>
      'Everyone in the group will see it as cancelled.';

  @override
  String get groupsTripKeep => 'Keep it';

  @override
  String get groupsTripCancelled => 'Cancelled';

  @override
  String get groupsPeople => 'People';

  @override
  String get groupsEarlierPeople => 'No longer in the group';

  @override
  String groupsYou(String name) {
    return '$name (you)';
  }

  @override
  String get groupsAdmin => 'Admin';

  @override
  String get groupsNoAccount => 'Added by name, no account';

  @override
  String get groupsFormer => 'Former member';

  @override
  String get groupsLeft => 'Left';

  @override
  String get groupsRemoved => 'Removed';

  @override
  String get groupsAddNamed => 'Add a friend by name';

  @override
  String get groupsAddNamedBody =>
      'For a friend without the app. They can take their place later with a code.';

  @override
  String get groupsFriendName => 'Friend\'s name';

  @override
  String get groupsAdd => 'Add';

  @override
  String get groupsInvite => 'Invite people';

  @override
  String groupsInviteFor(String name) {
    return 'Invite for $name';
  }

  @override
  String get groupsInviteBody =>
      'In Koooi, open My groups, choose \"Join with a code\", then type or scan this.';

  @override
  String groupsInviteUntil(String date) {
    return 'Works until $date.';
  }

  @override
  String get groupsInviteOnce => 'For one person only. Works once.';

  @override
  String get groupsInviteReplaces =>
      'Making a new code stops your earlier one.';

  @override
  String groupsInviteShare(String group, String code) {
    return 'Join \"$group\" on Koooi. Open My groups, choose Join with a code, and enter $code';
  }

  @override
  String get groupsCode => 'Invite code';

  @override
  String get groupsCodeCheck => 'Continue';

  @override
  String get groupsScan => 'Scan a QR code';

  @override
  String get groupsScanHint =>
      'Point the camera at the code on your friend\'s phone.';

  @override
  String get groupsScanFailed =>
      'The camera can\'t be used. Allow it in your phone\'s settings, or type the code.';

  @override
  String get groupsCodeBad => 'This code doesn\'t work. Ask for a new one.';

  @override
  String groupsPlaceHeld(String name) {
    return 'You are taking the place kept for $name.';
  }

  @override
  String get groupsAlreadyIn => 'You are already in this group.';

  @override
  String get groupsOpen => 'Open group';

  @override
  String get groupsJoinNow => 'Join group';

  @override
  String get groupsMenu => 'Group options';

  @override
  String groupsPersonMenu(String name) {
    return 'Options for $name';
  }

  @override
  String get groupsRename => 'Change name';

  @override
  String get groupsMakeAdmin => 'Make admin';

  @override
  String get groupsStopAdmin => 'Remove as admin';

  @override
  String get groupsGiveCode => 'Give them a code';

  @override
  String get groupsRemove => 'Remove from group';

  @override
  String groupsRemoveAsk(String name) {
    return 'Remove $name?';
  }

  @override
  String get groupsRemoveBody =>
      'They will no longer see this group. Trips they joined stay as they are.';

  @override
  String get groupsBlocked => 'Blocked. They still stay in this group.';

  @override
  String get groupsArchive => 'Archive group';

  @override
  String get groupsUnarchive => 'Bring back from archive';

  @override
  String get groupsArchivedNote =>
      'This group is archived. Nothing can be changed.';

  @override
  String get groupsLeave => 'Leave group';

  @override
  String get groupsLeaveAsk => 'Leave this group?';

  @override
  String get groupsLeaveBody =>
      'You won\'t see it any more. You need a code to come back.';

  @override
  String get groupsReport => 'Report group';

  @override
  String get groupsErrorNotFound => 'This is no longer there.';

  @override
  String get groupsErrorNotAllowed => 'You can\'t do that in this group.';

  @override
  String get groupsErrorName => 'Someone in the group already has this name.';

  @override
  String get groupsErrorLimit => 'The limit has been reached. Try again later.';

  @override
  String get groupsErrorChanged =>
      'Someone else just changed this trip. Here is the latest version.';

  @override
  String get groupsErrorClosed =>
      'This can\'t be changed any more, or groups are switched off.';

  @override
  String get groupsErrorInvalid => 'Check what you entered and try again.';

  @override
  String get spendTitle => 'Expenses';

  @override
  String get spendGeneral => 'General expenses';

  @override
  String get spendGeneralBody => 'Costs that don\'t belong to one trip';

  @override
  String get spendAdd => 'Add an expense';

  @override
  String get spendEdit => 'Edit expense';

  @override
  String get spendEmpty => 'No expenses yet';

  @override
  String get spendEmptyBody =>
      'Add what someone paid, and Koooi works out who owes whom.';

  @override
  String get spendTotal => 'Total spent';

  @override
  String get spendMyShare => 'Your share';

  @override
  String spendYouGet(String amount) {
    return 'You get back $amount';
  }

  @override
  String spendYouOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String get spendEven => 'You are settled up';

  @override
  String spendGets(String amount) {
    return 'gets back $amount';
  }

  @override
  String spendOwes(String amount) {
    return 'owes $amount';
  }

  @override
  String get spendIsEven => 'settled up';

  @override
  String get spendBalances => 'Balances';

  @override
  String spendPaidShare(String paid, String share) {
    return 'Paid $paid, share $share';
  }

  @override
  String get spendPlan => 'Who pays whom';

  @override
  String get spendPlanWhy =>
      'These are the fewest payments that settle everything, so you may pay someone you never borrowed from. They can change until all expenses are in.';

  @override
  String get spendPlanWhyLarge =>
      'These payments settle everything. With this many people there may be a shorter way. They can change until all expenses are in.';

  @override
  String spendPays(String from, String to) {
    return '$from pays $to';
  }

  @override
  String spendYouPay(String to) {
    return 'You pay $to';
  }

  @override
  String spendPaysYou(String from) {
    return '$from pays you';
  }

  @override
  String get spendEachShare => 'Each person\'s share';

  @override
  String get spendClose => 'Close the expenses';

  @override
  String get spendCloseAsk => 'Close these expenses?';

  @override
  String spendClosePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments settle everything.',
      one: 'One payment settles everything.',
      zero: 'Nobody has to pay anything.',
    );
    return '$_temp0';
  }

  @override
  String get spendCloseBody =>
      'After this nobody can add or change expenses. The organiser or an admin can reopen them.';

  @override
  String get spendCloseBlocked =>
      'First settle every disagreement and answer every payment that is waiting.';

  @override
  String get spendReopen => 'Reopen the expenses';

  @override
  String get spendReopenBody =>
      'Confirmed payments stay and count. Who pays whom is worked out again when you close.';

  @override
  String get spendReopenReason => 'Why?';

  @override
  String get spendSettled => 'Everyone is settled up.';

  @override
  String get spendLeftGroup =>
      'You left this group. You only see your own part.';

  @override
  String get spendPastTitle => 'Money open in groups you left';

  @override
  String get spendPlanKept =>
      'These are the fewest payments that settle everything, so you may pay someone you never borrowed from.';

  @override
  String get spendPlanKeptLarge =>
      'These payments settle everything. With this many people there may be a shorter way.';

  @override
  String get spendPaid => 'Paid';

  @override
  String spendPaidPart(String amount) {
    return 'paid $amount';
  }

  @override
  String spendPendingPart(String amount) {
    return 'waiting $amount';
  }

  @override
  String spendLeftPart(String amount) {
    return 'left $amount';
  }

  @override
  String get spendRecord => 'Tap to record a payment';

  @override
  String get spendRecordTitle => 'Record a payment';

  @override
  String get spendRecordWaits =>
      'The person who receives it confirms it. Until then it doesn\'t count.';

  @override
  String get spendRecordCounts => 'This counts straight away.';

  @override
  String spendTooMuch(String amount) {
    return 'At most $amount is left to pay.';
  }

  @override
  String get spendHow => 'How';

  @override
  String get spendPayNote => 'Note or reference (optional)';

  @override
  String get spendCash => 'Cash';

  @override
  String get spendBank => 'Bank transfer';

  @override
  String get spendApp => 'Payment app';

  @override
  String get spendOtherWay => 'Other';

  @override
  String get spendRecorded => 'Recorded payments';

  @override
  String get spendStPending => 'Waiting for confirmation';

  @override
  String get spendStConfirmed => 'Confirmed';

  @override
  String get spendStDisputed => 'Not received';

  @override
  String get spendStCancelled => 'Taken back';

  @override
  String get spendStReversed => 'Reversed';

  @override
  String spendPaySays(String name, String amount) {
    return '$name says they paid you $amount.';
  }

  @override
  String spendPaySaysTo(String from, String amount, String to) {
    return 'Did $to get $amount from $from?';
  }

  @override
  String get spendPayAnswer => 'Answer';

  @override
  String get spendPayGotIt => 'Yes, it was received';

  @override
  String get spendPayNotGot => 'No, not received';

  @override
  String get spendPayNotGotBody =>
      'The payer sees your reason. You can still confirm it if the money arrives.';

  @override
  String get spendPayReverse => 'Reverse the confirmation';

  @override
  String get spendPayReverseBody =>
      'The amount is owed again. Everyone sees the reason in the history.';

  @override
  String get spendPayCancel => 'Take it back';

  @override
  String spendPayReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get spendHistory => 'History';

  @override
  String get spendHistoryMore => 'Show older';

  @override
  String get spendHiAdded => 'Expense added';

  @override
  String get spendHiChanged => 'Expense changed';

  @override
  String get spendHiDeleted => 'Expense deleted';

  @override
  String get spendHiFlag => 'Disagreement raised';

  @override
  String get spendHiFlagDone => 'Disagreement settled';

  @override
  String get spendHiClosed => 'Expenses closed';

  @override
  String get spendHiReopened => 'Expenses reopened';

  @override
  String get spendHiPayRecorded => 'Payment recorded';

  @override
  String get spendHiPayConfirmed => 'Payment confirmed';

  @override
  String get spendHiPayDisputed => 'Payment not received';

  @override
  String get spendHiPayCancelled => 'Payment taken back';

  @override
  String get spendHiPayReversed => 'Confirmation reversed';

  @override
  String get spendMeet => 'Meeting point';

  @override
  String get spendMeetField => 'Meeting point (optional)';

  @override
  String get spendMeetHint => 'Only this group sees it.';

  @override
  String get spendComing => 'Who is coming';

  @override
  String get spendComingYou => 'Are you coming?';

  @override
  String get spendGoing => 'Coming';

  @override
  String get spendMaybe => 'Maybe';

  @override
  String get spendDeclined => 'Not coming';

  @override
  String get spendNoAnswer => 'No answer yet';

  @override
  String get spendAnswerFor => 'Answer for friends without an account';

  @override
  String get spendBring => 'What to bring';

  @override
  String get spendBringAdd => 'Add something to bring';

  @override
  String get spendBringWhat => 'What';

  @override
  String get spendBringWho => 'Who brings it?';

  @override
  String get spendBringNobody => 'Nobody yet';

  @override
  String get spendSplitSave => 'Save this split';

  @override
  String get spendSplitName => 'Name, like “boat owner double”';

  @override
  String get spendSplitSaved => 'Saved splits';

  @override
  String spendSplitDelete(String name) {
    return 'Delete the saved split “$name”?';
  }

  @override
  String get spendSplitDeleteBody => 'Expenses already added don\'t change.';

  @override
  String get spendSearch => 'Search expenses';

  @override
  String get spendSearchNone => 'Nothing found.';

  @override
  String get spendExport => 'Export as a spreadsheet';

  @override
  String get spendList => 'All expenses';

  @override
  String spendNewest(int count) {
    return 'Showing the newest $count expenses. Balances include all of them.';
  }

  @override
  String spendPaidBy(String names) {
    return 'Paid by $names';
  }

  @override
  String spendBackTo(String names) {
    return 'Money back to $names';
  }

  @override
  String get spendOffline =>
      'No connection. This is the last copy on your phone.';

  @override
  String get spendClosed => 'These expenses are closed.';

  @override
  String get spendWaiting => 'Waiting to send';

  @override
  String get spendWaitingBody =>
      'Saved on this phone. Not in the balances yet.';

  @override
  String spendRefused(String reason) {
    return 'Not added: $reason';
  }

  @override
  String get spendKept => 'No connection. Saved on this phone and sent later.';

  @override
  String get spendKindExpense => 'Expense';

  @override
  String get spendKindRefund => 'Money back';

  @override
  String get spendWhat => 'What for';

  @override
  String get spendWhatNeeded => 'Say what it was for.';

  @override
  String spendAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String spendAmountBad(String example) {
    return 'Enter an amount like $example.';
  }

  @override
  String get spendDate => 'Date';

  @override
  String get spendCategory => 'Category';

  @override
  String get spendCatBoat => 'Boat';

  @override
  String get spendCatFuel => 'Fuel';

  @override
  String get spendCatBait => 'Bait';

  @override
  String get spendCatTackle => 'Tackle';

  @override
  String get spendCatFood => 'Food and drink';

  @override
  String get spendCatIce => 'Ice';

  @override
  String get spendCatTransport => 'Transport';

  @override
  String get spendCatStay => 'Stay';

  @override
  String get spendCatPermits => 'Permits';

  @override
  String get spendCatOther => 'Other';

  @override
  String get spendWhoPaid => 'Who paid';

  @override
  String get spendWhoGot => 'Who got the money back';

  @override
  String get spendSeveral => 'Several people';

  @override
  String get spendPayersBad => 'What people paid must add up to the amount.';

  @override
  String get spendSplit => 'How to share it';

  @override
  String get spendEqual => 'Equally';

  @override
  String get spendExact => 'Amounts';

  @override
  String get spendPercent => 'Percent';

  @override
  String get spendShares => 'Parts';

  @override
  String spendSplitBadExact(String amount) {
    return 'The amounts must add up to the total. Left: $amount';
  }

  @override
  String get spendSplitBadPercent => 'The percentages must add up to 100.';

  @override
  String get spendSplitBadShares =>
      'Enter a whole number of parts for each person.';

  @override
  String get spendNote => 'Note (optional)';

  @override
  String spendAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get spendDeleteAsk => 'Delete this expense?';

  @override
  String get spendDeleteBody => 'The balances change for everyone it includes.';

  @override
  String get spendFlag => 'This is not right';

  @override
  String get spendFlagBody =>
      'Everyone will see your reason. The expenses can\'t be closed until it is settled.';

  @override
  String get spendFlagReason => 'What is wrong?';

  @override
  String get spendFlagSend => 'Send';

  @override
  String spendFlagBy(String name, String reason) {
    return '$name disagrees: $reason';
  }

  @override
  String get spendFlagged => 'Someone disagrees';

  @override
  String get spendFlagTakeBack => 'It\'s fine now';

  @override
  String get spendFlagSettle => 'Settle';

  @override
  String get spendFlagSettleReason => 'How was it settled?';

  @override
  String get spendReasonShort => 'Write at least 3 characters.';

  @override
  String get spendLeaveOpen => 'You still have money to settle in this group.';

  @override
  String get spendTripLeft =>
      'This person has expenses on the trip and can\'t be taken off it.';

  @override
  String get spendErrorChanged =>
      'Someone else just changed this. Here is the latest version.';

  @override
  String get spendNoCard =>
      'Koooi only keeps the count. Pay each other outside the app.';

  @override
  String get gearTitle => 'My gear';

  @override
  String get gearTileSubtitle => 'Tackle, line and upkeep';

  @override
  String get gearTabGear => 'Gear';

  @override
  String get gearTabUpkeep => 'Upkeep';

  @override
  String gearBoxCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'My tackle box · $count items',
      one: 'My tackle box · 1 item',
    );
    return '$_temp0';
  }

  @override
  String get gearScan => 'Scan gear';

  @override
  String get gearAdd => 'Add gear';

  @override
  String get gearEmptyTitle => 'Your tackle box is empty';

  @override
  String get gearEmptyBody =>
      'Add a reel, rod or lure to keep track of its line and upkeep.';

  @override
  String get gearUnavailable =>
      'Keeping a gear list needs an account and a connection.';

  @override
  String get gearLoadFailed =>
      'Could not load your gear. Pull down to try again.';

  @override
  String get gearCatReel => 'Reels';

  @override
  String get gearCatRod => 'Rods';

  @override
  String get gearCatLure => 'Lures';

  @override
  String get gearCatLine => 'Line';

  @override
  String get gearCatHook => 'Hooks';

  @override
  String get gearCatNet => 'Nets';

  @override
  String get gearCatBoat => 'Boats';

  @override
  String get gearCatOther => 'Other';

  @override
  String get gearOneReel => 'Reel';

  @override
  String get gearOneRod => 'Rod';

  @override
  String get gearOneLure => 'Lure';

  @override
  String get gearOneLine => 'Line';

  @override
  String get gearOneHook => 'Hooks';

  @override
  String get gearOneNet => 'Net';

  @override
  String get gearOneBoat => 'Boat';

  @override
  String get gearOneOther => 'Other gear';

  @override
  String get gearStatusOverdue => 'Overdue';

  @override
  String get gearStatusSoon => 'Due soon';

  @override
  String get gearStatusOk => 'Good';

  @override
  String get gearLineOverdue => 'Replace line';

  @override
  String get gearLineSoon => 'Line due soon';

  @override
  String get gearLineOk => 'Line OK';

  @override
  String get gearName => 'Name';

  @override
  String get gearCategory => 'Type';

  @override
  String get gearBrand => 'Brand';

  @override
  String get gearModel => 'Model';

  @override
  String get gearSeries => 'Size / series';

  @override
  String get gearPurchased => 'Purchase date';

  @override
  String get gearPricePaid => 'Price paid';

  @override
  String get gearNotes => 'Notes';

  @override
  String get gearSpecs => 'Specs';

  @override
  String get gearAddSpec => 'Add spec';

  @override
  String get gearSpecName => 'Spec';

  @override
  String get gearSpecValue => 'Value';

  @override
  String get gearSpecRemove => 'Remove';

  @override
  String get specGearRatio => 'Gear ratio';

  @override
  String get specLineCapacity => 'Line capacity';

  @override
  String get specLength => 'Length';

  @override
  String get specPower => 'Power';

  @override
  String get specAction => 'Action';

  @override
  String get specWeight => 'Weight';

  @override
  String get specBearings => 'Bearings';

  @override
  String get specMaxDrag => 'Max drag';

  @override
  String get specLureWeight => 'Lure weight';

  @override
  String get specLineStrength => 'Line strength';

  @override
  String get gearCurrentLine => 'Current line';

  @override
  String get gearChangedToday => 'Changed today';

  @override
  String get gearSpooled => 'Spooled';

  @override
  String get gearLineHealth => 'Line health';

  @override
  String gearLineUsed(int pct) {
    return '$pct% used';
  }

  @override
  String gearLineSessions(int sessions, int months, int interval) {
    return '$sessions sessions since the last change · replace every $months months or $interval sessions';
  }

  @override
  String get gearNoLine => 'No line logged yet';

  @override
  String get gearLogLine => 'Log line';

  @override
  String gearLineSheetTitle(String name) {
    return 'New line on $name';
  }

  @override
  String get gearLineType => 'Line type';

  @override
  String get gearLineBrand => 'Line brand';

  @override
  String get gearLineStrength => 'Strength (lb)';

  @override
  String get gearSpoolDate => 'Spooled on';

  @override
  String get lineTypeBraid => 'Braid';

  @override
  String get lineTypeMono => 'Mono';

  @override
  String get lineTypeFluoro => 'Fluorocarbon';

  @override
  String gearUpkeepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upkeep tasks',
      one: '1 upkeep task',
      zero: 'No upkeep tasks',
    );
    return '$_temp0';
  }

  @override
  String get gearAddTask => 'Add upkeep task';

  @override
  String get gearTaskName => 'Task';

  @override
  String get gearTaskHint => 'For example: clean and grease';

  @override
  String get gearEveryDays => 'Every how many days';

  @override
  String get gearEverySessions => 'Every how many trips';

  @override
  String get gearTaskNeedsName => 'Name the task.';

  @override
  String get gearTaskNeedsInterval => 'Set days, trips or both.';

  @override
  String get gearFilterAll => 'All';

  @override
  String get gearFilterOk => 'Up to date';

  @override
  String get gearDueToday => 'Due today';

  @override
  String gearDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String gearOverdueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String gearTripsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips left',
      one: '1 trip left',
      zero: 'Due now',
    );
    return '$_temp0';
  }

  @override
  String gearEveryDaysText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String gearEveryTripsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $count trips',
      one: 'every trip',
    );
    return '$_temp0';
  }

  @override
  String gearLastDone(String date) {
    return 'Last done $date';
  }

  @override
  String get gearNeverDone => 'Not done yet';

  @override
  String gearTripsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips since',
      one: '1 trip since',
    );
    return '$_temp0';
  }

  @override
  String get gearReplaceLine => 'Replace fishing line';

  @override
  String get gearMarkDone => 'Mark done';

  @override
  String get gearUpkeepEmptyTitle => 'No upkeep yet';

  @override
  String get gearUpkeepEmptyBody =>
      'Open a gear item and add a task, like cleaning a reel every 3 months.';

  @override
  String get gearScanHint => 'Centre your gear in the frame';

  @override
  String get gearScanLabel => 'Point at the reel, rod or its box';

  @override
  String get gearScanTake => 'Take photo';

  @override
  String get gearScanGallery => 'Choose a photo';

  @override
  String get gearAnalysing => 'Identifying your gear…';

  @override
  String get gearAnalysingSub => 'Reading the label';

  @override
  String get gearReviewTitle => 'Review and save';

  @override
  String get gearAiIdentified => 'AI identified';

  @override
  String get gearAiFilled => 'Filled in by AI: check and edit';

  @override
  String get gearAiMark => 'AI';

  @override
  String get gearFillYourself => 'Fill in yourself';

  @override
  String gearConfidence(int pct) {
    return '$pct% sure';
  }

  @override
  String get gearScanAgain => 'Scan again';

  @override
  String get gearSaveToList => 'Save to my gear';

  @override
  String get gearScanOff =>
      'Gear scan is not available right now. Add the details yourself.';

  @override
  String get gearScanQuota =>
      'You have used today\'s scans. Try again tomorrow.';

  @override
  String get gearScanFailed =>
      'Could not read the gear. Try a clearer photo or add it yourself.';

  @override
  String get gearScanNothing =>
      'Nothing readable found. Fill in the details yourself.';

  @override
  String get gearFormNew => 'Add gear';

  @override
  String get gearFormEdit => 'Edit gear';

  @override
  String get gearNameRequired => 'Give it a name.';

  @override
  String get gearPriceInvalid => 'Enter the price as a number.';

  @override
  String get gearEdit => 'Edit';

  @override
  String get gearDelete => 'Delete gear';

  @override
  String gearDeleteConfirm(String name) {
    return 'Delete $name? Its line history and upkeep go too.';
  }

  @override
  String get gearSaveFailed =>
      'Could not save. Check your connection and try again.';

  @override
  String get gearPickDate => 'Pick a date';

  @override
  String get tripShareTitle => 'Share this trip';

  @override
  String get tripShareCommunity => 'Post to Community';

  @override
  String get tripShareApps => 'Share with photos';

  @override
  String get tripShareIntro =>
      'Community posts are text only for now. Share with photos sends them through another app, such as WhatsApp. Your route is never included.';

  @override
  String get tripShareNote =>
      'Only this text and the district are posted. Your route, photos and exact position stay on this phone.';

  @override
  String tripShareText(String duration, String distance, String catches) {
    return 'My fishing trip: $duration h, $distance, catches: $catches.';
  }

  @override
  String get tripLast => 'Your last trip';

  @override
  String get tripAll => 'All trips';

  @override
  String get tripInterrupted => 'This trip was not ended';

  @override
  String get tripInterruptedBody =>
      'Koooi was closed while it was recording. Everything recorded until then is safe. Carry on, or save the trip as finished.';

  @override
  String get tripResume => 'Carry on recording';

  @override
  String get tripFinish => 'Save as finished';

  @override
  String get tripGpsWeak => 'Weak GPS, not recording yet';

  @override
  String get seaTitle => 'Waves and swell';

  @override
  String get waveHeight => 'Wave height';

  @override
  String forecastElsewhere(String place) {
    return 'Your position isn\'t available. These readings are for $place.';
  }

  @override
  String forecastFor(String place) {
    return 'Forecast for $place';
  }

  @override
  String forecastNear(String place) {
    return 'Forecast near $place';
  }

  @override
  String get placeDubai => 'Dubai';

  @override
  String get placeKochi => 'Kochi';

  @override
  String get videoCreate => 'Create video story';

  @override
  String get videoTitle => 'Video story';

  @override
  String get videoTripTitle => 'My fishing trip';

  @override
  String get videoMadeWith => 'Made with Koooi';

  @override
  String get videoLoadingMap => 'Loading the map for your route…';

  @override
  String get videoNoMap =>
      'The map for your route could not be loaded. Connect to the internet and try again. Your trip is safe on this phone.';

  @override
  String get videoRetry => 'Try again';

  @override
  String get videoTooShort =>
      'This trip is too short for a video. The area around the start and end is always left out.';

  @override
  String get videoLength => 'Length';

  @override
  String get videoPhotos => 'Photos in the video';

  @override
  String get videoPrivacy =>
      'The video is made on this phone and only shared when you share it. It shows the shape of your route, the coastline and the times of your photos, so people may recognise the area. The first and last 300 m, place names and coordinates are left out.';

  @override
  String get videoMake => 'Make and share video';

  @override
  String get videoShareAgain => 'Share video';

  @override
  String get videoFailed =>
      'The video could not be made. Check that the phone has free space and try again.';

  @override
  String get videoPreview => 'Video preview. Tap to play or pause.';

  @override
  String videoSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String videoPhotosFit(String count) {
    return 'Tap a photo to leave it out. This length has room for $count, catches first, spread over the trip.';
  }

  @override
  String videoMaking(String percent) {
    return 'Making your video: $percent. Keep Koooi open.';
  }

  @override
  String get pushOpen => 'Open';

  @override
  String inboxUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String inboxTideWindow(String start, String end) {
    return 'Good fishing window tomorrow, $start to $end: the tide turns while wind and swell stay calm.';
  }

  @override
  String inboxGearLine(String gear) {
    return 'Line on $gear';
  }

  @override
  String inboxGearDue(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gear tasks need attention: $names',
      one: '1 gear task needs attention: $names',
    );
    return '$_temp0';
  }

  @override
  String inboxEventTomorrow(String club, String time) {
    return '$club has an event tomorrow at $time.';
  }

  @override
  String get inboxEventTomorrowAny => 'A club event starts tomorrow.';

  @override
  String inboxAdvisoryDanger(String title) {
    return 'Safety warning: $title';
  }

  @override
  String inboxAdvisoryCaution(String title) {
    return 'Safety notice: $title';
  }

  @override
  String get inboxPushNote =>
      'These switches also decide what reaches this phone as a notification.';

  @override
  String get inboxPrefTides => 'Good fishing windows (the evening before)';

  @override
  String get inboxPrefGear => 'Gear upkeep that is due';

  @override
  String get inboxPrefClubs => 'Club events (the day before)';

  @override
  String get inboxPrefAdvisories => 'Safety notices for my area';

  @override
  String get diaryCollection => 'Collection';

  @override
  String collectionProgress(int caught, int total) {
    return '$caught of $total fish caught';
  }

  @override
  String get collectionEverywhere => 'Everywhere';

  @override
  String get collectionAll => 'All';

  @override
  String get collectionCaught => 'Caught';

  @override
  String get collectionNotCaught => 'Not caught yet';

  @override
  String get collectionSearch => 'Search fish';

  @override
  String get collectionNoMatch => 'No fish match.';

  @override
  String collectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catches',
      one: '1 catch',
    );
    return '$_temp0';
  }

  @override
  String collectionNoPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count catches have no place, so they count only under Everywhere.',
      one: '1 catch has no place, so it counts only under Everywhere.',
    );
    return '$_temp0';
  }

  @override
  String get collectionFirst => 'First catch';

  @override
  String get collectionLatest => 'Latest catch';

  @override
  String get collectionLongest => 'Longest';

  @override
  String get collectionHeaviest => 'Heaviest';

  @override
  String get collectionLivesIn => 'Lives in';

  @override
  String get collectionRelease =>
      'This fish is under pressure. Please release it.';

  @override
  String get collectionSaved =>
      'Offline. This is your collection from the last time it loaded.';

  @override
  String get collectionFailed => 'Couldn\'t load your collection';

  @override
  String get collectionFailedBody => 'Check your connection and try again.';

  @override
  String get collectionSignIn => 'Sign in to start your fish collection';

  @override
  String get collectionSignInBody =>
      'Every kind of fish you catch fills a card. Only you can see it.';

  @override
  String get recordsTitle => 'Personal records';

  @override
  String get recordsOwn => 'From the sizes you entered yourself.';

  @override
  String get recordsEmpty =>
      'Add a length or weight when you log a fish, and your records appear here.';

  @override
  String get recordsWaiting => 'A new catch of this fish is waiting to sync.';

  @override
  String get recordsSaved =>
      'Offline. These are your records from the last time they loaded.';

  @override
  String get recordsFailed => 'Couldn\'t load your records.';

  @override
  String get recordsNotOnPhone =>
      'This catch isn\'t on this phone yet. Sync your diary to see it.';
}
