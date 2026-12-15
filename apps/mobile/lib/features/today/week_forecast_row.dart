import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/conditions_api.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// "Best days this week" (S14-01): one compact card per day, scored on the
/// server from tides, swell, wind and moon. Tap a day to see why. Shows
/// nothing while the forecast is off, offline or has no week yet.
class WeekForecastRow extends ConsumerStatefulWidget {
  const WeekForecastRow({super.key});

  @override
  ConsumerState<WeekForecastRow> createState() => _WeekForecastRowState();
}

class _WeekForecastRowState extends ConsumerState<WeekForecastRow> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final week = ref.watch(liveConditionsProvider).value?.week ?? const [];
    if (week.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final open = _open != null && _open! < week.length ? week[_open!] : null;
    return Padding(
      key: const Key('weekForecast'),
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: KoooiTokens.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: KoooiTokens.space1,
              bottom: KoooiTokens.space2,
            ),
            child: Text(
              l.weekTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: week.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: KoooiTokens.space2),
              itemBuilder: (context, i) => _DayCard(
                day: week[i],
                first: i == 0,
                selected: _open == i,
                onTap: () => setState(() => _open = _open == i ? null : i),
              ),
            ),
          ),
          if (open != null) _Reasons(day: open),
        ],
      ),
    );
  }
}

/// Green, amber, grey and red for excellent, good, fair and poor.
Color weekLabelColor(String label) => switch (label) {
  'excellent' => KoooiTokens.success,
  'good' => KoooiTokens.colorSun400,
  'fair' => KoooiTokens.colorNeutral500,
  _ => KoooiTokens.danger,
};

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.first,
    required this.selected,
    required this.onTap,
  });
  final WeekDayScore day;
  final bool first;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = first ? l.weekToday : Fmt(context).weekday(day.date);
    final rating = l.weekRating(day.label);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: l.weekDayLabel(name, rating),
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surface,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
        child: InkWell(
          key: Key('weekDay-${day.date.toIso8601String().substring(0, 10)}'),
          borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
          onTap: onTap,
          child: SizedBox(
            width: 84,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: KoooiTokens.space1),
                  Icon(
                    Icons.phishing_rounded,
                    size: 28,
                    color: weekLabelColor(day.label),
                  ),
                  const SizedBox(height: KoooiTokens.space1),
                  Text(
                    rating,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Reasons extends StatelessWidget {
  const _Reasons({required this.day});
  final WeekDayScore day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lines = weekReasonLines(context, day);
    return Card(
      key: const Key('weekReasons'),
      margin: const EdgeInsetsDirectional.only(top: KoooiTokens.space2),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${Fmt(context).dateLong(day.date)} · ${l.weekRating(day.label)}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: KoooiTokens.space2),
            for (final line in lines)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: KoooiTokens.space1,
                ),
                child: Text('• $line'),
              ),
            const SizedBox(height: KoooiTokens.space1),
            Text(l.weekExplain, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// The day's reasons in the reader's language, e.g. "Calm swell 0.4 m".
List<String> weekReasonLines(BuildContext context, WeekDayScore day) {
  final l = AppLocalizations.of(context);
  final fmt = Fmt(context);
  final out = <String>[];
  for (final r in day.reasons) {
    switch (r.kind) {
      case 'swell' when r.value != null:
        out.add('${l.weekSwell(r.rating)} ${fmt.number(r.value!)} m');
      case 'wind' when r.value != null:
        out.add(
          '${l.weekWind(r.rating)} ${fmt.number(r.value!, decimals: 0)} km/h',
        );
      case 'tide':
        if (r.turns.isEmpty) {
          out.add(l.weekNoPrimeTide);
        } else {
          for (final t in r.turns) {
            out.add('${l.weekTideTurn(t.window)} ${fmt.time(t.at)}');
          }
        }
      case 'moon':
        final phase = l.weekMoonPhase(r.phase ?? 'none');
        out.add(
          r.phase == null
              ? phase
              : '$phase, ${l.weekMoonDays(r.daysOff.abs())}',
        );
    }
  }
  return out;
}
