import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/astronomy.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';

/// Moon phase, sun and moon times and the day's suggested windows for one
/// place (FR-04, doc 05 §6). Worked out on the phone; nothing is sent.
class SkyCard extends StatelessWidget {
  const SkyCard({
    super.key,
    required this.now,
    required this.lat,
    required this.lng,
    required this.utcOffset,
  });
  final DateTime now;
  final double lat;
  final double lng;

  /// The place's time zone; times are shown as wall-clock times in it.
  final Duration utcOffset;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final sky = skyDay(now, lat, lng, utcOffset: utcOffset);
    final windows = feedingWindows(
      now,
      lat: lat,
      lng: lng,
      utcOffset: utcOffset,
    );
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: KoooiTokens.textMuted);
    final moon = moonMomentOf(now, utcOffset);
    String t(DateTime? d) => d == null ? l.skyNone : fmt.time(d);
    return SectionCard(
      key: const Key('skyCard'),
      icon: Icons.nightlight_round,
      tone: TileTone.blue,
      title: l.moonCardTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l.moon(moonPhase(moon))} · ${l.moonLit(fmt.percent(moonIllumination(moon)))}',
            style: const TextStyle(color: KoooiTokens.textMuted),
          ),
          const SizedBox(height: KoooiTokens.space2),
          Wrap(
            spacing: KoooiTokens.space4,
            runSpacing: KoooiTokens.space1,
            children: [
              _Fact(Icons.wb_twilight, l.liveSunrise, t(sky.sunrise)),
              _Fact(Icons.nights_stay_outlined, l.liveSunset, t(sky.sunset)),
              _Fact(Icons.arrow_circle_up, l.skyMoonrise, t(sky.moonrise)),
              _Fact(Icons.arrow_circle_down, l.skyMoonset, t(sky.moonset)),
            ],
          ),
          const SizedBox(height: KoooiTokens.space2),
          for (final w in windows)
            _WindowRow(
              window: w,
              active: !now.isBefore(w.start) && now.isBefore(w.end),
            ),
          const SizedBox(height: KoooiTokens.space2),
          Text(l.moonApproximate, style: muted),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: KoooiTokens.space1),
            child: Icon(icon, size: 18, color: KoooiTokens.textMuted),
          ),
        ),
        TextSpan(text: '$label: '),
        TextSpan(
          text: value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// The windows the angler can still use from [now]: the rest of today's,
/// then tomorrow's.
List<FeedingWindow> upcomingWindows(
  DateTime now,
  double lat,
  double lng,
  Duration utcOffset,
) {
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  return [
      ...feedingWindows(now, lat: lat, lng: lng, utcOffset: utcOffset),
      ...feedingWindows(tomorrow, lat: lat, lng: lng, utcOffset: utcOffset),
    ].where((w) => w.end.isAfter(now)).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
}

extension WindowLabels on AppLocalizations {
  String windowAnchor(WindowAnchor? a) => switch (a) {
    WindowAnchor.moonOverhead => windowOverhead,
    WindowAnchor.moonUnderfoot => windowUnderfoot,
    WindowAnchor.moonrise => windowRise,
    WindowAnchor.moonset => windowSet,
    null => '',
  };
}

class _WindowRow extends StatelessWidget {
  const _WindowRow({required this.window, required this.active});
  final FeedingWindow window;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final major = window.kind == WindowKind.major;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: KoooiTokens.space2,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: KoooiTokens.colorNeutral100)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: WindowKindTag(major: major),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${fmt.time(window.start)} – ${fmt.time(window.end)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  l.windowAnchor(window.anchor),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: KoooiTokens.textMuted),
                ),
              ],
            ),
          ),
          if (active)
            Text(
              l.windowNow,
              style: const TextStyle(
                color: KoooiTokens.success,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

/// "Major" or "Minor" pill for a window.
class WindowKindTag extends StatelessWidget {
  const WindowKindTag({super.key, required this.major});
  final bool major;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space2 + 2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: major ? p.blue100 : p.aqua100,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
      ),
      child: Text(
        major ? l.windowMajor : l.windowMinor,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: major ? p.blue900 : p.aqua700,
        ),
      ),
    );
  }
}
