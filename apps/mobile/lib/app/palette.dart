import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design/tokens.g.dart';
import 'providers.dart';

/// The colour theme in use (design/tokens themes). Users pick one in
/// Settings; widgets read it with `context.palette` so the whole app
/// switches at once.
@immutable
class KoooiPalette extends ThemeExtension<KoooiPalette> {
  const KoooiPalette({
    required this.id,
    required this.blue900,
    required this.blue700,
    required this.blue500,
    required this.blue100,
    required this.blue50,
    required this.aqua700,
    required this.aqua500,
    required this.aqua100,
    required this.accent,
    required this.accent100,
  });

  factory KoooiPalette.of(String id) {
    final c = koooiThemeColors[id] ?? koooiThemeColors[koooiDefaultThemeId]!;
    return KoooiPalette(
      id: koooiThemeColors.containsKey(id) ? id : koooiDefaultThemeId,
      blue900: c['blue-900']!,
      blue700: c['blue-700']!,
      blue500: c['blue-500']!,
      blue100: c['blue-100']!,
      blue50: c['blue-50']!,
      aqua700: c['aqua-700']!,
      aqua500: c['aqua-500']!,
      aqua100: c['aqua-100']!,
      accent: c['accent']!,
      accent100: c['accent-100']!,
    );
  }

  final String id;
  final Color blue900;
  final Color blue700;
  final Color blue500;
  final Color blue100;
  final Color blue50;
  final Color aqua700;
  final Color aqua500;
  final Color aqua100;
  final Color accent;
  final Color accent100;

  Color get primary => blue700;
  Color get secondary => aqua700;
  Color get surface => blue50;

  @override
  KoooiPalette copyWith() => this;

  @override
  KoooiPalette lerp(KoooiPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension KoooiPaletteContext on BuildContext {
  KoooiPalette get palette =>
      Theme.of(this).extension<KoooiPalette>() ??
      KoooiPalette.of(koooiDefaultThemeId);
}

/// Theme ids in display order, default first.
List<String> get koooiThemeIds => koooiThemeColors.keys.toList();

const _themeKey = 'colourTheme';

/// Colour theme; the default until the user picks one. Saved on the device.
final themeIdProvider = AsyncNotifierProvider<ThemeIdController, String>(
  ThemeIdController.new,
);

class ThemeIdController extends AsyncNotifier<String> {
  @override
  Future<String> build() async {
    final saved = await ref.read(localDbProvider).readSetting(_themeKey);
    return koooiThemeColors.containsKey(saved) ? saved! : koooiDefaultThemeId;
  }

  Future<void> setTheme(String id) async {
    if (!koooiThemeColors.containsKey(id)) return;
    state = AsyncData(id);
    await ref.read(localDbProvider).writeSetting(_themeKey, id);
  }
}
