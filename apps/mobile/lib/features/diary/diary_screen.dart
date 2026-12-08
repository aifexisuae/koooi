import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/moon.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import 'diary_data.dart';

/// Private catch diary (FR-05) with an analytics tab (FR-17).
class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entries = ref.watch(diaryProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.diary),
          bottom: TabBar(
            tabs: [
              Tab(text: l.diaryCatches),
              Tab(text: l.diaryAnalytics),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _CatchList(entries: entries),
            _Analytics(entries: entries),
          ],
        ),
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
    if (entries.isEmpty) return Center(child: Text(l.diaryEmpty));
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      itemCount: entries.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: KoooiTokens.space2),
      itemBuilder: (context, i) =>
          i == 0 ? const PrototypeBanner() : _EntryCard(entry: entries[i - 1]),
    );
  }
}

class _EntryCard extends ConsumerWidget {
  const _EntryCard({required this.entry});
  final DiaryEntry entry;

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
    if (ok ?? false) {
      await ref.read(localDbProvider).deleteDraft(entry.draftId!);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final species = entry.speciesId == null
        ? null
        : SampleData.speciesById(entry.speciesId!);
    final spot = SampleData.spotById(entry.spotId);
    final facts = [
      if (entry.weightKg != null) '${fmt.number(entry.weightKg!)} kg',
      if (entry.lengthCm != null)
        '${fmt.number(entry.lengthCm!, decimals: 0)} cm',
      if (entry.released) l.released,
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                species == null
                    ? const Icon(Icons.help_outline, size: 48)
                    : SpeciesAvatar(species: species),
                const SizedBox(width: KoooiTokens.space3),
                Expanded(
                  child: species == null
                      ? Text(l.unknownSpecies)
                      : SpeciesNames(species: species, dense: true),
                ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space2),
            if (entry.onPhone)
              Chip(
                avatar: const Icon(Icons.phone_android, size: 16),
                label: Text(l.diaryOnThisPhone),
                visualDensity: VisualDensity.compact,
              )
            else
              const SampleBadge(),
            const SizedBox(height: KoooiTokens.space1),
            Text('${fmt.dateTime(entry.caughtAt)} · ${spot.name.of(locale)}'),
            if (facts.isNotEmpty) Text(facts.join(' · ')),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (entry.onPhone)
                  TextButton.icon(
                    onPressed: () => _confirmDelete(context, ref),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l.delete),
                  ),
                if (species != null)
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

class _Analytics extends StatelessWidget {
  const _Analytics({required this.entries});
  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final bySpecies = <String, int>{};
    final best = <String, double>{};
    final byMoon = <MoonPhase, int>{};
    for (final e in entries) {
      byMoon.update(moonPhase(e.caughtAt), (n) => n + 1, ifAbsent: () => 1);
      final id = e.speciesId;
      if (id == null) continue;
      bySpecies.update(id, (n) => n + 1, ifAbsent: () => 1);
      final w = e.weightKg;
      if (w != null && w > (best[id] ?? 0)) best[id] = w;
    }
    final speciesRows = bySpecies.entries.toList()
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
        const SizedBox(height: KoooiTokens.space2),
        Text(
          l.statZeroTrips(sampleZeroCatchTrips),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SectionTitle(l.statBySpecies),
        for (final row in speciesRows)
          _Bar(
            label: SampleData.speciesById(row.key).common.of(locale),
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
        SectionTitle(l.statPersonalBests),
        for (final b in best.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SpeciesAvatar(
              species: SampleData.speciesById(b.key),
              size: 40,
            ),
            title: Text(SampleData.speciesById(b.key).common.of(locale)),
            trailing: Text(
              '${fmt.number(b.value)} kg',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
      ],
    );
  }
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
