import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../data/gear_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import 'gear_form_screen.dart';
import 'gear_sheets.dart';
import 'gear_style.dart';

/// Angler gear profile (S12-03): my tackle grouped by type with line health
/// and upkeep status, and the upkeep list. Opened from the account screen.
class GearScreen extends ConsumerWidget {
  const GearScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final available =
        ref.watch(gearApiProvider) != null &&
        ref.watch(signedInUidProvider) != null;
    return Theme(
      data: gearTheme(context),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            flexibleSpace: const HeroGradient(),
            foregroundColor: Colors.white,
            title: Text(l.gearTitle),
            bottom: TabBar(
              indicatorColor: GearColors.cyan,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withValues(alpha: 0.7),
              tabs: [
                _CompactTab(icon: Icons.phishing_rounded, text: l.gearTabGear),
                _CompactTab(icon: Icons.build_outlined, text: l.gearTabUpkeep),
              ],
            ),
          ),
          floatingActionButton: available
              ? FloatingActionButton.extended(
                  key: const Key('addGear'),
                  backgroundColor: GearColors.cyan,
                  foregroundColor: GearColors.background,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GearFormScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.gearAdd),
                )
              : null,
          body: available
              ? const TabBarView(children: [_GearTab(), _UpkeepTab()])
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(KoooiTokens.space6),
                    child: Text(l.gearUnavailable, textAlign: TextAlign.center),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Icon and label side by side, so the tab bar takes one short row.
class _CompactTab extends StatelessWidget {
  const _CompactTab({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Tab(
    height: 44,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: KoooiTokens.space2),
        Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
      ],
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRetry,
    child: ListView(
      padding: const EdgeInsets.all(KoooiTokens.space6),
      children: [
        Text(
          AppLocalizations.of(context).gearLoadFailed,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _GearTab extends ConsumerWidget {
  const _GearTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final gear = ref.watch(gearListProvider);
    final scanOn = flagOn(ref, 'gear.ai_scan');
    Future<void> reload() => ref.refresh(gearListProvider.future);
    return gear.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _LoadError(onRetry: reload),
      data: (items) {
        final scan = scanOn
            ? TextButton.icon(
                key: const Key('scanGear'),
                onPressed: () => context.push('/gear/scan'),
                icon: const Icon(Icons.document_scanner_outlined, size: 18),
                label: Text(l.gearScan),
              )
            : null;
        return RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              KoooiTokens.space4,
              KoooiTokens.space2,
              KoooiTokens.space4,
              96,
            ),
            children: [
              GearSectionLabel(
                l.gearBoxCount(items.length).toUpperCase(),
                trailing: scan,
              ),
              if (items.isEmpty)
                EmptyState(
                  title: l.gearEmptyTitle,
                  bodyColor: GearColors.textSoft,
                  compact: true,
                  body: l.gearEmptyBody,
                  picture: const Icon(
                    Icons.backpack_outlined,
                    size: 56,
                    color: GearColors.cyan,
                  ),
                ),
              for (final c in gearCategories)
                if (items.any((g) => g.category == c)) ...[
                  GearSectionLabel(gearCategoryPlural(l, c).toUpperCase()),
                  for (final g in items.where((g) => g.category == c))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: KoooiTokens.space3,
                      ),
                      child: GearCard(item: g),
                    ),
                ],
            ],
          ),
        );
      },
    );
  }
}

/// Expandable gear card: header with status, then specs, the line tracker
/// for reels and the item's upkeep.
class GearCard extends StatefulWidget {
  const GearCard({super.key, required this.item});
  final GearItem item;

  @override
  State<GearCard> createState() => _GearCardState();
}

