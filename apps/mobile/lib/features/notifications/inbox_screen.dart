import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../data/notifications_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import 'push_controller.dart';

/// In-app notification inbox with per-category switches. With push on
/// (notifications.push), the reminder categories get switches too; the same
/// switches decide what reaches the phone.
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
      ref.invalidate(unreadCountProvider);
    } catch (_) {
      if (mounted) _say(AppLocalizations.of(context).errorGeneric);
    }
  }

  Future<void> _open(InboxItem n) async {
    if (!n.read) {
      try {
        await _api?.markRead(n.id);
        ref.invalidate(unreadCountProvider);
        await _load();
      } catch (_) {
        // Still open it; it stays unread.
      }
    }
    if (!mounted) return;
    final to = switch (n.kind) {
      'ticket_reply' when n.ticketId != null => '/support/${n.ticketId}',
      'event_tomorrow' when n.eventId != null => '/events/${n.eventId}',
      'gear_due' => '/gear',
      'removed' ||
      'appeal_upheld' ||
      'appeal_overturned' => '/notifications/removals',
      _ => null,
    };
    if (to != null) context.push(to);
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

  String _str(Object? v) => v is String ? v : '';

  String _gear(AppLocalizations l, InboxItem n) {
    final count = (n.payload['count'] as num?)?.toInt() ?? 1;
    final items = n.payload['items'] is List
        ? (n.payload['items'] as List).whereType<Map>().toList()
        : const <Map>[];
    final names = [
      for (final i in items)
        _str(i['task']).isNotEmpty
            ? _str(i['task'])
            : l.inboxGearLine(_str(i['gear'])),
    ];
    return l.inboxGearDue(count, names.join(', '));
  }

  String _text(AppLocalizations l, InboxItem n) => switch (n.kind) {
    'comment' => l.inboxComment,
    'like' => l.inboxLike(n.count),
    'follow' => l.inboxFollow,
    'removed' => l.inboxRemoved,
    'appeal_upheld' => l.inboxAppealUpheld,
    'appeal_overturned' => l.inboxAppealOverturned,
    'ticket_reply' => l.inboxTicketReply,
    'tide_window' => l.inboxTideWindow(
      _str(n.payload['start']),
      _str(n.payload['end']),
    ),
    'gear_due' => _gear(l, n),
    'event_tomorrow' =>
      n.subject == null
          ? l.inboxEventTomorrowAny
          : l.inboxEventTomorrow(n.subject!, _str(n.payload['time'])),
    'advisory' =>
      n.payload['severity'] == 'danger'
          ? l.inboxAdvisoryDanger(n.subject ?? '')
          : l.inboxAdvisoryCaution(n.subject ?? ''),
    _ => n.kind,
  };

  IconData _icon(InboxItem n) => switch (n.kind) {
    'tide_window' => Icons.waves_rounded,
    'gear_due' => Icons.build_circle_outlined,
    'event_tomorrow' => Icons.emoji_events_outlined,
    'advisory' => Icons.warning_amber_rounded,
    _ => n.read ? Icons.notifications_none : Icons.notifications_active,
  };

  Widget _switch(String category, String title, Key key) => SwitchListTile(
    key: key,
    title: Text(title),
    value: _prefs[category] ?? true,
    onChanged: _api == null ? null : (v) => _setPref(category, v),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final items = _items;
    final hasUnread = items?.any((n) => !n.read) ?? false;
    final push = flagOn(ref, 'notifications.push');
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
                      leading: Icon(_icon(n)),
                      title: Text(
                        _text(l, n),
                        style: n.read
                            ? null
                            : const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(fmt.dateTime(n.createdAt.toLocal())),
                      onTap: () => _open(n),
                    ),
                  const SizedBox(height: KoooiTokens.space4),
                  Text(
                    l.inboxSettings,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (push)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: KoooiTokens.space2,
                      ),
                      child: Text(
                        l.inboxPushNote,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  _switch('social', l.inboxPrefSocial, const Key('prefSocial')),
                  _switch(
                    'moderation',
                    l.inboxPrefModeration,
                    const Key('prefModeration'),
                  ),
                  if (push) ...[
                    _switch('tides', l.inboxPrefTides, const Key('prefTides')),
                    _switch('gear', l.inboxPrefGear, const Key('prefGear')),
                    _switch('clubs', l.inboxPrefClubs, const Key('prefClubs')),
                    _switch(
                      'advisories',
                      l.inboxPrefAdvisories,
                      const Key('prefAdvisories'),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
