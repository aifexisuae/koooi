import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/regulations_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// Fishing regulations. Null when the backend is not configured.
final regulationsApiProvider = Provider<RegulationsApi?>((ref) => null);

/// Every rule in the app language (the screen filters them). Empty while
/// the regulations.public flag is off, offline or without a backend.
final regulationsProvider = FutureProvider<List<Regulation>>((ref) async {
  final api = ref.watch(regulationsApiProvider);
  if (api == null) return const [];
  final locale = (await ref.watch(localeProvider.future)).languageCode;
  try {
    return await api.list(locale);
  } on Exception {
    return const [];
  }
});

/// Rules for where the phone is, for Today's banner: the phone's district
/// and the regions above it. With no position yet, every rule; outside the
/// known districts, none.
final regulationsHereProvider = FutureProvider<List<Regulation>>((ref) async {
  final api = ref.watch(regulationsApiProvider);
  if (api == null) return const [];
  final fix = await ref.watch(devicePositionProvider.future);
  final district = await ref.watch(locatedDistrictProvider.future);
  if (fix.position != null && district == null) return const [];
  final locale = (await ref.watch(localeProvider.future)).languageCode;
  try {
    return await api.list(locale, regionCode: district?.code);
  } on Exception {
    return const [];
  }
});

String regulationCategoryLabel(AppLocalizations l, String c) =>
    l.regulationCategory(c);

IconData _categoryIcon(String c) => switch (c) {
  'season' => Icons.event_busy_outlined,
  'size_limit' => Icons.straighten,
  'bag_limit' => Icons.shopping_basket_outlined,
  'gear_restriction' => Icons.block,
  'licence' => Icons.badge_outlined,
  _ => Icons.gavel_rounded,
};

/// Opens the regulations list from an app bar, once the flag is on.
class RegulationsButton extends ConsumerWidget {
  const RegulationsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!flagOn(ref, 'regulations.public')) return const SizedBox.shrink();
    return IconButton(
      key: const Key('openRegulations'),
      icon: const Icon(Icons.gavel_rounded),
      tooltip: AppLocalizations.of(context).regulationsTitle,
      onPressed: () => context.push('/regulations'),
    );
  }
}

