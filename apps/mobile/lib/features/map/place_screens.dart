import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/catch_sync.dart';
import '../../data/data_providers.dart';
import '../../data/local_db.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../conditions/conditions_panel.dart';
import '../conditions/sky_card.dart';

/// A curated public place from the live map (FR-02): access, source and
/// check date, conditions and windows there, directions, save privately.
class PublicPlaceScreen extends ConsumerStatefulWidget {
  const PublicPlaceScreen({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<PublicPlaceScreen> createState() => _PublicPlaceScreenState();
}

class _PublicPlaceScreenState extends ConsumerState<PublicPlaceScreen> {
  var _saved = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final places = ref.watch(publicPlacesProvider);
    final place = places.value?.where((p) => p.slug == widget.slug).firstOrNull;
    if (place == null) {
      return Scaffold(
        appBar: AppBar(flexibleSpace: const HeroGradient()),
        body: Center(
          child: places.isLoading
              ? const CircularProgressIndicator()
              : Text(l.spotNotFound),
        ),
      );
    }
    final messenger = ScaffoldMessenger.of(context);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(place.name),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(
            [
              if (place.districtName != null) place.districtName!,
              l.waterKey(place.waterType),
              l.access(place.accessStatus),
            ].join(' · '),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (place.accessNote != null) ...[
            const SizedBox(height: KoooiTokens.space2),
            Text(place.accessNote!),
          ],
          const SizedBox(height: KoooiTokens.space3),
          _Note(icon: Icons.public, text: l.spotLocalityNote),
          const SizedBox(height: KoooiTokens.space3),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('placeDirections'),
                  onPressed: () => ref.read(linkOpenerProvider)(
                    Uri.https('www.google.com', '/maps/dir/', {
                      'api': '1',
                      'destination': '${place.lat},${place.lng}',
                    }),
                  ),
                  icon: const Icon(Icons.directions_outlined),
                  label: Text(l.placeDirections),
                ),
              ),
              const SizedBox(width: KoooiTokens.space2),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('placeSave'),
                  onPressed: _saved
                      ? null
                      : () async {
                          final api = ref.read(conditionsApiProvider);
                          if (api == null || !ref.read(realDataProvider)) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(l.mapSignInToSave)),
                            );
                            return;
                          }
                          try {
                            await api.saveSpot(
                              clientUuid: newClientUuid(),
                              label: place.name,
                              lat: place.lat,
                              lng: place.lng,
                              waterType: place.waterType,
                            );
                            await ref
                                .read(syncControllerProvider.notifier)
                                .sync();
                            if (mounted) setState(() => _saved = true);
                            messenger.showSnackBar(
                              SnackBar(content: Text(l.spotSaved)),
                            );
                          } on Exception {
                            messenger.showSnackBar(
                              SnackBar(content: Text(l.mapSpotNotSaved)),
                            );
                          }
                        },
                  icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border),
                  label: Text(_saved ? l.spotSaved : l.spotSave),
                ),
              ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space3),
          ConditionsAt(lat: place.lat, lng: place.lng),
        ],
      ),
    );
  }
}

/// One of the angler's own private spots: conditions and windows there,
/// and delete. Only the owner ever has these coordinates.
class MySpotScreen extends ConsumerWidget {
  const MySpotScreen({super.key, required this.id});
  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref, MySpot spot) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.spotDeleteTitle),
        content: Text(l.spotDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('spotDeleteConfirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final api = ref.read(conditionsApiProvider);
    try {
      if (api == null) throw Exception('offline');
      await api.deleteSpot(spot.id);
      await ref.read(localDbProvider).deleteSpot(spot.id);
      await ref.read(syncControllerProvider.notifier).sync();
      messenger.showSnackBar(SnackBar(content: Text(l.spotDeleted)));
      if (router.canPop()) router.pop();
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l.spotDeleteFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final spots = ref.watch(mySpotsProvider);
    final spot = spots.value?.where((s) => s.id == id).firstOrNull;
    if (spot == null) {
      return Scaffold(
        appBar: AppBar(flexibleSpace: const HeroGradient()),
        body: Center(
          child: spots.isLoading
              ? const CircularProgressIndicator()
              : Text(l.spotNotFound),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(spot.label),
        actions: [
          IconButton(
            key: const Key('spotDelete'),
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref, spot),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(
            [
              l.waterKey(spot.waterType ?? 'backwater'),
              l.privateSpot,
            ].join(' · '),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: KoooiTokens.space3),
          _Note(icon: Icons.lock_outline, text: l.spotPrivateNote),
          const SizedBox(height: KoooiTokens.space3),
          ConditionsAt(lat: spot.lat, lng: spot.lng),
        ],
      ),
    );
  }
}

/// Live conditions, the moon and windows, and the official warnings link
/// for one point.
class ConditionsAt extends ConsumerWidget {
  const ConditionsAt({super.key, required this.lat, required this.lng});
  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.watch(conditionsAtProvider((lat: lat, lng: lng)));
    // Everything here is on the place's own clock, as its forecast is.
    final phone = ref.watch(phoneUtcOffsetProvider);
    final offset = c.value?.utcOffset ?? phone;
    final now = wallClockAt(ref.watch(nowProvider), phone, offset);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          key: const Key('conditionsHere'),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.conditionsHere,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: KoooiTokens.space2),
                switch (c) {
                  AsyncData(value: final v?) => ConditionsPanel(c: v, now: now),
                  AsyncLoading() => const LinearProgressIndicator(),
                  _ => Text(
                    l.conditionsUnavailable,
                    style: const TextStyle(color: KoooiTokens.textMuted),
                  ),
                },
              ],
            ),
          ),
        ),
        SkyCard(now: now, lat: lat, lng: lng, utcOffset: offset),
        OfficialAdvisoriesLink(lat: lat, lng: lng),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
    decoration: BoxDecoration(
      color: context.palette.blue100,
      borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
    ),
    child: Row(
      children: [
        Icon(icon, color: context.palette.blue900),
        const SizedBox(width: KoooiTokens.space2),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
