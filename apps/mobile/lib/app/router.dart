import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/map/tracks_screen.dart';
import '../features/account/account_screen.dart';
import '../features/account/sign_in_gate.dart';
import '../features/community/community_screen.dart';
import '../features/community/events_screen.dart';
import '../features/diary/diary_screen.dart';
import '../features/diary/share_screen.dart';
import '../features/gear/gear_scan_screen.dart';
import '../features/gear/gear_screen.dart';
import '../features/groups/group_screen.dart';
import '../features/groups/groups_screen.dart';
import '../features/groups/join_group_screen.dart';
import '../features/groups/ledger_screen.dart';
import '../features/learn/learn_screen.dart';
import '../features/log/log_catch_screen.dart';
import '../features/map/map_screen.dart';
import '../features/map/place_screens.dart';
import '../features/map/spot_screen.dart';
import '../features/notifications/inbox_screen.dart';
import '../features/notifications/removals_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/home_shell.dart';
import '../features/shops/shops_screen.dart';
import '../features/support/support_screen.dart';
import '../features/today/today_cards.dart';
import '../features/today/planner_widgets.dart';
import '../features/today/today_screen.dart';
import '../features/trip/checklist_screens.dart';
import '../features/trip/recap_screen.dart';
import '../features/trip/trip_screens.dart';
import '../features/regulations/regulations_screen.dart';
import '../l10n/generated/app_localizations.dart';

/// Five-tab shell: Plan (route /today), Map, Log catch, Community, Shops (doc 04).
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
        _branch('/community', (context) => const CommunityScreen()),
        _branch('/shops', (context) => const ShopsScreen()),
      ],
    ),
    GoRoute(
      path: '/account',
      builder: (context, state) => const AccountScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(path: '/diary', builder: (context, state) => const DiaryScreen()),
    GoRoute(path: '/gear', builder: (context, state) => const GearScreen()),
    GoRoute(
      path: '/gear/scan',
      builder: (context, state) => const GearScanScreen(),
    ),
    GoRoute(path: '/tracks', builder: (context, state) => const TracksScreen()),
    GoRoute(path: '/events', builder: (context, state) => const EventsScreen()),
    GoRoute(path: '/learn', builder: (context, state) => const LearnScreen()),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const InboxScreen(),
    ),
    GoRoute(
      path: '/notifications/removals',
      builder: (context, state) => const RemovalsScreen(),
    ),
    GoRoute(
      path: '/support',
      builder: (context, state) => const SupportScreen(),
    ),
    GoRoute(
      path: '/support/:id',
      builder: (context, state) =>
          TicketScreen(ticketId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/groups',
      builder: (context, state) => _groups(const GroupsScreen()),
    ),
    GoRoute(
      path: '/groups/new',
      builder: (context, state) => _groups(const GroupFormScreen()),
    ),
    GoRoute(
      path: '/groups/join',
      builder: (context, state) => _groups(const JoinGroupScreen()),
    ),
    GoRoute(
      path: '/groups/:id/expenses',
      builder: (context, state) =>
          _groups(LedgerScreen(groupId: state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/groups/:id/trips/:trip',
      builder: (context, state) => _groups(
        LedgerScreen(
          groupId: state.pathParameters['id']!,
          tripId: state.pathParameters['trip'],
        ),
      ),
    ),
    GoRoute(
      path: '/groups/:id',
      builder: (context, state) =>
          _groups(GroupScreen(groupId: state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/learn/:slug',
      builder: (context, state) =>
          ArticleScreen(slug: state.pathParameters['slug']!),
    ),
    GoRoute(
      path: '/events/:id',
      builder: (context, state) =>
          EventScreen(eventId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/offers/:id',
      builder: (context, state) =>
          OfferScreen(offerId: state.pathParameters['id']!),
    ),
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
    GoRoute(
      path: '/place/:slug',
      builder: (context, state) =>
          PublicPlaceScreen(slug: state.pathParameters['slug']!),
    ),
    GoRoute(
      path: '/my-spot/:id',
      builder: (context, state) =>
          MySpotScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/checklist',
      builder: (context, state) =>
          ChecklistStartScreen(initialNote: state.uri.queryParameters['note']),
    ),
    GoRoute(
      path: '/checklist/:id',
      builder: (context, state) =>
          ChecklistScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/today/cards',
      builder: (context, state) => const TodayCardsScreen(),
    ),
    GoRoute(
      path: '/today/day/:date',
      builder: (context, state) {
        final d = DateTime.tryParse(state.pathParameters['date']!);
        if (d == null) return const TodayScreen();
        return PlanDayScreen(date: DateTime(d.year, d.month, d.day));
      },
    ),
    GoRoute(
      path: '/regulations',
      builder: (context, state) => const RegulationsScreen(),
    ),
    GoRoute(
      path: '/checklists',
      builder: (context, state) => const RecentChecklistsScreen(),
    ),
    GoRoute(
      path: '/trip',
      builder: (context, state) => const TripStartScreen(),
    ),
    GoRoute(
      path: '/trip/live',
      builder: (context, state) => const TripLiveScreen(),
    ),
    GoRoute(
      path: '/trip/:id/video',
      builder: (context, state) =>
          RecapScreen(trackId: int.tryParse(state.pathParameters['id']!) ?? -1),
    ),
    GoRoute(
      path: '/trip/:id',
      builder: (context, state) => TripSummaryScreen(
        trackId: int.tryParse(state.pathParameters['id']!) ?? -1,
      ),
    ),
  ],
);

StatefulShellBranch _branch(String path, WidgetBuilder screen) =>
    StatefulShellBranch(
      routes: [
        GoRoute(path: path, builder: (context, state) => screen(context)),
      ],
    );

/// Writing needs an account (FR-01). In prototype mode the gate lets guests
/// through because drafts stay on the device only (see SignInGate).
Widget _signedIn(
  BuildContext context,
  String Function(AppLocalizations) title,
  Widget child,
) => SignInGate(title: title(AppLocalizations.of(context)), child: child);

/// Groups are for signed-in people only.
Widget _groups(Widget child) => Builder(
  builder: (context) => SignInGate(
    title: AppLocalizations.of(context).groupsTitle,
    promptTitle: (l) => l.groupsSignIn,
    promptBody: (l) => l.groupsSignInBody,
    child: child,
  ),
);
