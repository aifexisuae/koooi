import 'package:material_ui/material_ui.dart';

import '../design/tokens.g.dart';
import 'palette.dart';

/// Theme built from design tokens v1 (design/tokens/tokens.json, S1-12).
/// Latin text uses the platform font; Malayalam, Devanagari (Hindi) and
/// Arabic fall back to bundled Noto fonts so shaping is consistent.
/// Paddings use EdgeInsetsDirectional so Arabic mirrors correctly.
/// Bundled fonts for scripts the platform font may lack.
const scriptFallbacks = [
  'NotoSansMalayalam',
  'NotoSansDevanagari',
  'NotoSansArabic',
];

ThemeData buildTheme([String themeId = koooiDefaultThemeId]) {
  final p = KoooiPalette.of(themeId);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: p.primary,
        surface: KoooiTokens.background,
      ).copyWith(
        primary: p.primary,
        onPrimary: KoooiTokens.onPrimary,
        primaryContainer: p.blue100,
        onPrimaryContainer: p.blue900,
        secondary: p.secondary,
        onSecondary: KoooiTokens.colorWhite,
        secondaryContainer: p.aqua100,
        onSecondaryContainer: p.aqua700,
        tertiary: p.accent,
        tertiaryContainer: KoooiTokens.colorSun200,
        onTertiaryContainer: KoooiTokens.colorNeutral900,
        error: KoooiTokens.danger,
        onSurface: KoooiTokens.text,
        onSurfaceVariant: KoooiTokens.textMuted,
        outline: KoooiTokens.border,
        surfaceContainerLowest: KoooiTokens.colorWhite,
        surfaceContainerLow: p.surface,
        surfaceContainer: p.blue50,
        surfaceContainerHigh: KoooiTokens.colorNeutral100,
      );

  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: KoooiTokens.background,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );

  const radiusMd = BorderRadius.all(Radius.circular(KoooiTokens.radiusMd));
  const radiusLg = BorderRadius.all(Radius.circular(KoooiTokens.radiusLg));
  const minButton = Size(
    KoooiTokens.touchTargetMin,
    KoooiTokens.touchTargetMin,
  );

  return base.copyWith(
    extensions: [p],
    // Sizes first, then colours and script fallbacks so every style keeps
    // the Malayalam, Devanagari and Arabic fallbacks.
    textTheme: base.textTheme
        .copyWith(
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontSize: KoooiTokens.fontSizeXl,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontSize: KoooiTokens.fontSizeLg,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontSize: KoooiTokens.fontSizeMd,
            height: KoooiTokens.lineHeightNormal,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontSize: KoooiTokens.fontSizeSm,
            height: KoooiTokens.lineHeightNormal,
          ),
        )
        .apply(
          bodyColor: KoooiTokens.text,
          displayColor: KoooiTokens.text,
          fontFamilyFallback: scriptFallbacks,
        ),
    // Vibrant blue app bar (owner feedback, 7 Dec 2026).
    appBarTheme: AppBarTheme(
      backgroundColor: p.primary,
      foregroundColor: KoooiTokens.onPrimary,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radiusLg,
        side: BorderSide(color: KoooiTokens.colorNeutral100),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: minButton,
        shape: const RoundedRectangleBorder(borderRadius: radiusMd),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: minButton,
        shape: const RoundedRectangleBorder(borderRadius: radiusMd),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: minButton),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: KoooiTokens.onPrimary,
      unselectedLabelColor: p.blue100,
      indicatorColor: KoooiTokens.colorSun400,
      dividerColor: Colors.transparent,
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      side: const BorderSide(color: KoooiTokens.border),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: radiusMd),
      filled: true,
      fillColor: KoooiTokens.colorWhite,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: KoooiTokens.colorWhite,
      indicatorColor: p.blue100,
      height: 72,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: KoooiTokens.colorNeutral900,
    ),
    dividerTheme: const DividerThemeData(color: KoooiTokens.colorNeutral100),
  );
}
