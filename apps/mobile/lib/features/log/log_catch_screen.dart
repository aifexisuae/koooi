import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/conditions_api.dart';
import '../conditions/conditions_panel.dart'
    show weatherColour, weatherIconFilled;
import '../../data/catch_photos.dart';
import '../../data/catch_sync.dart';
import '../../data/data_providers.dart';
import '../../data/device_location.dart';
import '../../data/fish_id_api.dart';
import '../../data/local_db.dart';
import '../../data/nav_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../common/app_bar_actions.dart';
import '../../ui/brand.dart';

enum _Step { photo, identifying, suggestions, pick, details }

/// Sample suggestions, shown only to guests in the prototype (with a badge).
const _sampleCandidates = <FishCandidate>[
  (slug: 'pearl-spot', confidence: 0.82),
  (slug: 'milkfish', confidence: 0.09),
  (slug: 'flathead-mullet', confidence: 0.05),
];

/// Log catch (doc 04 §4): photo, AI suggestions the angler confirms,
/// editable details, private by default, saved as a draft on the phone.
class LogCatchScreen extends ConsumerStatefulWidget {
  const LogCatchScreen({super.key});

  @override
  ConsumerState<LogCatchScreen> createState() => _LogCatchScreenState();
}

class _LogCatchScreenState extends ConsumerState<LogCatchScreen> {
  _Step _step = _Step.photo;
  bool _hasPhoto = false;
  String? _photoPath;
  List<FishCandidate> _candidates = const [];
  bool _sampleSuggestions = false;

  /// Why there are no suggestions; shown above the species list.
  String? _pickNote;

  /// Counts photos, so an answer for an abandoned photo is ignored.
  var _photoRun = 0;
  String? _speciesId;
  String? _spotId;
  bool _spotChosen = false;

  /// Water picked by the angler; until then the chosen spot's own.
  String? _water;
  bool _waterChosen = false;

  /// Whether a catch without a saved spot carries the rough area.
  bool _useArea = true;
  DateTime? _caughtAt;
  bool _released = false;
  bool _private = true;
  final _weight = TextEditingController();
  final _length = TextEditingController();
  final _bait = TextEditingController();
  final _note = TextEditingController();
  final _hook = TextEditingController();
  final _depth = TextEditingController();
  final _waterTemp = TextEditingController();
  String? _technique;
  String? _tide;

  /// Weather when caught; filled from the live forecast once, then the
  /// angler's to change or clear.
  _Weather? _weather;
  var _prefilled = false;
  final _form = GlobalKey<FormState>();

  List<TextEditingController> get _texts => [
    _weight,
    _length,
    _bait,
    _note,
    _hook,
    _depth,
    _waterTemp,
  ];

