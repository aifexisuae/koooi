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
import 'ledger_csv.dart';
import 'settle_up.dart';
import 'trip_plan.dart';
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

  /// True when I left this group and only see my own part.
  bool _left = false;
  String _query = '';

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
      final led = await api.ledger(widget.groupId, tripId: widget.tripId);
      var left = false;
      FishingGroup g;
      try {
        g = await api.group(widget.groupId);
      } on GroupException catch (e) {
        if (e.problem != GroupProblem.notFound || led.me == null) rethrow;
        left = true;
        g = FishingGroup(
          id: widget.groupId,
          name: led.groupName ?? '',
          currency: led.currency,
          archived: false,
          myMemberId: led.me!,
          iAmAdmin: false,
          trips: const [],
          members: [
            for (final MapEntry(key: id, value: name) in led.people.entries)
              GroupMember(
                id: id,
                name: name,
                kind: name == null ? 'former' : 'named',
              ),
          ],
        );
      }
      final drafts = await store.of(widget.groupId);
      if (!mounted) return;
      setState(() {
        _group = g;
        _ledger = led;
        _left = left;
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

  Future<void> _reason({
    required String title,
    required String label,
    required String action,
    String? body,
    required Future<void> Function(String) save,
  }) async {
    final l = AppLocalizations.of(context);
    final ok = await askName(
      context,
      title: title,
      body: body,
      label: label,
      action: action,
      min: 3,
      max: 300,
      tooShort: l.spendReasonShort,
      save: save,
    );
    if (ok && mounted) await _load();
  }

  Future<void> _close() async {
    final l = AppLocalizations.of(context);
    final led = _ledger!;
    if (led.expenses.any((e) => e.flags.isNotEmpty) ||
        led.recorded.any((p) => p.state == PaymentState.pending)) {
      return groupSay(context, l.spendCloseBlocked);
    }
    if (await groupConfirm(
      context,
      title: l.spendCloseAsk,
      body: [
        l.spendClosePayments(led.payments.length),
        l.spendCloseBody,
      ].join('\n\n'),
      yes: l.spendClose,
    )) {
      await _change(
        () => _api.closeLedger(widget.groupId, widget.tripId, led.version),
      );
    }
  }

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(shareCsvProvider)(
        ledgerCsv(
          l,
          _ledger!,
          name: (id) => _name(l, id),
          category: (c) => spendCategoryLabel(l, c),
        ),
      );
    } catch (_) {
      if (mounted) groupSay(context, l.errorGeneric);
    }
  }

  /// Words, a category, a person or an amount.
  bool _found(AppLocalizations l, GroupExpense e) {
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        [
          e.input.description,
          e.input.note ?? '',
          spendCategoryLabel(l, e.input.category),
          moneyInput(e.input.amount, _ledger!.decimals),
          for (final id in {...e.input.payers.keys, ...e.shares.keys})
            _name(l, id),
        ].any((s) => s.toLowerCase().contains(q));
  }

  Future<void> _payment(GroupPayment p) async {
    final l = AppLocalizations.of(context);
    final open = !_ledger!.saved;
    final waits = p.state == PaymentState.pending;
    final action = await showModalBottomSheet<Future<void> Function()>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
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
                '${_pays(l, p.from, p.to)}: ${_money(p.amount)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                [
                  paymentStateLabel(l, p.state),
                  paymentMethodLabel(l, p.method),
                  Fmt(context).dateLong(p.paidOn),
                ].join(' · '),
              ),
              if (p.note != null) Text(p.note!),
              if (p.reason != null) Text(l.spendPayReason(p.reason!)),
              const SizedBox(height: KoooiTokens.space3),
              if (open && p.mayConfirm) ...[
                if (waits || p.state == PaymentState.disputed)
                  FilledButton(
                    key: const Key('payConfirm'),
                    onPressed: () => Navigator.pop(
                      context,
                      () => _change(() => _api.confirmPayment(p.id)),
                    ),
                    child: Text(l.spendPayGotIt),
                  ),
                if (waits)
                  TextButton(
                    key: const Key('payDispute'),
                    onPressed: () => Navigator.pop(
                      context,
                      () => _reason(
                        title: l.spendPayNotGot,
                        body: l.spendPayNotGotBody,
                        label: l.spendFlagReason,
                        action: l.spendFlagSend,
                        save: (r) => _api.disputePayment(p.id, r),
                      ),
                    ),
                    child: Text(l.spendPayNotGot),
                  ),
                if (p.state == PaymentState.confirmed)
                  TextButton(
                    key: const Key('payReverse'),
                    onPressed: () => Navigator.pop(
                      context,
                      () => _reason(
                        title: l.spendPayReverse,
                        body: l.spendPayReverseBody,
                        label: l.spendFlagReason,
                        action: l.spendPayReverse,
                        save: (r) => _api.reversePayment(p.id, r),
                      ),
                    ),
                    child: Text(l.spendPayReverse),
                  ),
              ],
              if (open &&
                  p.mayCancel &&
                  (waits || p.state == PaymentState.disputed))
                TextButton(
                  key: const Key('payCancel'),
                  onPressed: () => Navigator.pop(
                    context,
                    () => _change(() => _api.cancelPayment(p.id)),
                  ),
                  child: Text(l.spendPayCancel),
                ),
            ],
          ),
        ),
      ),
    );
    if (action != null && mounted) await action();
  }

  String _pays(AppLocalizations l, String from, String to) {
    final me = _group!.myMemberId;
    return from == me
        ? l.spendYouPay(_name(l, to))
        : to == me
        ? l.spendPaysYou(_name(l, from))
        : l.spendPays(_name(l, from), _name(l, to));
  }

  Widget _planTile(AppLocalizations l, PlanItem i) {
    final me = _group!.myMemberId;
    final left = i.amount - i.confirmed - i.pending;
    final mayRecord = i.mayRecord && left > 0 && !_ledger!.saved;
    return GroupedTile(
      key: Key('plan-${i.id}'),
      icon: i.confirmed == i.amount
          ? Icons.check_circle_outline
          : Icons.payments_outlined,
      tone: i.confirmed == i.amount
          ? TileTone.leaf
          : i.from == me
          ? TileTone.coral
          : TileTone.blue,
      title: '${_pays(l, i.from, i.to)}: ${_money(i.amount)}',
      subtitle: i.confirmed == i.amount
          ? l.spendPaid
          : [
              [
                if (i.confirmed > 0) l.spendPaidPart(_money(i.confirmed)),
                if (i.pending > 0) l.spendPendingPart(_money(i.pending)),
                if (left > 0) l.spendLeftPart(_money(left)),
              ].join(' · '),
              if (mayRecord) l.spendRecord,
            ].join('\n'),
      trailing: mayRecord ? null : const SizedBox.shrink(),
      onTap: mayRecord ? () => _record(i) : null,
    );
  }

  Future<void> _record(PlanItem i) => _open(
    PaymentForm(
      item: i,
      title: _pays(AppLocalizations.of(context), i.from, i.to),
      currency: _ledger!.currency,
      decimals: _ledger!.decimals,
    ),
  );

  Future<void> _details(GroupExpense e) async {
    final l = AppLocalizations.of(context);
    final g = _group!;
    final me = g.myMemberId;
    final open = !_ledger!.closed && !_ledger!.saved && !g.archived && !_left;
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
        !_left &&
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
        title: Text(t?.name ?? led.tripName ?? l.spendGeneral),
        actions: [
          if (!_left && !led.saved)
            IconButton(
              key: const Key('ledgerHistory'),
              tooltip: l.spendHistory,
              icon: const Icon(Icons.history_rounded),
              onPressed: () => _open(
                LedgerHistoryScreen(
                  group: g,
                  tripId: widget.tripId,
                  currency: led.currency,
                  decimals: led.decimals,
                ),
              ),
            ),
          if (led.expenses.isNotEmpty)
            IconButton(
              key: const Key('ledgerExport'),
              tooltip: l.spendExport,
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: _export,
            ),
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
            if (led.closed)
              led.settled
                  ? _note(Icons.celebration_outlined, l.spendSettled)
                  : _note(Icons.lock_outline, l.spendClosed),
            if (_left) _note(Icons.logout_rounded, l.spendLeftGroup),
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
            if (t != null && !_left) ...[
              TripPlan(
                key: ValueKey('plan-${t.id}'),
                group: g,
                trip: t,
                readOnly: led.saved,
                onChanged: _load,
              ),
              const SizedBox(height: KoooiTokens.space3),
            ],
            if (led.expenses.isEmpty && _drafts.isEmpty && !led.closed)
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
            for (final p in led.recorded)
              if (p.state == PaymentState.pending && p.mayConfirm && !led.saved)
                Card(
                  key: Key('waiting-${p.id}'),
                  color: KoooiTokens.colorSun100,
                  margin: const EdgeInsetsDirectional.only(
                    top: KoooiTokens.space3,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(
                      KoooiTokens.space3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          p.to == me
                              ? l.spendPaySays(
                                  _name(l, p.from),
                                  _money(p.amount),
                                )
                              : l.spendPaySaysTo(
                                  _name(l, p.from),
                                  _money(p.amount),
                                  _name(l, p.to),
                                ),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () => _payment(p),
                            child: Text(l.spendPayAnswer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (led.plan.isNotEmpty) ...[
              heading(l.spendPlan),
              GroupedList(
                children: [for (final i in led.plan) _planTile(l, i)],
              ),
              const SizedBox(height: KoooiTokens.space2),
              Text(
                '${led.fewestProven ? l.spendPlanKept : l.spendPlanKeptLarge} '
                '${l.spendNoCard}',
                style: theme.bodySmall,
              ),
            ],
            if (led.recorded.isNotEmpty) ...[
              heading(l.spendRecorded),
              GroupedList(
                children: [
                  for (final p in led.recorded)
                    GroupedTile(
                      key: Key('payment-${p.id}'),
                      icon: switch (p.state) {
                        PaymentState.confirmed => Icons.check_rounded,
                        PaymentState.pending => Icons.hourglass_empty_rounded,
                        _ => Icons.close_rounded,
                      },
                      tone: switch (p.state) {
                        PaymentState.confirmed => TileTone.leaf,
                        PaymentState.pending => TileTone.sun,
                        PaymentState.disputed => TileTone.coral,
                        _ => TileTone.slate,
                      },
                      title: '${_pays(l, p.from, p.to)}: ${_money(p.amount)}',
                      subtitle: [
                        paymentStateLabel(l, p.state),
                        Fmt(context).date(p.paidOn),
                      ].join(' · '),
                      onTap: () => _payment(p),
                    ),
                ],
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
                      title: _pays(l, p.from, p.to),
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
              if (led.expenses.length > 5) ...[
                TextField(
                  key: const Key('spendSearch'),
                  decoration: InputDecoration(
                    labelText: l.spendSearch,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: KoooiTokens.space2),
              ],
              if (!led.expenses.any((e) => _found(l, e)))
                Text(l.spendSearchNone),
              GroupedList(
                children: [
                  for (final e in led.expenses)
                    if (_found(l, e))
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
            if (led.iRunIt && !led.saved && !g.archived) ...[
              const SizedBox(height: KoooiTokens.space4),
              if (led.closed)
                OutlinedButton.icon(
                  key: const Key('ledgerReopen'),
                  onPressed: () => _reason(
                    title: l.spendReopen,
                    body: l.spendReopenBody,
                    label: l.spendReopenReason,
                    action: l.spendReopen,
                    save: (r) =>
                        _api.reopenLedger(widget.groupId, widget.tripId, r),
                  ),
                  icon: const Icon(Icons.lock_open_rounded),
                  label: Text(l.spendReopen),
                )
              else if (led.expenses.isNotEmpty)
                OutlinedButton.icon(
                  key: const Key('ledgerClose'),
                  onPressed: _close,
                  icon: const Icon(Icons.lock_outline),
                  label: Text(l.spendClose),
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
