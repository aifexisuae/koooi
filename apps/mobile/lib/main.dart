import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/env.dart';
import 'data/local_db.dart';
import 'features/account/account_providers.dart';
import 'features/account/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sign-in needs Supabase settings from env.json; without them the app runs
  // in guest mode and the account screen says sign-in is not available yet.
  AuthRepository auth = const UnavailableAuthRepository();
  if (Env.authConfigured) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    auth = SupabaseAuthRepository(Supabase.instance.client);
  }

  runApp(
    ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(LocalDb()),
        authRepositoryProvider.overrideWithValue(auth),
      ],
      child: const KoooiApp(),
    ),
  );
}
