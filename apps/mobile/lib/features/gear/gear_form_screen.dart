import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/gear_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import 'gear_sheets.dart';
import 'gear_style.dart';

/// Add or edit a gear item. After a scan, [suggestion] pre-fills the form:
/// filled fields carry an "AI" mark until the angler edits them, and
/// nothing is saved until they press save.
class GearFormScreen extends ConsumerStatefulWidget {
  const GearFormScreen({super.key, this.item, this.suggestion, this.photo});
  final GearItem? item;
  final GearSuggestion? suggestion;
  final Uint8List? photo;

  @override
  ConsumerState<GearFormScreen> createState() => _GearFormScreenState();
}

class _GearFormScreenState extends ConsumerState<GearFormScreen> {
  late final GearSuggestion? _s = widget.suggestion;
  late final _name = TextEditingController(
    text: widget.item?.name ?? _s?.name ?? '',
  );
  late final _brand = TextEditingController(
    text: widget.item?.brand ?? _s?.brand ?? '',
  );
  late final _model = TextEditingController(
    text: widget.item?.model ?? _s?.model ?? '',
  );
  late final _series = TextEditingController(
    text: widget.item?.series ?? _s?.series ?? '',
  );
  late final _price = TextEditingController(
    text: widget.item?.pricePaid == null
        ? ''
        : _priceText(widget.item!.pricePaid!),
  );
  late final _notes = TextEditingController(text: widget.item?.notes ?? '');
  late String _category =
      widget.item?.category ??
      (gearCategories.contains(_s?.category) ? _s!.category! : 'reel');
  late DateTime? _purchased = widget.item?.purchasedAt;
  late final Map<String, TextEditingController> _specs = {
    for (final e in (widget.item?.specs ?? _s?.specs ?? const {}).entries)
      e.key: TextEditingController(text: e.value),
  };

  /// Fields still as the scan filled them.
  late final Set<String> _ai = {
    if (_s != null) ...[
      if (_s.name != null) 'name',
      if (_s.brand != null) 'brand',
      if (_s.model != null) 'model',
      if (_s.series != null) 'series',
      if (gearCategories.contains(_s.category)) 'category',
      for (final k in _s.specs.keys) 'spec:$k',
    ],
  };
  bool _busy = false;
  String? _error;

