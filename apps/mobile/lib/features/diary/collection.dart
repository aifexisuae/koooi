import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/diary_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/models.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import 'diary_data.dart';

/// Flag for My Fish Collection (F01); off until the owner turns it on.
const collectionFlag = 'diary.collection';

/// What the Collection tab shows: the server's answer, or the last one kept
/// on the phone ([saved]) when it cannot be reached. Never an error, so a
/// missing connection is not retried behind the angler's back.
typedef CollectionResult = ({FishCollection? collection, bool saved});

/// The angler's collection for a region code, or everywhere (null). The
/// server counts; the phone only shows and remembers the answer.
final collectionProvider = FutureProvider.autoDispose
    .family<CollectionResult, String?>((ref, region) async {
      final uid = ref.watch(signedInUidProvider);
      final api = ref.watch(diaryApiProvider);
      if (uid == null || api == null) return (collection: null, saved: false);
      // A finished sync may have added, changed or removed catches.
      ref.listen(syncControllerProvider, (_, next) {
        if (next == SyncStatus.synced) ref.invalidateSelf();
      });
      final db = ref.watch(localDbProvider);
      final locale = (await ref.watch(localeProvider.future)).languageCode;
      final key = 'collection:$uid:$locale:${region ?? ''}';
      try {
        final json = await api.myCollection(locale, region);
        final collection = FishCollection.fromJson(json);
        await db.writeSetting(key, jsonEncode(json));
        return (collection: collection, saved: false);
      } on Exception {
        final kept = await db.readSetting(key);
        if (kept == null) return (collection: null, saved: false);
        return (
          collection: FishCollection.fromJson(
            jsonDecode(kept) as Map<String, dynamic>,
          ),
          saved: true,
        );
      }
    });

enum _Show { all, caught, notCaught }

/// My Fish Collection (F01): progress, search and a card for every fish of
/// the chosen region.
class CollectionTab extends ConsumerStatefulWidget {
  const CollectionTab({super.key});

  @override
  ConsumerState<CollectionTab> createState() => _CollectionTabState();
}

