import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/catch_sync.dart' show newClientUuid;
import '../../data/expense_drafts.dart';
import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import '../../ui/money.dart';
import 'group_ui.dart';
import 'groups_screen.dart' show GroupError;
import 'ledger_screen.dart' show spendCategoryLabel;

const _categories = [
  'boat', 'fuel', 'bait', 'tackle', 'food', 'ice', 'transport', //
  'accommodation', 'permits', 'other',
];

/// Add an expense or money back, change [expense], or finish [draft]. The
/// server works out the shares; they are shown here before saving.
class ExpenseForm extends ConsumerStatefulWidget {
  const ExpenseForm({
    super.key,
    required this.group,
    required this.ledger,
    this.trip,
    this.expense,
    this.draft,
  });
  final FishingGroup group;
  final GroupLedger ledger;
  final GroupTrip? trip;
  final GroupExpense? expense;
  final ExpenseDraft? draft;

  @override
  ConsumerState<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends ConsumerState<ExpenseForm> {
  // Kept for the whole form, so sending again never adds a second expense.
  late final _clientKey = widget.draft?.clientKey ?? newClientUuid();
  late final ExpenseInput? _old = widget.expense?.input ?? widget.draft?.input;
  late final _what = TextEditingController(text: _old?.description);
  late final _amount = TextEditingController(
    text: _old == null ? null : moneyInput(_old.amount, _decimals),
  );
  late final _note = TextEditingController(text: _old?.note);
  late bool _refund = _old?.refund ?? false;
  late String _category = _old?.category ?? 'other';
  late DateTime _date;
  late SplitMethod _method = _old?.method ?? SplitMethod.equal;
  late final List<GroupMember> _people;

  late bool _several = (_old?.payers.length ?? 1) > 1;
  late String _payer;
  late final Map<String, TextEditingController> _paid;
  late final Set<String> _in;
  late final Map<String, TextEditingController> _values;

  Map<String, int> _preview = const {};
  Timer? _wait;
  int _asked = 0;
  String? _error;
  bool _busy = false;

  int get _decimals => widget.ledger.decimals;

  @override
  void initState() {
    super.initState();
    final now = ref.read(nowProvider);
    _date = _old?.spentOn ?? DateTime(now.year, now.month, now.day);
    final g = widget.group;
    final onTrip = widget.trip?.memberIds.toSet();
    final already = {...?_old?.payers.keys, ...?_old?.splits.keys};
    _people = [
      for (final m in g.members)
        if (already.contains(m.id) ||
            (m.isActive && (onTrip == null || onTrip.contains(m.id))))
          m,
    ];
    final ids = {for (final m in _people) m.id};
    _payer =
        _old?.payers.keys.first ??
        (ids.contains(g.myMemberId) || ids.isEmpty ? g.myMemberId : ids.first);
    _paid = {
      for (final id in ids)
        id: TextEditingController(
          text: _old?.payers[id] == null
              ? null
              : moneyInput(_old!.payers[id]!, _decimals),
        ),
    };
    // Somebody who is not coming is not charged unless ticked.
    final away = {
      for (final MapEntry(key: id, value: a)
          in (widget.trip?.answers ?? const <String, TripAnswer>{}).entries)
        if (a == TripAnswer.declined) id,
    };
    _in = _old == null ? ids.difference(away) : {..._old.splits.keys};
    _values = {
      for (final id in ids)
        id: TextEditingController(text: _valueText(_old?.splits[id])),
    };
    _ask();
  }

  String? _valueText(int? v) => v == null
      ? (_method == SplitMethod.shares ? '1' : null)
      : switch (_method) {
          SplitMethod.exact => moneyInput(v, _decimals),
          SplitMethod.percent => moneyInput(v, 2),
          SplitMethod.shares => '$v',
          SplitMethod.equal => null,
        };

  @override
  void dispose() {
    _wait?.cancel();
    for (final c in [
      _what, _amount, _note, ..._paid.values, ..._values.values, //
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, int>? _splits() {
    final out = <String, int>{};
    for (final m in _people) {
      if (!_in.contains(m.id)) continue;
      final text = _values[m.id]!.text;
      final v = switch (_method) {
        SplitMethod.equal => 1,
        SplitMethod.exact => parseMoney(text, _decimals),
        SplitMethod.percent => parseMoney(text, 2),
        SplitMethod.shares => parseMoney(text, 0),
      };
      if (v == null) return null;
      out[m.id] = v;
    }
    return out;
  }

  ExpenseInput? _input() {
    final amount = parseMoney(_amount.text, _decimals);
    final splits = _splits();
    if (amount == null || splits == null || splits.isEmpty) return null;
    final note = _note.text.trim();
    return ExpenseInput(
      refund: _refund,
      description: _what.text.trim(),
      category: _category,
      spentOn: _date,
      amount: amount,
      method: _method,
      note: note.isEmpty ? null : note,
      payers: _several
          ? {
              for (final m in _people)
                m.id: ?parseMoney(_paid[m.id]!.text, _decimals),
            }
          : {_payer: amount},
      splits: splits,
    );
  }

  /// Asks the server for the shares shortly after the last change. Only a
  /// help: without a connection the form works, just without the numbers.
  void _ask() {
    _wait?.cancel();
    final mine = ++_asked;
    _wait = Timer(const Duration(milliseconds: 400), () async {
      final input = _input();
      var shares = const <String, int>{};
      if (input != null) {
        try {
          shares = await ref.read(groupsApiProvider)!.previewSplit(input);
        } catch (_) {
          // Shown again after the next change.
        }
      }
      if (mounted && mine == _asked) setState(() => _preview = shares);
    });
  }

  void _changed(VoidCallback change) {
    setState(() {
      change();
      _preview = const {};
    });
    _ask();
  }

  String _money(int v) =>
      formatMoney(context, v, widget.ledger.currency, _decimals);

  String? _check(AppLocalizations l) {
    if (_what.text.trim().isEmpty) return l.spendWhatNeeded;
    final amount = parseMoney(_amount.text, _decimals);
    String bad() => l.spendAmountBad(moneyInput(_example, _decimals));
    if (amount == null) return bad();
    if (_several) {
      var sum = 0;
      for (final c in _paid.values) {
        if (c.text.trim().isEmpty) continue;
        final v = parseMoney(c.text, _decimals);
        if (v == null) return bad();
        sum += v;
      }
      if (sum != amount) return l.spendPayersBad;
    }
    if (_in.isEmpty) return l.groupsTripWhoNeeded;
    final splits = _splits();
    final sum = splits?.values.fold(0, (a, b) => a + b);
    return switch (_method) {
      SplitMethod.equal => null,
      SplitMethod.exact when splits == null => bad(),
      SplitMethod.exact when sum != amount => l.spendSplitBadExact(
        _money(amount - sum!),
      ),
      SplitMethod.percent when sum != 10000 => l.spendSplitBadPercent,
      SplitMethod.shares when splits == null => l.spendSplitBadShares,
      _ => null,
    };
  }

  int get _example => switch (_decimals) {
    0 => 1250,
    2 => 1250,
    _ => 12500,
  };

  Future<void> _save() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final problem = _check(l);
    setState(() => _error = problem);
    if (problem != null) return;
    final input = _input()!;
    final api = ref.read(groupsApiProvider)!;
    final store = ref.read(expenseDraftsProvider);
    setState(() => _busy = true);
    try {
      if (widget.expense case final e?) {
        await api.updateExpense(e.id, e.version, input);
      } else {
        await api.addExpense(
          widget.group.id,
          widget.trip?.id,
          _clientKey,
          input,
        );
        if (widget.draft case final d?) await store.remove(d);
      }
      if (mounted) Navigator.pop(context, true);
    } on GroupException catch (e) {
      if (!mounted) return;
      if (e.problem == GroupProblem.changed) {
        // Never overwrite the newer change: go back and show it.
        groupSay(context, l.spendErrorChanged);
        Navigator.pop(context, true);
      } else {
        setState(() => _error = groupProblemText(l, e));
      }
    } catch (_) {
      if (widget.expense != null) {
        // Changes to saved expenses need the server's latest version.
        if (mounted) setState(() => _error = l.errorGeneric);
      } else {
        await store.put(
          ExpenseDraft(
            clientKey: _clientKey,
            groupId: widget.group.id,
            tripId: widget.trip?.id,
            input: input,
          ),
        );
        if (mounted) {
          groupSay(context, l.spendKept);
          Navigator.pop(context, true);
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  late final List<SavedSplit> _saved = [...widget.group.splits];

  /// Uses a saved split for the people who can be charged here.
  void _useSplit(SavedSplit s) => _changed(() {
    _method = s.method;
    _in.clear();
    for (final m in _people) {
      final v = s.splits[m.id];
      if (v != null) _in.add(m.id);
      _values[m.id]!.text =
          _valueText(v) ?? (_method == SplitMethod.shares ? '1' : '');
    }
  });

  Future<void> _saveSplit() async {
    final l = AppLocalizations.of(context);
    final splits = _splits();
    final problem = splits == null || splits.isEmpty
        ? l.groupsTripWhoNeeded
        : _method == SplitMethod.percent &&
              splits.values.fold(0, (a, b) => a + b) != 10000
        ? l.spendSplitBadPercent
        : null;
    setState(() => _error = problem);
    if (problem != null) return;
    final api = ref.read(groupsApiProvider)!;
    final ok = await askName(
      context,
      title: l.spendSplitSave,
      label: l.spendSplitName,
      action: l.save,
      max: 40,
      save: (name) async {
        await api.saveSplit(widget.group.id, name, _method, splits!);
        final fresh = await api.group(widget.group.id);
        _saved
          ..clear()
          ..addAll(fresh.splits);
      },
    );
    if (ok && mounted) setState(() {});
  }

  Future<void> _deleteSplit(SavedSplit s) async {
    final l = AppLocalizations.of(context);
    if (!await groupConfirm(
      context,
      title: l.spendSplitDelete(s.name),
      body: l.spendSplitDeleteBody,
      yes: l.delete,
    )) {
      return;
    }
    try {
      await ref.read(groupsApiProvider)!.deleteSplit(widget.group.id, s.id);
      if (mounted) setState(() => _saved.remove(s));
    } catch (e) {
      if (mounted) groupSay(context, groupProblemText(l, e));
    }
  }

  Future<void> _deleteDraft() async {
    await ref.read(expenseDraftsProvider).remove(widget.draft!);
    if (mounted) Navigator.pop(context, true);
  }

  Widget _numberField(
    Key key,
    TextEditingController c,
    String label, {
    String? suffix,
    bool whole = false,
  }) => Container(
    width: 120,
    margin: const EdgeInsetsDirectional.symmetric(vertical: KoooiTokens.space1),
    child: Semantics(
      label: label,
      child: TextField(
        key: key,
        controller: c,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.end,
        keyboardType: TextInputType.numberWithOptions(decimal: !whole),
        decoration: InputDecoration(
          isDense: true,
          suffixText: suffix,
          hintText: suffix,
        ),
        onChanged: (_) => _changed(() {}),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    const gap = SizedBox(height: KoooiTokens.space4);
    final currency = widget.ledger.currency;
    String name(GroupMember m) => m.id == widget.group.myMemberId
        ? l.groupsYou(memberName(l, m))
        : memberName(l, m);
    Widget heading(String text) =>
        Semantics(header: true, child: Text(text, style: theme.titleMedium));
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? l.spendAdd : l.spendEdit),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l.spendKindExpense)),
              ButtonSegment(value: true, label: Text(l.spendKindRefund)),
            ],
            selected: {_refund},
            onSelectionChanged: (v) => setState(() => _refund = v.first),
          ),
          gap,
          TextField(
            key: const Key('spendWhat'),
            controller: _what,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l.spendWhat),
          ),
          TextField(
            key: const Key('spendAmount'),
            controller: _amount,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.numberWithOptions(
              decimal: _decimals > 0,
            ),
            decoration: InputDecoration(labelText: l.spendAmount(currency)),
            onChanged: (_) => _changed(() {}),
          ),
          gap,
          DropdownButtonFormField<String>(
            key: const Key('spendCategory'),
            initialValue: _category,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.spendCategory),
            items: [
              for (final c in _categories)
                DropdownMenuItem(
                  value: c,
                  child: Text(spendCategoryLabel(l, c)),
                ),
            ],
            onChanged: (v) => _category = v ?? _category,
          ),
          ListTile(
            key: const Key('spendDate'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(l.spendDate),
            subtitle: Text(Fmt(context).dateLong(_date)),
            onTap: () async {
              final now = ref.read(nowProvider);
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(_date.year - 3),
                lastDate: DateTime(now.year + 1, 12, 31),
              );
              if (d != null && mounted) setState(() => _date = d);
            },
          ),
          gap,
          heading(_refund ? l.spendWhoGot : l.spendWhoPaid),
          const SizedBox(height: KoooiTokens.space2),
          if (!_several)
            DropdownButtonFormField<String>(
              key: const Key('spendPayer'),
              initialValue: _payer,
              isExpanded: true,
              items: [
                for (final m in _people)
                  DropdownMenuItem(value: m.id, child: Text(name(m))),
              ],
              onChanged: (v) => _payer = v ?? _payer,
            ),
          SwitchListTile(
            key: const Key('spendSeveral'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.spendSeveral),
            value: _several,
            onChanged: (v) => setState(() => _several = v),
          ),
          if (_several)
            for (final m in _people)
              Row(
                children: [
                  Expanded(child: Text(name(m))),
                  _numberField(Key('paid-${m.id}'), _paid[m.id]!, name(m)),
                ],
              ),
          gap,
          heading(l.spendSplit),
          const SizedBox(height: KoooiTokens.space2),
          Wrap(
            spacing: KoooiTokens.space2,
            children: [
              for (final (m, label) in [
                (SplitMethod.equal, l.spendEqual),
                (SplitMethod.exact, l.spendExact),
                (SplitMethod.percent, l.spendPercent),
                (SplitMethod.shares, l.spendShares),
              ])
                ChoiceChip(
                  key: Key('split-${m.name}'),
                  label: Text(label),
                  selected: _method == m,
                  onSelected: (_) => _changed(() {
                    if (_method == m) return;
                    _method = m;
                    for (final c in _values.values) {
                      c.text = m == SplitMethod.shares ? '1' : '';
                    }
                  }),
                ),
            ],
          ),
          if (_saved.isNotEmpty) ...[
            const SizedBox(height: KoooiTokens.space2),
            Text(l.spendSplitSaved, style: theme.bodySmall),
            Wrap(
              spacing: KoooiTokens.space2,
              children: [
                for (final s in _saved)
                  InputChip(
                    key: Key('saved-${s.id}'),
                    label: Text(s.name),
                    deleteButtonTooltipMessage: l.delete,
                    onPressed: () => _useSplit(s),
                    onDeleted: () => _deleteSplit(s),
                  ),
              ],
            ),
          ],
          const SizedBox(height: KoooiTokens.space2),
          for (final m in _people)
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    key: Key('in-${m.id}'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(name(m)),
                    subtitle: _preview[m.id] == null || !_in.contains(m.id)
                        ? null
                        : Text(_money(_preview[m.id]!)),
                    value: _in.contains(m.id),
                    onChanged: (v) => _changed(
                      () => v == true ? _in.add(m.id) : _in.remove(m.id),
                    ),
                  ),
                ),
                if (_method != SplitMethod.equal && _in.contains(m.id))
                  _numberField(
                    Key('value-${m.id}'),
                    _values[m.id]!,
                    name(m),
                    suffix: _method == SplitMethod.percent ? '%' : null,
                    whole: _method == SplitMethod.shares,
                  ),
              ],
            ),
          if (_method != SplitMethod.exact)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('splitSave'),
                onPressed: _busy ? null : _saveSplit,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(l.spendSplitSave),
              ),
            ),
          gap,
          TextField(
            controller: _note,
            maxLength: 500,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l.spendNote),
          ),
          if (_error != null) ...[GroupError(_error!), gap],
          FilledButton(
            key: const Key('spendSave'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(KoooiTokens.touchTargetMin),
            ),
            onPressed: _busy ? null : _save,
            child: Text(l.save),
          ),
          if (widget.draft != null)
            TextButton(
              key: const Key('draftDelete'),
              onPressed: _busy ? null : _deleteDraft,
              child: Text(l.delete),
            ),
        ],
      ),
    );
  }
}