  static String _priceText(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    for (final c in [_name, _brand, _model, _series, _price, _notes]) {
      c.dispose();
    }
    for (final c in _specs.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final name = _name.text.trim();
    final priceRaw = _price.text.trim().replaceAll(',', '.');
    final price = priceRaw.isEmpty ? null : double.tryParse(priceRaw);
    final error = name.isEmpty
        ? l.gearNameRequired
        : priceRaw.isNotEmpty && (price == null || price < 0)
        ? l.gearPriceInvalid
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final api = ref.read(gearApiProvider);
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await api.saveItem(
        GearDraft(
          name: name,
          category: _category,
          brand: _text(_brand),
          model: _text(_model),
          series: _text(_series),
          specs: {
            for (final e in _specs.entries)
              if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
          },
          purchasedAt: _purchased,
          pricePaid: price,
          notes: _text(_notes),
        ),
        id: widget.item?.id,
      );
      refreshGear(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.saved)));
      Navigator.of(context).pop(true);
    } on Exception {
      if (mounted) setState(() => _error = l.gearSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final item = widget.item!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.gearDelete),
        content: Text(l.gearDeleteConfirm(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('confirmDeleteGear'),
            style: FilledButton.styleFrom(
              backgroundColor: GearColors.overdue,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, KoooiTokens.touchTargetMin),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.gearDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final api = ref.read(gearApiProvider);
    try {
      await api?.deleteItem(item.id);
      refreshGear(ref);
      if (mounted) Navigator.of(context).pop(true);
    } on Exception {
      if (mounted) setState(() => _error = l.gearSaveFailed);
    }
  }

  Future<void> _addSpec() async {
    final l = AppLocalizations.of(context);
    final key = TextEditingController();
    final value = TextEditingController();
    final added = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.gearAddSpec),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('specName'),
              controller: key,
              maxLength: 40,
              decoration: InputDecoration(labelText: l.gearSpecName),
            ),
            TextField(
              key: const Key('specValue'),
              controller: value,
              maxLength: 80,
              decoration: InputDecoration(labelText: l.gearSpecValue),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            key: const Key('specAdd'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.gearAddSpec),
          ),
        ],
      ),
    );
    final k = key.text.trim();
    final v = value.text.trim();
    key.dispose();
    value.dispose();
    if (added == true && k.isNotEmpty && v.isNotEmpty && mounted) {
      setState(() {
        _specs[k]?.dispose();
        _specs[k] = TextEditingController(text: v);
        _ai.remove('spec:$k');
      });
    }
  }

  Widget _field(
    String key,
    TextEditingController c,
    String label, {
    int maxLength = 80,
  }) => _AiField(
    ai: _ai.contains(key),
    child: TextField(
      key: Key('gear-$key'),
      controller: c,
      maxLength: maxLength,
      onChanged: (_) {
        if (_ai.remove(key)) setState(() {});
      },
      decoration: InputDecoration(labelText: label, counterText: ''),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = _s;
    final editing = widget.item != null;
    final scanned = s != null;
    final gap = const SizedBox(height: KoooiTokens.space3);
    return Theme(
      data: gearTheme(context),
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: const HeroGradient(),
          foregroundColor: Colors.white,
          title: Text(
            scanned
                ? l.gearReviewTitle
                : editing
                ? l.gearFormEdit
                : l.gearFormNew,
          ),
          actions: [
            if (scanned) const _StepDots(done: 3),
            if (editing)
              IconButton(
                key: const Key('deleteGear'),
                tooltip: l.gearDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: _busy ? null : _delete,
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  KoooiTokens.space5,
                  KoooiTokens.space4,
                  KoooiTokens.space5,
                  KoooiTokens.space5,
                ),
                children: [
                  if (scanned) ...[
                    _ScanHero(suggestion: s, photo: widget.photo),
                    GearSectionLabel(
                      (s.isEmpty ? l.gearScanNothing : l.gearAiFilled)
                          .toUpperCase(),
                    ),
                  ],
                  _field('name', _name, l.gearName),
                  gap,
                  _AiField(
                    ai: _ai.contains('category'),
                    child: DropdownButtonFormField<String>(
                      key: const Key('gear-category'),
                      initialValue: _category,
                      dropdownColor: GearColors.card,
                      decoration: InputDecoration(labelText: l.gearCategory),
                      items: [
                        for (final c in gearCategories)
                          DropdownMenuItem(
                            value: c,
                            child: Text(gearCategoryName(l, c)),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _category = v ?? _category;
                        _ai.remove('category');
                      }),
                    ),
                  ),
                  gap,
                  _field('brand', _brand, l.gearBrand, maxLength: 60),
                  gap,
                  _field('model', _model, l.gearModel),
                  gap,
                  _field('series', _series, l.gearSeries, maxLength: 60),
                  GearSectionLabel(
                    l.gearSpecs.toUpperCase(),
                    trailing: TextButton.icon(
                      key: const Key('addSpec'),
                      onPressed: _specs.length >= 20 ? null : _addSpec,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l.gearAddSpec),
                    ),
                  ),
                  for (final e in _specs.entries) ...[
                    _AiField(
                      ai: _ai.contains('spec:${e.key}'),
                      child: TextField(
                        key: Key('spec-${e.key}'),
                        controller: e.value,
                        maxLength: 80,
                        onChanged: (_) {
                          if (_ai.remove('spec:${e.key}')) setState(() {});
                        },
                        decoration: InputDecoration(
                          labelText: specLabel(l, e.key),
                          counterText: '',
                          suffixIcon: IconButton(
                            tooltip: l.gearSpecRemove,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => setState(() {
                              _specs.remove(e.key)?.dispose();
                              _ai.remove('spec:${e.key}');
                            }),
                          ),
                        ),
                      ),
                    ),
                    gap,
                  ],
                  if (scanned)
                    GearSectionLabel(l.gearFillYourself.toUpperCase()),
                  if (!scanned) gap,
                  GearDateField(
                    key: const Key('gear-purchased'),
                    label: l.gearPurchased,
                    value: _purchased,
                    optional: true,
                    onChanged: (d) => setState(() => _purchased = d),
                  ),
                  gap,
                  TextField(
                    key: const Key('gear-price'),
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(labelText: l.gearPricePaid),
                  ),
                  gap,
                  TextField(
                    key: const Key('gear-notes'),
                    controller: _notes,
                    maxLength: 1000,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(labelText: l.gearNotes),
                  ),
                  if (_error != null)
                    Text(
                      _error!,
                      style: const TextStyle(color: GearColors.overdue),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  KoooiTokens.space5,
                  KoooiTokens.space3,
                  KoooiTokens.space5,
                  KoooiTokens.space4,
                ),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: GearColors.hairline)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      key: const Key('saveGear'),
                      onPressed: _busy ? null : _save,
                      child: Text(scanned ? l.gearSaveToList : l.save),
                    ),
                    if (scanned) ...[
                      const SizedBox(height: KoooiTokens.space2),
                      OutlinedButton.icon(
                        key: const Key('scanAgain'),
                        onPressed: _busy
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.replay_rounded, size: 18),
                        label: Text(l.gearScanAgain),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wraps a field and shows the "✦ AI" mark while the value is the scan's.
class _AiField extends StatelessWidget {
  const _AiField({required this.ai, required this.child});
  final bool ai;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!ai) return child;
    final l = AppLocalizations.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
            border: Border.all(color: GearColors.cyan.withValues(alpha: 0.25)),
          ),
          child: child,
        ),
        PositionedDirectional(
          top: -8,
          end: KoooiTokens.space3,
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: KoooiTokens.space2,
              vertical: 1,
            ),
            decoration: BoxDecoration(
              color: GearColors.background,
              borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
              border: Border.all(color: GearColors.cyan.withValues(alpha: 0.4)),
            ),
            child: Text(
              '✦ ${l.gearAiMark}',
              style: const TextStyle(
                color: GearColors.cyan,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanHero extends StatelessWidget {
  const _ScanHero({required this.suggestion, this.photo});
  final GearSuggestion suggestion;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = suggestion;
    final title =
        s.name ?? [s.brand, s.model, s.series].whereType<String>().join(' ');
    final sub = [
      if (gearCategories.contains(s.category)) gearCategoryName(l, s.category!),
      if (s.confidence != null) l.gearConfidence((s.confidence! * 100).round()),
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(KoooiTokens.space3),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [GearColors.cyan.withValues(alpha: 0.08), Colors.transparent],
        ),
        borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: GearColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: GearColors.cyan.withValues(alpha: 0.2)),
            ),
            child: photo == null
                ? Icon(gearIcon(s.category ?? 'other'), color: GearColors.cyan)
                : Image.memory(photo!, fit: BoxFit.cover),
          ),
          const SizedBox(width: KoooiTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: KoooiTokens.space2 + 2,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: GearColors.cyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
                    border: Border.all(
                      color: GearColors.cyan.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    '✦ ${l.gearAiIdentified}',
                    style: const TextStyle(
                      color: GearColors.cyan,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (title.isNotEmpty) ...[
                  const SizedBox(height: KoooiTokens.space1),
                  Text(
                    title,
                    style: const TextStyle(
                      color: GearColors.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    style: const TextStyle(
                      color: GearColors.faint,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Three-step progress for the scan flow (photo, reading, review).
class _StepDots extends StatelessWidget {
  const _StepDots({required this.done});
  final int done;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: KoooiTokens.space4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++)
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsetsDirectional.only(start: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= done
                  ? GearColors.cyan
                  : Colors.white.withValues(alpha: 0.25),
            ),
          ),
      ],
    ),
  );
}

/// Step dots, for the scan screen.
Widget gearStepDots(int done) => _StepDots(done: done);
