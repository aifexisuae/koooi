import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/conditions_api.dart' show Spread;
import '../l10n/generated/app_localizations.dart';
import '../prototype/models.dart';
import '../prototype/moon.dart';

/// Locale-aware labels for prototype enums and values.
extension KoooiLabels on AppLocalizations {
  String habitat(Habitat h) => switch (h) {
    Habitat.freshwater => habitatFreshwater,
    Habitat.brackish => habitatBrackish,
    Habitat.marine => habitatMarine,
  };

  String water(WaterType w) => switch (w) {
    WaterType.backwater => waterBackwater,
    WaterType.river => waterRiver,
    WaterType.sea => waterSea,
    WaterType.reservoir => waterReservoir,
    WaterType.pond => waterPond,
  };

  /// Water type as the server names it (private spots, public places).
  String waterKey(String w) => switch (w) {
    'backwater' => waterBackwater,
    'river' => waterRiver,
    'sea' => waterSea,
    'reservoir' => waterReservoir,
    'lake' => waterLake,
    _ => waterPond,
  };

  String access(String a) => switch (a) {
    'permit' => accessPermit,
    'restricted' => accessRestricted,
    'closed' => accessClosed,
    _ => accessOpen,
  };

  /// WMO weather code as words.
  String weather(int code) => switch (code) {
    0 || 1 => weatherClear,
    2 => weatherPartlyCloudy,
    3 => weatherCloudy,
    45 || 48 => weatherFog,
    >= 51 && <= 57 => weatherDrizzle,
    >= 95 => weatherStorm,
    _ => weatherRainy,
  };

  String moon(MoonPhase p) => switch (p) {
    MoonPhase.newMoon => moonNew,
    MoonPhase.waxingCrescent => moonWaxingCrescent,
    MoonPhase.firstQuarter => moonFirstQuarter,
    MoonPhase.waxingGibbous => moonWaxingGibbous,
    MoonPhase.fullMoon => moonFull,
    MoonPhase.waningGibbous => moonWaningGibbous,
    MoonPhase.lastQuarter => moonLastQuarter,
    MoonPhase.waningCrescent => moonWaningCrescent,
  };
}

/// Formatting per locale (doc 04 §3): dates, times and numbers.
class Fmt {
  Fmt(BuildContext context)
    : _locale = Localizations.localeOf(context).toLanguageTag();
  final String _locale;

  // Western digits everywhere so dates, times and numbers match (NumberFormat
  // already uses them for Arabic); revisit in the native-speaker review.
  String _f(DateFormat f, DateTime d) => (f..useNativeDigits = false).format(d);

  String date(DateTime d) => _f(DateFormat.MMMd(_locale), d);
  String weekday(DateTime d) => _f(DateFormat.E(_locale), d);
  String dateLong(DateTime d) => _f(DateFormat.yMMMEd(_locale), d);
  String time(DateTime d) => _f(DateFormat.jm(_locale), d);
  String dateTime(DateTime d) => '${date(d)}, ${time(d)}';
  String number(num n, {int decimals = 1}) => NumberFormat.decimalPatternDigits(
    locale: _locale,
    decimalDigits: decimals,
    // Just under zero would otherwise read "-0".
  ).format(num.parse(n.toStringAsFixed(decimals)) == 0 ? 0 : n);

  /// A length from the server's millimetres: "74 cm", "40.5 cm".
  String lengthCm(int mm) =>
      '${number(mm / 10, decimals: mm % 10 == 0 ? 0 : 1)} cm';

  /// A weight from the server's grams: "2.5 kg", "0.05 kg".
  String weightKg(int g) =>
      '${number(g / 1000, decimals: g % 100 == 0
          ? 1
          : g % 10 == 0
          ? 2
          : 3)} kg';

  /// "0.6–1.6", or one number when the forecasts agree once rounded or there
  /// is only [v]. Lowest first; show it left to right in every language.
  /// A missing value is a dash without its [unit].
  String spread(double? v, Spread? s, {int decimals = 0, String unit = ''}) {
    if (v == null) return '–';
    final low = number(s?.low ?? v, decimals: decimals);
    final high = number(s?.high ?? v, decimals: decimals);
    return low == high ? '$high$unit' : '$low–$high$unit';
  }

  String percent(double f) => NumberFormat.percentPattern(_locale).format(f);
}

/// An icon for a WMO weather code.
IconData weatherIcon(int code) => switch (code) {
  0 || 1 => Icons.wb_sunny_outlined,
  2 => Icons.wb_cloudy_outlined,
  3 => Icons.cloud_outlined,
  45 || 48 => Icons.foggy,
  >= 95 => Icons.thunderstorm_outlined,
  >= 51 => Icons.water_drop_outlined,
  _ => Icons.cloud_outlined,
};
