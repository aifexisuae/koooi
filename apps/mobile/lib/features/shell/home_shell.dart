import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/data_providers.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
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
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Plan has its own button; elsewhere this is the way back to a
          // running trip, and to ending it.
          if (shell.currentIndex != 0 &&
              flagOn(ref, 'trip.tracker') &&
              ref.watch(trackRecorderProvider) != null)
            Material(
              color: KoooiTokens.danger,
              child: InkWell(
                key: const Key('tripStrip'),
                onTap: () => context.push('/trip/live'),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: KoooiTokens.space2,
                    children: [
                      const Icon(
                        Icons.fiber_manual_record,
                        color: Colors.white,
                        size: 14,
                      ),
                      Flexible(
                        child: Text(
                          l.tripInProgress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          KoooiNavBar(
            selectedIndex: shell.currentIndex,
            onSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            items: [
              (Icons.event_note_outlined, Icons.event_note, l.tabPlan),
              (Icons.map_outlined, Icons.map, l.tabMap),
              (Icons.add_a_photo_outlined, Icons.add_a_photo, l.tabLogCatch),
              (Icons.forum_outlined, Icons.forum, l.tabCommunity),
              (Icons.storefront_outlined, Icons.storefront, l.tabShops),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom bar with five tabs. The middle tab (Log catch, the main action)
/// is a raised accent tile (polish pass, 8 Dec 2026). Labels shrink to fit
/// one line so long Malayalam labels do not wrap.
class KoooiNavBar extends StatelessWidget {
  const KoooiNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<(IconData, IconData, String)> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: KoooiTokens.colorWhite,
    elevation: 8,
    shadowColor: const Color(0x330F1B33),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 72,
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: KoooiNavItem(
                  icon: items[i].$1,
                  selectedIcon: items[i].$2,
                  label: items[i].$3,
                  selected: i == selectedIndex,
                  raised: i == items.length ~/ 2,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class KoooiNavItem extends StatelessWidget {
  const KoooiNavItem({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.raised = false,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final bool raised;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final colour = selected ? p.primary : KoooiTokens.textMuted;
    final Widget glyph;
    if (raised) {
      // Same 32 px footprint as the other icons so labels line up; the
      // tile is drawn above the bar.
      glyph = SizedBox(
        height: 32,
        child: OverflowBox(
          maxHeight: 52,
          maxWidth: 60,
          child: Transform.translate(
            offset: const Offset(0, -10),
            child: Container(
              width: 60,
              height: 52,
              decoration: BoxDecoration(
                color: p.accent,
                borderRadius: BorderRadius.circular(18),
                border: selected
                    ? Border.all(color: p.blue900, width: 2)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: p.accent.withValues(alpha: 0.45),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(icon, color: KoooiTokens.colorNeutral900, size: 28),
            ),
          ),
        ),
      );
    } else {
      glyph = AnimatedContainer(
        duration: KoooiTokens.motionNormal,
        width: 60,
        height: 32,
        decoration: BoxDecoration(
          color: selected ? p.blue100 : Colors.transparent,
          borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
        ),
        child: Icon(selected ? selectedIcon : icon, color: colour),
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        containedInkWell: true,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              glyph,
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected || raised
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: raised && !selected ? KoooiTokens.text : colour,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
