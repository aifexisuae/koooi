import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/data_providers.dart';
import '../../data/events_api.dart';
import '../../data/local_db.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/models.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../diary/diary_data.dart';

String _water(AppLocalizations l, String w) => switch (w) {
  'lake' => l.waterLake,
  'canal' => l.waterPond,
  _ => WaterType.values.where((x) => x.name == w).map(l.water).firstOrNull ?? w,
};

String _scoring(AppLocalizations l, String s) => switch (s) {
  'longest' => l.eventScoringLongest,
  'count' => l.eventScoringCount,
  _ => l.eventScoringHeaviest,
};

String _problem(AppLocalizations l, EntryProblem p) => switch (p) {
  EntryProblem.register => l.eventErrRegister,
  EntryProblem.eligible => l.eventErrEligible,
  EntryProblem.limit => l.eventErrLimit,
  EntryProblem.already => l.eventErrAlready,
  EntryProblem.closed => l.eventClosed,
  EntryProblem.members => l.eventErrMembers,
  EntryProblem.failed => l.eventErrFailed,
};

/// Live club events (FR-09) once the clubs.events flag is on.
class LiveEventsScreen extends ConsumerStatefulWidget {
  const LiveEventsScreen({super.key});

  @override
  ConsumerState<LiveEventsScreen> createState() => _LiveEventsScreenState();
}

