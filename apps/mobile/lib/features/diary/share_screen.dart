import '../../app/palette.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import 'diary_data.dart';

/// Share preview (FR-07, doc 04 §4): sanitised card, "what becomes public",
/// map blurred to district, explicit publish. Nothing is published here.
class ShareScreen extends ConsumerWidget {
  const ShareScreen({super.key, required this.entryKey});
  final String entryKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final entry = ref
        .watch(diaryProvider)
        .where((e) => e.key == entryKey)
        .firstOrNull;
    // Sharing real catches waits for the public locality from the server.
    if (entry == null ||
        entry.speciesId == null ||
        entry.spotId == null ||
        entry.source == EntrySource.synced ||
        entry.source == EntrySource.waiting) {
      return Scaffold(
        appBar: AppBar(title: Text(l.shareTitle)),
        body: Center(child: Text(l.spotNotFound)),
      );
    }
    final species = SampleData.speciesById(entry.speciesId!);
    final district = SampleData.spotById(entry.spotId!).district.of(locale);
    final caption = l.shareCaption(
      species.common.of(locale),
      district,
      fmt.date(entry.caughtAt),
    );
    final messenger = ScaffoldMessenger.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.shareTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            color: KoooiTokens.colorWhite,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SamplePhoto(species: species),
                Padding(
                  padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SpeciesNames(species: species),
                      const SizedBox(height: KoooiTokens.space2),
                      Text('${fmt.date(entry.caughtAt)} · $district'),
                      const SizedBox(height: KoooiTokens.space3),
                      _BlurredMap(label: l.shareMapBlurred),
                      const SizedBox(height: KoooiTokens.space3),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          'Koooi',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: context.palette.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(l.shareWhatPublic),
          _Line(ok: true, text: l.sharePublicPhoto),
          _Line(ok: true, text: l.sharePublicDistrict(district)),
          _Line(ok: false, text: l.sharePrivateSpot),
          _Line(ok: false, text: l.sharePrivateNotes),
          const SizedBox(height: KoooiTokens.space6),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: caption));
              messenger.showSnackBar(
                SnackBar(content: Text(l.shareCaptionCopied)),
              );
            },
            icon: const Icon(Icons.copy),
            label: Text(l.shareCopyCaption),
          ),
          const SizedBox(height: KoooiTokens.space2),
          FilledButton.icon(
            onPressed: () => messenger.showSnackBar(
              SnackBar(content: Text(l.sharePublishPrototype)),
            ),
            icon: const Icon(Icons.public),
            label: Text(l.sharePublish),
          ),
        ],
      ),
    );
  }
}

class _BlurredMap extends StatelessWidget {
  const _BlurredMap({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    height: 72,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: RadialGradient(
        colors: [KoooiTokens.colorSun200, context.palette.aqua100],
      ),
      borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.blur_on, color: KoooiTokens.textMuted),
        const SizedBox(width: KoooiTokens.space2),
        Flexible(child: Text(label)),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.ok, required this.text});
  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: KoooiTokens.space2),
    child: Row(
      children: [
        Icon(
          ok ? Icons.check_circle_outline : Icons.lock_outline,
          color: ok ? KoooiTokens.success : context.palette.secondary,
        ),
        const SizedBox(width: KoooiTokens.space2),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
