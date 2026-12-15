import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/app.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/local_db.dart';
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
            regionId: null,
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
  Future<List<District>> districts(String locale) async => const [
    District('d-tsr', 'Thrissur'),
    District('d-ekm', 'Ernakulam'),
  ];

  @override
  Future<bool> requiresAdultConfirmation() async => askAdult;

  @override
  Future<void> saveProfile({
    required String displayName,
    required String regionId,
    required String locale,
    required bool firstRun,
    bool adultConfirmed = false,
  }) async {
    saved = {
      'displayName': displayName,
      'regionId': regionId,
      'locale': locale,
      'firstRun': firstRun,
      'adultConfirmed': adultConfirmed,
    };
    _profile = Profile(
      displayName: displayName,
      regionId: regionId,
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
        ...overrides,
      ],
      child: const KoooiApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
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
    await tapVisible(tester, find.byKey(const Key('district')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Thrissur').last);
    await tester.pumpAndSettle();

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
      'regionId': 'd-tsr',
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
    await tapVisible(tester, find.byKey(const Key('district')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Ernakulam').last);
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
        regionId: 'd-ekm',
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

  testWidgets('deleting the account needs DELETE typed and signs out', (
    tester,
  ) async {
    final auth = FakeAuth(
      user: const AuthUser(id: 'u1', email: 'a@example.test'),
      profile: const Profile(
        displayName: 'Angler',
        regionId: 'd-ekm',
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
        regionId: 'd-ekm',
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
}
