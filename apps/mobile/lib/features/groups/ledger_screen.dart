import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/expense_drafts.dart';
import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/money.dart';
import 'expense_form.dart';
import 'group_trip_form.dart';
import 'group_ui.dart';
import 'trip_zone.dart';

bool canEditTrip(FishingGroup g, GroupTrip t) =>
    !t.cancelled &&
    !g.archived &&
    (g.iAmAdmin || t.organiserId == g.myMemberId);

String myNetText(
  BuildContext context,
  AppLocalizations l,
  int net,
  String currency,
  int decimals,
) {
  final amount = formatMoney(context, net.abs(), currency, decimals);
  return net > 0
      ? l.spendYouGet(amount)
      : net < 0
      ? l.spendYouOwe(amount)
      : l.spendEven;
}

String spendCategoryLabel(AppLocalizations l, String c) => switch (c) {
  'boat' => l.spendCatBoat,
  'fuel' => l.spendCatFuel,
  'bait' => l.spendCatBait,
  'tackle' => l.spendCatTackle,
  'food' => l.spendCatFood,
  'ice' => l.spendCatIce,
  'transport' => l.spendCatTransport,
  'accommodation' => l.spendCatStay,
  'permits' => l.spendCatPermits,
  _ => l.spendCatOther,
};

IconData spendCategoryIcon(String c) => switch (c) {
  'boat' => Icons.directions_boat_outlined,
  'fuel' => Icons.local_gas_station_outlined,
  'bait' => Icons.set_meal_outlined,
  'tackle' => Icons.phishing_rounded,
  'food' => Icons.restaurant_outlined,
  'ice' => Icons.ac_unit_rounded,
  'transport' => Icons.directions_car_outlined,
  'accommodation' => Icons.hotel_outlined,
  'permits' => Icons.badge_outlined,
  _ => Icons.receipt_long_outlined,
};