class _GearCardState extends State<GearCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final g = widget.item;
    final statusText = g.category == 'reel' && g.line != null
        ? switch (g.line!.status) {
            GearStatus.overdue => l.gearLineOverdue,
            GearStatus.soon => l.gearLineSoon,
            GearStatus.ok => l.gearLineOk,
          }
        : switch (g.status) {
            GearStatus.overdue => l.gearStatusOverdue,
            GearStatus.soon => l.gearStatusSoon,
            GearStatus.ok => l.gearStatusOk,
          };
    final status = g.category == 'reel' && g.line != null
        ? (g.line!.status.index < g.status.index ? g.line!.status : g.status)
        : g.status;
    final subtitle = [
      gearCategoryName(l, g.category),
      if (g.series != null) g.series!,
      if (g.purchasedAt != null) '${g.purchasedAt!.year}',
    ].join(' · ');
    final statusColor = status == GearStatus.ok
        ? GearColors.faint
        : GearColors.status(status);
    return AnimatedContainer(
      duration: KoooiTokens.motionNormal,
      decoration: BoxDecoration(
        color: GearColors.card,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
        border: Border.all(
          color: _open
              ? GearColors.cyan.withValues(alpha: 0.25)
              : GearColors.hairline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: Key('gear-${g.id}'),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: KoooiTokens.space4,
                vertical: KoooiTokens.space3 + 2,
              ),
              child: Row(
                children: [
                  GearIconTile(g.category),
                  const SizedBox(width: KoooiTokens.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: GearColors.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: GearColors.faint,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: KoooiTokens.space2),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusDot(status),
                      const SizedBox(height: KoooiTokens.space1),
                      Text(
                        statusText,
                        style: TextStyle(color: statusColor, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_open) _GearDetail(item: g),
        ],
      ),
    );
  }
}

