// Generated from design/tokens/tokens.json by scripts/build-tokens.mjs. Do not edit.
// ignore_for_file: constant_identifier_names

import 'dart:ui' show Color;

abstract final class KoooiTokens {
  static const colorBlue900 = Color(0xFF002E66);
  static const colorBlue700 = Color(0xFF0057B8);
  static const colorBlue500 = Color(0xFF2F80ED);
  static const colorBlue100 = Color(0xFFD6E6FA);
  static const colorBlue50 = Color(0xFFF2F7FD);
  static const colorAqua700 = Color(0xFF007C7C);
  static const colorAqua500 = Color(0xFF1FC7C7);
  static const colorAqua100 = Color(0xFFD2F4F4);
  static const colorCoral700 = Color(0xFFC42B1C);
  static const colorCoral500 = Color(0xFFFF6A3D);
  static const colorCoral100 = Color(0xFFFFE4DA);
  static const colorSun400 = Color(0xFFFFC233);
  static const colorSun200 = Color(0xFFFFE7A3);
  static const colorSun100 = Color(0xFFFFF5D6);
  static const colorLeaf500 = Color(0xFF2BB673);
  static const colorLeaf100 = Color(0xFFDDF6E8);
  static const colorNeutral900 = Color(0xFF0F1B33);
  static const colorNeutral700 = Color(0xFF3A4763);
  static const colorNeutral500 = Color(0xFF66728C);
  static const colorNeutral300 = Color(0xFFC2CBDD);
  static const colorNeutral100 = Color(0xFFEBF0F8);
  static const colorNeutral50 = Color(0xFFF4F7FC);
  static const colorWhite = Color(0xFFFFFFFF);
  static const colorSuccess700 = Color(0xFF12803F);
  static const colorWarning700 = Color(0xFF8F5300);
  static const colorDanger700 = Color(0xFFC42B1C);
  static const colorInfo700 = Color(0xFF0057B8);
  static const background = colorWhite;
  static const surface = colorBlue50;
  static const canvas = colorNeutral50;
  static const text = colorNeutral900;
  static const textMuted = colorNeutral700;
  static const primary = colorBlue700;
  static const onPrimary = colorWhite;
  static const secondary = colorAqua700;
  static const accent = colorSun400;
  static const border = colorNeutral300;
  static const focus = colorBlue700;
  static const success = colorSuccess700;
  static const warning = colorWarning700;
  static const danger = colorDanger700;
  static const info = colorInfo700;
  static const double space0 = 0;
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;
  static const double space10 = 40;
  static const double space12 = 48;
  static const double space16 = 64;
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusX2xl = 28;
  static const double radiusPill = 999;
  static const double fontSizeXs = 12;
  static const double fontSizeSm = 14;
  static const double fontSizeMd = 16;
  static const double fontSizeLg = 18;
  static const double fontSizeXl = 22;
  static const double fontSizeX2xl = 28;
  static const double fontSizeX3xl = 34;
  static const double lineHeightTight = 1.25;
  static const double lineHeightNormal = 1.5;
  static const double lineHeightScript = 1.7;
  static const double touchTargetMin = 48;
  static const motionFast = Duration(milliseconds: 120);
  static const motionNormal = Duration(milliseconds: 200);
  static const motionSlow = Duration(milliseconds: 320);
}

/// Colour themes users can pick in Settings; the first is the default.
const koooiDefaultThemeId = 'ocean';

const koooiThemeColors = <String, Map<String, Color>>{
  'ocean': {
    'blue-900': Color(0xFF002E66),
    'blue-700': Color(0xFF0057B8),
    'blue-500': Color(0xFF2F80ED),
    'blue-100': Color(0xFFD6E6FA),
    'blue-50': Color(0xFFF2F7FD),
    'aqua-700': Color(0xFF007C7C),
    'aqua-500': Color(0xFF1FC7C7),
    'aqua-100': Color(0xFFD2F4F4),
    'accent': Color(0xFFFFC233),
    'accent-100': Color(0xFFFFF1C7),
  },
  'electric': {
    'blue-900': Color(0xFF0B2A6F),
    'blue-700': Color(0xFF1A5CFF),
    'blue-500': Color(0xFF4D8BFF),
    'blue-100': Color(0xFFDCE8FF),
    'blue-50': Color(0xFFF3F7FF),
    'aqua-700': Color(0xFF00718A),
    'aqua-500': Color(0xFF12C2E9),
    'aqua-100': Color(0xFFD3F5FC),
    'accent': Color(0xFFFF6A3D),
    'accent-100': Color(0xFFFFE4DA),
  },
  'indigo': {
    'blue-900': Color(0xFF1B1F6B),
    'blue-700': Color(0xFF3A3FD8),
    'blue-500': Color(0xFF6A6FF0),
    'blue-100': Color(0xFFE0E1FC),
    'blue-50': Color(0xFFF5F5FF),
    'aqua-700': Color(0xFF006E9E),
    'aqua-500': Color(0xFF2EC5F0),
    'aqua-100': Color(0xFFD5F2FC),
    'accent': Color(0xFFFF4FA3),
    'accent-100': Color(0xFFFFE0EF),
  },
  'navy': {
    'blue-900': Color(0xFF061F4D),
    'blue-700': Color(0xFF0B3D91),
    'blue-500': Color(0xFF2F6FDB),
    'blue-100': Color(0xFFDCE6F7),
    'blue-50': Color(0xFFF4F7FC),
    'aqua-700': Color(0xFF006E9E),
    'aqua-500': Color(0xFF3FC1F2),
    'aqua-100': Color(0xFFDAF3FD),
    'accent': Color(0xFF7ED321),
    'accent-100': Color(0xFFECF8DC),
  },
  'premium': {
    'blue-900': Color(0xFF082B3A),
    'blue-700': Color(0xFF007F83),
    'blue-500': Color(0xFF1E9AA0),
    'blue-100': Color(0xFFD4ECEC),
    'blue-50': Color(0xFFF5F9FA),
    'aqua-700': Color(0xFF00756F),
    'aqua-500': Color(0xFF25C9B7),
    'aqua-100': Color(0xFFD5F5F1),
    'accent': Color(0xFFFFB547),
    'accent-100': Color(0xFFFFEBCB),
  },
};