/// Today's banner: rules that are new or a season in force here, until
/// the angler taps "Got it" on them.
class RegulationsBanner extends ConsumerWidget {
  const RegulationsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = [
      for (final r in ref.watch(regulationsHereProvider).value ?? const [])
        if (r.highlight) r,
    ];
    if (rules.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final season = rules.where((r) => r.category == 'season' && r.inForce);
    return Card(
      key: const Key('regulationsBanner'),
      color: KoooiTokens.colorSun100,
      child: InkWell(
        borderRadius: BorderRadius.circular(KoooiTokens.radiusXl),
        onTap: () => context.push('/regulations'),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.gavel_rounded, color: KoooiTokens.warning),
              const SizedBox(width: KoooiTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      season.isNotEmpty
                          ? l.regulationsInForceNow
                          : l.regulationsNew(rules.length),
                      style: theme.labelLarge?.copyWith(
                        color: KoooiTokens.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      (season.isNotEmpty ? season.first : rules.first).title,
                      style: theme.titleMedium,
                    ),
                    Text(l.regulationsSeeAll, style: theme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Browse rules by category and region; "Got it" marks one as seen.
class RegulationsScreen extends ConsumerStatefulWidget {
  const RegulationsScreen({super.key});

  @override
  ConsumerState<RegulationsScreen> createState() => _RegulationsScreenState();
}

class _RegulationsScreenState extends ConsumerState<RegulationsScreen> {
  String? _category;
  String? _region;
  final _seen = <String>{};

  Future<void> _ack(Regulation r) async {
    final api = ref.read(regulationsApiProvider);
    if (api == null) return;
    setState(() => _seen.add(r.id));
    try {
      await api.acknowledge(r.id);
      ref.invalidate(regulationsHereProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() => _seen.remove(r.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(regulationsProvider);
    final all = async.value ?? const <Regulation>[];
    final regions = {for (final r in all) r.regionCode: r.regionName};
    final shown = [
      for (final r in all)
        if ((_category == null || r.category == _category) &&
            (_region == null || r.regionCode == _region))
          _seen.contains(r.id) ? r.seen() : r,
    ];
    final signedIn = ref.watch(signedInUidProvider) != null;
    return Scaffold(
      appBar: AppBar(title: Text(l.regulationsTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(regulationsProvider.future),
        child: ListView(
          key: const Key('regulations'),
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          children: [
            Text(l.regulationsIntro),
            const SizedBox(height: KoooiTokens.space3),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final c in [null, ...regulationCategories])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: KoooiTokens.space2,
                      ),
                      child: ChoiceChip(
                        key: Key('regCat-${c ?? 'all'}'),
                        label: Text(
                          c == null
                              ? l.regulationsAll
                              : regulationCategoryLabel(l, c),
                        ),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ),
                ],
              ),
            ),
            if (regions.length > 1) ...[
              const SizedBox(height: KoooiTokens.space2),
              DropdownButton<String?>(
                key: const Key('regRegion'),
                value: _region,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l.regulationsAllRegions),
                  ),
                  for (final e in regions.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => setState(() => _region = v),
              ),
            ],
            const SizedBox(height: KoooiTokens.space3),
            if (async.isLoading && all.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (shown.isEmpty)
              Text(l.regulationsEmpty)
            else
              for (final r in shown)
                _RegulationCard(
                  r: r,
                  onAck: signedIn && !r.acknowledged ? () => _ack(r) : null,
                ),
            const SizedBox(height: KoooiTokens.space2),
            Text(
              l.regulationsDisclaimer,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _RegulationCard extends StatelessWidget {
  const _RegulationCard({required this.r, this.onAck});
  final Regulation r;
  final VoidCallback? onAck;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final dates = r.effectiveUntil == null
        ? l.regulationsFrom(fmt.date(r.effectiveFrom))
        : l.regulationsBetween(
            fmt.date(r.effectiveFrom),
            fmt.date(r.effectiveUntil!),
          );
    return Card(
      key: Key('regulation-${r.id}'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_categoryIcon(r.category), color: scheme.primary),
                const SizedBox(width: KoooiTokens.space2),
                Expanded(
                  child: Text(
                    regulationCategoryLabel(l, r.category),
                    style: theme.labelMedium,
                  ),
                ),
                if (r.inForce && r.category == 'season')
                  _Badge(
                    text: l.regulationsInForce,
                    color: scheme.errorContainer,
                  ),
              ],
            ),
            const SizedBox(height: KoooiTokens.space1),
            Text(r.title, style: theme.titleMedium),
            const SizedBox(height: KoooiTokens.space1),
            Wrap(
              spacing: KoooiTokens.space2,
              runSpacing: KoooiTokens.space1,
              children: [
                _Badge(
                  text: r.regionName,
                  color: scheme.surfaceContainerHighest,
                ),
                if (r.speciesName != null)
                  _Badge(
                    key: Key('species-${r.id}'),
                    text: r.speciesName!,
                    color: scheme.secondaryContainer,
                  ),
                _Badge(text: dates, color: scheme.surfaceContainerHighest),
                if (r.indicative)
                  _Badge(
                    text: l.regulationsIndicative,
                    color: KoooiTokens.colorSun200,
                  ),
              ],
            ),
            if (r.body.isNotEmpty) ...[
              const SizedBox(height: KoooiTokens.space2),
              MarkdownText(r.body),
            ],
            const SizedBox(height: KoooiTokens.space2),
            if (r.acknowledged)
              Row(
                key: Key('seen-${r.id}'),
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: KoooiTokens.success,
                    size: 18,
                  ),
                  const SizedBox(width: KoooiTokens.space1),
                  Text(l.regulationsSeen),
                ],
              )
            else if (onAck != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonal(
                  key: Key('ack-${r.id}'),
                  onPressed: onAck,
                  child: Text(l.regulationsGotIt),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({super.key, required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: KoooiTokens.space2,
      vertical: 2,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
    ),
    child: Text(text, style: Theme.of(context).textTheme.labelSmall),
  );
}

/// A small markdown renderer for curator text: paragraphs, "- " lists,
/// **bold** and _italic_. Everything else is shown as plain text.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.source, {super.key});
  final String source;

  static final _inline = RegExp(r'\*\*(.+?)\*\*|_(.+?)_');

  static List<InlineSpan> spans(String line) {
    final out = <InlineSpan>[];
    var at = 0;
    for (final m in _inline.allMatches(line)) {
      if (m.start > at) out.add(TextSpan(text: line.substring(at, m.start)));
      out.add(
        m.group(1) != null
            ? TextSpan(
                text: m.group(1),
                style: const TextStyle(fontWeight: FontWeight.w700),
              )
            : TextSpan(
                text: m.group(2),
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
      );
      at = m.end;
    }
    if (at < line.length) out.add(TextSpan(text: line.substring(at)));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final blocks = source.trim().split(RegExp(r'\n\s*\n'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final b in blocks)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: KoooiTokens.space2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in b.split('\n'))
                  if (line.trimLeft().startsWith('- '))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: KoooiTokens.space2,
                      ),
                      child: Text.rich(
                        TextSpan(
                          style: style,
                          children: [
                            const TextSpan(text: '• '),
                            ...spans(line.trimLeft().substring(2)),
                          ],
                        ),
                      ),
                    )
                  else
                    Text.rich(TextSpan(style: style, children: spans(line))),
              ],
            ),
          ),
      ],
    );
  }
}
