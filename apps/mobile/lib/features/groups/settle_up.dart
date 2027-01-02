import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/catch_sync.dart' show newClientUuid;
import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/money.dart';
import 'group_ui.dart';
import 'groups_screen.dart' show GroupError;

String paymentStateLabel(AppLocalizations l, PaymentState s) => switch (s) {
  PaymentState.pending => l.spendStPending,
  PaymentState.confirmed => l.spendStConfirmed,
  PaymentState.disputed => l.spendStDisputed,
  PaymentState.cancelled => l.spendStCancelled,
  PaymentState.reversed => l.spendStReversed,
};

String paymentMethodLabel(AppLocalizations l, PaymentMethod m) => switch (m) {
  PaymentMethod.cash => l.spendCash,
  PaymentMethod.bank => l.spendBank,
  PaymentMethod.app => l.spendApp,
  PaymentMethod.other => l.spendOtherWay,
};

/// Says that all or part of [item] was paid, outside Koooi.
class PaymentForm extends ConsumerStatefulWidget {
  const PaymentForm({
    super.key,
    required this.item,
    required this.title,
    required this.currency,
    required this.decimals,
  });
  final PlanItem item;
  final String title;
  final String currency;
  final int decimals;

  @override
  ConsumerState<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<PaymentForm> {
  // Kept for the whole form, so sending again never counts twice.
  final _clientKey = newClientUuid();
  late final _left =
      widget.item.amount - widget.item.confirmed - widget.item.pending;
  late final _amount = TextEditingController(
    text: moneyInput(_left, widget.decimals),
  );
  final _note = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  late DateTime _date;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final now = ref.read(nowProvider);
    _date = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final amount = parseMoney(_amount.text, widget.decimals);
    if (amount == null || amount > _left) {
      setState(
        () => _error = amount == null
            ? l.spendAmountBad(moneyInput(_left, widget.decimals))
            : l.spendTooMuch(
                formatMoney(context, _left, widget.currency, widget.decimals),
              ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final note = _note.text.trim();
    try {
      await ref
          .read(groupsApiProvider)!
          .recordPayment(
            widget.item.id,
            _clientKey,
            amount: amount,
            paidOn: _date,
            method: _method,
            note: note.isEmpty ? null : note,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = groupProblemText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const gap = SizedBox(height: KoooiTokens.space4);
    return Scaffold(
      appBar: AppBar(title: Text(l.spendRecordTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          Text(
            '${widget.item.mayConfirm ? l.spendRecordCounts : l.spendRecordWaits} '
            '${l.spendNoCard}',
          ),
          gap,
          TextField(
            key: const Key('payAmount'),
            controller: _amount,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.numberWithOptions(
              decimal: widget.decimals > 0,
            ),
            decoration: InputDecoration(
              labelText: l.spendAmount(widget.currency),
            ),
          ),
          gap,
          Text(l.spendHow, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: KoooiTokens.space2),
          Wrap(
            spacing: KoooiTokens.space2,
            children: [
              for (final m in PaymentMethod.values)
                ChoiceChip(
                  key: Key('method-${m.name}'),
                  label: Text(paymentMethodLabel(l, m)),
                  selected: _method == m,
                  onSelected: (_) => setState(() => _method = m),
                ),
            ],
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(l.spendDate),
            subtitle: Text(Fmt(context).dateLong(_date)),
            onTap: () async {
              final now = ref.read(nowProvider);
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(now.year - 3),
                lastDate: now,
              );
              if (d != null && mounted) setState(() => _date = d);
            },
          ),
          TextField(
            controller: _note,
            maxLength: 200,
            decoration: InputDecoration(labelText: l.spendPayNote),
          ),
          if (_error != null) ...[GroupError(_error!), gap],
          FilledButton(
            key: const Key('paySave'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(KoooiTokens.touchTargetMin),
            ),
            onPressed: _busy ? null : _save,
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}

/// Everything that happened to the expenses of a trip, newest first.
class LedgerHistoryScreen extends ConsumerStatefulWidget {
  const LedgerHistoryScreen({
    super.key,
    required this.group,
    required this.currency,
    required this.decimals,
    this.tripId,
  });
  final FishingGroup group;
  final String? tripId;
  final String currency;
  final int decimals;

  @override
  ConsumerState<LedgerHistoryScreen> createState() =>
      _LedgerHistoryScreenState();
}

class _LedgerHistoryScreenState extends ConsumerState<LedgerHistoryScreen> {
  final _events = <LedgerEvent>[];
  bool _more = true;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final next = await ref
          .read(groupsApiProvider)!
          .history(
            widget.group.id,
            widget.tripId,
            before: _events.lastOrNull?.id,
          );
      _events.addAll(next);
      _more = next.length == 50;
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _busy = false);
  }

  String _name(AppLocalizations l, Object? id) {
    final m = widget.group.members.where((m) => m.id == id).firstOrNull;
    return m == null ? l.groupsFormer : memberName(l, m);
  }

  (IconData, String) _what(AppLocalizations l, String action) =>
      switch (action) {
        'expense_added' => (Icons.add_rounded, l.spendHiAdded),
        'expense_changed' => (Icons.edit_outlined, l.spendHiChanged),
        'expense_deleted' => (Icons.delete_outline, l.spendHiDeleted),
        'flag_raised' => (Icons.flag_outlined, l.spendHiFlag),
        'flag_settled' => (Icons.flag_outlined, l.spendHiFlagDone),
        'closed' => (Icons.lock_outline, l.spendHiClosed),
        'reopened' => (Icons.lock_open_rounded, l.spendHiReopened),
        'payment_recorded' => (Icons.payments_outlined, l.spendHiPayRecorded),
        'payment_confirmed' => (Icons.check_rounded, l.spendHiPayConfirmed),
        'payment_disputed' => (Icons.close_rounded, l.spendHiPayDisputed),
        'payment_cancelled' => (Icons.undo_rounded, l.spendHiPayCancelled),
        'payment_reversed' => (Icons.undo_rounded, l.spendHiPayReversed),
        _ => (Icons.history_rounded, l.spendHistory),
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.spendHistory)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          if (_events.isNotEmpty)
            GroupedList(
              children: [
                for (final e in _events)
                  GroupedTile(
                    icon: _what(l, e.action).$1,
                    tone: TileTone.slate,
                    title: _what(l, e.action).$2,
                    subtitle: [
                      '${_name(l, e.actor)} · '
                          '${Fmt(context).dateTime(e.at.toLocal())}',
                      [
                        if (e.detail['from'] != null)
                          l.spendPays(
                            _name(l, e.detail['from']),
                            _name(l, e.detail['to']),
                          ),
                        ?(e.detail['description'] as String?),
                        if (e.detail['amount'] case final num n)
                          formatMoney(
                            context,
                            n.toInt(),
                            widget.currency,
                            widget.decimals,
                          ),
                        ?((e.detail['reason'] ?? e.detail['note']) as String?),
                      ].join(' · '),
                    ].where((s) => s.isNotEmpty).join('\n'),
                  ),
              ],
            ),
          if (_error != null) GroupError(groupProblemText(l, _error!)),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else if (_more || _error != null)
            TextButton(
              onPressed: _load,
              child: Text(_error == null ? l.spendHistoryMore : l.groupsRetry),
            ),
        ],
      ),
    );
  }
}
