import 'package:material_ui/material_ui.dart';

/// Placeholder theme until design tokens v0 (S1-12) land.
/// Latin text uses the platform font; Malayalam, Devanagari (Hindi) and
/// Arabic fall back to bundled Noto fonts so shaping is consistent.
ThemeData buildTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0E5E6F)),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamilyFallback: [
        'NotoSansMalayalam',
        'NotoSansDevanagari',
        'NotoSansArabic',
      ],
    ),
  );
}
