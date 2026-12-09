import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../data/notifications_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// In-app notification inbox with per-category switches.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  List<InboxItem>? _items;
  Map<String, bool> _prefs = const {};
  bool _failed = false;
  bool _started = false;

  NotificationsApi? get _api => ref.read(notificationsApiProvider);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) {
      setState(() => _items = const []);
      return;
    }
    try {
      final items = await api.inbox();
      final prefs = await api.prefs();
      if (!mounted) return;
      setState(() {
        _items = items;
        _prefs = prefs;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _markAll() async {
    try {
      await _api?.markAllRead();
      await _load();
    } catch (_) {
      if (mounted) _say(AppLocalizations.of(context).errorGeneric);
    }
  }

  Future<void> _setPref(String category, bool on) async {
    setState(() => _prefs = {..._prefs, category: on});
    try {
      await _api?.setPref(category, on);
    } catch (_) {
      if (!mounted) return;
      setState(() => _prefs = {..._prefs, category: !on});
      _say(AppLocalizations.of(context).errorGeneric);
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  String _text(AppLocalizations l, InboxItem n) => switch (n.kind) {
    'comment' => l.inboxComment,
    'like' => l.inboxLike(n.count),
    'follow' => l.inboxFollow,
    'removed' => l.inboxRemoved,
    'appeal_upheld' => l.inboxAppealUpheld,
    'appeal_overturned' => l.inboxAppealOverturned,
    'ticket_reply' => l.inboxTicketReply,
    _ => n.kind,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final items = _items;
    final hasUnread = items?.any((n) => !n.read) ?? false;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.inboxTitle),
        actions: [
          if (hasUnread)
            IconButton(
              key: const Key('markAllRead'),
              icon: const Icon(Icons.done_all),
              tooltip: l.inboxMarkAll,
              onPressed: _markAll,
            ),
        ],
      ),
      body: _failed
          ? Center(child: Text(l.errorGeneric))
          : items == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                key: const Key('inbox'),
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                children: [
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: KoooiTokens.space6,
                      ),
                      child: Text(l.inboxEmpty, textAlign: TextAlign.center),
                    ),
                  for (final n in items)
                    ListTile(
                      key: Key('inbox-${n.id}'),
                      leading: Icon(
                        n.read
                            ? Icons.notifications_none
                            : Icons.notifications_active,
                      ),
                      title: Text(
                        _text(l, n),
                        style: n.read
                            ? null
                            : const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(fmt.dateTime(n.createdAt.toLocal())),
                      onTap: n.ticketId == null
                          ? null
                          : () => context.push('/support/${n.ticketId}'),
                    ),
                  const SizedBox(height: KoooiTokens.space4),
                  Text(
                    l.inboxSettings,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SwitchListTile(
                    key: const Key('prefSocial'),
                    title: Text(l.inboxPrefSocial),
                    value: _prefs['social'] ?? true,
                    onChanged: _api == null
                        ? null
                        : (v) => _setPref('social', v),
                  ),
                  SwitchListTile(
                    key: const Key('prefModeration'),
                    title: Text(l.inboxPrefModeration),
                    value: _prefs['moderation'] ?? true,
                    onChanged: _api == null
                        ? null
                        : (v) => _setPref('moderation', v),
                  ),
                ],
              ),
            ),
    );
  }
}
