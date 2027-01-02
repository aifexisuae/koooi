import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/diary_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import 'diary_data.dart';
import 'diary_screen.dart' show DiaryEntryCard;
import 'server_answer.dart';

/// Flag for personal records (F03); off until the owner turns it on.
const recordsFlag = 'diary.records';

/// The longest and heaviest of each fish. The server picks them, ties
/// included; the phone only shows and remembers the answer.
final recordsProvider =
    FutureProvider.autoDispose<ServerAnswer<List<FishRecords>>>(
      (ref) => askOrKept(
        ref,
        'records',
        ask: (api, locale) => api.myRecords(locale),
        parse: FishRecords.listFromJson,
      ),
    );

/// Personal records (F03) inside the Analytics tab. Each opens its catch.
class RecordsSection extends ConsumerWidget {
  const RecordsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final async = ref.watch(recordsProvider);
    final records = async.value?.value;
    final waiting = {
      for (final e in ref.watch(diaryProvider))
        if (e.source == EntrySource.waiting) ?e.speciesId,
    };
    return Column(
      key: const Key('records'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.recordsTitle),
        if (records == null && async.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (records == null)
          Row(
            children: [
              Expanded(child: Text(l.recordsFailed)),
              TextButton(
                onPressed: () => ref.invalidate(recordsProvider),
                child: Text(l.videoRetry),
              ),
            ],
          )
        else ...[
          if (async.value!.saved) Text(l.recordsSaved, style: small),
          if (records.isEmpty)
            Text(l.recordsEmpty)
          else
            Text(l.recordsOwn, style: small),
          for (final r in records)
            Card(
              margin: const EdgeInsetsDirectional.only(top: KoooiTokens.space2),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.all(
                        KoooiTokens.space1,
                      ),
                      child: Text(
                        r.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    if (waiting.contains(r.slug))
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: KoooiTokens.space1,
                        ),
                        child: Text(l.recordsWaiting, style: small),
                      ),
                    if (r.longest case final best?)
                      _RecordRow(
                        key: Key('longest-${r.slug}'),
                        label: l.collectionLongest,
                        value: fmt.lengthCm(best.value),
                        record: best,
                      ),
                    if (r.heaviest case final best?)
                      _RecordRow(
                        key: Key('heaviest-${r.slug}'),
                        label: l.collectionHeaviest,
                        value: fmt.weightKg(best.value),
                        record: best,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    super.key,
    required this.label,
    required this.value,
    required this.record,
  });
  final String label;
  final String value;
  final CatchRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _RecordSheet(title: '$label: $value', record: record),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: KoooiTokens.space1,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label),
                    Text(
                      Fmt(context).dateLong(record.caughtAt.toLocal()),
                      style: theme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: KoooiTokens.space2),
              Text(value, style: theme.titleMedium),
              const SizedBox(width: KoooiTokens.space1),
              const Icon(Icons.chevron_right, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// The catch behind a record, as the diary shows it.
class _RecordSheet extends ConsumerWidget {
  const _RecordSheet({required this.title, required this.record});
  final String title;
  final CatchRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entry = ref
        .watch(diaryProvider)
        .where((e) => e.serverId == record.catchId)
        .firstOrNull;
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('recordSheet'),
        padding: const EdgeInsetsDirectional.only(
          start: KoooiTokens.space4,
          end: KoooiTokens.space4,
          bottom: KoooiTokens.space6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: KoooiTokens.space2),
            if (entry == null)
              Text(l.recordsNotOnPhone)
            else
              DiaryEntryCard(entry: entry, canDelete: false),
          ],
        ),
      ),
    );
  }
}
