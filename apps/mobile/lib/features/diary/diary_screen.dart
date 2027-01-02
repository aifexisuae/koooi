import '../../app/palette.dart';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/scenes.dart';
import '../../ui/widgets.dart';
import 'collection.dart';
import 'diary_data.dart';
import 'records.dart';

/// Private catch diary (FR-05) with a fish collection (F01, flag
/// diary.collection) and an analytics tab (FR-17).
class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entries = ref.watch(diaryProvider);
    final real = ref.watch(realDataProvider);
    final collection = flagOn(ref, collectionFlag);
    return DefaultTabController(
      length: collection ? 3 : 2,
      child: Scaffold(
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(
                child: _DiaryHeader(entries: entries, real: real),
              ),
            ],
            body: Column(
              children: [
                Material(
                  color: KoooiTokens.colorWhite,
                  child: TabBar(
                    labelColor: context.palette.primary,
                    unselectedLabelColor: KoooiTokens.textMuted,
                    indicatorColor: context.palette.primary,
                    tabs: [
                      Tab(text: l.diaryCatches),
                      if (collection) Tab(text: l.diaryCollection),
                      Tab(text: l.diaryAnalytics),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _CatchList(entries: entries),
                      if (collection) const CollectionTab(),
                      _Analytics(entries: entries),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Under water, with a fish for each species caught (up to three).
class _DiaryHeader extends StatelessWidget {
  const _DiaryHeader({required this.entries, required this.real});
  final List<DiaryEntry> entries;
  final bool real;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final species = {for (final e in entries) ?(e.speciesId ?? e.speciesName)}
        .length;
    final released = entries.where((e) => e.released).length;
    return SceneHeader(
      title: l.diary,
      leading: Navigator.of(context).canPop() ? const BackButton() : null,
      actions: [if (real) const _SyncButton()],
      scene: UnderwaterPainter(context.palette, fish: species),
      sceneHeight: species == 0 ? 72 : 116,
      child: entries.isEmpty
          ? null
          : Text(
              [
                '${l.statCatches} ${entries.length}',
                '${l.statSpecies} $species',
                '${l.statReleased} $released',
              ].join(' · '),
              key: const Key('diaryTotals'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
            ),
    );
  }
}

class _CatchList extends ConsumerWidget {
  const _CatchList({required this.entries});
  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final real = ref.watch(realDataProvider);
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space6),
          child: Text(
            real ? l.diaryEmptySignedIn : l.diaryEmpty,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    // Guests see the sample banner; signed-in anglers see only their data.
    final offset = real ? 0 : 1;
    final list = ListView.separated(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      itemCount: entries.length + offset,
      separatorBuilder: (_, _) => const SizedBox(height: KoooiTokens.space2),
      itemBuilder: (context, i) => i < offset
          ? const PrototypeBanner()
          : DiaryEntryCard(entry: entries[i - offset]),
    );
    if (!real) return list;
    return RefreshIndicator(
      onRefresh: () => ref.read(syncControllerProvider.notifier).sync(),
      child: list,
    );
  }
}

/// One catch as the diary shows it.
class DiaryEntryCard extends ConsumerWidget {
  const DiaryEntryCard({super.key, required this.entry, this.canDelete = true});
  final DiaryEntry entry;
  final bool canDelete;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.diaryDeleteDraft),
        content: Text(l.diaryDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KoooiTokens.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok ?? false) await deleteEntry(ref, entry);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final species = entry.speciesId == null
        ? null
        : ref.watch(speciesCatalogueProvider)[entry.speciesId!];
    final speciesText = entry.speciesName ?? entry.speciesId;
    final spotText = switch (entry.source) {
      EntrySource.sample || EntrySource.phone when entry.spotId != null =>
        SampleData.spotById(entry.spotId!).name.of(locale),
      _ => entry.spotLabel,
    };
    final facts = [
      if (entry.weightKg != null) '${fmt.number(entry.weightKg!)} kg',
      if (entry.lengthCm != null)
        '${fmt.number(entry.lengthCm!, decimals: 0)} cm',
      if (entry.released) l.released,
      if (entry.technique != null) l.technique(entry.technique!),
      if (entry.bait != null) entry.bait!,
      if (entry.depthM != null) '${fmt.number(entry.depthM!, decimals: 0)} m',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (entry.photoPath != null)
                  LocalPhoto(path: entry.photoPath!, size: 76)
                else if (species == null)
                  const Icon(Icons.help_outline, size: 76)
                else
                  SpeciesAvatar(species: species, size: 76),
                const SizedBox(width: KoooiTokens.space3),
                Expanded(
                  child: species != null
                      ? SpeciesNames(species: species, dense: true)
                      : Text(speciesText ?? l.unknownSpecies),
                ),
                if (entry.tideState != null) ...[
                  const SizedBox(width: KoooiTokens.space2),
                  TideGlyph(
                    state: entry.tideState!,
                    label: l.tideState(entry.tideState!),
                  ),
                ],
              ],
            ),
            const SizedBox(height: KoooiTokens.space2),
            switch (entry.source) {
              EntrySource.sample => const SampleBadge(),
              EntrySource.phone => _SourceChip(
                icon: Icons.phone_android,
                label: l.diaryOnThisPhone,
              ),
              EntrySource.synced => _SourceChip(
                icon: Icons.cloud_done_outlined,
                label: l.diarySynced,
              ),
              EntrySource.waiting => _SourceChip(
                icon: Icons.cloud_upload_outlined,
                label: l.diaryWaitingToSync,
              ),
            },
            const SizedBox(height: KoooiTokens.space1),
            Text([fmt.dateTime(entry.caughtAt), ?spotText].join(' · ')),
            if (facts.isNotEmpty) Text(facts.join(' · ')),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (entry.onPhone && canDelete)
                  TextButton.icon(
                    onPressed: () => _confirmDelete(context, ref),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l.delete),
                  ),
                // Synced catches share to the community, when it is open;
                // samples and guest drafts show the prototype preview.
                if ((entry.source == EntrySource.synced &&
                        flagOn(ref, 'community.posts')) ||
                    (entry.source != EntrySource.synced &&
                        species != null &&
                        entry.source != EntrySource.waiting))
                  TextButton.icon(
                    onPressed: () => context.push('/share/${entry.key}'),
                    icon: const Icon(Icons.ios_share),
                    label: Text(l.share),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Analytics extends ConsumerWidget {
  const _Analytics({required this.entries});
  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(speciesCatalogueProvider);
    final real = ref.watch(realDataProvider);
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    String name(String id) => catalogue[id]?.common.of(locale) ?? id;
    // The server's records; without them, the heaviest seen on this phone.
    final records = real && flagOn(ref, recordsFlag);
    final bySpecies = <String, int>{};
    final best = <String, double>{};
    final byMoon = <MoonPhase, int>{};
    final byTime = <_DayBand, int>{};
    final bySpot = <String, int>{};
    for (final e in entries) {
      byMoon.update(moonPhase(e.caughtAt), (n) => n + 1, ifAbsent: () => 1);
      byTime.update(_DayBand.of(e.caughtAt), (n) => n + 1, ifAbsent: () => 1);
      final spot = e.spotLabel;
      if (spot != null) bySpot.update(spot, (n) => n + 1, ifAbsent: () => 1);
      final id = e.speciesId;
      if (id == null || !catalogue.containsKey(id)) continue;
      bySpecies.update(id, (n) => n + 1, ifAbsent: () => 1);
      final w = e.weightKg;
      if (w != null && w > (best[id] ?? 0)) best[id] = w;
    }
    final speciesRows = bySpecies.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final spotRows = bySpot.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      key: const Key('analytics'),
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      children: [
        Row(
          children: [
            _Stat(value: '${entries.length}', label: l.statCatches),
            _Stat(value: '${bySpecies.length}', label: l.statSpecies),
            _Stat(
              value: '${entries.where((e) => e.released).length}',
              label: l.statReleased,
            ),
          ],
        ),
        if (!real) ...[
          const SizedBox(height: KoooiTokens.space2),
          Text(
            l.statZeroTrips(sampleZeroCatchTrips),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (records) const RecordsSection(),
        SectionTitle(l.statBySpecies),
        for (final row in speciesRows)
          _Bar(
            label: name(row.key),
            value: row.value,
            max: speciesRows.first.value,
          ),
        SectionTitle(l.statByMoon),
        for (final phase in MoonPhase.values)
          if (byMoon[phase] != null)
            _Bar(
              label: l.moon(phase),
              value: byMoon[phase]!,
              max: byMoon.values.reduce((a, b) => a > b ? a : b),
              colour: context.palette.secondary,
            ),
        SectionTitle(l.statByTime),
        for (final band in _DayBand.values)
          if (byTime[band] != null)
            _Bar(
              label: band.label(l),
              value: byTime[band]!,
              max: byTime.values.reduce((a, b) => a > b ? a : b),
              colour: context.palette.secondary,
            ),
        if (spotRows.isNotEmpty) ...[
          SectionTitle(l.statBySpot),
          for (final row in spotRows)
            _Bar(label: row.key, value: row.value, max: spotRows.first.value),
        ],
        if (!records) ...[
          SectionTitle(l.statPersonalBests),
          for (final b in best.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SpeciesAvatar(species: catalogue[b.key]!, size: 40),
              title: Text(name(b.key)),
              trailing: Text(
                '${fmt.number(b.value)} kg',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
        ],
      ],
    );
  }
}

/// Time of day on the phone's clock: dawn 4-8, day 8-16, dusk 16-20, night.
/// Same bands as the server's diary insights.
enum _DayBand {
  dawn,
  day,
  dusk,
  night;

  static _DayBand of(DateTime when) {
    final h = when.toLocal().hour;
    if (h >= 4 && h < 8) return dawn;
    if (h >= 8 && h < 16) return day;
    if (h >= 16 && h < 20) return dusk;
    return night;
  }

  String label(AppLocalizations l) => switch (this) {
    dawn => l.timeDawn,
    day => l.timeDay,
    dusk => l.timeDusk,
    night => l.timeNight,
  };
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}

/// Simple horizontal bar; label and number are text, not colour alone.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.max,
    this.colour,
  });
  final String label;
  final int value;
  final int max;
  final Color? colour;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: KoooiTokens.space2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text('$value'),
          ],
        ),
        const SizedBox(height: KoooiTokens.space1),
        ClipRRect(
          borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
          child: LinearProgressIndicator(
            value: value / max,
            minHeight: 10,
            color: colour ?? context.palette.primary,
            backgroundColor: KoooiTokens.colorNeutral100,
          ),
        ),
      ],
    ),
  );
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 16),
    label: Text(label),
    visualDensity: VisualDensity.compact,
  );
}

/// Sync now, with the last result as the tooltip.
class _SyncButton extends ConsumerWidget {
  const _SyncButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final status = ref.watch(syncControllerProvider);
    if (status == SyncStatus.syncing) {
      return Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
      );
    }
    return IconButton(
      key: const Key('syncNow'),
      tooltip: status == SyncStatus.offline
          ? l.diarySyncOffline
          : l.diarySyncNow,
      icon: Icon(
        status == SyncStatus.offline ? Icons.cloud_off_outlined : Icons.sync,
      ),
      onPressed: () => ref.read(syncControllerProvider.notifier).sync(),
    );
  }
}
