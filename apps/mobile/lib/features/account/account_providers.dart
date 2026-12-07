import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repository.dart';

/// Overridden in main() (Supabase or unavailable) and in tests (fake).
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const UnavailableAuthRepository(),
);

/// Current user; starts with the restored session so it survives restarts.
final authUserProvider = StreamProvider<AuthUser?>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  yield repo.currentUser;
  yield* repo.userChanges();
});

final profileProvider = FutureProvider<Profile?>((ref) async {
  final user = await ref.watch(authUserProvider.future);
  if (user == null) return null;
  return ref.watch(authRepositoryProvider).fetchProfile();
});
