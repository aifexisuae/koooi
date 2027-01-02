import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../data/groups_api.dart';
import '../../l10n/generated/app_localizations.dart';

/// The server refuses groups while this is off; the app only hides them.
const groupsFlag = 'groups.private';

/// Private groups. Null when the backend is not configured.
final groupsApiProvider = Provider<GroupsApi?>((ref) => null);

/// Shared expenses inside groups; off on its own.
const expensesFlag = 'groups.expenses';

/// True when the way in to groups should be shown.
bool groupsOn(WidgetRef ref) =>
    ref.watch(groupsApiProvider) != null &&
    ref.watch(signedInUidProvider) != null &&
    flagOn(ref, groupsFlag);

bool expensesOn(WidgetRef ref) => groupsOn(ref) && flagOn(ref, expensesFlag);

const groupCurrencies = [
  'AED', 'INR', 'OMR', 'SAR', 'QAR', 'KWD', 'BHD', 'USD', //
];

String groupProblemText(AppLocalizations l, Object e) =>
    switch (e is GroupException ? e.problem : GroupProblem.failed) {
      GroupProblem.notFound => l.groupsErrorNotFound,
      GroupProblem.notAllowed => l.groupsErrorNotAllowed,
      GroupProblem.nameTaken => l.groupsErrorName,
      GroupProblem.limit => l.groupsErrorLimit,
      GroupProblem.changed => l.groupsErrorChanged,
      GroupProblem.closed => l.groupsErrorClosed,
      GroupProblem.inUse => l.spendTripLeft,
      GroupProblem.invalid => l.groupsErrorInvalid,
      GroupProblem.failed => l.errorGeneric,
    };

String memberName(AppLocalizations l, GroupMember m) =>
    m.name ?? l.groupsFormer;

void groupSay(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// Asks before something that affects other people or is hard to undo.
Future<bool> groupConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String yes,
  String? no,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(no ?? AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            key: const Key('confirmYes'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;

/// Asks for one name, or another short text of at least [min] characters
/// ([tooShort] says so). False when closed. [save] may throw: the problem is
/// shown in the dialog and the typed name is kept.
Future<bool> askName(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  required Future<void> Function(String name) save,
  String? body,
  String initial = '',
  int min = 1,
  int max = 60,
  String? tooShort,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => _NameDialog(
        title: title,
        label: label,
        action: action,
        save: save,
        body: body,
        initial: initial,
        min: min,
        max: max,
        tooShort: tooShort,
      ),
    ) ??
    false;

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.label,
    required this.action,
    required this.save,
    required this.initial,
    required this.min,
    required this.max,
    this.body,
    this.tooShort,
  });
  final int min;
  final int max;
  final String? tooShort;
  final String title;
  final String label;
  final String action;
  final String initial;
  final String? body;
  final Future<void> Function(String name) save;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.length < widget.min) {
      setState(() => _error = widget.tooShort ?? l.groupsNameNeeded);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.save(name);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = groupProblemText(l, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.body != null) ...[
          Text(widget.body!),
          const SizedBox(height: 16),
        ],
        TextField(
          key: const Key('nameField'),
          controller: _name,
          autofocus: true,
          maxLength: widget.max,
          maxLines: widget.max > 60 ? 3 : 1,
          textCapitalization: widget.max > 60
              ? TextCapitalization.sentences
              : TextCapitalization.words,
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: _error,
            errorMaxLines: 3,
          ),
          onSubmitted: (_) => _save(),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(AppLocalizations.of(context).cancel),
      ),
      FilledButton(
        key: const Key('nameSave'),
        onPressed: _busy ? null : _save,
        child: Text(widget.action),
      ),
    ],
  );
}
