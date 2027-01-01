// Runs SupabaseAuthRepository against the LOCAL Supabase stack only.
// Skipped unless started with the local URL and key, for example:
//   flutter test test/local --dart-define-from-file=env.local-test.json
// where the file has SUPABASE_URL=http://127.0.0.1:54321, the local
// publishable key and MAILPIT_URL=http://127.0.0.1:54324. Never point this
// at the hosted project.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/home_place.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _url = String.fromEnvironment('SUPABASE_URL');
const _key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const _mailpit = String.fromEnvironment('MAILPIT_URL');
final _isLocal =
    _url.startsWith('http://127.0.0.1') || _url.startsWith('http://localhost');

Future<String> _latestCode(String email) async {
  final client = HttpClient();
  try {
    for (var i = 0; i < 20; i++) {
      final search = await client.getUrl(
        Uri.parse(
          '$_mailpit/api/v1/search?query=${Uri.encodeQueryComponent('to:$email')}',
        ),
      );
      final body = jsonDecode(
        await (await search.close()).transform(utf8.decoder).join(),
      );
      final messages = body['messages'] as List<dynamic>;
      if (messages.isNotEmpty) {
        final req = await client.getUrl(
          Uri.parse('$_mailpit/api/v1/message/${messages.first['ID']}'),
        );
        final msg = jsonDecode(
          await (await req.close()).transform(utf8.decoder).join(),
        );
        final match = RegExp(r'\b(\d{6})\b').firstMatch(msg['Text'] as String);
        if (match != null) return match.group(1)!;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  } finally {
    client.close();
  }
  throw StateError('no code email for $email');
}

void main() {
  test(
    'email code sign-in, profile setup and consents on the local stack',
    () async {
      final repo = SupabaseAuthRepository(
        SupabaseClient(
          _url,
          _key,
          // The app uses Supabase.initialize (PKCE with device storage); a bare
          // client in tests has no storage, so use the implicit flow here.
          authOptions: const AuthClientOptions(
            authFlowType: AuthFlowType.implicit,
          ),
        ),
      );
      final email =
          'mobile${DateTime.now().millisecondsSinceEpoch}@example.test';

      await repo.sendCode(email, locale: 'hi');
      await expectLater(
        repo.verifyCode(email, '000000'),
        throwsA(
          isA<SignInException>().having(
            (e) => e.failure,
            'failure',
            AuthFailure.invalidCode,
          ),
        ),
      );
      await repo.verifyCode(email, await _latestCode(email));
      expect(repo.currentUser?.email, email);

      var profile = await repo.fetchProfile();
      expect(profile.locale, 'hi');
      expect(profile.onboarded, isFalse);

      await repo.saveProfile(
        displayName: 'Mobile Angler',
        home: const HomePlace(
          name: 'Lisbon, Portugal',
          countryCode: 'PT',
          lat: 38.7,
          lng: -9.1,
        ),
        locale: 'ar',
        firstRun: true,
      );
      profile = await repo.fetchProfile();
      expect(profile.onboarded, isTrue);
      expect(profile.locale, 'ar');
      expect(profile.homeName, 'Lisbon, Portugal');

      await repo.signOut();
      expect(repo.currentUser, isNull);
    },
    skip: _isLocal && _key.isNotEmpty && _mailpit.isNotEmpty
        ? false
        : 'needs the local Supabase stack (see file header)',
  );
}
