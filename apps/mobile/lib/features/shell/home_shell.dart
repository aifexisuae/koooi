import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../l10n/generated/app_localizations.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps diary sync alive: it runs on sign-in and after each save.
    ref.listen(syncControllerProvider, (_, _) {});
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.wb_sunny_outlined),
            label: l.tabToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            label: l.tabMap,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_a_photo_outlined),
            label: l.tabLogCatch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.forum_outlined),
            label: l.tabCommunity,
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            label: l.tabShops,
          ),
        ],
      ),
    );
  }
}
