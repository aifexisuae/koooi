import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../design/tokens.g.dart';
import 'palette.dart';

/// Theme built from design tokens v1 (design/tokens/tokens.json, S1-12).
/// Latin text uses bundled Noto Sans (doc 04); Malayalam, Devanagari (Hindi)
/// and Arabic fall back to bundled Noto fonts so shaping is consistent.
/// Paddings use EdgeInsetsDirectional so Arabic mirrors correctly.
/// Bundled fonts for scripts the platform font may lack.
const latinFont = 'NotoSans';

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
        outlineVariant: KoooiTokens.colorNeutral100,
        surfaceContainerLowest: KoooiTokens.colorWhite,
        surfaceContainerLow: p.surface,
        surfaceContainer: p.blue50,
        surfaceContainerHigh: KoooiTokens.colorNeutral100,
      );

  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: latinFont,
    fontFamilyFallback: scriptFallbacks,
    scaffoldBackgroundColor: KoooiTokens.canvas,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );

  const radiusLg = BorderRadius.all(Radius.circular(KoooiTokens.radiusLg));
  const radiusXl = BorderRadius.all(Radius.circular(KoooiTokens.radiusXl));
  const minButton = Size(KoooiTokens.touchTargetMin, 52);
  const buttonText = TextStyle(
    fontFamily: latinFont,
    fontFamilyFallback: scriptFallbacks,
    fontSize: KoooiTokens.fontSizeMd,
    fontWeight: FontWeight.w700,
  );
  OutlineInputBorder field(Color c, [double w = 1.5]) => OutlineInputBorder(
    borderRadius: radiusLg,
    borderSide: BorderSide(color: c, width: w),
  );

  return base.copyWith(
    extensions: [p],
    // Display and title styles are heavier and tighter; body text keeps the
    // normal line height so Malayalam and Hindi do not clip.
    textTheme: base.textTheme
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontSize: KoooiTokens.fontSizeX2xl,
            fontWeight: FontWeight.w800,
            height: KoooiTokens.lineHeightTight,
            letterSpacing: -0.5,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: KoooiTokens.lineHeightTight,
            letterSpacing: -0.3,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontSize: KoooiTokens.fontSizeMd,
            height: KoooiTokens.lineHeightNormal,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontSize: KoooiTokens.fontSizeSm,
            height: KoooiTokens.lineHeightNormal,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            height: KoooiTokens.lineHeightNormal,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          labelSmall: base.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        )
        .apply(
          bodyColor: KoooiTokens.text,
          displayColor: KoooiTokens.text,
          fontFamily: latinFont,
          fontFamilyFallback: scriptFallbacks,
        ),
    // Vibrant blue app bar (owner feedback, 7 Dec 2026). Screens with a
    // hero header (KoooiHeroScaffold) draw their own gradient instead.
    appBarTheme: AppBarTheme(
      // White status bar icons on the blue bar.
      systemOverlayStyle: SystemUiOverlayStyle.light,
      backgroundColor: p.primary,
      foregroundColor: KoooiTokens.onPrimary,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      titleTextStyle: const TextStyle(
        fontFamily: latinFont,
        fontFamilyFallback: scriptFallbacks,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: KoooiTokens.onPrimary,
      ),
    ),
    // White cards with a soft shadow on the canvas, instead of outlined
    // tinted boxes.
    cardTheme: const CardThemeData(
      color: KoooiTokens.colorWhite,
      surfaceTintColor: Colors.transparent,
      shadowColor: Color(0x330F1B33),
      elevation: 1.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radiusXl),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: minButton,
        textStyle: buttonText,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
        shape: const RoundedRectangleBorder(borderRadius: radiusLg),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: minButton,
        textStyle: buttonText,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
        side: const BorderSide(color: KoooiTokens.border, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: radiusLg),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(
          KoooiTokens.touchTargetMin,
          KoooiTokens.touchTargetMin,
        ),
        textStyle: buttonText,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: KoooiTokens.onPrimary,
      unselectedLabelColor: p.blue100,
      indicatorColor: KoooiTokens.colorSun400,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(
        fontFamily: latinFont,
        fontFamilyFallback: scriptFallbacks,
        fontWeight: FontWeight.w700,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      side: const BorderSide(color: KoooiTokens.colorNeutral100),
      backgroundColor: KoooiTokens.colorWhite,
      labelStyle: const TextStyle(
        fontFamily: latinFont,
        fontFamilyFallback: scriptFallbacks,
        color: KoooiTokens.text,
        fontWeight: FontWeight.w600,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: KoooiTokens.colorWhite,
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space4,
        vertical: KoooiTokens.space4,
      ),
      border: field(KoooiTokens.border),
      enabledBorder: field(KoooiTokens.border),
      focusedBorder: field(p.primary, 2),
      errorBorder: field(KoooiTokens.danger),
      focusedErrorBorder: field(KoooiTokens.danger, 2),
      floatingLabelStyle: TextStyle(
        fontFamily: latinFont,
        fontFamilyFallback: scriptFallbacks,
        color: p.primary,
        fontWeight: FontWeight.w600,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space4,
      ),
      titleTextStyle: TextStyle(
        fontFamily: latinFont,
        fontFamilyFallback: scriptFallbacks,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: KoooiTokens.text,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: KoooiTokens.colorWhite,
      surfaceTintColor: Colors.transparent,
      shadowColor: const Color(0x330F1B33),
      elevation: 3,
      indicatorColor: p.blue100,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: latinFont,
          fontFamilyFallback: scriptFallbacks,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? p.primary
              : KoooiTokens.textMuted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? p.primary
              : KoooiTokens.textMuted,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: KoooiTokens.colorNeutral900,
      elevation: 3,
      shape: const RoundedRectangleBorder(borderRadius: radiusXl),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radiusLg),
    ),
    dividerTheme: const DividerThemeData(color: KoooiTokens.colorNeutral100),
  );
}
