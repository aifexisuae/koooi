import 'package:go_router/go_router.dart';

import '../features/account/account_screen.dart';
import '../features/account/sign_in_gate.dart';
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
        _branch('/log', (l) => l.tabLogCatch, requiresSignIn: true),
        _branch('/community', (l) => l.tabCommunity),
        _branch('/shops', (l) => l.tabShops),
      ],
    ),
    GoRoute(
      path: '/account',
      builder: (context, state) => const AccountScreen(),
    ),
  ],
);

StatefulShellBranch _branch(
  String path,
  String Function(AppLocalizations) title, {
  bool requiresSignIn = false,
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (context, state) {
        final text = title(AppLocalizations.of(context));
        final screen = PlaceholderScreen(title: text);
        return requiresSignIn ? SignInGate(title: text, child: screen) : screen;
      },
    ),
  ],
);
