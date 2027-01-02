import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/catch_sync.dart' show newClientUuid;
import '../../data/data_providers.dart';
import '../../data/groups_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../account/account_providers.dart';
import 'group_ui.dart';
import 'ledger_screen.dart' show myNetText;

/// My private groups, with the ways to start or join one.
class GroupsScreen extends ConsumerStatefulWidget {
  const GroupsScreen({super.key});

  @override
  ConsumerState<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends ConsumerState<GroupsScreen> {
  List<GroupSummary>? _groups;
  List<PastLedger> _past = const [];
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final g = await ref.read(groupsApiProvider)?.myGroups() ?? const [];
      var past = const <PastLedger>[];
      if ((await ref.read(enabledFlagsProvider.future))
          .contains(expensesFlag)) {
        try {
          past = await ref.read(groupsApiProvider)?.pastLedgers() ?? past;
        } catch (_) {
          // Only an extra; my groups still show.
        }
      }
      if (mounted) {
        setState(() {
          _past = past;
          _groups = g;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _go(String path) async {
    await context.push(path);
    if (mounted) await _load();
  }

  Future<void> _leaveRemoved(GroupSummary g) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(groupsApiProvider)!.leave(g.id);
      await _load();
    } catch (e) {
      if (mounted) groupSay(context, groupProblemText(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final groups = _groups;
    return Scaffold(
      appBar: AppBar(title: Text(l.groupsTitle)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            if (_error != null && groups == null)
              EmptyState(
                title: groupProblemText(l, _error!),
                action: FilledButton(
                  onPressed: _load,
                  child: Text(l.groupsRetry),
                ),
              )
            else if (groups == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (groups.isEmpty)
                EmptyState(title: l.groupsEmpty, body: l.groupsEmptyBody)
              else
                GroupedList(
                  children: [
                    for (final g in groups)
                      if (g.state == 'removed')
                        GroupedTile(
                          key: Key('group-${g.id}'),
                          icon: Icons.block_outlined,
                          tone: TileTone.slate,
                          title: l.groupsRemovedName,
                          subtitle: l.groupsRemovedBody,
                          trailing: TextButton(
                            onPressed: () => _leaveRemoved(g),
                            child: Text(l.groupsLeave),
                          ),
                        )
                      else
                        GroupedTile(
                          key: Key('group-${g.id}'),
                          icon: Icons.groups_outlined,
                          tone: g.state == 'archived'
                              ? TileTone.slate
                              : TileTone.aqua,
                          title: g.name,
                          subtitle: [
                            l.groupsMemberCount(g.members),
                            if (g.state == 'archived') l.groupsArchived,
                          ].join(' · '),
                          onTap: () => _go('/groups/${g.id}'),
                        ),
                  ],
                ),
              if (_past.isNotEmpty) ...[
                const SizedBox(height: KoooiTokens.space4),
                Text(
                  l.spendPastTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: KoooiTokens.space2),
                GroupedList(
                  children: [
                    for (final p in _past)
                      GroupedTile(
                        key: Key('past-${p.groupId}-${p.tripId}'),
                        icon: Icons.receipt_long_outlined,
                        tone: TileTone.coral,
                        title:
                            '${p.groupName} · '
                            '${p.tripName ?? l.spendGeneral}',
                        subtitle: myNetText(
                          context,
                          l,
                          p.myNet,
                          p.currency,
                          p.decimals,
                        ),
                        onTap: () => _go(
                          p.tripId == null
                              ? '/groups/${p.groupId}/expenses'
                              : '/groups/${p.groupId}/trips/${p.tripId}',
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: KoooiTokens.space4),
              FilledButton.icon(
                key: const Key('groupCreate'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    KoooiTokens.touchTargetMin,
                  ),
                ),
                onPressed: () => _go('/groups/new'),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(l.groupsCreate),
              ),
              const SizedBox(height: KoooiTokens.space2),
              OutlinedButton.icon(
                key: const Key('groupJoin'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    KoooiTokens.touchTargetMin,
                  ),
                ),
                onPressed: () => _go('/groups/join'),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(l.groupsJoin),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Create a group, or change [group]. Closes with true after a change.
class GroupFormScreen extends ConsumerStatefulWidget {
  const GroupFormScreen({super.key, this.group});
  final FishingGroup? group;

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen> {
  final _form = GlobalKey<FormState>();
  // Kept for the whole form, so sending again never makes a second group.
  final _clientKey = newClientUuid();
  late final _name = TextEditingController(text: widget.group?.name);
  late final _about = TextEditingController(text: widget.group?.about);
  final _myName = TextEditingController();
  late String _currency;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _currency =
        widget.group?.currency ??
        (ref.read(phoneUtcOffsetProvider) == const Duration(hours: 4)
            ? 'AED'
            : 'INR');
    if (widget.group == null) prefillMyName(ref, _myName);
  }

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    _myName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final api = ref.read(groupsApiProvider);
    if (api == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final about = _about.text.trim().isEmpty ? null : _about.text.trim();
    try {
      if (widget.group case final g?) {
        await api.update(g.id, _name.text.trim(), _currency, about);
        if (mounted) Navigator.pop(context, true);
      } else {
        final id = await api.create(
          clientKey: _clientKey,
          name: _name.text.trim(),
          currency: _currency,
          myName: _myName.text.trim(),
          about: about,
        );
        if (mounted) context.pushReplacement('/groups/$id');
      }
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
      appBar: AppBar(
        title: Text(widget.group == null ? l.groupsCreate : l.groupsEdit),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            TextFormField(
              key: const Key('groupName'),
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.groupsName),
              validator: (v) =>
                  (v ?? '').trim().length < 2 ? l.groupsNameShort : null,
            ),
            gap,
            if (widget.group == null) ...[
              MyNameField(controller: _myName),
              gap,
            ],
            DropdownButtonFormField<String>(
              key: const Key('groupCurrency'),
              initialValue: _currency,
              decoration: InputDecoration(labelText: l.groupsCurrency),
              items: [
                for (final c in {...groupCurrencies, _currency})
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => _currency = v ?? _currency,
            ),
            gap,
            TextFormField(
              controller: _about,
              maxLength: 500,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.groupsAbout),
            ),
            if (_error != null) ...[gap, GroupError(_error!)],
            gap,
            FilledButton(
              key: const Key('groupSave'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(KoooiTokens.touchTargetMin),
              ),
              onPressed: _busy ? null : _save,
              child: Text(widget.group == null ? l.groupsCreate : l.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// Suggests the profile's name once it is known; the person can use another
/// one per group. Listens, because a provider nobody listens to is paused.
void prefillMyName(WidgetRef ref, TextEditingController c) {
  ref.listenManual(profileProvider, (_, next) {
    final name = next.value?.displayName?.trim();
    if (name != null && c.text.isEmpty) c.text = name;
  }, fireImmediately: true);
}

class MyNameField extends StatelessWidget {
  const MyNameField({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TextFormField(
      key: const Key('myName'),
      controller: controller,
      maxLength: 60,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(labelText: l.groupsMyName),
      validator: (v) => (v ?? '').trim().isEmpty ? l.groupsNameNeeded : null,
    );
  }
}

class GroupError extends StatelessWidget {
  const GroupError(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      key: const Key('groupError'),
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
