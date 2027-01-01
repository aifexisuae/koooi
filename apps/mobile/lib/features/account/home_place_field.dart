import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/device_location.dart';
import '../../data/home_place.dart';
import '../../data/place_namer.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';

/// The town the phone is in, or the reason the phone gave no position.
/// Only a position rounded to about 11 km is looked up.
final townHereProvider =
    FutureProvider.autoDispose<({HomePlace? home, LocationProblem? problem})>((
      ref,
    ) async {
      final fix = await ref.watch(devicePositionProvider.future);
      final at = fix.position;
      if (at == null) return (home: null, problem: fix.problem);
      final language = (await ref.watch(localeProvider.future)).languageCode;
      try {
        final home = await ref
            .watch(placeNamerProvider)
            .townAt(at.lat, at.lng, language);
        return (home: home, problem: null);
      } on Exception {
        return (home: null, problem: null);
      }
    });

typedef HomeChanged = void Function(HomePlace home, {required bool fromHere});

/// The home location on the profile form: tap to use the phone's location or
/// search for any town in the world.
class HomePlaceField extends StatelessWidget {
  const HomePlaceField({
    super.key,
    required this.name,
    required this.fromHere,
    required this.onChanged,
  });
  final String? name;

  /// Whether [name] came from the phone's location.
  final bool fromHere;
  final HomeChanged onChanged;

  Future<void> _choose(BuildContext context) async {
    final chosen = await showModalBottomSheet<(HomePlace, bool)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _HomePlaceSheet(),
    );
    if (chosen case (final home, final fromHere)) {
      onChanged(home, fromHere: fromHere);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = this.name;
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('home'),
        borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
        onTap: () => _choose(context),
        child: InputDecorator(
          isEmpty: name == null,
          decoration: InputDecoration(
            labelText: l.homeLocation,
            helperText: fromHere ? l.homeFromHere : null,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.location_on_outlined),
            suffixIcon: const Icon(Icons.search),
          ),
          child: name == null
              ? null
              : Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

class _HomePlaceSheet extends ConsumerStatefulWidget {
  const _HomePlaceSheet();
  @override
  ConsumerState<_HomePlaceSheet> createState() => _HomePlaceSheetState();
}

class _HomePlaceSheetState extends ConsumerState<_HomePlaceSheet> {
  Timer? _wait;
  int _asked = 0;
  List<FoundTown>? _found;
  bool _searching = false;
  bool _locating = false;
  String? _searchError;
  String? _hereError;
  bool _needsSettings = false;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _typed(String raw) {
    _wait?.cancel();
    _asked++;
    final text = raw.trim();
    setState(() {
      _searchError = null;
      _searching = text.length >= 2;
      if (text.length < 2) _found = null;
    });
    if (text.length < 2) return;
    _wait = Timer(const Duration(milliseconds: 400), () => _search(text));
  }

  Future<void> _search(String text) async {
    final asked = _asked;
    final l = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    List<FoundTown>? found;
    try {
      found = await ref.read(townSearchProvider)?.search(text, language);
    } on Exception {
      found = null;
    }
    // A later letter has started another search.
    if (!mounted || asked != _asked) return;
    setState(() {
      _searching = false;
      _found = found;
      _searchError = found == null
          ? l.homeSearchFailed
          : found.isEmpty
          ? l.homeSearchNone
          : null;
    });
  }

  Future<void> _useHere() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _locating = true;
      _hereError = null;
      _needsSettings = false;
    });
    // Read again: the phone may have moved, or location just been allowed.
    ref.invalidate(devicePositionProvider);
    final (:home, :problem) = await ref.read(townHereProvider.future);
    if (!mounted) return;
    if (home != null) return Navigator.of(context).pop((home, true));
    setState(() {
      _locating = false;
      _needsSettings =
          problem == LocationProblem.denied ||
          problem == LocationProblem.deniedForever;
      _hereError = _needsSettings || problem == LocationProblem.serviceOff
          ? l.homeLocationOff
          : l.homeHereFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    // Kept alive while the sheet is open, so a read isn't dropped midway.
    ref.listen(townHereProvider, (_, _) {});
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: KoooiTokens.space5,
        end: KoooiTokens.space5,
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: ListView(
          children: [
            Text(l.homeLocation, style: theme.titleLarge),
            const SizedBox(height: KoooiTokens.space1),
            Text(
              l.homePrivacy,
              style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
            ),
            const SizedBox(height: KoooiTokens.space4),
            OutlinedButton.icon(
              key: const Key('homeHere'),
              onPressed: _locating ? null : _useHere,
              icon: _locating
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: Text(l.homeUseHere),
            ),
            if (_hereError case final error?) ...[
              const SizedBox(height: KoooiTokens.space2),
              Text(error, style: theme.bodyMedium),
              if (_needsSettings)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () =>
                        ref.read(deviceLocationProvider).openSettings(),
                    child: Text(l.homeOpenSettings),
                  ),
                ),
            ],
            const SizedBox(height: KoooiTokens.space4),
            TextField(
              key: const Key('homeSearch'),
              onChanged: _typed,
              maxLength: 80,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: l.homeSearch,
                hintText: l.homeSearchHint,
                counterText: '',
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            if (_searching)
              const Padding(
                padding: EdgeInsetsDirectional.only(top: KoooiTokens.space3),
                child: LinearProgressIndicator(),
              ),
            if (_searchError case final error?)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: KoooiTokens.space3,
                ),
                child: Text(error, style: theme.bodyMedium),
              ),
            for (final t in _found ?? const <FoundTown>[])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on_outlined),
                title: Text(t.town),
                subtitle: Text(t.detail),
                onTap: () => Navigator.of(context).pop((t.place, false)),
              ),
            if (_found?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: KoooiTokens.space3,
                ),
                child: Text(
                  'Open-Meteo · GeoNames (CC BY 4.0)',
                  style: theme.bodySmall?.copyWith(
                    color: KoooiTokens.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
