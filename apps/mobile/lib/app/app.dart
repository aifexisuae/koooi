import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'palette.dart';
import 'providers.dart';
import 'router.dart';
import 'theme.dart';

class KoooiApp extends ConsumerStatefulWidget {
  const KoooiApp({super.key});

  @override
  ConsumerState<KoooiApp> createState() => _KoooiAppState();
}

class _KoooiAppState extends ConsumerState<KoooiApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).value ?? supportedLocales.first;
    final themeId = ref.watch(themeIdProvider).value;
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: themeId == null ? buildTheme() : buildTheme(themeId),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
    );
  }
}
