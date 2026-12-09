import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// Live forecast (FR-04) when the conditions.open_meteo flag is on. Shows
/// nothing when the flag is off, offline or without a backend, so the
/// sample cards below still explain the screen.
class LiveConditionsCard extends ConsumerWidget {
  const LiveConditionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(advisoriesProvider).value ?? const [];
    final c = ref.watch(liveConditionsProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in notices) _AdvisoryCard(a),
        if (c != null) _conditions(context, ref, c),
      ],
    );
  }

  Widget _conditions(BuildContext context, WidgetRef ref, LiveConditions c) {
    final l = AppLocalizations.of(context);
    final tides = c.nextTides(ref.watch(nowProvider));
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    String n(double v, [int d = 0]) => fmt.number(v, decimals: d);
    final facts = <(IconData, String, String)>[
      if (c.tempC != null) (Icons.thermostat, l.liveAir, '${n(c.tempC!)} °C'),
      if (c.windKmh != null) (Icons.air, l.liveWind, '${n(c.windKmh!)} km/h'),
      if (c.rainChancePct != null)
        (Icons.umbrella_outlined, l.liveRain, '${n(c.rainChancePct!)}%'),
      if (c.waveM != null) (Icons.waves, l.liveWaves, '${n(c.waveM!, 1)} m'),
      if (c.seaTempC != null) (Icons.water, l.liveSea, '${n(c.seaTempC!)} °C'),
      if (tides.high != null)
        (Icons.arrow_upward, l.liveHighTide, _hm(tides.high!.at)),
      if (tides.low != null)
        (Icons.arrow_downward, l.liveLowTide, _hm(tides.low!.at)),
      if (c.sunrise != null) (Icons.wb_twilight, l.liveSunrise, c.sunrise!),
      if (c.sunset != null)
        (Icons.nights_stay_outlined, l.liveSunset, c.sunset!),
    ];
    return Card(
      key: const Key('liveConditions'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.liveConditionsTitle, style: theme.titleMedium),
            const SizedBox(height: KoooiTokens.space2),
            Wrap(
              spacing: KoooiTokens.space4,
              runSpacing: KoooiTokens.space2,
              children: [
                for (final (icon, label, value) in facts)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 20),
                      const SizedBox(width: KoooiTokens.space1),
                      Text('$label: '),
                      // Numbers and units stay left to right in Arabic.
                      Text(value, textDirection: TextDirection.ltr),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space2),
            if (c.tides.isNotEmpty)
              Text(
                l.liveTideNote,
                style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
              ),
            if (c.fetchedAt != null)
              Text(
                l.updatedMinutesAgo(
                  DateTime.now().difference(c.fetchedAt!).inMinutes,
                ),
                key: const Key('liveUpdated'),
                style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
              ),
            Text(
              c.attribution,
              style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

String _hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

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
