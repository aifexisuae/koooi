import 'package:go_router/go_router.dart';

import '../features/placeholder/placeholder_screen.dart';
import '../features/shell/home_shell.dart';
import '../l10n/generated/app_localizations.dart';

/// Five-tab shell: Today, Map, Log catch, Community, Shops (doc 04).
GoRouter buildRouter() => GoRouter(
  initialLocation: '/today',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(shell: shell),
      branches: [
        _branch('/today', (l) => l.tabToday),
        _branch('/map', (l) => l.tabMap),
        _branch('/log', (l) => l.tabLogCatch),
        _branch('/community', (l) => l.tabCommunity),
        _branch('/shops', (l) => l.tabShops),
      ],
    ),
  ],
);

StatefulShellBranch _branch(
  String path,
  String Function(AppLocalizations) title,
) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (context, state) =>
          PlaceholderScreen(title: title(AppLocalizations.of(context))),
    ),
  ],
);
