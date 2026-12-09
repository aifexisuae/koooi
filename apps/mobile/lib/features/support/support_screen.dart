import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../data/support_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

String supportCategoryLabel(AppLocalizations l, String c) => switch (c) {
  'account' => l.supportCatAccount,
  'app_problem' => l.supportCatAppProblem,
  'safety' => l.supportCatSafety,
  'privacy' => l.supportCatPrivacy,
  _ => l.supportCatOther,
};

String supportStateLabel(AppLocalizations l, String s) => switch (s) {
  'answered' => l.supportStateAnswered,
  'closed' => l.supportStateClosed,
  _ => l.supportStateOpen,
};

String supportProblemText(AppLocalizations l, Object e) =>
    switch (e is SupportException ? e.problem : SupportProblem.other) {
      SupportProblem.tooMany => l.supportLimit,
      SupportProblem.notFound => l.supportNotFound,
      SupportProblem.invalid => l.supportOpenFailed,
      SupportProblem.other => l.errorGeneric,
    };

/// My support tickets and a form to ask a new question (FR-19).
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _subject = TextEditingController();
  final _body = TextEditingController();
  String _category = 'app_problem';
  List<Ticket>? _tickets;
  bool _failed = false;
  bool _busy = false;
  String? _error;

  SupportApi? get _api => ref.read(supportApiProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) {
      setState(() => _tickets = const []);
      return;
    }
    try {
      final t = await api.myTickets();
      if (mounted) {
        setState(() {
          _tickets = t;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final subject = _subject.text.trim();
    final body = _body.text.trim();
    if (subject.length < 3 || body.length < 2) {
      setState(() => _error = l.supportFormError);
      return;
    }
    final api = _api;
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await api.open(_category, subject, body);
      _subject.clear();
      _body.clear();
      await _load();
      if (mounted) context.push('/support/$id');
    } catch (e) {
      if (mounted) setState(() => _error = supportProblemText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final tickets = _tickets;
    return Scaffold(
      appBar: AppBar(title: Text(l.supportTitle)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: const Key('support'),
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            Text(l.supportIntro),
            const SizedBox(height: KoooiTokens.space4),
            if (_failed)
              Text(l.errorGeneric)
            else if (tickets == null)
              const Center(child: CircularProgressIndicator())
            else if (tickets.isEmpty)
              Text(l.supportEmpty, style: TextStyle(color: Colors.grey[700]))
            else
              for (final t in tickets)
                Card(
                  child: ListTile(
                    key: Key('ticket-${t.id}'),
                    title: Text(t.subject),
                    subtitle: Text(
                      '${supportCategoryLabel(l, t.category)} · '
                      '${supportStateLabel(l, t.state)} · '
                      '${fmt.date(t.updatedAt.toLocal())}',
                    ),
                    trailing: Icon(
                      t.state == 'answered'
                          ? Icons.mark_chat_unread_outlined
                          : Icons.chevron_right,
                    ),
                    onTap: () async {
                      await context.push('/support/${t.id}');
                      _load();
                    },
                  ),
                ),
            const SizedBox(height: KoooiTokens.space6),
            Text(l.supportNew, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: KoooiTokens.space3),
            DropdownButtonFormField<String>(
              key: const Key('supportCategory'),
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.supportCategory),
              items: [
                for (final c in supportCategories)
                  DropdownMenuItem(
                    value: c,
                    child: Text(
                      supportCategoryLabel(l, c),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _category = v ?? 'other'),
            ),
            const SizedBox(height: KoooiTokens.space3),
            TextField(
              key: const Key('supportSubject'),
              controller: _subject,
              maxLength: 120,
              decoration: InputDecoration(labelText: l.supportSubject),
            ),
            TextField(
              key: const Key('supportBody'),
              controller: _body,
              maxLength: 4000,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(labelText: l.supportMessage),
            ),
            Text(
              l.supportPrivacyNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_error != null) ...[
              const SizedBox(height: KoooiTokens.space3),
              Text(
                _error!,
                key: const Key('supportError'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: KoooiTokens.space4),
            FilledButton(
              key: const Key('supportSend'),
              onPressed: _busy || _api == null ? null : _send,
              child: Text(l.supportSend),
            ),
          ],
        ),
      ),
    );
  }
}

/// One ticket: the thread, a reply box and a close button.
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.ticketId});
  final String ticketId;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final _reply = TextEditingController();
  Ticket? _ticket;
  List<TicketMessage>? _messages;
  bool _failed = false;
  bool _busy = false;
  String? _error;

  SupportApi? get _api => ref.read(supportApiProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) {
      setState(() => _failed = true);
      return;
    }
    try {
      final tickets = await api.myTickets();
      final ticket = tickets.where((t) => t.id == widget.ticketId).firstOrNull;
      final messages = ticket == null
          ? const <TicketMessage>[]
          : await api.messages(widget.ticketId);
      if (!mounted) return;
      setState(() {
        _ticket = ticket;
        _messages = messages;
        _failed = ticket == null;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _act(Future<void> Function(SupportApi api) run) async {
    final l = AppLocalizations.of(context);
    final api = _api;
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await run(api);
      await _load();
    } catch (e) {
      if (mounted) setState(() => _error = supportProblemText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final body = _reply.text.trim();
    if (body.length < 2) {
      setState(() => _error = AppLocalizations.of(context).supportFormError);
      return;
    }
    await _act((api) async {
      await api.reply(widget.ticketId, body);
      _reply.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final ticket = _ticket;
    final messages = _messages;
    return Scaffold(
      appBar: AppBar(title: Text(ticket?.subject ?? l.supportTitle)),
      body: _failed
          ? Center(child: Text(l.supportNotFound))
          : ticket == null || messages == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const Key('ticket'),
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              children: [
                Text(
                  '${supportCategoryLabel(l, ticket.category)} · '
                  '${supportStateLabel(l, ticket.state)}',
                  key: const Key('ticketState'),
                ),
                const SizedBox(height: KoooiTokens.space3),
                for (final m in messages)
                  Align(
                    alignment: m.fromStaff
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.centerEnd,
                    child: Card(
                      color: m.fromStaff
                          ? Theme.of(context).colorScheme.surfaceContainerHigh
                          : Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(
                          KoooiTokens.space3,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${m.fromStaff ? l.supportFromStaff : l.supportFromYou}'
                              ' · ${fmt.dateTime(m.createdAt.toLocal())}',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: KoooiTokens.space1),
                            Text(m.body),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: KoooiTokens.space4),
                TextField(
                  key: const Key('ticketReply'),
                  controller: _reply,
                  maxLength: 4000,
                  minLines: 2,
                  maxLines: 6,
                  decoration: InputDecoration(labelText: l.supportReply),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    key: const Key('ticketError'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: KoooiTokens.space3),
                FilledButton(
                  key: const Key('ticketSend'),
                  onPressed: _busy ? null : _send,
                  child: Text(l.supportReply),
                ),
                if (ticket.state != 'closed') ...[
                  const SizedBox(height: KoooiTokens.space2),
                  OutlinedButton(
                    key: const Key('ticketClose'),
                    onPressed: _busy
                        ? null
                        : () => _act((api) => api.close(widget.ticketId)),
                    child: Text(l.supportClose),
                  ),
                ],
              ],
            ),
    );
  }
}
