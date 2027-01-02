import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/app.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/device_location.dart';
import 'package:koooi/data/home_place.dart';
import 'package:koooi/data/local_db.dart';
import 'package:koooi/data/nav.dart';
import 'package:koooi/data/place_namer.dart';
import 'package:koooi/features/account/account_screen.dart';
import 'package:koooi/features/account/account_providers.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:material_ui/material_ui.dart';

/// In-memory stand-in for Supabase. Mirrors the server outcomes the screens
/// handle; access rules themselves are tested in supabase/tests.
class FakeAuth implements AuthRepository {
  FakeAuth({AuthUser? user, Profile? profile})
    : _user = user, // ignore: prefer_initializing_formals
      _profile =
          profile ??
          const Profile(
            displayName: null,
            homeName: null,
            locale: 'ml',
            onboarded: false,
          );

  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _user;
  Profile _profile;
  String? sentTo;
  String? sentLocale;
  bool askAdult = false;
  Map<String, Object?>? saved;

  @override
  bool get available => true;
  @override
  AuthUser? get currentUser => _user;
  @override
  Stream<AuthUser?> userChanges() => _changes.stream;

  @override
  Future<void> sendCode(String email, {required String locale}) async {
    sentTo = email;
    sentLocale = locale;
  }

  @override
  Future<void> verifyCode(String email, String code) async {
    if (code != '123456') throw const SignInException(AuthFailure.invalidCode);
    _user = AuthUser(id: 'u1', email: email);
    _changes.add(_user);
  }

  int googleStarts = 0;
  bool googleOpens = true;
  final _googleFailures = StreamController<void>.broadcast();

  @override
  Stream<void> get googleFailures => _googleFailures.stream;

  @override
  Future<void> signInWithGoogle() async {
    googleStarts++;
    if (!googleOpens) throw const SignInException(AuthFailure.google);
  }

