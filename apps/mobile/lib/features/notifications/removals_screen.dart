import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../data/notifications_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';

/// What moderators removed of the reader's, why, and one appeal each (FR-08).
class RemovalsScreen extends ConsumerStatefulWidget {
  const RemovalsScreen({super.key});

  @override
  ConsumerState<RemovalsScreen> createState() => _RemovalsScreenState();
}

class _RemovalsScreenState extends ConsumerState<RemovalsScreen> {
  List<Removal>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items =
          await ref.read(notificationsApiProvider)?.removals() ??
          const <Removal>[];
      if (!mounted) return;
      setState(() {
        _items = items;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.removalsTitle)),
      body: items == null && !_failed
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                children: [
                  if (_failed)
                    Text(l.errorGeneric)
                  else if (items!.isEmpty)
                    Text(l.removalsEmpty)
                  else ...[
                    Text(l.removalsIntro),
                    const SizedBox(height: KoooiTokens.space4),
                    for (final r in items)
                      _RemovalCard(
                        key: ValueKey(r.id),
                        removal: r,
                        onSent: _load,
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _RemovalCard extends ConsumerStatefulWidget {
  const _RemovalCard({super.key, required this.removal, required this.onSent});
  final Removal removal;
  final Future<void> Function() onSent;

  @override
  ConsumerState<_RemovalCard> createState() => _RemovalCardState();
}

class _RemovalCardState extends ConsumerState<_RemovalCard> {
  final _body = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var sent = false;
    try {
      // The server checks the length, the 30 days and "once".
      await ref
          .read(notificationsApiProvider)!
          .appeal(widget.removal.id, _body.text.trim());
      sent = true;
    } catch (_) {
      // Reported below.
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(sent ? l.appealSent : l.appealFailed)),
      );
    if (sent) await widget.onSent();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = widget.removal;
    final state = switch (r.appealState) {
      'open' => l.appealOpen,
      'upheld' => l.inboxAppealUpheld,
      'overturned' => l.inboxAppealOverturned,
      _ => null,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (r.excerpt.isNotEmpty)
              Text(r.excerpt, maxLines: 3, overflow: TextOverflow.ellipsis),
            Text(
              l.removalReason(r.reason),
              style: const TextStyle(color: KoooiTokens.textMuted),
            ),
            if (state != null) ...[
              const SizedBox(height: KoooiTokens.space2),
              Text(state, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
            if (r.canAppeal) ...[
              const SizedBox(height: KoooiTokens.space3),
              TextField(
                key: Key('appeal-${r.id}'),
                controller: _body,
                minLines: 3,
                maxLines: 6,
                maxLength: 1000,
                decoration: InputDecoration(labelText: l.appealLabel),
              ),
              const SizedBox(height: KoooiTokens.space2),
              FilledButton(
                key: Key('appealSend-${r.id}'),
                onPressed: _busy ? null : _send,
                child: Text(l.appealButton),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
