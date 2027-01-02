import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import 'group_ui.dart';

/// Where to meet, who is coming and what to bring, on a trip's page.
class TripPlan extends ConsumerStatefulWidget {
  const TripPlan({
    super.key,
    required this.group,
    required this.trip,
    required this.readOnly,
    required this.onChanged,
  });
  final FishingGroup group;
  final GroupTrip trip;
  final bool readOnly;

  /// Reads the group again, after an answer.
  final Future<void> Function() onChanged;

  @override
  ConsumerState<TripPlan> createState() => _TripPlanState();
}

class _TripPlanState extends ConsumerState<TripPlan> {
  List<TripItem> _items = const [];

  GroupsApi get _api => ref.read(groupsApiProvider)!;
  GroupTrip get _trip => widget.trip;
  String get _me => widget.group.myMemberId;

  bool get _iRunIt => widget.group.iAmAdmin || _trip.organiserId == _me;
  bool get _canEdit =>
      !widget.readOnly &&
      !_trip.cancelled &&
      !widget.group.archived &&
      (_iRunIt || _trip.memberIds.contains(_me));

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await _api.tripItems(_trip.id);
      if (mounted) setState(() => _items = items);
    } catch (_) {
      // The page itself already says when there is no connection.
    }
  }

  Future<void> _change(
    Future<void> Function() change, {
    bool group = false,
  }) async {
    final l = AppLocalizations.of(context);
    try {
      await change();
    } catch (e) {
      if (mounted) groupSay(context, groupProblemText(l, e));
    }
    if (!mounted) return;
    await (group ? widget.onChanged() : _load());
  }

  String _name(AppLocalizations l, String id) {
    final m = widget.group.members.where((m) => m.id == id).firstOrNull;
    final name = m == null ? l.groupsFormer : memberName(l, m);
    return id == _me ? l.groupsYou(name) : name;
  }

  Future<void> _addItem() async {
    final l = AppLocalizations.of(context);
    final ok = await askName(
      context,
      title: l.spendBringAdd,
      label: l.spendBringWhat,
      action: l.save,
      save: (label) => _api.saveTripItem(_trip.id, label: label),
    );
    if (ok && mounted) await _load();
  }

  /// Who brings it, or remove it.
  Future<void> _item(TripItem i) async {
    final l = AppLocalizations.of(context);
    final action = await showModalBottomSheet<Future<void> Function()>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  i.label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                subtitle: Text(l.spendBringWho),
              ),
              for (final id in [null, ..._trip.memberIds])
                ListTile(
                  key: Key('brings-$id'),
                  leading: Icon(
                    id == i.memberId
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(id == null ? l.spendBringNobody : _name(l, id)),
                  onTap: () => Navigator.pop(
                    context,
                    () => _api.saveTripItem(
                      _trip.id,
                      itemId: i.id,
                      label: i.label,
                      memberId: id,
                      done: i.done,
                    ),
                  ),
                ),
              ListTile(
                key: const Key('itemDelete'),
                leading: const Icon(Icons.delete_outline),
                title: Text(l.delete),
                onTap: () => Navigator.pop(
                  context,
                  () => _api.deleteTripItem(_trip.id, i.id),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (action != null && mounted) await _change(action);
  }

  Widget _answers(AppLocalizations l, String? memberId) => Wrap(
    spacing: KoooiTokens.space2,
    children: [
      for (final (a, label) in [
        (TripAnswer.going, l.spendGoing),
        (TripAnswer.maybe, l.spendMaybe),
        (TripAnswer.declined, l.spendDeclined),
      ])
        ChoiceChip(
          key: Key('answer-${memberId ?? 'me'}-${a.name}'),
          label: Text(label),
          selected: _trip.answers[memberId ?? _me] == a,
          onSelected: (_) => _change(
            () => _api.answerTrip(_trip.id, a, memberId: memberId),
            group: true,
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final byAnswer = <TripAnswer?, List<String>>{};
    for (final id in _trip.memberIds) {
      (byAnswer[_trip.answers[id]] ??= []).add(_name(l, id));
    }
    // The organiser answers for friends who are not on Koooi.
    final standIns = [
      for (final m in widget.group.members)
        if (_iRunIt && m.kind == 'named' && _trip.memberIds.contains(m.id)) m,
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_trip.meetingPoint != null) ...[
              Text(l.spendMeet, style: theme.titleSmall),
              Text(_trip.meetingPoint!),
              const SizedBox(height: KoooiTokens.space2),
            ],
            if (_trip.notes != null) ...[
              Text(_trip.notes!),
              const SizedBox(height: KoooiTokens.space2),
            ],
            Text(l.spendComing, style: theme.titleSmall),
            for (final (a, label) in [
              (TripAnswer.going, l.spendGoing),
              (TripAnswer.maybe, l.spendMaybe),
              (TripAnswer.declined, l.spendDeclined),
              (null, l.spendNoAnswer),
            ])
              if (byAnswer[a] case final names?)
                Text('$label: ${names.join(', ')}'),
            if (_canEdit) ...[
              if (_trip.memberIds.contains(_me)) ...[
                const SizedBox(height: KoooiTokens.space2),
                Text(l.spendComingYou, style: theme.bodySmall),
                _answers(l, null),
              ],
              if (standIns.isNotEmpty)
                ExpansionTile(
                  key: const Key('answerOthers'),
                  tilePadding: EdgeInsets.zero,
                  title: Text(l.spendAnswerFor, style: theme.bodyMedium),
                  children: [
                    for (final m in standIns)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [Text(memberName(l, m)), _answers(l, m.id)],
                        ),
                      ),
                  ],
                ),
            ],
            if (_items.isNotEmpty || _canEdit) ...[
              const SizedBox(height: KoooiTokens.space3),
              Text(l.spendBring, style: theme.titleSmall),
            ],
            for (final i in _items)
              CheckboxListTile(
                key: Key('item-${i.id}'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(i.label),
                subtitle: i.memberId == null
                    ? null
                    : Text(_name(l, i.memberId!)),
                value: i.done,
                onChanged: _canEdit
                    ? (v) => _change(
                        () => _api.saveTripItem(
                          _trip.id,
                          itemId: i.id,
                          label: i.label,
                          memberId: i.memberId,
                          done: v ?? false,
                        ),
                      )
                    : null,
                secondary: _canEdit
                    ? IconButton(
                        key: Key('itemMore-${i.id}'),
                        tooltip: l.spendBringWho,
                        icon: const Icon(Icons.more_horiz_rounded),
                        onPressed: () => _item(i),
                      )
                    : null,
              ),
            if (_canEdit)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('itemAdd'),
                  onPressed: _addItem,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.spendBringAdd),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