  /// The browser returns from Google, with or without a session.
  void googleReturns({AuthUser? user}) {
    if (user == null) return _googleFailures.add(null);
    _user = user;
    _changes.add(user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }

  @override
  Future<String> exportData() async => '{"catches": []}';

  int deletes = 0;
  String? refuseDelete;

  @override
  Future<void> deleteAccount() async {
    if (refuseDelete != null) throw DeleteRefused(refuseDelete!);
    deletes++;
    await signOut();
  }

  @override
  Future<Profile> fetchProfile() async => _profile;

  @override
  Future<bool> requiresAdultConfirmation() async => askAdult;

  @override
  Future<void> saveProfile({
    required String displayName,
    required HomePlace? home,
    required String locale,
    required bool firstRun,
    bool adultConfirmed = false,
  }) async {
    saved = {
      'displayName': displayName,
      'home': home?.name,
      'locale': locale,
      'firstRun': firstRun,
      'adultConfirmed': adultConfirmed,
    };
    _profile = Profile(
      displayName: displayName,
      homeName: home?.name ?? _profile.homeName,
      locale: locale,
      onboarded: true,
    );
  }
}

Future<LocalDb> pumpApp(
  WidgetTester tester,
  AuthRepository auth, {
  String? locale,
  bool prototype = false,
  List<Override> overrides = const [],
}) async {
  final db = LocalDb(NativeDatabase.memory());
  if (locale != null) await db.writeSetting('locale', locale);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(db),
        authRepositoryProvider.overrideWithValue(auth),
        prototypeModeProvider.overrideWithValue(prototype),
        townSearchProvider.overrideWithValue(FakeTownSearch()),
        ...overrides,
      ],
      child: const KoooiApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

const lisbon = HomePlace(
  name: 'Lisbon, Portugal',
  countryCode: 'PT',
  lat: 38.7,
  lng: -9.1,
);

/// Knows two towns, and fails for "boom".
class FakeTownSearch implements TownSearch {
  final asked = <String>[];
  @override
  Future<List<FoundTown>> search(String text, String language) async {
    asked.add(text);
    if (text == 'boom') throw Exception('offline');
    return [
      if ('Lisbon'.startsWith(text))
        (place: lisbon, town: 'Lisbon', detail: 'Portugal'),
    ];
  }
}

class FakePhone implements DeviceLocation {
  FakePhone(this.at);
  DevicePosition? at;
  int settings = 0;
  @override
  Future<DevicePosition> current() async =>
      at ?? (throw const LocationException(LocationProblem.denied));
  @override
  Future<DevicePosition?> currentIfAllowed() async => at;
  @override
  Future<void> openSettings() async => settings++;
  @override
  Stream<NavFix> watch({
    bool background = false,
    String backgroundNotice = '',
  }) => const Stream.empty();
}

/// The phone is in Abu Dhabi.
class FakeTownNamer implements PlaceNamer {
  @override
  Future<String?> nameAt(double lat, double lng, String language) async => null;
  @override
  Future<HomePlace?> townAt(double lat, double lng, String language) async =>
      homePlaceFrom(
        ['Al Bateen', 'Abu Dhabi', 'Abu Dhabi', 'United Arab Emirates', 'ae'],
        lat,
        lng,
      );
}

Future<void> searchHome(WidgetTester tester, String text) async {
  await tapVisible(tester, find.byKey(const Key('home')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('homeSearch')), text);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view, then taps it: the account screens scroll.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

Future<void> openAccount(WidgetTester tester) async {
  await tapVisible(tester, find.byIcon(Icons.account_circle_outlined).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'without Supabase settings the account screen says sign-in is not available',
    (tester) async {
      final db = await pumpApp(
        tester,
        const UnavailableAuthRepository(),
        locale: 'en',
      );
      addTearDown(db.close);
      await openAccount(tester);
      expect(
        find.textContaining('Sign-in is not available yet'),
        findsOneWidget,
      );
    },
  );

  testWidgets('welcome language chips switch the app language', (tester) async {
    final db = await pumpApp(tester, FakeAuth(), locale: 'en');
    addTearDown(db.close);
    await openAccount(tester);
    expect(find.text('Fish smarter, every trip'), findsOneWidget);
    await tapVisible(tester, find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(await db.readSetting('locale'), 'hi');
    expect(find.text('हर यात्रा में बेहतर मछली पकड़ें'), findsOneWidget);
  });

  testWidgets('guests are asked to sign in before logging a catch', (
    tester,
  ) async {
    final db = await pumpApp(tester, FakeAuth(), locale: 'en');
    addTearDown(db.close);
    await tapVisible(tester, find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to log your catches'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('email')), findsOneWidget);
  });

  testWidgets('prototype mode lets guests try logging on the device', (
    tester,
  ) async {
    final db = await pumpApp(tester, FakeAuth(), locale: 'en', prototype: true);
    addTearDown(db.close);
    await tapVisible(tester, find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to log your catches'), findsNothing);
  });

  testWidgets('email code sign-in, first-run setup and language change', (
    tester,
  ) async {
    final auth = FakeAuth();
    final db = await pumpApp(tester, auth, locale: 'en');
    addTearDown(db.close);
    await openAccount(tester);

    await tester.enterText(find.byKey(const Key('email')), 'not-an-email');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Send code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('email')),
      ' Angler@Example.test ',
    );
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Send code'));
    await tester.pumpAndSettle();
    expect(auth.sentTo, 'angler@example.test');
    expect(auth.sentLocale, 'en');
    expect(find.textContaining('angler@example.test'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('That code is wrong'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Set up your profile'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('displayName')), 'Test Angler');
    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(find.text('Choose your home location.'), findsOneWidget);
    await searchHome(tester, 'Lisb');
    await tapVisible(tester, find.text('Lisbon'));
    await tester.pumpAndSettle();
    expect(find.text('Lisbon, Portugal'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(
      find.text('Please accept the terms of use and the privacy notice.'),
      findsOneWidget,
    );
    expect(auth.saved, isNull);

    await tapVisible(tester, find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('العربية').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('terms')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();

    expect(auth.saved, {
      'displayName': 'Test Angler',
      'home': 'Lisbon, Portugal',
      'locale': 'ar',
      'firstRun': true,
      'adultConfirmed': false,
    });
    expect(await db.readSetting('locale'), 'ar');
    // Saving moves on: the account screen closes and the app is in Arabic.
    expect(find.byKey(const Key('save')), findsNothing);
    expect(find.byIcon(Icons.account_circle_outlined), findsWidgets);
    final context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);

    // Editing later also returns to the app after saving.
    await openAccount(tester);
    expect(find.text('حسابك'), findsWidgets);
    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save')), findsNothing);
    expect(auth.saved?['firstRun'], false);
  });

  final googleOn = enabledFlagsProvider.overrideWith(
    (ref) async => {'auth.google_mobile'},
  );

  testWidgets('Google sign-in stays hidden while its flag is off', (
    tester,
  ) async {
    final db = await pumpApp(tester, FakeAuth(), locale: 'en');
    addTearDown(db.close);
    await openAccount(tester);
    expect(find.byKey(const Key('email')), findsOneWidget);
    expect(find.byKey(const Key('google')), findsNothing);
  });

  testWidgets('Google sign-in can be retried, then leads to first-run setup', (
    tester,
  ) async {
    final auth = FakeAuth()..googleOpens = false;
    final db = await pumpApp(tester, auth, locale: 'en', overrides: [googleOn]);
    addTearDown(db.close);
    await openAccount(tester);
    const failed = 'Google sign-in did not finish. Please try again.';

    // The browser did not open.
    expect(find.text('Continue with Google'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('google')));
    await tester.pumpAndSettle();
    expect(find.text(failed), findsOneWidget);

    // Opened, then cancelled: the form stays and the message comes back.
    auth.googleOpens = true;
    await tapVisible(tester, find.byKey(const Key('google')));
    await tester.pumpAndSettle();
    expect(find.text(failed), findsNothing);
    auth.googleReturns();
    await tester.pumpAndSettle();
    expect(find.text(failed), findsOneWidget);
    expect(find.byKey(const Key('email')), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('google')));
    await tester.pumpAndSettle();
    auth.googleReturns(
      user: const AuthUser(id: 'u1', email: 'g@example.test'),
    );
    await tester.pumpAndSettle();
    expect(auth.googleStarts, 3);
    expect(find.text('Set up your profile'), findsOneWidget);
    // The new account defaults to Malayalam; setup offers the app language.
    expect(
      find.descendant(
        of: find.byKey(const Key('language')),
        matching: find.text('English'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('18+ confirmation is required when the server asks for it', (
    tester,
  ) async {
    final auth = FakeAuth(
      user: const AuthUser(id: 'u1', email: 'a@example.test'),
    )..askAdult = true;
    final db = await pumpApp(tester, auth, locale: 'en');
    addTearDown(db.close);
    await openAccount(tester);

    await tester.enterText(find.byKey(const Key('displayName')), 'Test Angler');
    await searchHome(tester, 'Lisbon');
    await tapVisible(tester, find.text('Portugal'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('terms')));
    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(find.text('Please confirm you are 18 or older.'), findsOneWidget);
    expect(auth.saved, isNull);

    await tapVisible(tester, find.byKey(const Key('adult')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(auth.saved?['adultConfirmed'], true);
  });

  testWidgets('restored session adopts the language saved on the account', (
    tester,
  ) async {
    final auth = FakeAuth(
      user: const AuthUser(id: 'u1', email: 'a@example.test'),
      profile: const Profile(
        displayName: 'Angler',
        homeName: 'Ernakulam',
        locale: 'hi',
        onboarded: true,
      ),
    );
    final db = await pumpApp(tester, auth, locale: 'en');
    addTearDown(db.close);

    // Signed-in users see the Log catch tab itself, not the prompt.
    await tapVisible(tester, find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to log your catches'), findsNothing);

    await openAccount(tester);
    expect(await db.readSetting('locale'), 'hi');
    expect(find.text('आपका खाता'), findsWidgets);

    await tapVisible(tester, find.byKey(const Key('signOut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('email')), findsOneWidget);
  });

  const signedIn = AuthUser(id: 'u1', email: 'a@example.test');
  const fromKerala = Profile(
    displayName: 'Angler',
    homeName: 'Thiruvananthapuram',
    locale: 'en',
    onboarded: true,
  );

  testWidgets('a new angler gets the town the phone is in, at town level', (
    tester,
  ) async {
    final auth = FakeAuth(user: signedIn);
    final db = await pumpApp(
      tester,
      auth,
      locale: 'en',
      overrides: [
        deviceLocationProvider.overrideWithValue(
          FakePhone((lat: 24.4539, lng: 54.3773)),
        ),
        placeNamerProvider.overrideWithValue(FakeTownNamer()),
      ],
    );
    addTearDown(db.close);
    await openAccount(tester);
    expect(find.text('Abu Dhabi, United Arab Emirates'), findsOneWidget);
    expect(find.textContaining('From your current location'), findsOneWidget);
    expect(find.textContaining('Al Bateen'), findsNothing);
  });

  testWidgets('a saved home stays until the angler uses their location', (
    tester,
  ) async {
    final auth = FakeAuth(user: signedIn, profile: fromKerala);
    final phone = FakePhone(null);
    final db = await pumpApp(
      tester,
      auth,
      locale: 'en',
      overrides: [
        deviceLocationProvider.overrideWithValue(phone),
        placeNamerProvider.overrideWithValue(FakeTownNamer()),
      ],
    );
    addTearDown(db.close);
    await openAccount(tester);
    expect(find.text('Thiruvananthapuram'), findsNWidgets(2));

    // Location is off: say so, with a way to the phone's settings.
    await tapVisible(tester, find.byKey(const Key('home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('homeHere')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Location is off for Koooi'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    expect(phone.settings, 1);

    phone.at = (lat: 24.4539, lng: 54.3773);
    await tester.tap(find.byKey(const Key('homeHere')));
    await tester.pumpAndSettle();
    expect(find.text('Abu Dhabi, United Arab Emirates'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(auth.saved?['home'], 'Abu Dhabi, United Arab Emirates');
  });

  testWidgets('home search says when nothing is found or it fails', (
    tester,
  ) async {
    final auth = FakeAuth(user: signedIn, profile: fromKerala);
    final db = await pumpApp(tester, auth, locale: 'en');
    addTearDown(db.close);
    await openAccount(tester);
    await searchHome(tester, 'Qqqq');
    expect(find.textContaining('No places found'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('homeSearch')), 'boom');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.textContaining("Search isn't working"), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('homeSearch')))).pop();
    await tester.pumpAndSettle();

    // Saving without a change keeps the home.
    await tapVisible(tester, find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(auth.saved?['home'], isNull);
  });

  test('home places are at town level, anywhere in the world', () {
    final home = homePlaceFrom(
      ['Ponsonby', 'Auckland', 'Auckland', 'New Zealand', 'nz'],
      -36.8485,
      174.7633,
    )!;
    expect(home.name, 'Auckland, New Zealand');
    expect((home.countryCode, home.lat, home.lng), ('NZ', -36.8, 174.8));
    // No town: its area. At sea, or a name the phone can't give: nothing.
    expect(
      homePlaceFrom(['', '', 'Nordland', 'Norway', 'NO'], 67, 15)?.name,
      'Nordland, Norway',
    );
    expect(
      homePlaceFrom(['', 'Singapore', '', 'Singapore', 'SG'], 1, 104)?.name,
      'Singapore',
    );
    expect(homePlaceFrom(['', '', '', '', ''], 0, 0), isNull);
    expect(homePlaceFrom(const [], 0, 0), isNull);
    final found = townFromJson({
      'name': 'Springfield',
      'area': 'Illinois',
      'country': 'United States',
      'country_code': 'US',
      'lat': 39.8,
      'lng': -89,
    });
    expect(found.detail, 'Illinois, United States');
    expect(found.place.name, 'Springfield, United States');
  });

  testWidgets('deleting the account needs DELETE typed and signs out', (
    tester,
  ) async {
    final auth = FakeAuth(
      user: const AuthUser(id: 'u1', email: 'a@example.test'),
      profile: const Profile(
        displayName: 'Angler',
        homeName: 'Ernakulam',
        locale: 'en',
        onboarded: true,
      ),
    )..refuseDelete = 'staff_account';
    final db = await pumpApp(tester, auth, locale: 'en');
    addTearDown(db.close);
    await openAccount(tester);

    await tapVisible(tester, find.byKey(const Key('deleteAccount')));
    await tester.pumpAndSettle();
    final confirm = find.byKey(const Key('deleteConfirmButton'));
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('deleteConfirm')), 'delete');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('deleteConfirm')), 'DELETE');
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(
      find.text('Staff accounts are closed by an administrator.'),
      findsOneWidget,
    );
    expect(auth.deletes, 0);

    auth.refuseDelete = null;
    await tapVisible(tester, find.byKey(const Key('deleteAccount')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('deleteConfirm')), 'DELETE');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deleteConfirmButton')));
    await tester.pumpAndSettle();
    expect(auth.deletes, 1);
    expect(auth.currentUser, isNull);
  });

  testWidgets('legal pages open on the website in the app language', (
    tester,
  ) async {
    final opened = <Uri>[];
    final auth = FakeAuth(
      user: const AuthUser(id: 'u1', email: 'a@example.test'),
      profile: const Profile(
        displayName: 'Angler',
        homeName: 'Ernakulam',
        locale: 'ml',
        onboarded: true,
      ),
    );
    final db = await pumpApp(
      tester,
      auth,
      locale: 'ml',
      overrides: [
        webUrlProvider.overrideWithValue('https://koooi.example'),
        linkOpenerProvider.overrideWithValue((uri) async => opened.add(uri)),
      ],
    );
    addTearDown(db.close);
    await openAccount(tester);
    await tapVisible(tester, find.byKey(const Key('legalPrivacy')));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://koooi.example/ml/legal/privacy')]);
    // No support desk without a backend.
    expect(find.byKey(const Key('openSupport')), findsNothing);
  });

  testWidgets('my data is downloaded from the account screen', (tester) async {
    final shared = <String>[];
    final db = await pumpApp(
      tester,
      FakeAuth(
        user: const AuthUser(id: 'u1', email: 'a@example.test'),
        profile: const Profile(
          displayName: 'Angler',
          homeName: 'Ernakulam',
          locale: 'en',
          onboarded: true,
        ),
      ),
      overrides: [
        shareExportProvider.overrideWithValue((json) async => shared.add(json)),
      ],
    );
    addTearDown(db.close);
    await openAccount(tester);
    await tapVisible(tester, find.byKey(const Key('exportData')));
    await tester.pumpAndSettle();
    expect(shared, ['{"catches": []}']);
  });
}
