import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../conditions/conditions_panel.dart';
import 'planner_state.dart';

/// Live forecast (FR-04) when the conditions.open_meteo flag is on, for the
/// place being planned, while today is the selected day. Safety notices
/// show on every day. Shows no forecast when the flag is off, offline or
/// without a backend, so the sample cards below still explain the screen.
class LiveConditionsCard extends ConsumerWidget {
  const LiveConditionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(advisoriesProvider).value ?? const [];
    final c = ref.watch(plannerDayOffsetProvider) == 0
        ? ref.watch(plannerConditionsProvider).value
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in notices) _AdvisoryCard(a),
        if (c != null) _conditions(context, ref, c),
        // Real builds always point to the official warnings.
        if (ref.watch(plannerConditionsProvider).value != null ||
            !ref.watch(prototypeModeProvider))
          const OfficialAdvisoriesLink(),
      ],
    );
  }

  Widget _conditions(BuildContext context, WidgetRef ref, LiveConditions c) {
    final l = AppLocalizations.of(context);
    // No card around it: the "now" block is its own gradient card, like
    // the top of a weather app.
    return Padding(
      key: const Key('liveConditions'),
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: KoooiTokens.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: KoooiTokens.space1,
              bottom: KoooiTokens.space2,
            ),
            child: Text(
              l.liveConditionsTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ConditionsPanel(c: c, now: ref.watch(nowProvider)),
        ],
      ),
    );
  }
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
