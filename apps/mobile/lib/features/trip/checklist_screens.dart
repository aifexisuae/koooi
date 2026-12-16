import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/checklist_api.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';

/// Trip checklists. Null when the backend is not configured.
final checklistApiProvider = Provider<ChecklistApi?>((ref) => null);

String _lang(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

IconData _typeIcon(String type) => switch (type) {
  'boat' || 'offshore' => Icons.directions_boat_outlined,
  'kayak' => Icons.kayaking_outlined,
  _ => Icons.beach_access_outlined,
};

/// The "Start trip checklist" button on Today (S14-02).
class StartChecklistButton extends StatelessWidget {
  const StartChecklistButton({super.key, this.label, this.note});

  /// Button text; "Start trip checklist" when null.
  final String? label;

  /// Prefills the trip note (the planner passes the day and place).
  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      vertical: KoooiTokens.space2,
    ),
    child: FilledButton.tonalIcon(
      key: const Key('startChecklist'),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      icon: const Icon(Icons.checklist_rounded),
      label: Text(label ?? AppLocalizations.of(context).checklistStart),
      onPressed: () => context.push(
        note == null
            ? '/checklist'
            : Uri(
                path: '/checklist',
                queryParameters: {'note': note},
              ).toString(),
      ),
    ),
  );
}

/// Pick a template and an optional note, then start (signed in only).
class ChecklistStartScreen extends ConsumerStatefulWidget {
  const ChecklistStartScreen({super.key, this.initialNote});

  /// Trip note to start with; the angler can change or clear it.
  final String? initialNote;

  @override
  ConsumerState<ChecklistStartScreen> createState() =>
      _ChecklistStartScreenState();
}