class _GearDetail extends ConsumerWidget {
  const _GearDetail({required this.item});
  final GearItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final g = item;
    final purchased = [
      if (g.purchasedAt != null) gearDate(context, g.purchasedAt!),
      if (g.pricePaid != null) _price(g.pricePaid!),
    ].join(' · ');
    final rows = <(String, String)>[
      if (g.brand != null) (l.gearBrand, g.brand!),
      if (g.model != null) (l.gearModel, g.model!),
      if (g.series != null) (l.gearSeries, g.series!),
      for (final e in g.specs.entries) (specLabel(l, e.key), e.value),
      if (purchased.isNotEmpty) (l.gearPurchased, purchased),
      if (g.notes != null) (l.gearNotes, g.notes!),
    ];
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GearColors.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in rows) _DetailRow(label, value),
          if (g.category == 'reel') LineTracker(item: g),
          InkWell(
            key: Key('upkeep-${g.id}'),
            onTap: () => DefaultTabController.of(context).animateTo(1),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: KoooiTokens.space4,
                vertical: KoooiTokens.space3,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.assignment_outlined,
                    size: 18,
                    color: GearColors.cyan,
                  ),
                  const SizedBox(width: KoooiTokens.space2),
                  Expanded(
                    child: Text(
                      l.gearUpkeepCount(g.maintenanceCount),
                      style: const TextStyle(color: GearColors.cyan),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: GearColors.cyan,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              KoooiTokens.space3,
              0,
              KoooiTokens.space3,
              KoooiTokens.space2,
            ),
            child: Wrap(
              spacing: KoooiTokens.space2,
              children: [
                TextButton.icon(
                  key: Key('addTask-${g.id}'),
                  onPressed: () => showAddTaskSheet(context, gearItemId: g.id),
                  icon: const Icon(Icons.add_task_rounded, size: 18),
                  label: Text(l.gearAddTask),
                ),
                TextButton.icon(
                  key: Key('edit-${g.id}'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GearFormScreen(item: g),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l.gearEdit),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _price(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: KoooiTokens.space4,
      vertical: KoooiTokens.space2 + 2,
    ),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0x0AFFFFFF))),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: GearColors.faint, fontSize: 13),
        ),
        const SizedBox(width: KoooiTokens.space4),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: GearColors.textSoft,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The line on a reel: brand, type and spool date, a health bar (sessions
/// or months used, whichever is further along) and "Changed today".
class LineTracker extends StatelessWidget {
  const LineTracker({super.key, required this.item});
  final GearItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final line = item.line;
    final change = OutlinedButton(
      key: Key('changeLine-${item.id}'),
      style: OutlinedButton.styleFrom(
        foregroundColor: GearColors.cyan,
        backgroundColor: GearColors.cyan.withValues(alpha: 0.12),
        side: BorderSide(color: GearColors.cyan.withValues(alpha: 0.3)),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: KoooiTokens.space3,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
        ),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      onPressed: () => showLineChangeSheet(
        context,
        gearItemId: item.id,
        gearName: item.name,
        current: line,
      ),
      child: Text(line == null ? l.gearLogLine : l.gearChangedToday),
    );
    return Container(
      key: Key('lineTracker-${item.id}'),
      margin: const EdgeInsetsDirectional.fromSTEB(
        KoooiTokens.space4,
        KoooiTokens.space3,
        KoooiTokens.space4,
        KoooiTokens.space1,
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        KoooiTokens.space3 + 2,
        KoooiTokens.space3,
        KoooiTokens.space3 + 2,
        KoooiTokens.space3,
      ),
      decoration: BoxDecoration(
        color: GearColors.background,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd + 4),
        border: Border.all(color: GearColors.cyan.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.linear_scale_rounded,
                size: 16,
                color: GearColors.cyan,
              ),
              const SizedBox(width: KoooiTokens.space1),
              Expanded(
                child: Text(
                  l.gearCurrentLine.toUpperCase(),
                  style: const TextStyle(
                    color: GearColors.cyan,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              change,
            ],
          ),
          const SizedBox(height: KoooiTokens.space3),
          if (line == null)
            Text(l.gearNoLine, style: const TextStyle(color: GearColors.faint))
          else ...[
            Row(
              children: [
                _Pill(l.gearBrand, line.brand ?? '—'),
                const SizedBox(width: KoooiTokens.space2),
                _Pill(
                  l.gearCategory,
                  [
                    lineTypeName(l, line.type),
                    if (line.strengthLb != null) '${_num(line.strengthLb!)} lb',
                  ].join(' '),
                ),
                const SizedBox(width: KoooiTokens.space2),
                _Pill(l.gearSpooled, shortDate(context, line.spooledAt)),
              ],
            ),
            const SizedBox(height: KoooiTokens.space3),
            HealthBar(line: line),
            const SizedBox(height: KoooiTokens.space2),
            Text(
              l.gearLineSessions(
                line.sessionsSince,
                (line.intervalDays / 30).round(),
                line.intervalSessions,
              ),
              style: const TextStyle(color: GearColors.faint, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space2 + 2,
        vertical: KoooiTokens.space2,
      ),
      decoration: BoxDecoration(
        color: GearColors.card,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF8193AB),
              fontSize: 10,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GearColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Line health bar: green into amber as the line wears, red when due.
class HealthBar extends StatelessWidget {
  const HealthBar({super.key, required this.line});
  final LineInfo line;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pct = line.healthPct.clamp(0, 100);
    final colors = switch (line.status) {
      GearStatus.ok => [GearColors.ok, GearColors.ok],
      GearStatus.soon => [GearColors.ok, GearColors.soon],
      GearStatus.overdue => [GearColors.soon, GearColors.overdue],
    };
    return Semantics(
      label: l.gearLineHealth,
      value: l.gearLineUsed(line.healthPct),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.gearLineHealth,
                  style: const TextStyle(
                    color: Color(0xFF8193AB),
                    fontSize: 11,
                  ),
                ),
              ),
              Text(
                l.gearLineUsed(line.healthPct),
                style: TextStyle(
                  color: GearColors.status(line.status),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space1),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0x0FFFFFFF)),
                  ),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: pct / 100,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: colors,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpkeepTab extends ConsumerStatefulWidget {
  const _UpkeepTab();

  @override
  ConsumerState<_UpkeepTab> createState() => _UpkeepTabState();
}

class _UpkeepTabState extends ConsumerState<_UpkeepTab> {
  GearStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final upkeep = ref.watch(gearUpkeepProvider);
    Future<void> reload() => ref.refresh(gearUpkeepProvider.future);
    return upkeep.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _LoadError(onRetry: reload),
      data: (all) {
        final shown = _filter == null
            ? all
            : all.where((u) => u.status == _filter).toList();
        String title(GearStatus s) => switch (s) {
          GearStatus.overdue => l.gearStatusOverdue,
          GearStatus.soon => l.gearStatusSoon,
          GearStatus.ok => l.gearFilterOk,
        };
        return RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              KoooiTokens.space4,
              KoooiTokens.space3,
              KoooiTokens.space4,
              96,
            ),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final f in <GearStatus?>[null, ...GearStatus.values])
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: KoooiTokens.space2,
                        ),
                        child: ChoiceChip(
                          key: Key('filter-${f?.name ?? 'all'}'),
                          label: Text(f == null ? l.gearFilterAll : title(f)),
                          selected: _filter == f,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            color: _filter == f
                                ? GearColors.cyan
                                : GearColors.muted,
                          ),
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              if (all.isEmpty) ...[
                const SizedBox(height: KoooiTokens.space4),
                EmptyState(
                  title: l.gearUpkeepEmptyTitle,
                  bodyColor: GearColors.textSoft,
                  compact: true,
                  body: l.gearUpkeepEmptyBody,
                  picture: const Icon(
                    Icons.build_circle_outlined,
                    size: 56,
                    color: GearColors.cyan,
                  ),
                ),
              ],
              for (final s in GearStatus.values)
                if (shown.any((u) => u.status == s)) ...[
                  GearSectionLabel(
                    '${title(s).toUpperCase()} · ${shown.where((u) => u.status == s).length}',
                    color: s == GearStatus.ok
                        ? GearColors.muted
                        : GearColors.status(s),
                  ),
                  for (final u in shown.where((u) => u.status == s))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: KoooiTokens.space3,
                      ),
                      child: UpkeepCard(item: u),
                    ),
                ],
            ],
          ),
        );
      },
    );
  }
}

