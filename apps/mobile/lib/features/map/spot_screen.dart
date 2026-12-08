import '../../app/palette.dart';

import 'package:material_ui/material_ui.dart';

import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/models.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../../ui/brand.dart';

/// Place details (FR-02/FR-03): access, source and verification date,
/// recent public catches, save privately, suggest a correction.
class SpotScreen extends StatefulWidget {
  const SpotScreen({super.key, required this.spotId});
  final String spotId;

  @override
  State<SpotScreen> createState() => _SpotScreenState();
}

class _SpotScreenState extends State<SpotScreen> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final spot = SampleData.spots
        .where((s) => s.id == widget.spotId)
        .firstOrNull;
    if (spot == null) {
      return Scaffold(
        appBar: AppBar(flexibleSpace: const HeroGradient()),
        body: Center(child: Text(l.spotNotFound)),
      );
    }
    final catches = spot.private
        ? const <Catch>[]
        : SampleData.catches.where((c) => c.spotId == spot.id).toList();
    final messenger = ScaffoldMessenger.of(context);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(spot.name.of(locale)),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  [spot.district.of(locale), l.water(spot.water)].join(' · '),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SampleBadge(),
            ],
          ),
          const SizedBox(height: KoooiTokens.space3),
          _Note(
            icon: spot.private ? Icons.lock_outline : Icons.public,
            text: spot.private ? l.spotPrivateNote : l.spotLocalityNote,
          ),
          SectionTitle(l.spotAccess),
          Text(spot.access.of(locale)),
          if (spot.shop) ...[
            const SizedBox(height: KoooiTokens.space2),
            Row(
              children: [
                const Icon(Icons.storefront_outlined, size: 20),
                const SizedBox(width: KoooiTokens.space2),
                Text(l.spotShopNearby),
              ],
            ),
          ],
          if (!spot.private) ...[
            const SizedBox(height: KoooiTokens.space2),
            Text(
              l.spotSource(l.sampleData, fmt.date(DateTime(2026, 11, 20))),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SectionTitle(l.spotRecentCatches),
            if (catches.isEmpty) Text(l.spotNoCatches),
            for (final c in catches)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: KoooiTokens.space2,
                ),
                child: _CatchRow(c: c),
              ),
          ],
          const SizedBox(height: KoooiTokens.space6),
          if (!spot.private)
            FilledButton.icon(
              onPressed: _saved
                  ? null
                  : () {
                      setState(() => _saved = true);
                      messenger.showSnackBar(
                        SnackBar(content: Text(l.spotSaved)),
                      );
                    },
              icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border),
              label: Text(_saved ? l.spotSaved : l.spotSave),
            ),
          const SizedBox(height: KoooiTokens.space2),
          OutlinedButton.icon(
            onPressed: () => messenger.showSnackBar(
              SnackBar(content: Text(l.correctionSent)),
            ),
            icon: const Icon(Icons.edit_location_alt_outlined),
            label: Text(l.spotSuggestCorrection),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
    decoration: BoxDecoration(
      color: context.palette.blue100,
      borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
    ),
    child: Row(
      children: [
        Icon(icon, color: context.palette.blue900),
        const SizedBox(width: KoooiTokens.space2),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _CatchRow extends StatelessWidget {
  const _CatchRow({required this.c});
  final Catch c;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final species = SampleData.speciesById(c.speciesId);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
        child: Row(
          children: [
            SpeciesAvatar(species: species),
            const SizedBox(width: KoooiTokens.space3),
            Expanded(child: SpeciesNames(species: species, dense: true)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(fmt.date(c.caughtAt)),
                if (c.weightKg != null) Text('${fmt.number(c.weightKg!)} kg'),
                if (c.released)
                  Text(
                    l.released,
                    style: const TextStyle(color: KoooiTokens.success),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
