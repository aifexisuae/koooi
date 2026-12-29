import '../data/catch_photos.dart';
import '../app/palette.dart';

import 'package:material_ui/material_ui.dart';

import '../core/env.dart';
import '../design/tokens.g.dart';
import '../l10n/generated/app_localizations.dart';
import '../prototype/models.dart';

/// Small tag that marks sample content in the prototype.
class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Env.prototypeMode) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space2,
        vertical: KoooiTokens.space1 / 2,
      ),
      decoration: BoxDecoration(
        color: KoooiTokens.colorSun200,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
      ),
      child: Text(
        l.sampleData,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: KoooiTokens.colorNeutral900),
      ),
    );
  }
}

/// Full-width notice shown at the top of prototype screens.
class PrototypeBanner extends StatelessWidget {
  const PrototypeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Env.prototypeMode) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space3),
      decoration: BoxDecoration(
        color: context.palette.blue50,
        borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
        border: Border.all(color: KoooiTokens.colorSun200),
      ),
      child: Row(
        children: [
          const Icon(Icons.science_outlined, color: KoooiTokens.textMuted),
          const SizedBox(width: KoooiTokens.space2),
          Expanded(child: Text(l.prototypeNotice)),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      top: KoooiTokens.space6,
      bottom: KoooiTokens.space2,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Placeholder photo tile for a species until curated photos exist.
class SpeciesAvatar extends StatelessWidget {
  const SpeciesAvatar({super.key, required this.species, this.size = 48});
  final Species species;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: species.colour,
      borderRadius: BorderRadius.circular(KoooiTokens.radiusMd),
    ),
    child: Icon(Icons.set_meal, color: Colors.white, size: size * 0.55),
  );
}

/// Species name block: local name, Malayalam name and scientific name.
class SpeciesNames extends StatelessWidget {
  const SpeciesNames({super.key, required this.species, this.dense = false});
  final Species species;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context).textTheme;
    final primary = species.common.of(locale);
    final showMl = locale.languageCode != 'ml';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(primary, style: dense ? theme.titleSmall : theme.titleMedium),
        Text(
          [
            if (showMl) species.malayalam,
            if (!showMl) species.common.en,
            species.scientific,
          ].join(' · '),
          style: theme.bodySmall?.copyWith(
            color: KoooiTokens.textMuted,
            fontStyle: FontStyle.normal,
          ),
        ),
      ],
    );
  }
}

/// The angler's own photo, from the copy kept on the phone.
class LocalPhoto extends StatelessWidget {
  const LocalPhoto({super.key, required this.path, this.size});
  final String path;

  /// Square thumbnail of this size; null shows a wide photo.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: context.palette.aqua700,
      alignment: Alignment.center,
      child: Icon(
        Icons.set_meal,
        size: (size ?? 96) / 2,
        color: Colors.white70,
      ),
    );
    final image = Image.file(
      photoFile(path),
      fit: BoxFit.cover,
      cacheWidth: size == null ? 1200 : (size! * 3).round(),
      errorBuilder: (_, _, _) => fallback,
    );
    final radius = BorderRadius.circular(
      size == null ? KoooiTokens.radiusLg : KoooiTokens.radiusMd,
    );
    return ClipRRect(
      borderRadius: radius,
      child: size == null
          ? AspectRatio(aspectRatio: 4 / 3, child: image)
          : SizedBox.square(dimension: size, child: image),
    );
  }
}

/// Stand-in for the angler's photo in the prototype.
class SamplePhoto extends StatelessWidget {
  const SamplePhoto({super.key, required this.species, this.icon = 96});
  final Species species;
  final double icon;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [species.colour, context.palette.aqua700],
          ),
          borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
        ),
        child: Icon(Icons.set_meal, size: icon, color: Colors.white70),
      ),
    );
  }
}
