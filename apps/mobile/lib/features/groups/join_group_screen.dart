import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import 'group_ui.dart';
import 'groups_screen.dart';
import 'invite_sheet.dart';

/// Opens the camera and returns the invite code it saw, or null (overridden
/// in tests).
final scanInviteProvider = Provider<Future<String?> Function(BuildContext)>(
  (ref) =>
      (context) => Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const ScanInviteScreen()),
      ),
);

/// Type or scan a code, see which group it is, then join.
class JoinGroupScreen extends ConsumerStatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  ConsumerState<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends ConsumerState<JoinGroupScreen> {
  final _code = TextEditingController();
  final _myName = TextEditingController();
  final _form = GlobalKey<FormState>();
  InvitePreview? _preview;

  /// The code [_preview] belongs to.
  String? _checked;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _myName.dispose();
    super.dispose();
  }

  String _problem(AppLocalizations l, Object e) =>
      e is GroupException && e.problem == GroupProblem.notFound
      ? l.groupsCodeBad
      : groupProblemText(l, e);

  Future<void> _check() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final code = inviteCodeIn(_code.text);
    if (code == null) {
      setState(() => _error = l.groupsCodeBad);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final p = await ref.read(groupsApiProvider)!.preview(code);
      if (!mounted) return;
      setState(() {
        _preview = p;
        _checked = code;
      });
      if (p.placeName != null) {
        _myName.text = p.placeName!;
      } else {
        prefillMyName(ref, _myName);
      }
    } catch (e) {
      if (mounted) setState(() => _error = _problem(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    final code = await ref.read(scanInviteProvider)(context);
    if (code == null || !mounted) return;
    _code.text = inviteCodeSpaced(code);
    await _check();
  }

  Future<void> _join() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await ref
          .read(groupsApiProvider)!
          .join(_checked!, _myName.text.trim());
      if (mounted) context.pushReplacement('/groups/$id');
    } catch (e) {
      if (mounted) setState(() => _error = _problem(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _preview;
    const gap = SizedBox(height: KoooiTokens.space4);
    final wide = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(KoooiTokens.touchTargetMin),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.groupsJoin)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            if (p == null) ...[
              TextField(
                key: const Key('joinCode'),
                controller: _code,
                // Codes are Latin letters and digits in every language.
                textDirection: TextDirection.ltr,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9 -]')),
                  LengthLimitingTextInputFormatter(14),
                ],
                decoration: InputDecoration(labelText: l.groupsCode),
                onSubmitted: (_) => _check(),
              ),
              if (_error != null) ...[gap, GroupError(_error!)],
              gap,
              FilledButton(
                key: const Key('joinCheck'),
                style: wide,
                onPressed: _busy ? null : _check,
                child: Text(l.groupsCodeCheck),
              ),
              const SizedBox(height: KoooiTokens.space2),
              OutlinedButton.icon(
                key: const Key('joinScan'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    KoooiTokens.touchTargetMin,
                  ),
                ),
                onPressed: _busy ? null : _scan,
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(l.groupsScan),
              ),
            ] else ...[
              GroupedList(
                children: [
                  GroupedTile(
                    icon: Icons.groups_outlined,
                    tone: TileTone.aqua,
                    title: p.groupName,
                    subtitle: l.groupsMemberCount(p.members),
                  ),
                ],
              ),
              gap,
              if (p.alreadyMember) ...[
                Text(l.groupsAlreadyIn),
                gap,
                FilledButton(
                  key: const Key('joinOpen'),
                  style: wide,
                  onPressed: () =>
                      context.pushReplacement('/groups/${p.groupId}'),
                  child: Text(l.groupsOpen),
                ),
              ] else ...[
                if (p.placeName != null) ...[
                  Text(l.groupsPlaceHeld(p.placeName!)),
                  gap,
                ],
                MyNameField(controller: _myName),
                if (_error != null) ...[gap, GroupError(_error!)],
                gap,
                FilledButton(
                  key: const Key('joinNow'),
                  style: wide,
                  onPressed: _busy ? null : _join,
                  child: Text(l.groupsJoinNow),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _preview = null;
                          _error = null;
                          _myName.clear();
                        }),
                  child: Text(l.cancel),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// The camera, looking for a group's QR code. Other QR codes are ignored.
class ScanInviteScreen extends StatefulWidget {
  const ScanInviteScreen({super.key});

  @override
  State<ScanInviteScreen> createState() => _ScanInviteScreenState();
}

class _ScanInviteScreenState extends State<ScanInviteScreen> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _done = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _seen(BarcodeCapture capture) {
    if (_done) return;
    for (final b in capture.barcodes) {
      final code = inviteCodeInQr(b.rawValue ?? '');
      if (code != null) {
        _done = true;
        Navigator.pop(context, code);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.groupsScan)),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _camera,
              onDetect: _seen,
              errorBuilder: (context, error) =>
                  Center(child: EmptyState(title: l.groupsScanFailed)),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              child: Text(l.groupsScanHint, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }
}
