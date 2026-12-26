import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';

/// The cards of the planner home that each person can hide and reorder
/// (owner, 26 Dec 2026), in their default order. The tide picture, safety
/// notices, the official warnings link and fishing rules are not here on
/// purpose: they always show.
enum TodayCard { window, days, hours, trip, outlook, forecast, moon, spots }

/// The order of the cards and which are hidden. Saved on the phone only.
class TodayLayout {
  const TodayLayout(this.order, [this.hidden = const {}]);

  /// Reads "days,-moon,…", where a minus means hidden. Names this version
  /// does not know are skipped, and cards it does not mention (added later)
  /// show in their default place.
  factory TodayLayout.parse(String? saved) {
    final order = <TodayCard>[];
    final hidden = <TodayCard>{};
    for (final part in (saved ?? '').split(',')) {
      final off = part.startsWith('-');
      final card = TodayCard.values.asNameMap()[off ? part.substring(1) : part];
      if (card == null || order.contains(card)) continue;
      order.add(card);
      if (off) hidden.add(card);
    }
    for (final card in TodayCard.values) {
      if (order.contains(card)) continue;
      // After the card that comes before it by default.
      final before = card.index == 0
          ? -1
          : order.indexOf(TodayCard.values[card.index - 1]);
      order.insert(before + 1, card);
    }
    return TodayLayout(order, hidden);
  }

  final List<TodayCard> order;
  final Set<TodayCard> hidden;

  List<TodayCard> get visible => [
    for (final c in order)
      if (!hidden.contains(c)) c,
  ];

  bool get isDefault =>
      hidden.isEmpty &&
      order.indexed.every((e) => TodayCard.values[e.$1] == e.$2);

  String encode() =>
      [for (final c in order) '${hidden.contains(c) ? '-' : ''}${c.name}']
          .join(',');
}

const _key = 'today_cards';

final todayLayoutProvider =
    AsyncNotifierProvider<TodayLayoutController, TodayLayout>(
      TodayLayoutController.new,
    );

class TodayLayoutController extends AsyncNotifier<TodayLayout> {
  @override
  Future<TodayLayout> build() async =>
      TodayLayout.parse(await ref.read(localDbProvider).readSetting(_key));

  Future<void> _save(TodayLayout next) async {
    state = AsyncData(next);
    await ref.read(localDbProvider).writeSetting(_key, next.encode());
  }

  Future<void> show(TodayCard card, bool on) async {
    final now = await future;
    await _save(
      TodayLayout(now.order, {
        for (final c in now.hidden)
          if (c != card) c,
        if (!on) card,
      }),
    );
  }

  Future<void> move(int from, int to) async {
    final now = await future;
    final order = [...now.order];
    order.insert(to, order.removeAt(from));
    await _save(TodayLayout(order, now.hidden));
  }

  Future<void> reset() => _save(const TodayLayout(TodayCard.values));
}

(IconData, TileTone, String) _about(
  AppLocalizations l,
  TodayCard card,
) => switch (card) {
  TodayCard.window => (
    Icons.phishing_rounded,
    TileTone.leaf,
    l.nextWindowTitle,
  ),
  TodayCard.days => (
    Icons.calendar_month_rounded,
    TileTone.blue,
    l.planCardDays,
  ),
  TodayCard.hours => (Icons.show_chart_rounded, TileTone.aqua, l.hourlyTitle),
  TodayCard.trip => (Icons.checklist_rounded, TileTone.sun, l.planCardTrip),
  TodayCard.outlook => (Icons.today_rounded, TileTone.blue, l.planCardOutlook),
  TodayCard.forecast => (Icons.air, TileTone.aqua, l.planCardForecast),
  TodayCard.moon => (Icons.nightlight_round, TileTone.slate, l.moonCardTitle),
  TodayCard.spots => (Icons.lock_outline, TileTone.coral, l.savedSpots),
};

/// Opens [TodayCardsScreen]; the last thing on the planner home.
class CustomiseTodayButton extends StatelessWidget {
  const CustomiseTodayButton({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton.icon(
      key: const Key('customiseToday'),
      icon: const Icon(Icons.tune_rounded),
      label: Text(AppLocalizations.of(context).planCustomise),
      onPressed: () => context.push('/today/cards'),
    ),
  );
}

/// Choose which cards show on the planner home, and in what order.
class TodayCardsScreen extends ConsumerWidget {
  const TodayCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final layout = ref.watch(todayLayoutProvider).value;
    final edit = ref.read(todayLayoutProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.planCustomise),
      ),
      body: layout == null
          ? const SizedBox.shrink()
          : ReorderableListView(
              padding: const EdgeInsets.all(KoooiTokens.space4),
              buildDefaultDragHandles: false,
              onReorderItem: edit.move,
              header: Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: KoooiTokens.space3,
                ),
                child: Text(
                  l.planCustomiseNote,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: KoooiTokens.textMuted),
                ),
              ),
              footer: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: KoooiTokens.space3,
                ),
                child: Center(
                  child: TextButton.icon(
                    key: const Key('resetTodayCards'),
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: Text(l.planCustomiseReset),
                    onPressed: layout.isDefault ? null : edit.reset,
                  ),
                ),
              ),
              children: [
                for (final (i, card) in layout.order.indexed)
                  _CardRow(
                    key: ValueKey(card),
                    index: i,
                    card: card,
                    on: !layout.hidden.contains(card),
                    onChanged: (on) => edit.show(card, on),
                  ),
              ],
            ),
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({
    super.key,
    required this.index,
    required this.card,
    required this.on,
    required this.onChanged,
  });
  final int index;
  final TodayCard card;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final (icon, tone, name) = _about(AppLocalizations.of(context), card);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: KoooiTokens.space2),
      child: Card(
        child: Row(
          children: [
            Expanded(
              child: SwitchListTile(
                key: Key('todayCard-${card.name}'),
                contentPadding: const EdgeInsetsDirectional.only(
                  start: KoooiTokens.space3,
                ),
                secondary: ToneTile(icon, tone, size: 36),
                title: Text(name),
                value: on,
                onChanged: onChanged,
              ),
            ),
            // Screen readers get "move up" and "move down" on the row.
            ReorderableDragStartListener(
              index: index,
              child: const ExcludeSemantics(
                child: Padding(
                  padding: EdgeInsetsDirectional.all(KoooiTokens.space3),
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: KoooiTokens.textMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