class _ChecklistStartScreenState extends ConsumerState<ChecklistStartScreen> {
  late final _note = TextEditingController(text: widget.initialNote);
  List<ChecklistTemplate>? _templates;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = ref.read(checklistApiProvider);
    if (api == null || ref.read(signedInUidProvider) == null) {
      setState(() => _templates = const []);
      return;
    }
    try {
      final t = await api.templates();
      if (mounted) setState(() => _templates = t);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _start(ChecklistTemplate t) async {
    final api = ref.read(checklistApiProvider);
    if (api == null || _busy) return;
    setState(() => _busy = true);
    try {
      final id = await api.start(t.id, tripNote: _note.text.trim());
      if (mounted) context.pushReplacement('/checklist/$id');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final templates = _templates;
    // Checklists live on the account, so even the prototype needs sign-in.
    if (ref.watch(signedInUidProvider) == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.checklistTitle)),
        body: ListView(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            EmptyState(
              title: l.checklistSignIn,
              body: l.checklistSignInBody,
              action: FilledButton(
                onPressed: () => context.push('/account'),
                child: Text(l.signInTitle),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.checklistTitle)),
      body: ListView(
        key: const Key('checklistStart'),
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(l.checklistPickIntro),
          const SizedBox(height: KoooiTokens.space3),
          TextField(
            key: const Key('checklistNote'),
            controller: _note,
            maxLength: 280,
            decoration: InputDecoration(labelText: l.checklistNoteHint),
          ),
          const SizedBox(height: KoooiTokens.space2),
          if (_failed)
            Text(l.errorGeneric)
          else if (templates == null)
            const Center(child: CircularProgressIndicator())
          else
            GroupedList(
              children: [
                for (final t in templates)
                  GroupedTile(
                    key: Key('template-${t.id}'),
                    icon: _typeIcon(t.fishingType),
                    tone: TileTone.aqua,
                    title: t.name(_lang(context)),
                    subtitle: l.checklistItemCount(t.items.length),
                    onTap: _busy ? null : () => _start(t),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Tick items off with big, one-handed targets, then "Head out".
class ChecklistScreen extends ConsumerStatefulWidget {
  const ChecklistScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends ConsumerState<ChecklistScreen> {
  ChecklistSession? _s;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = ref.read(checklistApiProvider);
    if (api == null) {
      setState(() => _failed = true);
      return;
    }
    try {
      final s = await api.session(widget.id);
      if (mounted) {
        setState(() {
          _s = s;
          _failed = s == null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _toggle(ChecklistItem item, bool value) async {
    final s = _s;
    final api = ref.read(checklistApiProvider);
    if (s == null || api == null || s.completedAt != null) return;
    // Show the tick at once; the saved list replaces it.
    setState(
      () => _s = s.copyWith(
        items: [
          for (final i in s.items) i.id == item.id ? i.withChecked(value) : i,
        ],
      ),
    );
    try {
      final saved = await api.setItem(s.id, item.id, value);
      if (mounted) setState(() => _s = _s!.copyWith(items: saved));
    } catch (_) {
      if (mounted) {
        setState(() => _s = s);
        _snack(AppLocalizations.of(context).errorGeneric);
      }
    }
  }

  Future<void> _headOut() async {
    final s = _s;
    final api = ref.read(checklistApiProvider);
    if (s == null || api == null || _busy) return;
    setState(() => _busy = true);
    try {
      final at = await api.complete(s.id);
      if (!mounted) return;
      setState(() => _s = s.copyWith(completedAt: at));
      _snack(AppLocalizations.of(context).checklistSafeTrip);
    } catch (_) {
      if (mounted) _snack(AppLocalizations.of(context).errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final api = ref.read(checklistApiProvider);
    if (api == null) return;
    try {
      await api.delete(widget.id);
      if (mounted) context.pop();
    } catch (_) {
      if (mounted) _snack(AppLocalizations.of(context).errorGeneric);
    }
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = _s;
    final lang = _lang(context);
    final done = s?.completedAt != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.checklistTitle),
        actions: [
          if (s != null)
            IconButton(
              key: const Key('deleteChecklist'),
              icon: const Icon(Icons.delete_outline),
              tooltip: l.checklistDelete,
              onPressed: _delete,
            ),
        ],
      ),
      body: _failed
          ? Center(child: Text(l.errorGeneric))
          : s == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const Key('checklist'),
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              children: [
                if (s.tripNote != null)
                  Text(
                    s.tripNote!,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                Text(
                  l.checklistProgress(s.done, s.items.length),
                  key: const Key('checklistProgress'),
                ),
                const SizedBox(height: KoooiTokens.space2),
                LinearProgressIndicator(
                  value: s.items.isEmpty ? 0 : s.done / s.items.length,
                ),
                const SizedBox(height: KoooiTokens.space3),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final i in s.items)
                        CheckboxListTile(
                          key: Key('item-${i.id}'),
                          minTileHeight: 56,
                          value: i.checked,
                          onChanged: done
                              ? null
                              : (v) => _toggle(i, v ?? false),
                          title: Text(i.label(lang)),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: s == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                child: done
                    ? Text(
                        l.checklistHeadedOut(
                          Fmt(context).dateTime(s.completedAt!),
                        ),
                        key: const Key('checklistDone'),
                        textAlign: TextAlign.center,
                      )
                    : FilledButton.icon(
                        key: const Key('headOut'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                        icon: const Icon(Icons.sailing_rounded),
                        label: Text(l.checklistHeadOut),
                        onPressed: _busy ? null : _headOut,
                      ),
              ),
            ),
    );
  }
}

/// My recent checklists, from Account.
class RecentChecklistsScreen extends ConsumerStatefulWidget {
  const RecentChecklistsScreen({super.key});

  @override
  ConsumerState<RecentChecklistsScreen> createState() =>
      _RecentChecklistsScreenState();
}

class _RecentChecklistsScreenState
    extends ConsumerState<RecentChecklistsScreen> {
  List<ChecklistSession>? _list;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = ref.read(checklistApiProvider);
    if (api == null) {
      setState(() => _list = const []);
      return;
    }
    try {
      final list = await api.recent();
      if (mounted) setState(() => _list = list);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final list = _list;
    return Scaffold(
      appBar: AppBar(title: Text(l.checklistRecent)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newChecklist'),
        icon: const Icon(Icons.add),
        label: Text(l.checklistStart),
        onPressed: () async {
          await context.push('/checklist');
          await _load();
        },
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: const Key('recentChecklists'),
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            if (_failed)
              Text(l.errorGeneric)
            else if (list == null)
              const Center(child: CircularProgressIndicator())
            else if (list.isEmpty)
              EmptyState(title: l.checklistEmpty)
            else
              GroupedList(
                children: [
                  for (final s in list)
                    GroupedTile(
                      key: Key('session-${s.id}'),
                      icon: s.completedAt != null
                          ? Icons.check_circle_outline
                          : Icons.pending_outlined,
                      tone: s.completedAt != null
                          ? TileTone.leaf
                          : TileTone.sun,
                      title: s.tripNote ?? s.templateName,
                      subtitle: [
                        fmt.date(s.createdAt),
                        l.checklistProgress(s.done, s.items.length),
                      ].join(' · '),
                      onTap: () async {
                        await context.push('/checklist/${s.id}');
                        await _load();
                      },
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
