import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/catch_sync.dart' show newClientUuid;
import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import 'group_ui.dart';
import 'groups_screen.dart' show GroupError;
import 'trip_zone.dart';

/// Plan a trip for [group], or change [trip]. Closes with true when the
/// group should be read again.
class GroupTripForm extends ConsumerStatefulWidget {
  const GroupTripForm({super.key, required this.group, this.trip});
  final FishingGroup group;
  final GroupTrip? trip;

  @override
  ConsumerState<GroupTripForm> createState() => _GroupTripFormState();
}

class _GroupTripFormState extends ConsumerState<GroupTripForm> {
  final _form = GlobalKey<FormState>();
  // Kept for the whole form, so sending again never makes a second trip.
  final _clientKey = newClientUuid();
  late final _name = TextEditingController(text: widget.trip?.name);
  late final _meet = TextEditingController(text: widget.trip?.meetingPoint);
  late final _notes = TextEditingController(text: widget.trip?.notes);
  late final String _zone;

  // Wall-clock times at the trip.
  late DateTime _start;
  DateTime? _end;
  late final Set<String> _who;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    if (t != null) {
      // An edited trip keeps its own zone, wherever the editor is.
      _zone = t.timeZone;
      _start = tripLocal(t.startsAt, _zone);
      _end = t.endsAt == null ? null : tripLocal(t.endsAt!, _zone);
      _who = {...t.memberIds};
    } else {
      _zone = tripZoneFor(ref.read(phoneUtcOffsetProvider));
      final n = ref.read(nowProvider);
      _start = DateTime(n.year, n.month, n.day + 1, 6);
      _who = {
        for (final m in widget.group.members)
          if (m.isActive) m.id,
      };
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _meet.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime from) async {
    final today = ref.read(nowProvider);
    final first = DateTime(today.year - 1);
    final last = DateTime(today.year + 3);
    final day = await showDatePicker(
      context: context,
      initialDate: from.isBefore(first)
          ? first
          : from.isAfter(last)
          ? last
          : from,
      firstDate: first,
      lastDate: last,
    );
    if (day == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(from),
    );
    if (time == null) return null;
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final end = _end;
    final problem = _who.isEmpty
        ? l.groupsTripWhoNeeded
        : end != null &&
              (end.isBefore(_start) ||
                  end.difference(_start) > const Duration(days: 31))
        ? l.groupsTripEndEarly
        : null;
    setState(() => _error = problem);
    if (problem != null) return;
    final input = GroupTripInput(
      name: _name.text.trim(),
      startsAt: tripInstant(_start, _zone),
      endsAt: end == null ? null : tripInstant(end, _zone),
      timeZone: _zone,
      memberIds: _who.toList(),
      meetingPoint: _meet.text.trim(),
      notes: _notes.text.trim(),
    );
    final api = ref.read(groupsApiProvider)!;
    final t = widget.trip;
    await _send(
      () => t == null
          ? api.createTrip(widget.group.id, _clientKey, input)
          : api.updateTrip(t.id, t.version, input),
    );
  }

  Future<void> _cancel() async {
    final l = AppLocalizations.of(context);
    final t = widget.trip!;
    if (!await groupConfirm(
      context,
      title: l.groupsTripCancelAsk,
      body: l.groupsTripCancelBody,
      yes: l.groupsTripCancel,
      no: l.groupsTripKeep,
    )) {
      return;
    }
    await _send(() => ref.read(groupsApiProvider)!.cancelTrip(t.id, t.version));
  }

  Future<void> _send(Future<void> Function() change) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await change();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final text = groupProblemText(l, e);
      if (e is GroupException && e.problem == GroupProblem.changed) {
        // Never overwrite the newer change: go back and show it.
        groupSay(context, text);
        Navigator.pop(context, true);
      } else {
        setState(() => _error = text);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final end = _end;
    const gap = SizedBox(height: KoooiTokens.space4);
    // People already on the trip stay listed after they left the group.
    final people = widget.group.members.where(
      (m) => m.isActive || (widget.trip?.memberIds.contains(m.id) ?? false),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trip == null ? l.groupsPlanTrip : l.groupsEditTrip),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            TextFormField(
              key: const Key('tripName'),
              controller: _name,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.groupsTripName),
              validator: (v) =>
                  (v ?? '').trim().length < 2 ? l.groupsNameShort : null,
            ),
            ListTile(
              key: const Key('tripStart'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(l.groupsTripStart),
              subtitle: Text('${fmt.dateLong(_start)}, ${fmt.time(_start)}'),
              onTap: () async {
                final d = await _pick(_start);
                if (d != null && mounted) setState(() => _start = d);
              },
            ),
            ListTile(
              key: const Key('tripEnd'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_available_outlined),
              title: Text(l.groupsTripEnd),
              subtitle: Text(
                end == null
                    ? l.groupsTripNoEnd
                    : '${fmt.dateLong(end)}, ${fmt.time(end)}',
              ),
              trailing: end == null
                  ? null
                  : IconButton(
                      tooltip: l.groupsTripClearEnd,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _end = null),
                    ),
              onTap: () async {
                final d = await _pick(
                  end ?? _start.add(const Duration(hours: 6)),
                );
                if (d != null && mounted) setState(() => _end = d);
              },
            ),
            Text(
              l.groupsTripZone(tripZoneLabel(_zone)),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            gap,
            TextFormField(
              key: const Key('tripMeet'),
              controller: _meet,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.spendMeetField,
                helperText: l.spendMeetHint,
              ),
            ),
            TextFormField(
              key: const Key('tripNotes'),
              controller: _notes,
              maxLength: 500,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.spendNote),
            ),
            gap,
            Text(
              l.groupsTripWho,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final m in people)
              CheckboxListTile(
                key: Key('who-${m.id}'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  m.id == widget.group.myMemberId
                      ? l.groupsYou(memberName(l, m))
                      : memberName(l, m),
                ),
                value: _who.contains(m.id),
                onChanged: (v) => setState(
                  () => v == true ? _who.add(m.id) : _who.remove(m.id),
                ),
              ),
            if (_error != null) ...[gap, GroupError(_error!)],
            gap,
            FilledButton(
              key: const Key('tripSave'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(KoooiTokens.touchTargetMin),
              ),
              onPressed: _busy ? null : _save,
              child: Text(widget.trip == null ? l.groupsPlanTrip : l.save),
            ),
            if (widget.trip != null) ...[
              const SizedBox(height: KoooiTokens.space2),
              TextButton(
                key: const Key('tripCancel'),
                onPressed: _busy ? null : _cancel,
                child: Text(l.groupsTripCancel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
