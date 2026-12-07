import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final c = ref.watch(liveConditionsProvider).value;
    if (c == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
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
