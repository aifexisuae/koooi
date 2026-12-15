import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/gear_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import 'gear_style.dart';

/// Opens the quick log for new line on a reel ("Changed today").
Future<void> showLineChangeSheet(
  BuildContext context, {
  required String gearItemId,
  required String gearName,
  LineInfo? current,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => Theme(
    data: gearTheme(context),
    child: _LineChangeSheet(
      gearItemId: gearItemId,
      gearName: gearName,
      current: current,
    ),
  ),
);

/// Opens the form for a new upkeep task on a gear item.
Future<void> showAddTaskSheet(
  BuildContext context, {
  required String gearItemId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => Theme(
    data: gearTheme(context),
    child: _AddTaskSheet(gearItemId: gearItemId),
  ),
);

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      KoooiTokens.space5,
      0,
      KoooiTokens.space5,
      KoooiTokens.space5 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: KoooiTokens.space4),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: KoooiTokens.space3),
            children[i],
          ],
        ],
      ),
    ),
  );
}

class _LineChangeSheet extends ConsumerStatefulWidget {
  const _LineChangeSheet({
    required this.gearItemId,
    required this.gearName,
    this.current,
  });
  final String gearItemId;
  final String gearName;
  final LineInfo? current;

  @override
  ConsumerState<_LineChangeSheet> createState() => _LineChangeSheetState();
}

class _LineChangeSheetState extends ConsumerState<_LineChangeSheet> {
  // Most anglers respool with the same line, so start from the current one.
  late String _type = widget.current?.type ?? 'braid';
  late final _brand = TextEditingController(text: widget.current?.brand ?? '');
  late final _strength = TextEditingController(
    text: _strengthText(widget.current?.strengthLb),
  );
  late DateTime _date = ref.read(nowProvider);
  bool _busy = false;
  String? _error;

  static String _strengthText(double? v) => v == null
      ? ''
      : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  @override
  void dispose() {
    _brand.dispose();
    _strength.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final api = ref.read(gearApiProvider);
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await api.logLineChange(
        widget.gearItemId,
        type: _type,
        brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(),
        strengthLb: double.tryParse(_strength.text.replaceAll(',', '.')),
        spooledAt: _date,
      );
      refreshGear(ref);
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      if (mounted) setState(() => _error = l.gearSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _SheetFrame(
      title: l.gearLineSheetTitle(widget.gearName),
      children: [
        Text(l.gearLineType, style: const TextStyle(color: GearColors.muted)),
        SegmentedButton<String>(
          key: const Key('lineType'),
          segments: [
            for (final t in lineTypes)
              ButtonSegment(value: t, label: Text(lineTypeName(l, t))),
          ],
          selected: {_type},
          onSelectionChanged: (s) => setState(() => _type = s.first),
        ),
        TextField(
          key: const Key('lineBrand'),
          controller: _brand,
          maxLength: 60,
          decoration: InputDecoration(labelText: l.gearLineBrand),
        ),
        TextField(
          key: const Key('lineStrength'),
          controller: _strength,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          decoration: InputDecoration(labelText: l.gearLineStrength),
        ),
        _DateField(
          label: l.gearSpoolDate,
          value: _date,
          onChanged: (d) => setState(() => _date = d),
        ),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: GearColors.overdue)),
        FilledButton(
          key: const Key('saveLine'),
          onPressed: _busy ? null : _save,
          child: Text(l.save),
        ),
      ],
    );
  }
}

class _AddTaskSheet extends ConsumerStatefulWidget {
  const _AddTaskSheet({required this.gearItemId});
  final String gearItemId;

  @override
  ConsumerState<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<_AddTaskSheet> {
  final _task = TextEditingController();
  final _days = TextEditingController();
  final _trips = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _task.dispose();
    _days.dispose();
    _trips.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final task = _task.text.trim();
    final days = int.tryParse(_days.text);
    final trips = int.tryParse(_trips.text);
    final error = task.isEmpty
        ? l.gearTaskNeedsName
        : (days == null || days < 1) && (trips == null || trips < 1)
        ? l.gearTaskNeedsInterval
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final api = ref.read(gearApiProvider);
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await api.addTask(
        widget.gearItemId,
        task,
        intervalDays: days != null && days > 0 ? days : null,
        intervalSessions: trips != null && trips > 0 ? trips : null,
      );
      refreshGear(ref);
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      if (mounted) setState(() => _error = l.gearSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return _SheetFrame(
      title: l.gearAddTask,
      children: [
        TextField(
          key: const Key('taskName'),
          controller: _task,
          maxLength: 80,
          decoration: InputDecoration(
            labelText: l.gearTaskName,
            hintText: l.gearTaskHint,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('taskDays'),
                controller: _days,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                maxLength: 4,
                decoration: InputDecoration(labelText: l.gearEveryDays),
              ),
            ),
            const SizedBox(width: KoooiTokens.space3),
            Expanded(
              child: TextField(
                key: const Key('taskTrips'),
                controller: _trips,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                maxLength: 4,
                decoration: InputDecoration(labelText: l.gearEverySessions),
              ),
            ),
          ],
        ),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: GearColors.overdue)),
        FilledButton(
          key: const Key('saveTask'),
          onPressed: _busy ? null : _save,
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// Tappable date row that opens the date picker.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => GearDateField(
    label: label,
    value: value,
    onChanged: (d) {
      if (d != null) onChanged(d);
    },
  );
}

/// Date field in the gear look; [value] may be empty when [optional].
class GearDateField extends StatelessWidget {
  const GearDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.optional = false,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(1950),
          lastDate: now,
          helpText: l.gearPickDate,
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: optional && value != null
              ? IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .deleteButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => onChanged(null),
                )
              : const Icon(Icons.event_outlined),
        ),
        child: Text(value == null ? '' : gearDate(context, value!)),
      ),
    );
  }
}
