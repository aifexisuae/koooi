import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';

String themeName(AppLocalizations l, String id) => switch (id) {
  'electric' => l.themeElectric,
  'indigo' => l.themeIndigo,
  'navy' => l.themeNavy,
  'premium' => l.themePremium,
  _ => l.themeOcean,
};

/// Device settings: language and colour theme. Both are saved on the device
/// only (nothing is sent to the server).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(themeIdProvider).value ?? koooiDefaultThemeId;
    final locale = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.settings),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(l.settingsColourTheme, style: text.titleMedium),
          const SizedBox(height: KoooiTokens.space1),
          Text(
            l.settingsColourThemeHint,
            style: text.bodyMedium?.copyWith(color: KoooiTokens.textMuted),
          ),
          const SizedBox(height: KoooiTokens.space3),
          RadioGroup<String>(
            groupValue: current,
            onChanged: (id) {
              if (id != null) ref.read(themeIdProvider.notifier).setTheme(id);
            },
            child: Column(
              children: [
                for (final id in koooiThemeIds)
                  _ThemeTile(
                    id: id,
                    name: themeName(l, id),
                    isDefault: id == koooiDefaultThemeId,
                    selected: id == current,
                    defaultTag: l.settingsDefaultTag,
                  ),
              ],
            ),
          ),
          const SizedBox(height: KoooiTokens.space4),
          GroupedList(
            children: [
              GroupedTile(
                key: const Key('settingsTodayCards'),
                icon: Icons.tune_rounded,
                tone: TileTone.blue,
                title: l.plannerTitle,
                subtitle: l.planCustomise,
                onTap: () => context.push('/today/cards'),
              ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space6),
          Text(l.language, style: text.titleMedium),
          const SizedBox(height: KoooiTokens.space2),
          RadioGroup<String>(
            groupValue: locale,
            onChanged: (code) {
              if (code == null) return;
              ref
                  .read(localeProvider.notifier)
                  .setLocale(
                    supportedLocales.firstWhere((x) => x.languageCode == code),
                  );
            },
            child: Column(
              children: [
                for (final (code, name) in [
                  ('ml', l.languageMalayalam),
                  ('en', l.languageEnglish),
                  ('hi', l.languageHindi),
                  ('ar', l.languageArabic),
                ])
                  RadioListTile<String>(
                    value: code,
                    title: Text(name, locale: Locale(code)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.id,
    required this.name,
    required this.isDefault,
    required this.selected,
    required this.defaultTag,
  });
  final String id;
  final String name;
  final bool isDefault;
  final bool selected;
  final String defaultTag;

  @override
  Widget build(BuildContext context) {
    final p = KoooiPalette.of(id);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: KoooiTokens.space2),
      child: Material(
        color: selected ? p.blue50 : KoooiTokens.colorWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
          side: BorderSide(
            color: selected ? p.blue700 : KoooiTokens.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: RadioListTile<String>(
          key: Key('theme-$id'),
          value: id,
          title: Text(name),
          subtitle: isDefault ? Text(defaultTag) : null,
          secondary: _Swatches(palette: p),
        ),
      ),
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches({required this.palette});
  final KoooiPalette palette;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in [palette.blue700, palette.aqua700, palette.accent])
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsetsDirectional.only(start: 4),
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(color: KoooiTokens.colorWhite, width: 2),
            ),
          ),
      ],
    ),
  );
}
