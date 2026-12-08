import 'package:material_ui/material_ui.dart';

import '../design/tokens.g.dart';

/// Theme built from design tokens v0 (design/tokens/tokens.json, S1-12).
/// Latin text uses the platform font; Malayalam, Devanagari (Hindi) and
/// Arabic fall back to bundled Noto fonts so shaping is consistent.
/// Paddings use EdgeInsetsDirectional so Arabic mirrors correctly.
/// Bundled fonts for scripts the platform font may lack.
const scriptFallbacks = [
  'NotoSansMalayalam',
  'NotoSansDevanagari',
  'NotoSansArabic',
];

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: KoooiTokens.primary,
        surface: KoooiTokens.background,
      ).copyWith(
        primary: KoooiTokens.primary,
        onPrimary: KoooiTokens.onPrimary,
        primaryContainer: KoooiTokens.colorTeal100,
        onPrimaryContainer: KoooiTokens.colorTeal900,
        secondary: KoooiTokens.secondary,
        onSecondary: KoooiTokens.colorWhite,
        secondaryContainer: KoooiTokens.colorSea100,
        onSecondaryContainer: KoooiTokens.colorSea700,
        tertiary: KoooiTokens.accent,
        tertiaryContainer: KoooiTokens.colorSand200,
        onTertiaryContainer: KoooiTokens.colorNeutral900,
        error: KoooiTokens.danger,
        onSurface: KoooiTokens.text,
        onSurfaceVariant: KoooiTokens.textMuted,
        outline: KoooiTokens.border,
        surfaceContainerLowest: KoooiTokens.colorWhite,
        surfaceContainerLow: KoooiTokens.surface,
        surfaceContainer: KoooiTokens.colorSand50,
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
    appBarTheme: const AppBarTheme(
      backgroundColor: KoooiTokens.background,
      foregroundColor: KoooiTokens.text,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    cardTheme: const CardThemeData(
      color: KoooiTokens.surface,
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
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      side: const BorderSide(color: KoooiTokens.border),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: radiusMd),
      filled: true,
      fillColor: KoooiTokens.colorWhite,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: KoooiTokens.surface,
      indicatorColor: KoooiTokens.colorTeal100,
      height: 72,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: KoooiTokens.primary,
      foregroundColor: KoooiTokens.onPrimary,
    ),
    dividerTheme: const DividerThemeData(color: KoooiTokens.colorNeutral100),
  );
}