  @override
  void dispose() {
    for (final c in _texts) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset() => setState(() {
    _step = _Step.photo;
    _hasPhoto = false;
    _photoPath = null;
    _candidates = const [];
    _sampleSuggestions = false;
    _pickNote = null;
    _photoRun++;
    _speciesId = null;
    _caughtAt = null;
    _released = false;
    _private = true;
    _spotId = null;
    _spotChosen = false;
    _water = null;
    _waterChosen = false;
    _useArea = true;
    _technique = null;
    _tide = null;
    _weather = null;
    _prefilled = false;
    for (final c in _texts) {
      c.clear();
    }
  });

  /// Fills water temperature, tide and weather from the live forecast when
  /// the catch is from the last few hours. Never overwrites the angler.
  void _prefill() {
    if (_prefilled) return;
    _prefilled = true;
    final c = ref.read(liveConditionsProvider).value;
    if (c == null) return;
    final now = ref.read(nowProvider);
    final caught = _caughtAt ?? now;
    if (now.difference(caught).inHours.abs() > 3) return;
    if (_waterTemp.text.isEmpty && c.seaTempC != null) {
      _waterTemp.text = c.seaTempC!.toStringAsFixed(1);
    }
    // The tide times are on the place's clock.
    final phone = ref.read(phoneUtcOffsetProvider);
    _tide ??= c.tideStateAt(wallClockAt(caught, phone, c.utcOffset ?? phone));
    _weather ??= _Weather.from(c);
  }

  Future<void> _withPhoto(PhotoSource source) async {
    final String? path;
    try {
      path = await ref.read(catchPhotoPickerProvider)(source);
    } on Exception {
      // Camera or gallery refused (permission, no camera).
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).logPhotoFailed)),
      );
      return;
    }
    if (path == null || !mounted) return;
    final run = ++_photoRun;
    setState(() {
      _hasPhoto = true;
      _photoPath = path;
      _pickNote = null;
      _step = _Step.identifying;
    });
    final l = AppLocalizations.of(context);
    final api = ref.read(realDataProvider) ? ref.read(fishIdApiProvider) : null;
    final sample = api == null && ref.read(prototypeModeProvider);
    var found = const <FishCandidate>[];
    String? note;
    if (sample) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      found = _sampleCandidates;
    } else if (api == null) {
      note = l.fishIdOff;
    } else {
      try {
        found = await api.identify(path);
      } on FishIdException catch (e) {
        note = switch (e.problem) {
          FishIdProblem.off => l.fishIdOff,
          FishIdProblem.quota => l.fishIdQuota,
          FishIdProblem.failed => l.fishIdFailed,
        };
      } on Exception {
        note = l.fishIdFailed;
      }
    }
    if (!mounted || run != _photoRun) return;
    // The phone's species list can be older than the server's.
    final known = ref.read(speciesCatalogueProvider);
    found = [
      for (final c in found)
        if (known.containsKey(c.slug)) c,
    ];
    setState(() {
      _candidates = found;
      _sampleSuggestions = sample;
      _pickNote = found.isEmpty ? note ?? l.fishIdNone : null;
      _step = found.isEmpty ? _Step.pick : _Step.suggestions;
    });
  }

  void _choose(String? speciesId) => setState(() {
    _speciesId = speciesId;
    _step = _Step.details;
    _prefill();
  });

  double? _parse(String v) => double.tryParse(v.trim().replaceAll(',', '.'));

  String? _validateNumber(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = _parse(v);
    return n == null || n <= 0 || n > 1000
        ? AppLocalizations.of(context).logInvalidNumber
        : null;
  }

  String? _validateTemp(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = _parse(v);
    return n == null || n < -2 || n > 40
        ? AppLocalizations.of(context).logInvalidNumber
        : null;
  }

  /// Guests start on a sample spot; signed-in anglers start on their saved
  /// spot nearest the phone (within 3 km), else no spot.
  String? get _effectiveSpot => _spotChosen
      ? _spotId
      : (ref.read(realDataProvider)
            ? ref.read(nearestSpotIdProvider)
            : SampleConditions.savedSpotIds.first);

  String? get _effectiveWater {
    if (_waterChosen || !ref.read(realDataProvider)) return _water;
    final spot = _effectiveSpot;
    return (ref.read(mySpotsProvider).value ?? const <MySpot>[])
        .where((s) => s.id == spot)
        .firstOrNull
        ?.waterType;
  }

  /// The rough area the phone is in, for a signed-in angler's catch without
  /// a saved spot. Null for an older catch: the phone may have moved.
  DevicePosition? get _area {
    if (!ref.read(realDataProvider) || _effectiveSpot != null) return null;
    final now = ref.read(nowProvider);
    if (now.difference(_caughtAt ?? now).inHours.abs() > 3) return null;
    final at = ref.read(devicePositionProvider).value?.position;
    return at == null ? null : roundedArea(at);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final now = ref.read(nowProvider);
    final real = ref.read(realDataProvider);
    final uid = ref.read(signedInUidProvider);
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final db = ref.read(localDbProvider);
    final caughtAt = _caughtAt ?? now;
    final area = _useArea ? _area : null;
    final rec = ref.read(trackRecorderProvider);
    final live = rec == null ? null : await db.trackById(rec.trackId);
    final trip = !real
        ? null
        : live != null &&
              live.ownerId == uid &&
              !caughtAt.isBefore(live.startedAt)
        ? live
        : await db.trackAt(uid!, caughtAt);
    await db.addDraft(
      CatchDraftsCompanion.insert(
        speciesId: Value(_speciesId),
        spotId: Value(_effectiveSpot),
        caughtAt: caughtAt,
        waterType: Value(_effectiveWater),
        areaLat: Value(area?.lat),
        areaLng: Value(area?.lng),
        trackId: Value(trip?.id),
        tripId: Value(trip?.serverId),
        weightKg: Value(_parse(_weight.text)),
        lengthCm: Value(_parse(_length.text)),
        bait: Value(text(_bait)),
        note: Value(text(_note)),
        hookSize: Value(text(_hook)),
        technique: Value(_technique),
        depthM: Value(_parse(_depth.text)),
        waterTempC: Value(_parse(_waterTemp.text)),
        tideState: Value(_tide),
        weatherCode: Value(_weather?.code),
        airTempC: Value(_weather?.airTempC),
        windKmh: Value(_weather?.windKmh),
        windDirDeg: Value(_weather?.windDirDeg),
        waveM: Value(_weather?.waveM),
        released: Value(_released),
        isPrivate: Value(_private),
        hasPhoto: Value(_hasPhoto),
        photoPath: Value(_photoPath),
        photoClientUuid: Value(
          real && _photoPath != null ? newClientUuid() : null,
        ),
        createdAt: now,
        ownerId: Value(real ? uid : null),
        clientUuid: Value(real ? newClientUuid() : null),
        syncState: Value(real ? 'pending' : 'local'),
      ),
    );
    // The trip is no longer one without a catch.
    if (trip != null) await db.queueTrack(trip.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(real ? l.logSavedSyncing : l.logSavedOnPhone)),
    );
    _reset();
    context.push('/diary');
    if (real) await ref.read(syncControllerProvider.notifier).sync();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.tabLogCatch),
        actions: [
          if (_step != _Step.photo)
            IconButton(
              tooltip: l.logStartOver,
              icon: const Icon(Icons.restart_alt),
              onPressed: _reset,
            ),
          ...commonAppBarActions(context),
        ],
      ),
      body: SafeArea(
        child: switch (_step) {
          _Step.photo => _photoStep(l),
          _Step.identifying => _identifying(l),
          _Step.suggestions => _suggestions(l),
          _Step.pick => _picker(l),
          _Step.details => _details(l),
        },
      ),
    );
  }

  Widget _photoStep(AppLocalizations l) => ListView(
    padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
    children: [
      // Signed in, catches and photos save to the private diary.
      if (!ref.watch(realDataProvider)) const PrototypeBanner(),
      const SizedBox(height: KoooiTokens.space6),
      Text(l.logStepPhoto, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: KoooiTokens.space4),
      // Large primary actions for one-handed use outdoors (doc 04 §2).
      SizedBox(
        height: 72,
        child: FilledButton.icon(
          onPressed: () => _withPhoto(PhotoSource.camera),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(l.logTakePhoto),
        ),
      ),
      const SizedBox(height: KoooiTokens.space3),
      SizedBox(
        height: 56,
        child: OutlinedButton.icon(
          onPressed: () => _withPhoto(PhotoSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(l.logChooseGallery),
        ),
      ),
      const SizedBox(height: KoooiTokens.space3),
      TextButton(
        onPressed: () => setState(() => _step = _Step.pick),
        child: Text(l.logNoPhoto),
      ),
      const SizedBox(height: KoooiTokens.space2),
      Text(
        !ref.watch(realDataProvider) && ref.watch(prototypeModeProvider)
            ? l.logPhotoSampleNote
            : l.logPhotoAiNote,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );

  Widget _identifying(AppLocalizations l) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: KoooiTokens.space4),
        Text(l.logIdentifying),
      ],
    ),
  );

  Widget _suggestions(AppLocalizations l) {
    final fmt = Fmt(context);
    final catalogue = ref.watch(speciesCatalogueProvider);
    return ListView(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      children: [
        _photoPath != null
            ? LocalPhoto(path: _photoPath!)
            : SamplePhoto(species: SampleData.speciesById('pearl-spot')),
        const SizedBox(height: KoooiTokens.space4),
        Row(
          children: [
            Expanded(
              child: Text(
                l.logSuggestions,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (_sampleSuggestions) const SampleBadge(),
          ],
        ),
        const SizedBox(height: KoooiTokens.space1),
        Text(l.logAiDisclaimer),
        const SizedBox(height: KoooiTokens.space3),
        for (final (slug: id, confidence: score) in _candidates)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: KoooiTokens.space2,
            ),
            child: Card(
              child: InkWell(
                key: Key('candidate-$id'),
                borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                onTap: () => _choose(id),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
                  child: Row(
                    children: [
                      SpeciesAvatar(species: catalogue[id]!),
                      const SizedBox(width: KoooiTokens.space3),
                      Expanded(
                        child: SpeciesNames(
                          species: catalogue[id]!,
                          dense: true,
                        ),
                      ),
                      Text(l.logConfidence(fmt.percent(score))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        TextButton(
          onPressed: () => setState(() => _step = _Step.pick),
          child: Text(l.logNoneOfThese),
        ),
      ],
    );
  }

  Widget _picker(AppLocalizations l) => ListView(
    padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
    children: [
      if (_pickNote != null) ...[
        if (_photoPath != null) LocalPhoto(path: _photoPath!),
        const SizedBox(height: KoooiTokens.space3),
        Text(_pickNote!, key: const Key('pickNote')),
        const SizedBox(height: KoooiTokens.space3),
      ],
      Text(l.logPickSpecies, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: KoooiTokens.space3),
      for (final s in ref.watch(speciesListProvider))
        ListTile(
          leading: SpeciesAvatar(species: s, size: 40),
          title: SpeciesNames(species: s, dense: true),
          onTap: () => _choose(s.id),
        ),
      ListTile(
        leading: const Icon(Icons.help_outline),
        title: Text(l.logUnknownSpecies),
        onTap: () => _choose(null),
      ),
      if (ref.watch(realDataProvider))
        ListTile(
          key: const Key('suggestSpecies'),
          leading: const Icon(Icons.add_comment_outlined),
          title: Text(l.suggestSpeciesTitle),
          subtitle: Text(l.suggestSpeciesHint),
          onTap: _suggest,
        ),
    ],
  );

  /// Sends a fish that is missing from the catalogue to the curators.
  Future<void> _suggest() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final name = TextEditingController();
    final sent = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.suggestSpeciesTitle),
        content: TextField(
          key: const Key('suggestName'),
          controller: name,
          autofocus: true,
          maxLength: 80,
          decoration: InputDecoration(labelText: l.suggestSpeciesName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('suggestSend'),
            onPressed: () => Navigator.of(context).pop(name.text.trim()),
            child: Text(l.suggestSpeciesSend),
          ),
        ],
      ),
    );
    name.dispose();
    final api = ref.read(diaryApiProvider);
    if (sent == null || sent.length < 2 || api == null) return;
    try {
      await api.suggestSpecies(sent, locale);
      messenger.showSnackBar(SnackBar(content: Text(l.suggestSpeciesThanks)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.errorGeneric)));
    }
  }

  Widget _details(AppLocalizations l) {
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final species = _speciesId == null
        ? null
        : ref.watch(speciesCatalogueProvider)[_speciesId!];
    final real = ref.watch(realDataProvider);
    final mySpots = ref.watch(mySpotsProvider).value ?? const [];
    ref.watch(devicePositionProvider);
    final DateTime caught = _caughtAt ?? ref.watch(nowProvider);
    // Every field stays built (not lazily like a list), so the whole form
    // validates and tests can reach the save button.
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.logDetails, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: KoooiTokens.space3),
            Card(
              child: ListTile(
                leading: species == null
                    ? const Icon(Icons.help_outline)
                    : SpeciesAvatar(species: species, size: 40),
                title: species == null
                    ? Text(l.unknownSpecies)
                    : SpeciesNames(species: species, dense: true),
                trailing: TextButton(
                  onPressed: () => setState(() => _step = _Step.pick),
                  child: Text(l.logChange),
                ),
              ),
            ),
            const SizedBox(height: KoooiTokens.space3),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(l.logWhen),
              subtitle: Text(fmt.dateTime(caught)),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: caught,
                    firstDate: DateTime(2020),
                    lastDate: caught,
                  );
                  if (picked != null) {
                    setState(() {
                      _caughtAt = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        caught.hour,
                        caught.minute,
                      );
                      // The forecast only describes the last few hours.
                      final now = ref.read(nowProvider);
                      if (now.difference(_caughtAt!).inHours > 3) {
                        _weather = null;
                        _tide = null;
                      }
                    });
                  }
                },
                child: Text(l.logChange),
              ),
            ),
            // Rebuilt when the nearest spot becomes known (until the angler picks).
            KeyedSubtree(
              key: ValueKey(
                _spotChosen ? 'chosen' : ref.watch(nearestSpotIdProvider),
              ),
              child: DropdownButtonFormField<String?>(
                key: const Key('spot'),
                initialValue: _effectiveSpot,
                decoration: InputDecoration(
                  labelText: l.logWhere,
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
                isExpanded: true,
                items: real
                    ? [
                        DropdownMenuItem(value: null, child: Text(l.logNoSpot)),
                        for (final s in mySpots)
                          DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              s.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ]
                    : [
                        for (final s in SampleData.spots)
                          DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              s.name.of(locale),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                onChanged: (v) => setState(() {
                  _spotId = v;
                  _spotChosen = true;
                }),
              ),
            ),
            if (_area != null)
              SwitchListTile(
                key: const Key('useArea'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.logUseArea),
                subtitle: Text(l.logUseAreaHelp),
                value: _useArea,
                onChanged: (v) => setState(() => _useArea = v),
              ),
            const SizedBox(height: KoooiTokens.space5),
            _Section(icon: Icons.straighten, title: l.logSectionCatch),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('weight'),
                    controller: _weight,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.logWeightKg),
                    validator: _validateNumber,
                  ),
                ),
                const SizedBox(width: KoooiTokens.space3),
                Expanded(
                  child: TextFormField(
                    key: const Key('length'),
                    controller: _length,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.logLengthCm),
                    validator: _validateNumber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space5),
            _Section(icon: Icons.phishing, title: l.logSectionTackle),
            TextFormField(
              key: const Key('bait'),
              controller: _bait,
              maxLength: 80,
              decoration: InputDecoration(labelText: l.logBaitLure),
            ),
            Wrap(
              spacing: KoooiTokens.space2,
              children: [
                for (final b in _baitPresets)
                  ActionChip(
                    label: Text(l.baitPreset(b)),
                    onPressed: () =>
                        setState(() => _bait.text = l.baitPreset(b)),
                  ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space3),
            TextFormField(
              key: const Key('hookSize'),
              controller: _hook,
              maxLength: 20,
              decoration: InputDecoration(
                labelText: l.logHookSize,
                hintText: l.logHookHint,
              ),
            ),
            Text(l.logTechnique, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: KoooiTokens.space1),
            Wrap(
              spacing: KoooiTokens.space2,
              runSpacing: KoooiTokens.space1,
              children: [
                for (final t in _techniques)
                  ChoiceChip(
                    key: Key('technique-$t'),
                    label: Text(l.technique(t)),
                    selected: _technique == t,
                    onSelected: (on) =>
                        setState(() => _technique = on ? t : null),
                  ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space5),
            _Section(icon: Icons.water, title: l.logSectionWater),
            Wrap(
              spacing: KoooiTokens.space2,
              runSpacing: KoooiTokens.space1,
              children: [
                for (final w in _waterTypes)
                  ChoiceChip(
                    key: Key('water-$w'),
                    label: Text(l.waterKey(w)),
                    // The chip for ponds covers canals too.
                    selected:
                        _effectiveWater == w ||
                        (w == 'pond' && _effectiveWater == 'canal'),
                    onSelected: (on) => setState(() {
                      _water = on ? w : null;
                      _waterChosen = true;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space3),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('depth'),
                    controller: _depth,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.logDepthM),
                    validator: _validateNumber,
                  ),
                ),
                const SizedBox(width: KoooiTokens.space3),
                Expanded(
                  child: TextFormField(
                    key: const Key('waterTemp'),
                    controller: _waterTemp,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.logWaterTempC),
                    validator: _validateTemp,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space3),
            Text(l.logTideState, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: KoooiTokens.space1),
            Wrap(
              spacing: KoooiTokens.space2,
              children: [
                for (final t in const ['rising', 'high', 'falling', 'low'])
                  ChoiceChip(
                    key: Key('tide-$t'),
                    label: Text(l.tideState(t)),
                    selected: _tide == t,
                    onSelected: (on) => setState(() => _tide = on ? t : null),
                  ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space5),
            _Section(icon: Icons.cloud_outlined, title: l.logSectionWeather),
            _WeatherCard(
              weather: _weather,
              canFill: ref.watch(liveConditionsProvider).value != null,
              onClear: () => setState(() => _weather = null),
              onFill: () => setState(() {
                final c = ref.read(liveConditionsProvider).value;
                if (c != null) _weather = _Weather.from(c);
              }),
            ),
            const SizedBox(height: KoooiTokens.space5),
            _Section(icon: Icons.edit_note, title: l.logNote),
            TextFormField(
              key: const Key('note'),
              controller: _note,
              maxLines: 4,
              maxLength: 2000,
              decoration: InputDecoration(labelText: l.logNote),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.logReleased),
              value: _released,
              onChanged: (v) => setState(() => _released = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.logKeepPrivate),
              subtitle: Text(l.logKeepPrivateHelp),
              value: _private,
              onChanged: (v) => setState(() => _private = v),
            ),
            const SizedBox(height: KoooiTokens.space4),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                key: const Key('saveCatch'),
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(real ? l.logSaveCatch : l.logSaveDraft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _baitPresets = [
  'liveBait',
  'squid',
  'sardine',
  'prawn',
  'jig',
  'popper',
  'softPlastic',
  'spoon',
  'trolling',
];

const _waterTypes = ['sea', 'backwater', 'river', 'lake', 'reservoir', 'pond'];

const _techniques = [
  'trolling',
  'jigging',
  'bottom',
  'popping',
  'casting',
  'liveBait',
  'handline',
  'spinning',
  'fly',
  'other',
];

/// The weather saved with a catch.
class _Weather {
  const _Weather({
    this.code,
    this.airTempC,
    this.windKmh,
    this.windDirDeg,
    this.waveM,
  });

  factory _Weather.from(LiveConditions c) => _Weather(
    code: c.weatherCode,
    airTempC: c.tempC,
    windKmh: c.windKmh,
    windDirDeg: c.windDirDeg,
    waveM: c.waveM,
  );

  final int? code;
  final double? airTempC;
  final double? windKmh;
  final double? windDirDeg;
  final double? waveM;
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: KoooiTokens.space2),
    child: Row(
      children: [
        Icon(icon, size: 20, color: context.palette.primary),
        const SizedBox(width: KoooiTokens.space2),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.weather,
    required this.canFill,
    required this.onClear,
    required this.onFill,
  });
  final _Weather? weather;
  final bool canFill;
  final VoidCallback onClear;
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final p = context.palette;
    final w = weather;
    String n(double v, [int d = 0]) => fmt.number(v, decimals: d);
    if (w == null) {
      return Container(
        key: const Key('weatherEmpty'),
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
        decoration: BoxDecoration(
          color: p.blue50,
          borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
        ),
        child: Row(
          children: [
            Expanded(child: Text(l.logWeatherNone)),
            if (canFill)
              TextButton(onPressed: onFill, child: Text(l.logWeatherFill)),
          ],
        ),
      );
    }
    final facts = <(IconData, String)>[
      if (w.airTempC != null) (Icons.thermostat, '${n(w.airTempC!)} °C'),
      if (w.windKmh != null) (Icons.air, '${n(w.windKmh!)} km/h'),
      if (w.waveM != null) (Icons.waves, '${n(w.waveM!, 1)} m'),
    ];
    return Container(
      key: const Key('weatherAuto'),
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
      decoration: BoxDecoration(
        color: p.blue50,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (w.code != null) ...[
                Icon(
                  weatherIconFilled(w.code!),
                  color: weatherColour(w.code!),
                  size: 32,
                ),
                const SizedBox(width: KoooiTokens.space2),
                Expanded(
                  child: Text(
                    l.weather(w.code!),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ] else
                const Spacer(),
              IconButton(
                tooltip: l.logWeatherClear,
                icon: const Icon(Icons.close),
                onPressed: onClear,
              ),
            ],
          ),
          Wrap(
            spacing: KoooiTokens.space4,
            children: [
              for (final (icon, text) in facts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: p.primary),
                    const SizedBox(width: KoooiTokens.space1),
                    Text(text, textDirection: TextDirection.ltr),
                  ],
                ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space1),
          Text(
            l.logWeatherAuto,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: KoooiTokens.textMuted),
          ),
        ],
      ),
    );
  }
}
