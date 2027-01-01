import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../notifications/push_controller.dart';
import '../placeholder/placeholder_screen.dart';

/// Language switch, notifications and account entry, shared by every tab's
/// app bar.
List<Widget> commonAppBarActions(BuildContext context) {
  final l = AppLocalizations.of(context);
  return [
    const LanguageMenu(),
    IconButton(
      icon: const Icon(Icons.palette_outlined),
      tooltip: l.settings,
      onPressed: () => context.push('/settings'),
    ),
    const NotificationBell(),
    IconButton(
      icon: const Icon(Icons.account_circle_outlined),
      tooltip: l.account,
      onPressed: () => context.push('/account'),
    ),
  ];
}

/// Opens the inbox; a badge shows the unread count. Only for signed-in
/// members (guests have no inbox).
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(notificationsApiProvider) == null ||
        ref.watch(signedInUidProvider) == null) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    return IconButton(
      key: const Key('notificationBell'),
      tooltip: unread > 0 ? l.inboxUnread(unread) : l.inboxTitle,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () async {
        await context.push('/notifications');
        ref.invalidate(unreadCountProvider);
      },
    );
  }
}
