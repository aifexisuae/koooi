import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/account_screen.dart';
import '../features/account/sign_in_gate.dart';
import '../features/diary/diary_screen.dart';
import '../features/diary/share_screen.dart';
import '../features/log/log_catch_screen.dart';
import '../features/map/map_screen.dart';
import '../features/map/spot_screen.dart';
import '../features/placeholder/placeholder_screen.dart';
import '../features/shell/home_shell.dart';
import '../features/today/today_screen.dart';
import '../l10n/generated/app_localizations.dart';

/// Five-tab shell: Today, Map, Log catch, Community, Shops (doc 04).
/// Detail screens (spot, diary, share, offers, events) open above the shell.
GoRouter buildRouter() => GoRouter(
  initialLocation: '/today',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(shell: shell),
      branches: [
        _branch('/today', (context) => const TodayScreen()),
        _branch('/map', (context) => const MapScreen()),
        _branch(
          '/log',
          (context) =>
              _signedIn(context, (l) => l.tabLogCatch, const LogCatchScreen()),
        ),
        _branch(
          '/community',
          (context) => _placeholder(context, (l) => l.tabCommunity),
        ),
        _branch(
          '/shops',
          (context) => _placeholder(context, (l) => l.tabShops),
        ),
      ],
    ),
    GoRoute(
      path: '/account',
      builder: (context, state) => const AccountScreen(),
    ),
    GoRoute(path: '/diary', builder: (context, state) => const DiaryScreen()),
    GoRoute(
      path: '/share/:key',
      builder: (context, state) =>
          ShareScreen(entryKey: state.pathParameters['key']!),
    ),
    GoRoute(
      path: '/spot/:id',
      builder: (context, state) =>
          SpotScreen(spotId: state.pathParameters['id']!),
    ),
  ],
);

StatefulShellBranch _branch(String path, WidgetBuilder screen) =>
    StatefulShellBranch(
      routes: [
        GoRoute(path: path, builder: (context, state) => screen(context)),
      ],
    );

Widget _placeholder(
  BuildContext context,
  String Function(AppLocalizations) title,
) => PlaceholderScreen(title: title(AppLocalizations.of(context)));

/// Writing needs an account (FR-01). In prototype mode the gate lets guests
/// through because drafts stay on the device only (see SignInGate).
Widget _signedIn(
  BuildContext context,
  String Function(AppLocalizations) title,
  Widget child,
) => SignInGate(title: title(AppLocalizations.of(context)), child: child);