class _LiveEventsScreenState extends ConsumerState<LiveEventsScreen> {
  List<LiveEvent>? _events;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_events == null && !_failed) _load();
  }

  Future<void> _load() async {
    try {
      final rows = await ref
          .read(eventsApiProvider)!
          .events(Localizations.localeOf(context).languageCode);
      if (mounted) {
        setState(() {
          _events = rows;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final events = _events;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.clubsAndEvents),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            if (_failed)
              Text(l.eventsLoadFailed)
            else if (events == null)
              const Center(child: CircularProgressIndicator())
            else if (events.isEmpty)
              Text(l.eventsNone)
            else
              for (final e in events)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: KoooiTokens.space3,
                  ),
                  child: Card(
                    child: ListTile(
                      key: Key('event-${e.id}'),
                      contentPadding: const EdgeInsetsDirectional.all(
                        KoooiTokens.space3,
                      ),
                      leading: Icon(
                        Icons.emoji_events_outlined,
                        color: context.palette.accent,
                        size: 36,
                      ),
                      title: Text(e.title),
                      subtitle: Text(
                        [
                          e.clubName,
                          fmt.dateTime(e.startsAt.toLocal()),
                          e.districtName,
                          if (e.sponsorName != null)
                            l.eventSponsored(e.sponsorName!),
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
      ),
    );
  }
}

/// One live event: details, register, enter a synced diary catch, my
/// entries with reasons, and published results.
class LiveEventScreen extends ConsumerStatefulWidget {
  const LiveEventScreen({super.key, required this.eventId});
  final String eventId;

  @override
  ConsumerState<LiveEventScreen> createState() => _LiveEventScreenState();
}

class _LiveEventScreenState extends ConsumerState<LiveEventScreen> {
  LiveEvent? _event;
  List<MyEntry> _entries = const [];
  List<ResultRow> _results = const [];
  bool _loaded = false;
  bool _busy = false;
  String? _chosen;

  EventsApi get _api => ref.read(eventsApiProvider)!;
  String get _locale => Localizations.localeOf(context).languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) _load();
  }

  Future<void> _load() async {
    final signedIn = ref.read(signedInUidProvider) != null;
    try {
      final e = await _api.event(_locale, widget.eventId);
      final entries = e != null && signedIn && e.registered
          ? await _api.myEntries(e.id, _locale)
          : <MyEntry>[];
      final results = e != null && e.state == 'results'
          ? await _api.results(e.id)
          : <ResultRow>[];
      if (!mounted) return;
      setState(() {
        _event = e;
        _entries = entries;
        _results = results;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() call, {String? ok}) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await call();
      if (ok != null) _say(ok);
    } on EntryException catch (e) {
      _say(_problem(l, e.problem));
    } catch (_) {
      _say(l.errorGeneric);
    }
    if (mounted) setState(() => _busy = false);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final e = _event;
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(flexibleSpace: const HeroGradient()),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (e == null) {
      return Scaffold(
        appBar: AppBar(flexibleSpace: const HeroGradient()),
        body: Center(child: Text(l.spotNotFound)),
      );
    }
    final now = DateTime.now();
    final open = e.state == 'published' && now.isBefore(e.submitUntil);
    final started = !now.isBefore(e.startsAt);
    final signedIn = ref.watch(signedInUidProvider) != null;
    return Scaffold(
      appBar: AppBar(flexibleSpace: const HeroGradient(), title: Text(e.title)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            Text(l.eventOrganiser(e.clubName)),
            const SizedBox(height: KoooiTokens.space2),
            Text(
              '${fmt.dateTime(e.startsAt.toLocal())} – '
              '${fmt.dateTime(e.endsAt.toLocal())}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('${e.districtName} · ${l.eventEntries(e.registrations)}'),
            if (e.sponsorName != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: KoooiTokens.space2,
                ),
                child: Text(
                  l.eventSponsored(e.sponsorName!),
                  style: TextStyle(color: context.palette.accent),
                ),
              ),
            const SizedBox(height: KoooiTokens.space3),
            Text(_scoring(l, e.scoring)),
            Text(
              e.speciesNames.isEmpty
                  ? l.eventAnySpecies
                  : e.speciesNames.join(', '),
            ),
            Text(
              e.waterTypes.isEmpty
                  ? l.eventAnyWater
                  : e.waterTypes.map((w) => _water(l, w)).join(', '),
            ),
            Text(l.eventMaxEntries(e.maxEntries)),
            Text(l.eventSubmitUntil(fmt.dateTime(e.submitUntil.toLocal()))),
            if (e.membersOnly) Text(l.eventMembersOnly),
            if (e.rules != null) ...[
              SectionTitle(l.eventRules),
              Text(e.rules!),
            ],
            const SizedBox(height: KoooiTokens.space4),
            if (e.state == 'published')
              ..._takePart(l, e, signedIn, open, started),
            if (_entries.isNotEmpty) ..._myEntries(l),
            if (e.state == 'results') ..._resultsTable(l, e),
          ],
        ),
      ),
    );
  }

  List<Widget> _takePart(
    AppLocalizations l,
    LiveEvent e,
    bool signedIn,
    bool open,
    bool started,
  ) {
    if (!signedIn) {
      return [
        FilledButton.icon(
          onPressed: () => context.push('/account'),
          icon: const Icon(Icons.login),
          label: Text(l.eventSignIn),
        ),
      ];
    }
    if (!e.registered) {
      if (!open) return [Text(l.eventClosed)];
      return [
        FilledButton.icon(
          key: const Key('event-register'),
          onPressed: _busy ? null : () => _run(() => _api.register(e.id)),
          icon: const Icon(Icons.how_to_reg_outlined),
          label: Text(l.eventRegister),
        ),
        if (e.membersOnly)
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() => _api.joinClub(e.clubSlug)),
            child: Text(l.eventJoinClub),
          ),
      ];
    }
    final out = <Widget>[Text(l.eventRegistered)];
    if (!open) return [...out, Text(l.eventClosed)];
    if (!started) return [...out, Text(l.eventNotOpenYet)];
    final uid = ref.watch(signedInUidProvider);
    final entered = {
      for (final x in _entries)
        if (x.reviewState != 'withdrawn') x.catchId,
    };
    final from = e.startsAt.subtract(const Duration(days: 1));
    final drafts = (ref.watch(draftsProvider).value ?? const <CatchDraft>[])
        .where(
          (d) =>
              d.ownerId == uid &&
              d.serverId != null &&
              !d.pendingDelete &&
              !entered.contains(d.serverId) &&
              !d.caughtAt.isBefore(from) &&
              !d.caughtAt.isAfter(e.endsAt),
        )
        .toList();
    final catalogue = ref.watch(speciesCatalogueProvider);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    String label(CatchDraft d) => [
      d.speciesName ??
          (d.speciesId == null
              ? l.unknownSpecies
              : catalogue[d.speciesId!]?.common.of(locale) ?? d.speciesId!),
      if (d.weightKg != null) l.eventGrams((d.weightKg! * 1000).round()),
      if (d.lengthCm != null) l.eventMm((d.lengthCm! * 10).round()),
      fmt.dateTime(d.caughtAt),
    ].join(' · ');
    return [
      ...out,
      SectionTitle(l.eventSubmitTitle),
      Text(l.eventSubmitHelp, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: KoooiTokens.space2),
      if (drafts.isEmpty)
        Text(l.eventNoCatches)
      else ...[
        RadioGroup<String>(
          groupValue: _chosen,
          onChanged: (v) => setState(() => _chosen = v),
          child: Column(
            children: [
              for (final d in drafts)
                RadioListTile<String>(
                  key: Key('entry-catch-${d.serverId}'),
                  value: d.serverId!,
                  title: Text(label(d)),
                ),
            ],
          ),
        ),
        FilledButton(
          key: const Key('event-submit'),
          onPressed: _busy || _chosen == null
              ? null
              : () {
                  final chosen = _chosen!;
                  _chosen = null;
                  _run(() => _api.submit(e.id, chosen), ok: l.eventEntryOk);
                },
          child: Text(l.eventSubmitTitle),
        ),
      ],
    ];
  }

  List<Widget> _myEntries(AppLocalizations l) => [
    SectionTitle(l.eventMyEntries),
    for (final x in _entries)
      Card(
        child: ListTile(
          title: Text(
            [
              x.speciesName ?? l.unknownSpecies,
              if (x.weightG != null) l.eventGrams(x.weightG!),
              if (x.lengthMm != null) l.eventMm(x.lengthMm!),
            ].join(' · '),
          ),
          subtitle: Text(
            [
              switch (x.reviewState) {
                'accepted' => l.eventStateAccepted,
                'rejected' => l.eventStateRejected,
                'withdrawn' => l.eventStateWithdrawn,
                _ => l.eventStatePending,
              },
              ?x.reviewReason,
            ].join('\n'),
          ),
          trailing: x.reviewState == 'pending'
              ? TextButton(
                  onPressed: _busy
                      ? null
                      : () => _run(() => _api.withdraw(x.id)),
                  child: Text(l.eventWithdraw),
                )
              : null,
        ),
      ),
  ];

  List<Widget> _resultsTable(AppLocalizations l, LiveEvent e) => [
    SectionTitle(l.eventResults),
    for (final r in _results)
      ListTile(
        key: Key('result-${r.rank}'),
        leading: CircleAvatar(child: Text('${r.rank}')),
        title: Text(
          r.isMe ? l.eventYou : (r.displayName ?? l.eventAngler),
          style: r.isMe ? const TextStyle(fontWeight: FontWeight.bold) : null,
        ),
        trailing: Text(switch (e.scoring) {
          'heaviest' => l.eventGrams(r.score.round()),
          'longest' => l.eventMm(r.score.round()),
          _ => '${r.score.round()}',
        }),
      ),
  ];
}