class _CollectionTabState extends ConsumerState<CollectionTab> {
  String? _region;
  _Show _show = _Show.all;
  // Kept here so the text survives a change of region.
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(CollectionFish f) {
    final caught = f.count > 0;
    if (_show == _Show.caught && !caught) return false;
    if (_show == _Show.notCaught && caught) return false;
    final q = _search.text.trim().toLowerCase();
    return q.isEmpty ||
        [
          f.name,
          f.malayalamName ?? '',
          f.scientificName,
        ].any((n) => n.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!ref.watch(realDataProvider)) {
      return ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          EmptyState(
            title: l.collectionSignIn,
            body: l.collectionSignInBody,
            action: FilledButton(
              onPressed: () => context.push('/account'),
              child: Text(l.signInTitle),
            ),
          ),
        ],
      );
    }
    final async = ref.watch(collectionProvider(_region));
    final result = async.value;
    final c = result?.collection;
    if (c == null) {
      if (async.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          EmptyState(
            title: l.collectionFailed,
            body: l.collectionFailedBody,
            action: FilledButton(
              // Back to everywhere, which is the likeliest to be kept.
              onPressed: () {
                setState(() => _region = null);
                ref.invalidate(collectionProvider);
              },
              child: Text(l.videoRetry),
            ),
          ),
        ],
      );
    }
    final entries = ref.watch(diaryProvider);
    final waiting = {
      for (final e in entries)
        if (e.source == EntrySource.waiting) ?e.speciesId,
    };
    // Newest first, so the first photo of a fish is its latest.
    final photos = <String, String>{};
    for (final e in entries) {
      if (e.speciesId != null && e.photoPath != null) {
        photos.putIfAbsent(e.speciesId!, () => e.photoPath!);
      }
    }
    final fish = c.species.where(_matches).toList();
    Widget card(int i) => i < fish.length
        ? _FishCard(
            fish: fish[i],
            waiting: waiting.contains(fish[i].slug),
            photo: fish[i].count > 0 ? photos[fish[i].slug] : null,
          )
        : const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(syncControllerProvider.notifier).sync();
        ref.invalidate(collectionProvider);
        await ref.read(collectionProvider(_region).future);
      },
      child: CustomScrollView(
        key: const Key('collection'),
        slivers: [
          SliverPadding(
            padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
            sliver: SliverList.list(
              children: [
                Text(
                  l.collectionProgress(c.caught, c.total),
                  key: const Key('collectionProgress'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: KoooiTokens.space2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
                  // The same numbers are in the text above.
                  child: ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: c.total == 0 ? 0 : c.caught / c.total,
                      minHeight: 12,
                      color: context.palette.primary,
                      backgroundColor: KoooiTokens.colorNeutral100,
                    ),
                  ),
                ),
                if (result!.saved) ...[
                  const SizedBox(height: KoooiTokens.space2),
                  Text(l.collectionSaved),
                ],
                const SizedBox(height: KoooiTokens.space3),
                Wrap(
                  spacing: KoooiTokens.space2,
                  children: [
                    for (final (code, name) in [
                      (null, l.collectionEverywhere),
                      for (final r in c.regions) (r.code, r.name),
                    ])
                      ChoiceChip(
                        key: Key('collectionRegion${code ?? ''}'),
                        label: Text(name),
                        selected: _region == code,
                        onSelected: (_) => setState(() => _region = code),
                      ),
                  ],
                ),
                if (_region != null && c.withoutPlace > 0) ...[
                  const SizedBox(height: KoooiTokens.space1),
                  Text(
                    l.collectionNoPlace(c.withoutPlace),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: KoooiTokens.space3),
                TextField(
                  key: const Key('collectionSearch'),
                  controller: _search,
                  decoration: InputDecoration(
                    labelText: l.collectionSearch,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: KoooiTokens.space2),
                Wrap(
                  spacing: KoooiTokens.space2,
                  children: [
                    for (final (show, label) in [
                      (_Show.all, l.collectionAll),
                      (_Show.caught, l.collectionCaught),
                      (_Show.notCaught, l.collectionNotCaught),
                    ])
                      ChoiceChip(
                        key: Key('collectionShow${show.name}'),
                        label: Text(label),
                        selected: _show == show,
                        onSelected: (_) => setState(() => _show = show),
                      ),
                  ],
                ),
                if (fish.isEmpty) ...[
                  const SizedBox(height: KoooiTokens.space4),
                  Text(l.collectionNoMatch, textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsetsDirectional.only(
              start: KoooiTokens.space4,
              end: KoooiTokens.space4,
              bottom: KoooiTokens.space6,
            ),
            sliver: SliverList.separated(
              itemCount: (fish.length + 1) ~/ 2,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: KoooiTokens.space2),
              // Rows as tall as their text, so large type is never cut off.
              itemBuilder: (_, row) => IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: card(row * 2)),
                    const SizedBox(width: KoooiTokens.space2),
                    Expanded(child: card(row * 2 + 1)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FishPicture extends ConsumerWidget {
  const _FishPicture({required this.fish, required this.photo});
  final CollectionFish fish;
  final String? photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (photo != null) return LocalPhoto(path: photo!, size: 72);
    final known = ref.watch(speciesCatalogueProvider)[fish.slug];
    final caught = fish.count > 0;
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: caught
            ? known?.colour ?? context.palette.primary
            : KoooiTokens.colorNeutral100,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
      ),
      child: Icon(
        Icons.set_meal,
        color: caught ? Colors.white : KoooiTokens.textMuted,
        size: 40,
      ),
    );
  }
}

class _FishCard extends StatelessWidget {
  const _FishCard({
    required this.fish,
    required this.waiting,
    required this.photo,
  });
  final CollectionFish fish;

  /// A catch of this fish is still on its way to the server.
  final bool waiting;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final caught = fish.count > 0;
    return Card(
      key: Key('fish-${fish.slug}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _FishSheet(fish: fish, photo: photo),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FishPicture(fish: fish, photo: photo),
              const SizedBox(height: KoooiTokens.space2),
              Text(fish.name, style: theme.titleSmall),
              const SizedBox(height: KoooiTokens.space1),
              Row(
                children: [
                  Icon(
                    caught ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 16,
                    color: caught
                        ? context.palette.primary
                        : KoooiTokens.textMuted,
                  ),
                  const SizedBox(width: KoooiTokens.space1),
                  Expanded(
                    child: Text(
                      caught
                          ? l.collectionCount(fish.count)
                          : l.collectionNotCaught,
                      style: theme.bodySmall,
                    ),
                  ),
                ],
              ),
              if (waiting)
                Text(
                  l.diaryWaitingToSync,
                  style: theme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One fish: what the angler has caught of it, and what it is.
class _FishSheet extends StatelessWidget {
  const _FishSheet({required this.fish, required this.photo});
  final CollectionFish fish;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    String day(DateTime d) => fmt.dateLong(d.toLocal());
    final facts = [
      if (fish.firstAt != null) (l.collectionFirst, day(fish.firstAt!)),
      if (fish.lastAt != null) (l.collectionLatest, day(fish.lastAt!)),
      if (fish.bestMm != null)
        (
          l.collectionLongest,
          '${fmt.number(fish.bestMm! / 10, decimals: fish.bestMm! % 10 == 0 ? 0 : 1)} cm',
        ),
      if (fish.bestG != null)
        (
          l.collectionHeaviest,
          '${fmt.number(fish.bestG! / 1000, decimals: fish.bestG! % 100 == 0 ? 1 : 2)} kg',
        ),
      (
        l.collectionLivesIn,
        l.habitat(switch (fish.habitat) {
          'freshwater' => Habitat.freshwater,
          'marine' => Habitat.marine,
          _ => Habitat.brackish,
        }),
      ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('fishSheet'),
        padding: const EdgeInsetsDirectional.only(
          start: KoooiTokens.space4,
          end: KoooiTokens.space4,
          bottom: KoooiTokens.space6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _FishPicture(fish: fish, photo: photo),
                const SizedBox(width: KoooiTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fish.name, style: theme.titleLarge),
                      Text(
                        {
                          ?fish.malayalamName,
                          fish.scientificName,
                        }.where((n) => n != fish.name).join(' · '),
                        style: theme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space3),
            Text(
              fish.count > 0
                  ? l.collectionCount(fish.count)
                  : l.collectionNotCaught,
              style: theme.titleMedium,
            ),
            for (final (label, value) in facts)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: KoooiTokens.space2,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(label)),
                    const SizedBox(width: KoooiTokens.space3),
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: theme.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            if (fish.releaseAdvised) ...[
              const SizedBox(height: KoooiTokens.space3),
              Text(
                l.collectionRelease,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
