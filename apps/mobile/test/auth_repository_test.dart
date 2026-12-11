import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('an auth error does not break the signed-in user stream', () async {
    final client = SupabaseClient(
      'http://localhost:1',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(client.dispose);
    final repo = SupabaseAuthRepository(client);
    final errors = <Object>[];
    var googleFailures = 0;
    final users = repo.userChanges().listen((_) {}, onError: errors.add);
    final failures = repo.googleFailures.listen((_) => googleFailures++);
    addTearDown(users.cancel);
    addTearDown(failures.cancel);

    // What supabase_flutter does when a sign-in link returns with an error.
    // ignore: invalid_use_of_internal_member
    client.auth.notifyException(const AuthException('access_denied'));
    await pumpEventQueue();

    expect(errors, isEmpty);
    // No Google sign-in was started, so there is none to report as failed.
    expect(googleFailures, 0);
  });
}
