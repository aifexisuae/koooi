import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/expense_drafts.dart';
import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import 'group_trip_form.dart';
import 'group_ui.dart';
import 'groups_screen.dart';
import 'invite_sheet.dart';
import 'ledger_screen.dart' show canEditTrip, myNetText;
import 'trip_zone.dart';

/// One private group: its trips, its people and what I may do with them.
class GroupScreen extends ConsumerStatefulWidget {
  const GroupScreen({super.key, required this.groupId});
  final String groupId;

  @override
  ConsumerState<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends ConsumerState<GroupScreen> {
  FishingGroup? _group;
  List<LedgerSummary> _balances = const [];
  Object? _error;
  bool _busy = false;

  GroupsApi get _api => ref.read(groupsApiProvider)!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = ref.read(groupsApiProvider);
    if (api == null) {
      _error = const GroupException(GroupProblem.failed);
      return;
    }
    try {
      final on = (await ref.read(enabledFlagsProvider.future))
          .contains(expensesFlag);
      if (on) {
        await ref.read(expenseDraftsProvider).send(api, widget.groupId);
      }
      final g = await api.group(widget.groupId);
      final balances = on
          ? await api.balances(widget.groupId)
          : const <LedgerSummary>[];
      if (mounted) {
        setState(() {
          _group = g;
          _balances = balances;
          _error = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      // Removed from the group meanwhile: what was shown must go too.
      final gone = e is GroupException && e.problem == GroupProblem.notFound;
      setState(() {
        _error = e;
        if (gone) _group = null;
      });
      if (_group != null) {
        groupSay(context, groupProblemText(AppLocalizations.of(context), e));
      }
    }
  }

  /// Runs one change, says what went wrong, then shows the server's state.
  Future<bool> _do(Future<void> Function() change) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await change();
      await _load();
      return true;
    } catch (e) {
      if (mounted) {
        groupSay(context, groupProblemText(AppLocalizations.of(context), e));
      }
      if (e is GroupException && e.problem != GroupProblem.failed) {
        await _load();
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(Widget form) async {
    final changed = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => form));
    if (changed == true && mounted) await _load();
  }

  Future<void> _addNamed() async {
    final l = AppLocalizations.of(context);
    final ok = await askName(
      context,
      title: l.groupsAddNamed,
      body: l.groupsAddNamedBody,
      label: l.groupsFriendName,
      action: l.groupsAdd,
      save: (name) => _api.addNamed(widget.groupId, name),
    );
    if (ok && mounted) await _load();
  }

  Future<void> _leave() async {
    final l = AppLocalizations.of(context);
    if (!await groupConfirm(
      context,
      title: l.groupsLeaveAsk,
      body: [
        if (_balances.any((b) => b.myNet != 0)) l.spendLeaveOpen,
        l.groupsLeaveBody,
      ].join('\n\n'),
      yes: l.groupsLeave,
    )) {
      return;
    }
    try {
      await _api.leave(widget.groupId);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) groupSay(context, groupProblemText(l, e));
    }
  }

  Future<void> _report() async {
    final l = AppLocalizations.of(context);
    final reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  l.postReportTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final (code, label) in [
                ('spam', l.reportSpam),
                ('unsafe', l.reportUnsafe),
                ('abuse', l.reportAbuse),
                ('private_info', l.reportPrivateInfo),
                ('other', l.reportOther),
              ])
                ListTile(
                  key: Key('reason-$code'),
                  title: Text(label),
                  onTap: () => Navigator.pop(context, code),
                ),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !mounted) return;
    if (await _do(() => _api.report(widget.groupId, reason)) && mounted) {
      groupSay(context, l.communityReported);
    }
  }

  Future<void> _person(GroupMember m, String action) async {
    final l = AppLocalizations.of(context);
    final id = widget.groupId;
    final name = memberName(l, m);
    switch (action) {
      case 'rename':
        final ok = await askName(
          context,
          title: l.groupsRename,
          label: m.kind == 'named' ? l.groupsFriendName : l.groupsMyName,
          action: l.save,
          initial: m.name ?? '',
          save: (n) => _api.rename(id, m.id, n),
        );
        if (ok && mounted) await _load();
      case 'code':
        await showInvite(context, ref, _group!, member: m);
      case 'admin':
        await _do(() => _api.setAdmin(id, m.id, !m.isAdmin));
      case 'remove':
        if (await groupConfirm(
          context,
          title: l.groupsRemoveAsk(name),
          body: l.groupsRemoveBody,
          yes: l.groupsRemove,
        )) {
          await _do(() => _api.remove(id, m.id));
        }
      case 'block':
        if (await _do(() => _api.block(id, m.id)) && mounted) {
          groupSay(context, l.groupsBlocked);
        }
    }
  }

  /// What I may do with [m]; the server decides again.
  List<(String, String)> _personActions(
    AppLocalizations l,
    FishingGroup g,
    GroupMember m,
  ) {
    final me = m.id == g.myMemberId;
    final account = m.kind == 'account';
    final admin = g.iAmAdmin && !g.archived;
    return [
      if (!g.archived && m.isActive && (me || (admin && m.kind == 'named')))
        ('rename', l.groupsRename),
      if (admin &&
          ((m.kind == 'named' && m.isActive) || (account && !m.isActive)))
        ('code', l.groupsGiveCode),
      if (admin && account && m.isActive && !me)
        ('admin', m.isAdmin ? l.groupsStopAdmin : l.groupsMakeAdmin),
      if (admin && m.isActive && !me) ('remove', l.groupsRemove),
      if (account && !me) ('block', l.communityBlockAuthor),
    ];
  }

  Widget _personTile(AppLocalizations l, FishingGroup g, GroupMember m) {
    final name = memberName(l, m);
    final actions = _personActions(l, g, m);
    final notes = [
      if (m.isAdmin) l.groupsAdmin,
      if (m.kind == 'named') l.groupsNoAccount,
      if (m.state == 'left' && m.kind != 'former') l.groupsLeft,
      if (m.state == 'removed') l.groupsRemoved,
    ];
    return GroupedTile(
      key: Key('member-${m.id}'),
      icon: m.kind == 'account'
          ? Icons.person_rounded
          : Icons.person_outline_rounded,
      tone: m.isActive ? TileTone.blue : TileTone.slate,
      title: m.id == g.myMemberId ? l.groupsYou(name) : name,
      subtitle: notes.isEmpty ? null : notes.join(' · '),
      trailing: actions.isEmpty
          ? const SizedBox.shrink()
          : PopupMenuButton<String>(
              key: Key('memberMenu-${m.id}'),
              tooltip: l.groupsPersonMenu(name),
              enabled: !_busy,
              onSelected: (a) => _person(m, a),
              itemBuilder: (_) => [
                for (final (code, label) in actions)
                  PopupMenuItem(
                    key: Key('member-$code'),
                    value: code,
                    child: Text(label),
                  ),
              ],
            ),
    );
  }

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) await _load();
  }

  /// "You owe AED 12.50" for one ledger, or null without expenses.
  String? _myBalance(AppLocalizations l, String? tripId) {
    final b = _balances.where((b) => b.tripId == tripId).firstOrNull;
    return b == null
        ? null
        : myNetText(context, l, b.myNet, b.currency, b.decimals);
  }

  Widget _tripTile(AppLocalizations l, FishingGroup g, GroupTrip t) {
    final fmt = Fmt(context);
    final organiser = g.members.where((m) => m.id == t.organiserId).firstOrNull;
    final away =
        tripZoneOffset(t.timeZone) != ref.watch(phoneUtcOffsetProvider);
    final canEdit = canEditTrip(g, t);
    final expenses = expensesOn(ref);
    final when = [
      fmt.dateTime(tripLocal(t.startsAt, t.timeZone)),
      if (t.endsAt != null) fmt.dateTime(tripLocal(t.endsAt!, t.timeZone)),
    ].join(' – ');
    return GroupedTile(
      key: Key('trip-${t.id}'),
      icon: Icons.sailing_outlined,
      tone: t.cancelled ? TileTone.slate : TileTone.sun,
      title: t.name,
      subtitle: [
        if (t.cancelled) l.groupsTripCancelled,
        away ? '$when (${tripZoneLabel(t.timeZone)})' : when,
        l.groupsMemberCount(t.memberIds.length),
        if (organiser != null) l.groupsTripBy(memberName(l, organiser)),
        ?_myBalance(l, t.id),
      ].join('\n'),
      trailing: canEdit || expenses ? null : const SizedBox.shrink(),
      // With expenses on, a trip opens its own page; editing moves there.
      onTap: expenses
          ? () => _open('/groups/${g.id}/trips/${t.id}')
          : canEdit
          ? () => _edit(GroupTripForm(group: g, trip: t))
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final g = _group;
    if (g == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.groupsTitle)),
        body: _error == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                children: [
                  EmptyState(
                    title: groupProblemText(l, _error!),
                    action: FilledButton(
                      onPressed: _load,
                      child: Text(l.groupsRetry),
                    ),
                  ),
                ],
              ),
      );
    }
    final now = ref.watch(nowProvider).toUtc();
    bool past(GroupTrip t) =>
        t.cancelled ||
        (t.endsAt ?? t.startsAt.add(const Duration(hours: 12))).isBefore(now);
    final coming = g.trips.where((t) => !past(t)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final earlierTrips = g.trips.where(past).toList()
      ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
    final people = g.members.where((m) => m.isActive).toList();
    final earlier = g.members.where((m) => !m.isActive).toList();
    final theme = Theme.of(context).textTheme;
    Widget heading(String text) => Padding(
      padding: const EdgeInsetsDirectional.only(
        top: KoooiTokens.space4,
        bottom: KoooiTokens.space2,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.titleMedium),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(g.name),
        actions: [
          PopupMenuButton<String>(
            key: const Key('groupMenu'),
            tooltip: l.groupsMenu,
            enabled: !_busy,
            onSelected: (a) => switch (a) {
              'edit' => _edit(GroupFormScreen(group: g)),
              'archive' => _do(() => _api.setArchived(g.id, !g.archived)),
              'report' => _report(),
              _ => _leave(),
            },
            itemBuilder: (_) => [
              for (final (code, label) in [
                if (g.iAmAdmin && !g.archived) ('edit', l.groupsEdit),
                if (g.iAmAdmin)
                  ('archive', g.archived ? l.groupsUnarchive : l.groupsArchive),
                ('report', l.groupsReport),
                ('leave', l.groupsLeave),
              ])
                PopupMenuItem(
                  key: Key('group-$code'),
                  value: code,
                  child: Text(label),
                ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            if (g.archived)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.archive_outlined),
                  title: Text(l.groupsArchivedNote),
                ),
              ),
            if (g.about case final about? when about.isNotEmpty) Text(about),
            heading(l.groupsTrips),
            if (coming.isEmpty)
              Text(l.groupsNoTrips)
            else
              GroupedList(
                children: [for (final t in coming) _tripTile(l, g, t)],
              ),
            if (!g.archived) ...[
              const SizedBox(height: KoooiTokens.space3),
              FilledButton.icon(
                key: const Key('planTrip'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    KoooiTokens.touchTargetMin,
                  ),
                ),
                onPressed: () => _edit(GroupTripForm(group: g)),
                icon: const Icon(Icons.add_rounded),
                label: Text(l.groupsPlanTrip),
              ),
            ],
            if (earlierTrips.isNotEmpty) ...[
              heading(l.groupsPastTrips),
              GroupedList(
                children: [for (final t in earlierTrips) _tripTile(l, g, t)],
              ),
            ],
            if (expensesOn(ref)) ...[
              const SizedBox(height: KoooiTokens.space4),
              GroupedList(
                children: [
                  GroupedTile(
                    key: const Key('generalExpenses'),
                    icon: Icons.receipt_long_outlined,
                    tone: TileTone.leaf,
                    title: l.spendGeneral,
                    subtitle: _myBalance(l, null) ?? l.spendGeneralBody,
                    onTap: () => _open('/groups/${g.id}/expenses'),
                  ),
                ],
              ),
            ],
            heading('${l.groupsPeople} · ${people.length}'),
            GroupedList(
              children: [for (final m in people) _personTile(l, g, m)],
            ),
            if (!g.archived) ...[
              const SizedBox(height: KoooiTokens.space3),
              OutlinedButton.icon(
                key: const Key('invite'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    KoooiTokens.touchTargetMin,
                  ),
                ),
                onPressed: () => showInvite(context, ref, g),
                icon: const Icon(Icons.qr_code_rounded),
                label: Text(l.groupsInvite),
              ),
              const SizedBox(height: KoooiTokens.space2),
              OutlinedButton.icon(
                key: const Key('addNamed'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    KoooiTokens.touchTargetMin,
                  ),
                ),
                onPressed: _addNamed,
                icon: const Icon(Icons.person_add_alt_outlined),
                label: Text(l.groupsAddNamed),
              ),
            ],
            if (earlier.isNotEmpty) ...[
              heading(l.groupsEarlierPeople),
              GroupedList(
                children: [for (final m in earlier) _personTile(l, g, m)],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
