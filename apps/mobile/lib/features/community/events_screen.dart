import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../../ui/brand.dart';
import 'live_events.dart';

/// Clubs and events list (FR-09). Live once the clubs.events flag is on;
/// samples until then.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(liveEventsProvider)) return const LiveEventsScreen();
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.clubsAndEvents),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          for (final e in SampleData.events)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                bottom: KoooiTokens.space3,
              ),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsetsDirectional.all(
                    KoooiTokens.space3,
                  ),
                  leading: Icon(
                    Icons.emoji_events_outlined,
                    color: context.palette.accent,
                    size: 36,
                  ),
                  title: Text(e.title.of(locale)),
                  subtitle: Text(
                    [
                      e.club.of(locale),
                      fmt.dateLong(e.startsAt),
                      e.district.of(locale),
                      l.eventEntries(e.entries),
                    ].join('\n'),
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/events/${e.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Event details: rules, date, entries and an entry button (FR-09).
class EventScreen extends ConsumerWidget {
  const EventScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(liveEventsProvider)) {
      return LiveEventScreen(eventId: eventId);
    }
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final e = SampleData.events.where((x) => x.id == eventId).firstOrNull;
    if (e == null) {
      return Scaffold(
        appBar: AppBar(flexibleSpace: const HeroGradient()),
        body: Center(child: Text(l.spotNotFound)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(e.title.of(locale)),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Row(
            children: [
              Expanded(child: Text(l.eventOrganiser(e.club.of(locale)))),
              const SampleBadge(),
            ],
          ),
          const SizedBox(height: KoooiTokens.space2),
          Text(
            '${fmt.dateLong(e.startsAt)}, ${fmt.time(e.startsAt)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text('${e.district.of(locale)} · ${l.eventEntries(e.entries)}'),
          SectionTitle(l.eventRules),
          Text(e.rules.of(locale)),
          const SizedBox(height: KoooiTokens.space6),
          FilledButton.icon(
            onPressed: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l.eventEnterPrototype))),
            icon: const Icon(Icons.how_to_reg_outlined),
            label: Text(l.eventEnter),
          ),
        ],
      ),
    );
  }
}
