import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import 'group_ui.dart';
import 'groups_screen.dart' show GroupError;

const _qrPrefix = 'KOOOI-GROUP:';

/// The code in a QR code made by [showInvite]; null for any other QR code.
String? inviteCodeInQr(String text) =>
    text.startsWith(_qrPrefix) ? inviteCodeIn(text) : null;

/// The code inside a shared or typed text, without spaces and dashes.
/// Null when it cannot be an invite, such as another app's QR code.
String? inviteCodeIn(String text) {
  var t = text.trim().toUpperCase();
  if (t.startsWith(_qrPrefix)) t = t.substring(_qrPrefix.length);
  t = t.replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^[A-Z0-9]{10}$').hasMatch(t) ? t : null;
}

/// "AEPN8 X33T8": easier to read out and type.
String inviteCodeSpaced(String code) =>
    code.length == 10 ? '${code.substring(0, 5)} ${code.substring(5)}' : code;

/// Opens the phone's share sheet (overridden in tests).
final shareInviteProvider = Provider<Future<void> Function(String text)>(
  (ref) => (text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  },
);

/// Makes and shows a code: a general one, or a personal one for [member].
Future<void> showInvite(
  BuildContext context,
  WidgetRef ref,
  FishingGroup group, {
  GroupMember? member,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _InviteSheet(group: group, member: member),
);

class _InviteSheet extends ConsumerStatefulWidget {
  const _InviteSheet({required this.group, this.member});
  final FishingGroup group;
  final GroupMember? member;

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  GroupInvite? _invite;
  String? _error;
  bool _busy = false;

  Future<void> _make() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final i = await ref
          .read(groupsApiProvider)!
          .invite(widget.group.id, memberId: widget.member?.id);
      if (mounted) setState(() => _invite = i);
    } catch (e) {
      if (mounted) setState(() => _error = groupProblemText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final i = _invite;
    const gap = SizedBox(height: KoooiTokens.space3);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KoooiTokens.space4,
          0,
          KoooiTokens.space4,
          KoooiTokens.space4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.member == null
                  ? l.groupsInvite
                  : l.groupsInviteFor(memberName(l, widget.member!)),
              style: theme.titleLarge,
              textAlign: TextAlign.center,
            ),
            gap,
            if (i == null) ...[
              Text(
                widget.member == null
                    ? l.groupsInviteReplaces
                    : l.groupsInviteOnce,
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[gap, GroupError(_error!)],
              gap,
              FilledButton(
                key: const Key('inviteMake'),
                onPressed: _busy ? null : _make,
                child: Text(l.groupsInviteNew),
              ),
            ] else ...[
              Center(
                child: QrImageView(
                  data: '$_qrPrefix${i.code}',
                  size: 200,
                  backgroundColor: KoooiTokens.colorWhite,
                  semanticsLabel: l.groupsCode,
                ),
              ),
              gap,
              Directionality(
                textDirection: TextDirection.ltr,
                child: SelectableText(
                  inviteCodeSpaced(i.code),
                  key: const Key('inviteCode'),
                  textAlign: TextAlign.center,
                  style: theme.headlineSmall?.copyWith(letterSpacing: 2),
                ),
              ),
              gap,
              Text(l.groupsInviteBody, textAlign: TextAlign.center),
              const SizedBox(height: KoooiTokens.space2),
              Text(
                [
                  if (widget.member != null) l.groupsInviteOnce,
                  l.groupsInviteUntil(
                    Fmt(context).dateTime(i.expiresAt.toLocal()),
                  ),
                ].join(' '),
                textAlign: TextAlign.center,
                style: theme.bodySmall,
              ),
              gap,
              FilledButton.icon(
                key: const Key('inviteShare'),
                onPressed: () => ref.read(shareInviteProvider)(
                  l.groupsInviteShare(widget.group.name, i.code),
                ),
                icon: const Icon(Icons.share_outlined),
                label: Text(l.share),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