/// One upkeep task or reel line, with when it is due and the action.
class UpkeepCard extends ConsumerStatefulWidget {
  const UpkeepCard({super.key, required this.item});
  final UpkeepItem item;

  @override
  ConsumerState<UpkeepCard> createState() => _UpkeepCardState();
}

class _UpkeepCardState extends ConsumerState<UpkeepCard> {
  bool _busy = false;

  Future<void> _markDone() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final api = ref.read(gearApiProvider);
    if (api == null) return;
    setState(() => _busy = true);
    try {
      await api.markDone(widget.item.id);
      refreshGear(ref);
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l.gearSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final u = widget.item;
    final color = GearColors.status(u.status);
    final due = switch (u) {
      UpkeepItem(daysLeft: final d?) when d < 0 => l.gearOverdueDays(-d),
      UpkeepItem(sessionsLeft: final s?) when s <= 0 => l.gearTripsLeft(0),
      UpkeepItem(daysLeft: 0) => l.gearDueToday,
      UpkeepItem(daysLeft: final d?, sessionsLeft: final s?) =>
        s < d ? l.gearTripsLeft(s) : l.gearDueInDays(d),
      UpkeepItem(daysLeft: final d?) => l.gearDueInDays(d),
      UpkeepItem(sessionsLeft: final s?) => l.gearTripsLeft(s),
      _ => '',
    };
    final every = [
      if (u.intervalDays != null) l.gearEveryDaysText(u.intervalDays!),
      if (u.intervalSessions != null) l.gearEveryTripsText(u.intervalSessions!),
    ].join(' · ');
    final last = u.lastDoneAt == null
        ? l.gearNeverDone
        : '${l.gearLastDone(shortDate(context, u.lastDoneAt!))} · ${l.gearTripsDone(u.sessionsSince)}';
    return Container(
      key: Key('upkeepCard-${u.id}'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        KoooiTokens.space4,
        KoooiTokens.space3 + 2,
        KoooiTokens.space4,
        KoooiTokens.space3,
      ),
      decoration: BoxDecoration(
        color: GearColors.card,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd + 6),
        border: BorderDirectional(start: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u.isLine ? l.gearReplaceLine : (u.task ?? ''),
                      style: const TextStyle(
                        color: GearColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          gearIcon(u.category),
                          size: 14,
                          color: GearColors.faint,
                        ),
                        const SizedBox(width: KoooiTokens.space1),
                        Flexible(
                          child: Text(
                            u.gearName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: GearColors.faint,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (due.isNotEmpty)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: KoooiTokens.space2,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    due,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space2),
          Text(
            [if (every.isNotEmpty) every, last].join(' · '),
            style: const TextStyle(color: Color(0xFF8193AB), fontSize: 11),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                top: KoooiTokens.space2,
              ),
              child: OutlinedButton.icon(
                key: Key('done-${u.id}'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: GearColors.ok,
                  backgroundColor: GearColors.ok.withValues(alpha: 0.15),
                  side: BorderSide(color: GearColors.ok.withValues(alpha: 0.3)),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
                  ),
                ),
                onPressed: _busy
                    ? null
                    : u.isLine
                    ? () => showLineChangeSheet(
                        context,
                        gearItemId: u.gearItemId,
                        gearName: u.gearName,
                        current: ref
                            .read(gearListProvider)
                            .value
                            ?.where((g) => g.id == u.gearItemId)
                            .firstOrNull
                            ?.line,
                      )
                    : _markDone,
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(u.isLine ? l.gearChangedToday : l.gearMarkDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
