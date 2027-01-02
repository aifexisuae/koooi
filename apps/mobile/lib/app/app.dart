import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/push_messaging.dart';
import '../features/notifications/push_controller.dart';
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
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<String?>? _opened;

  @override
  void initState() {
    super.initState();
    // A tapped push opens the inbox.
    _opened = ref
        .read(pushMessagingProvider)
        ?.opened
        .listen((_) => _router.push('/notifications'));
  }

  @override
  void dispose() {
    _opened?.cancel();
    super.dispose();
  }

  // A push that arrives while the app is open shows as a short note.
  void _showPush(PushNote? note) {
    final messenger = _messenger.currentState;
    final context = _messenger.currentContext;
    if (note == null || messenger == null || context == null) return;
    final l = AppLocalizations.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('pushNote'),
          content: Text(
            note.body.isEmpty ? note.title : '${note.title}\n${note.body}',
          ),
          action: SnackBarAction(
            label: l.pushOpen,
            onPressed: () => _router.push('/notifications'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).value ?? supportedLocales.first;
    final themeId = ref.watch(themeIdProvider).value;
    ref.listen(pushControllerProvider, (_, note) => _showPush(note));
    return MaterialApp.router(
      scaffoldMessengerKey: _messenger,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: themeId == null ? buildTheme() : buildTheme(themeId),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
    );
  }
}
