import '../../app/palette.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/diary_api.dart';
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
    // A synced catch shares through a server link; the server decides what
    // becomes public (species, day, size, district) and never the spot.
    if (entry != null && entry.source == EntrySource.synced) {
      return _RealShare(entry: entry);
    }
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

class _RealShare extends ConsumerStatefulWidget {
  const _RealShare({required this.entry});
  final DiaryEntry entry;
  @override
  ConsumerState<_RealShare> createState() => _RealShareState();
}

class _RealShareState extends ConsumerState<_RealShare> {
  String? _link;
  bool _busy = false;
  bool _posted = false;

  Future<String?> _serverId() async {
    final draft = await ref
        .read(localDbProvider)
        .draftById(widget.entry.draftId!);
    return draft?.serverId;
  }

  Future<void> _run(
    Future<void> Function(DiaryApi api, String id) action,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final api = ref.read(diaryApiProvider);
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    if (ref.read(webUrlProvider).isEmpty || api == null) {
      return say(l.shareNoWebsite);
    }
    setState(() => _busy = true);
    try {
      final id = await _serverId();
      if (id == null) return say(l.shareNeedsSync);
      await action(api, id);
    } on SharingOff {
      say(l.shareOff);
    } catch (_) {
      say(l.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() => _run((api, id) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final token = await api.shareCatch(id);
    final link = '${ref.read(webUrlProvider)}/$locale/c/$token';
    await Clipboard.setData(ClipboardData(text: link));
    if (mounted) setState(() => _link = link);
    messenger.showSnackBar(SnackBar(content: Text(l.shareLinkCopied)));
  });

  Future<void> _post() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final api = ref.read(diaryApiProvider);
    final locale = Localizations.localeOf(context).languageCode;
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    if (api == null) return say(l.errorGeneric);
    setState(() => _busy = true);
    try {
      final id = await _serverId();
      if (id == null) return say(l.shareNeedsSync);
      await api.publishCatch(id, locale);
      if (mounted) setState(() => _posted = true);
      say(l.communityPosted);
    } on CommunityOff {
      say(l.communityOff);
    } on DistrictNeeded {
      say(l.communityNeedsDistrict);
    } catch (_) {
      say(l.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() => _run((api, id) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    await api.unshareCatch(id);
    if (mounted) setState(() => _link = null);
    messenger.showSnackBar(SnackBar(content: Text(l.shareLinkStopped)));
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final e = widget.entry;
    final catalogue = ref.watch(speciesCatalogueProvider);
    final species = e.speciesId == null ? null : catalogue[e.speciesId];
    final name =
        species?.common.of(locale) ?? e.speciesName ?? l.unknownSpecies;
    return Scaffold(
      appBar: AppBar(title: Text(l.shareTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: KoooiTokens.space2),
                  Text(
                    [
                      fmt.date(e.caughtAt),
                      if (e.weightKg != null) '${fmt.number(e.weightKg!)} kg',
                      if (e.lengthCm != null) '${fmt.number(e.lengthCm!)} cm',
                    ].join(' · '),
                  ),
                  const SizedBox(height: KoooiTokens.space3),
                  _BlurredMap(label: l.shareMapBlurred),
                ],
              ),
            ),
          ),
          SectionTitle(l.shareWhatPublic),
          _Line(ok: true, text: l.sharePublicSpecies),
          _Line(ok: true, text: l.sharePublicDistrictAuto),
          _Line(ok: false, text: l.sharePrivateSpot),
          _Line(ok: false, text: l.sharePrivateNotes),
          if (_link != null) ...[
            const SizedBox(height: KoooiTokens.space3),
            SelectableText(_link!, key: const Key('shareLink')),
          ],
          const SizedBox(height: KoooiTokens.space6),
          FilledButton.icon(
            key: const Key('createLink'),
            onPressed: _busy ? null : _create,
            icon: const Icon(Icons.link),
            label: Text(l.shareCreateLink),
          ),
          if (_link != null) ...[
            const SizedBox(height: KoooiTokens.space2),
            OutlinedButton.icon(
              key: const Key('stopLink'),
              onPressed: _busy ? null : _stop,
              icon: const Icon(Icons.link_off),
              label: Text(l.shareStopLink),
            ),
          ],
          if (flagOn(ref, 'community.posts')) ...[
            const SizedBox(height: KoooiTokens.space2),
            OutlinedButton.icon(
              key: const Key('postCommunity'),
              onPressed: _busy || _posted ? null : _post,
              icon: const Icon(Icons.forum_outlined),
              label: Text(_posted ? l.communityPosted : l.communityPost),
            ),
          ],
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
