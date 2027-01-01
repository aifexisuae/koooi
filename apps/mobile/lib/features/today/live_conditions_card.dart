import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/conditions_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../conditions/conditions_panel.dart';
import 'planner_state.dart';
import 'place_label.dart';
import 'planner_widgets.dart';

/// The full live forecast (FR-04) for the place being planned. Only for
/// today; the tide scene and timeline already show its hours.
class LiveConditionsCard extends ConsumerWidget {
  const LiveConditionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.watch(plannerConditionsProvider).value;
    if (c == null) return const SizedBox.shrink();
    return Padding(
      key: const Key('liveConditions'),
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: KoooiTokens.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KoooiTokens.space2,
        children: [
          if (forecastPlace(context, ref) case final place?)
            Row(
              key: const Key('forecastPlace'),
              spacing: KoooiTokens.space1,
              children: [
                const Icon(Icons.place_outlined, size: 18),
                Expanded(
                  child: Text(
                    place.near
                        ? l.forecastNear(place.name)
                        : l.forecastFor(place.name),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ConditionsPanel(
            c: c,
            now: ref.watch(plannerNowProvider),
            showNow: false,
          ),
        ],
      ),
    );
  }
}

/// Safety notices for the place being planned, on every day and with the
/// forecast off too. Takes no room when there are none.
class SafetyNotices extends ConsumerWidget {
  const SafetyNotices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final a in ref.watch(advisoriesProvider).value ?? const [])
        _AdvisoryCard(a),
    ],
  );
}

/// One safety notice. Danger notices use the error colour.
class _AdvisoryCard extends StatelessWidget {
  const _AdvisoryCard(this.a);
  final Advisory a;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final danger = a.severity == 'danger';
    final (bg, fg) = danger
        ? (scheme.errorContainer, scheme.onErrorContainer)
        : (scheme.secondaryContainer, scheme.onSecondaryContainer);
    return Card(
      key: Key('advisory-${a.id}'),
      color: bg,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              danger ? Icons.warning_amber_rounded : Icons.info_outline,
              color: fg,
            ),
            const SizedBox(width: KoooiTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.advisoryFor(a.regionName),
                    style: theme.labelMedium?.copyWith(color: fg),
                  ),
                  Text(a.title, style: theme.titleMedium?.copyWith(color: fg)),
                  if (a.body != null)
                    Text(a.body!, style: theme.bodyMedium?.copyWith(color: fg)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