/// The expenses of one trip, or the group's general ones without [tripId]:
/// what was spent, who owes what, and the fewest payments that settle it.
class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({super.key, required this.groupId, this.tripId});
  final String groupId;
  final String? tripId;

  @override
  ConsumerState<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends ConsumerState<LedgerScreen> {
  FishingGroup? _group;
  GroupLedger? _ledger;
  List<ExpenseDraft> _drafts = const [];
  Object? _error;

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
    final store = ref.read(expenseDraftsProvider);
    try {
      await store.send(api, widget.groupId);
      final g = await api.group(widget.groupId);
      final led = await api.ledger(widget.groupId, tripId: widget.tripId);
      final drafts = await store.of(widget.groupId);
      if (!mounted) return;
      setState(() {
        _group = g;
        _ledger = led;
        _drafts = [
          for (final d in drafts)
            if (d.tripId == widget.tripId) d,
        ];
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      final gone = e is GroupException && e.problem == GroupProblem.notFound;
      setState(() {
        _error = e;
        if (gone) _ledger = null;
      });
      if (_ledger != null) {
        groupSay(context, _problem(AppLocalizations.of(context), e));
      }
    }
  }

  String _problem(AppLocalizations l, Object e) =>
      e is GroupException && e.problem == GroupProblem.changed
      ? l.spendErrorChanged
      : groupProblemText(l, e);

  Future<void> _open(Widget page) async {
    await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => page));
    if (mounted) await _load();
  }

  Future<void> _form({GroupExpense? expense, ExpenseDraft? draft}) => _open(
    ExpenseForm(
      group: _group!,
      trip: _trip,
      ledger: _ledger!,
      expense: expense,
      draft: draft,
    ),
  );

  GroupTrip? get _trip =>
      _group?.trips.where((t) => t.id == widget.tripId).firstOrNull;

  String _name(AppLocalizations l, String id) {
    final m = _group!.members.where((m) => m.id == id).firstOrNull;
    return m == null ? l.groupsFormer : memberName(l, m);
  }

  String _nameOrYou(AppLocalizations l, String id) =>
      id == _group!.myMemberId ? l.groupsYou(_name(l, id)) : _name(l, id);

  String _money(int minor) =>
      formatMoney(context, minor, _ledger!.currency, _ledger!.decimals);

  Future<void> _change(Future<void> Function() change) async {
    final l = AppLocalizations.of(context);
    try {
      await change();
    } catch (e) {
      if (mounted) groupSay(context, _problem(l, e));
    }
    if (mounted) await _load();
  }

  Future<void> _delete(GroupExpense e) async {
    final l = AppLocalizations.of(context);
    if (await groupConfirm(
      context,
      title: l.spendDeleteAsk,
      body: l.spendDeleteBody,
      yes: l.delete,
    )) {
      await _change(() => _api.deleteExpense(e.id, e.version));
    }
  }

  Future<void> _flag(GroupExpense e) async {
    final l = AppLocalizations.of(context);
    final ok = await askName(
      context,
      title: l.spendFlag,
      body: l.spendFlagBody,
      label: l.spendFlagReason,
      action: l.spendFlagSend,
      min: 3,
      max: 300,
      tooShort: l.spendReasonShort,
      save: (reason) => _api.flagExpense(e.id, reason),
    );
    if (ok && mounted) await _load();
  }

  Future<void> _settleFlag(ExpenseFlag f) async {
    final l = AppLocalizations.of(context);
    if (f.memberId == _group!.myMemberId) {
      await _change(() => _api.settleFlag(f.id));
      return;
    }
    final ok = await askName(
      context,
      title: l.spendFlagSettle,
      body: l.spendFlagBy(_name(l, f.memberId), f.reason),
      label: l.spendFlagSettleReason,
      action: l.spendFlagSettle,
      min: 3,
      max: 300,
      tooShort: l.spendReasonShort,
      save: (note) => _api.settleFlag(f.id, note: note),
    );
    if (ok && mounted) await _load();
  }

  Future<void> _details(GroupExpense e) async {
    final l = AppLocalizations.of(context);
    final g = _group!;
    final me = g.myMemberId;
    final open = !_ledger!.closed && !_ledger!.saved && !g.archived;
    final canEdit = open && (e.createdBy == me || _ledger!.iRunIt);
    final involved = e.shares.containsKey(me) || e.input.payers.containsKey(me);
    final flagged = e.flags.any((f) => f.memberId == me);
    final action = await showModalBottomSheet<Future<void> Function()>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context).textTheme;
        Widget line(String name, int amount) => Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: KoooiTokens.space1,
          ),
          child: Row(
            children: [
              Expanded(child: Text(name)),
              Text(_money(amount)),
            ],
          ),
        );
        Widget heading(String text) => Padding(
          padding: const EdgeInsetsDirectional.only(top: KoooiTokens.space4),
          child: Text(text, style: theme.titleSmall),
        );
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
                Text(e.input.description, style: theme.titleLarge),
                Text(
                  [
                    if (e.input.refund) l.spendKindRefund,
                    _money(e.input.amount),
                    spendCategoryLabel(l, e.input.category),
                    Fmt(context).dateLong(e.input.spentOn),
                  ].join(' · '),
                ),
                Text(
                  l.spendAddedBy(_name(l, e.createdBy)),
                  style: theme.bodySmall,
                ),
                if (e.input.note != null) ...[
                  const SizedBox(height: KoooiTokens.space2),
                  Text(e.input.note!),
                ],
                const SizedBox(height: KoooiTokens.space2),
                for (final f in e.flags)
                  Card(
                    color: KoooiTokens.colorSun100,
                    child: ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(
                        l.spendFlagBy(_name(l, f.memberId), f.reason),
                      ),
                      trailing: open && (f.memberId == me || _ledger!.iRunIt)
                          ? TextButton(
                              key: Key('settle-${f.id}'),
                              onPressed: () =>
                                  Navigator.pop(context, () => _settleFlag(f)),
                              child: Text(
                                f.memberId == me
                                    ? l.spendFlagTakeBack
                                    : l.spendFlagSettle,
                              ),
                            )
                          : null,
                    ),
                  ),
                heading(e.input.refund ? l.spendWhoGot : l.spendWhoPaid),
                for (final MapEntry(key: id, value: v)
                    in e.input.payers.entries)
                  line(_nameOrYou(l, id), v),
                heading(l.spendEachShare),
                for (final MapEntry(key: id, value: v) in e.shares.entries)
                  line(_nameOrYou(l, id), v),
                const SizedBox(height: KoooiTokens.space3),
                if (canEdit) ...[
                  FilledButton(
                    key: const Key('expenseEdit'),
                    onPressed: () =>
                        Navigator.pop(context, () => _form(expense: e)),
                    child: Text(l.spendEdit),
                  ),
                  TextButton(
                    key: const Key('expenseDelete'),
                    onPressed: () => Navigator.pop(context, () => _delete(e)),
                    child: Text(l.delete),
                  ),
                ],
                if (open && involved && !flagged)
                  TextButton.icon(
                    key: const Key('expenseFlag'),
                    onPressed: () => Navigator.pop(context, () => _flag(e)),
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(l.spendFlag),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (action != null && mounted) await action();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final g = _group;
    final led = _ledger;
    if (g == null || led == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.spendTitle)),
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
    final t = _trip;
    final me = g.myMemberId;
    final mine = led.balances.where((b) => b.memberId == me).firstOrNull;
    final canAdd =
        !led.closed &&
        !g.archived &&
        (t == null || led.iRunIt || t.memberIds.contains(me));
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
        title: Text(t?.name ?? l.spendGeneral),
        actions: [
          if (t != null && canEditTrip(g, t))
            IconButton(
              key: const Key('editTrip'),
              tooltip: l.groupsEditTrip,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _open(GroupTripForm(group: g, trip: t)),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            if (led.saved) _note(Icons.cloud_off_outlined, l.spendOffline),
            if (led.closed) _note(Icons.lock_outline, l.spendClosed),
            if (t != null)
              Text(
                [
                  Fmt(context).dateTime(tripLocal(t.startsAt, t.timeZone)),
                  if (tripZoneOffset(t.timeZone) !=
                      ref.watch(phoneUtcOffsetProvider))
                    tripZoneLabel(t.timeZone),
                  l.groupsMemberCount(t.memberIds.length),
                  if (t.cancelled) l.groupsTripCancelled,
                ].join(' · '),
              ),
            const SizedBox(height: KoooiTokens.space3),
            if (led.expenses.isEmpty && _drafts.isEmpty)
              EmptyState(title: l.spendEmpty, body: l.spendEmptyBody)
            else
              Card(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        myNetText(
                          context,
                          l,
                          mine?.net ?? 0,
                          led.currency,
                          led.decimals,
                        ),
                        key: const Key('myNet'),
                        style: theme.titleLarge,
                      ),
                      const SizedBox(height: KoooiTokens.space2),
                      _sum(l.spendTotal, led.total),
                      _sum(l.spendMyShare, mine?.share ?? 0),
                    ],
                  ),
                ),
              ),
            if (canAdd) ...[
              const SizedBox(height: KoooiTokens.space3),
              FilledButton.icon(
                key: const Key('addExpense'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    KoooiTokens.touchTargetMin,
                  ),
                ),
                onPressed: _form,
                icon: const Icon(Icons.add_rounded),
                label: Text(l.spendAdd),
              ),
            ],
            if (_drafts.isNotEmpty) ...[
              heading(l.spendWaiting),
              GroupedList(
                children: [
                  for (final d in _drafts)
                    GroupedTile(
                      key: Key('draft-${d.clientKey}'),
                      icon: Icons.schedule_send_outlined,
                      tone: d.refused == null ? TileTone.slate : TileTone.coral,
                      title:
                          '${d.input.description} · ${_money(d.input.amount)}',
                      subtitle: d.refused == null
                          ? l.spendWaitingBody
                          : l.spendRefused(
                              groupProblemText(l, GroupException(d.refused!)),
                            ),
                      onTap: () => _form(draft: d),
                    ),
                ],
              ),
            ],
            if (led.payments.isNotEmpty) ...[
              heading(l.spendPlan),
              GroupedList(
                children: [
                  for (final p in led.payments)
                    GroupedTile(
                      icon: Icons.payments_outlined,
                      tone: p.from == me
                          ? TileTone.coral
                          : p.to == me
                          ? TileTone.leaf
                          : TileTone.blue,
                      title: p.from == me
                          ? l.spendYouPay(_name(l, p.to))
                          : p.to == me
                          ? l.spendPaysYou(_name(l, p.from))
                          : l.spendPays(_name(l, p.from), _name(l, p.to)),
                      subtitle: _money(p.amount),
                    ),
                ],
              ),
              const SizedBox(height: KoooiTokens.space2),
              Text(
                '${led.fewestProven ? l.spendPlanWhy : l.spendPlanWhyLarge} '
                '${l.spendNoCard}',
                style: theme.bodySmall,
              ),
            ],
            if (led.balances.isNotEmpty) ...[
              heading(l.spendBalances),
              GroupedList(
                children: [
                  for (final b in led.balances)
                    GroupedTile(
                      icon: Icons.person_outline_rounded,
                      tone: b.net < 0 ? TileTone.coral : TileTone.leaf,
                      title:
                          '${_nameOrYou(l, b.memberId)}: '
                          '${b.net > 0
                              ? l.spendGets(_money(b.net))
                              : b.net < 0
                              ? l.spendOwes(_money(-b.net))
                              : l.spendIsEven}',
                      subtitle: l.spendPaidShare(
                        _money(b.paid),
                        _money(b.share),
                      ),
                    ),
                ],
              ),
            ],
            if (led.expenses.isNotEmpty) ...[
              heading(l.spendList),
              GroupedList(
                children: [
                  for (final e in led.expenses)
                    GroupedTile(
                      key: Key('expense-${e.id}'),
                      icon: spendCategoryIcon(e.input.category),
                      tone: e.flags.isNotEmpty
                          ? TileTone.coral
                          : e.input.refund
                          ? TileTone.leaf
                          : TileTone.sun,
                      title:
                          '${e.input.description} · '
                          '${_money(e.input.refund ? -e.input.amount : e.input.amount)}',
                      subtitle: [
                        Fmt(context).date(e.input.spentOn),
                        (e.input.refund ? l.spendBackTo : l.spendPaidBy)(
                          e.input.payers.keys
                              .map((id) => _name(l, id))
                              .join(', '),
                        ),
                        if (e.flags.isNotEmpty) l.spendFlagged,
                      ].join(' · '),
                      onTap: () => _details(e),
                    ),
                ],
              ),
              if (led.expenseCount > led.expenses.length)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    top: KoooiTokens.space2,
                  ),
                  child: Text(
                    l.spendNewest(led.expenses.length),
                    style: theme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _note(IconData icon, String text) => Card(
    child: ListTile(leading: Icon(icon), title: Text(text)),
  );

  Widget _sum(String label, int amount) => Row(
    children: [
      Expanded(child: Text(label)),
      Text(_money(amount)),
    ],
  );
}
