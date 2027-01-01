import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/gear_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import 'gear_form_screen.dart';
import 'gear_style.dart';

/// AI gear scan (S12-03): frame the gear and take a photo, watch the label
/// being read, then review the pre-filled form. The photo stays in memory
/// and is sent once to identify-gear; nothing is saved until the angler
/// confirms the form.
class GearScanScreen extends ConsumerStatefulWidget {
  const GearScanScreen({super.key});

  @override
  ConsumerState<GearScanScreen> createState() => _GearScanScreenState();
}

enum _Step { frame, reading }

class _GearScanScreenState extends ConsumerState<GearScanScreen> {
  _Step _step = _Step.frame;
  Uint8List? _photo;
  String? _problem;

  /// Tags lit so far while reading (brand, type, series, model).
  final List<String?> _found = [null, null, null, null];

  Future<void> _capture({required bool camera}) async {
    final l = AppLocalizations.of(context);
    final GearPhoto? picked;
    try {
      picked = await ref.read(gearPhotoPickerProvider)(camera: camera);
    } on Exception {
      // Camera or gallery refused (permission, no camera).
      if (mounted) setState(() => _problem = l.logPhotoFailed);
      return;
    }
    if (picked == null || !mounted) return;
    final photo = picked;
    final api = ref.read(gearApiProvider);
    if (api == null) return;
    setState(() {
      _step = _Step.reading;
      _photo = photo.bytes;
      _problem = null;
      _found.fillRange(0, _found.length, null);
    });
    GearSuggestion suggestion;
    try {
      suggestion = await api.scan(photo.bytes, photo.mimeType);
    } on ScanException catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _Step.frame;
        _problem = switch (e.problem) {
          ScanProblem.off => l.gearScanOff,
          ScanProblem.quota => l.gearScanQuota,
          ScanProblem.failed => l.gearScanFailed,
        };
      });
      return;
    } on Exception {
      if (!mounted) return;
      setState(() {
        _step = _Step.frame;
        _problem = l.gearScanFailed;
      });
      return;
    }
    // Light up what was read, one tag at a time, then open the form.
    final values = [
      suggestion.brand,
      gearCategories.contains(suggestion.category)
          ? gearCategoryName(l, suggestion.category!)
          : null,
      suggestion.series,
      suggestion.model,
    ];
    for (var i = 0; i < values.length; i++) {
      if (values[i] == null) continue;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      setState(() => _found[i] = values[i]);
    }
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) =>
            GearFormScreen(suggestion: suggestion, photo: photo.bytes),
      ),
    );
    // Back from the form: saved (back to the list) or "scan again".
    if (!mounted) return;
    if (saved == true) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _step = _Step.frame;
      _photo = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Theme(
      data: gearTheme(context),
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: const HeroGradient(),
          foregroundColor: Colors.white,
          title: Text(_step == _Step.frame ? l.gearScan : l.gearAnalysing),
          actions: [gearStepDots(_step == _Step.frame ? 1 : 2)],
        ),
        body: _step == _Step.frame ? _frame(l) : _reading(l),
      ),
    );
  }

  Widget _frame(AppLocalizations l) => ColoredBox(
    color: Colors.black,
    child: SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0D1F2D),
                          Color(0xFF1A2F3A),
                          Color(0xFF0A1A26),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _Viewfinder(),
                      const SizedBox(height: KoooiTokens.space3),
                      Text(
                        l.gearScanLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: KoooiTokens.space5,
                  start: KoooiTokens.space5,
                  end: KoooiTokens.space5,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: KoooiTokens.space4,
                        vertical: KoooiTokens.space2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(
                          KoooiTokens.radiusPill,
                        ),
                      ),
                      child: Text(
                        _problem ?? l.gearScanHint,
                        key: const Key('scanMessage'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _problem == null
                              ? Colors.white.withValues(alpha: 0.8)
                              : GearColors.soon,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                KoooiTokens.space5,
                KoooiTokens.space3,
                KoooiTokens.space5,
                0,
              ),
              child: OutlinedButton(
                key: const Key('addByHand'),
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const GearFormScreen(),
                  ),
                ),
                child: Text(l.gearAdd),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: KoooiTokens.space5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  key: const Key('scanGallery'),
                  tooltip: l.gearScanGallery,
                  iconSize: 28,
                  color: Colors.white,
                  icon: const Icon(Icons.photo_library_outlined),
                  onPressed: () => _capture(camera: false),
                ),
                Semantics(
                  button: true,
                  label: l.gearScanTake,
                  child: InkWell(
                    key: const Key('shutter'),
                    customBorder: const CircleBorder(),
                    onTap: () => _capture(camera: true),
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 4,
                          strokeAlign: BorderSide.strokeAlignOutside,
                        ),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: GearColors.background,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _reading(AppLocalizations l) {
    final labels = [l.gearBrand, l.gearCategory, l.gearSeries, l.gearModel];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(KoooiTokens.space8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 160,
              height: 120,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: GearColors.card,
                borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                border: Border.all(
                  color: GearColors.cyan.withValues(alpha: 0.2),
                ),
              ),
              child: _photo == null
                  ? null
                  : Image.memory(_photo!, fit: BoxFit.cover),
            ),
            const SizedBox(height: KoooiTokens.space5),
            const SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: GearColors.cyan,
              ),
            ),
            const SizedBox(height: KoooiTokens.space4),
            Text(
              l.gearAnalysing,
              style: const TextStyle(
                color: GearColors.cyan,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: KoooiTokens.space1),
            Text(
              l.gearAnalysingSub,
              style: const TextStyle(color: GearColors.faint, fontSize: 12),
            ),
            const SizedBox(height: KoooiTokens.space4),
            Wrap(
              spacing: KoooiTokens.space2,
              runSpacing: KoooiTokens.space2,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < labels.length; i++)
                  _Tag(text: _found[i] ?? labels[i], found: _found[i] != null),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.found});
  final String text;
  final bool found;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: found ? 1 : 0.94,
    duration: KoooiTokens.motionSlow,
    child: AnimatedContainer(
      duration: KoooiTokens.motionSlow,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space3,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: GearColors.cyan.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
        border: Border.all(
          color: GearColors.cyan.withValues(alpha: found ? 0.4 : 0.2),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: found ? GearColors.cyan : GearColors.faint,
          fontSize: 11,
        ),
      ),
    ),
  );
}

/// Rounded frame with cyan corners over a dimmed camera area.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    height: 200,
    child: Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
              border: Border.all(
                color: GearColors.cyan.withValues(alpha: 0.7),
                width: 2,
              ),
            ),
          ),
        ),
        const Center(
          child: Icon(
            Icons.phishing_rounded,
            size: 72,
            color: Color(0x5522D3EE),
          ),
        ),
        for (final (top, start) in [
          (true, true),
          (true, false),
          (false, true),
          (false, false),
        ])
          PositionedDirectional(
            top: top ? -1 : null,
            bottom: top ? null : -1,
            start: start ? -1 : null,
            end: start ? null : -1,
            child: SizedBox(
              width: 22,
              height: 22,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    top: top
                        ? const BorderSide(color: GearColors.cyan, width: 3)
                        : BorderSide.none,
                    bottom: top
                        ? BorderSide.none
                        : const BorderSide(color: GearColors.cyan, width: 3),
                    start: start
                        ? const BorderSide(color: GearColors.cyan, width: 3)
                        : BorderSide.none,
                    end: start
                        ? BorderSide.none
                        : const BorderSide(color: GearColors.cyan, width: 3),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
