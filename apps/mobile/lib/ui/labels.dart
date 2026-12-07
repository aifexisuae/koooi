import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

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
  String dateLong(DateTime d) => _f(DateFormat.yMMMEd(_locale), d);
  String time(DateTime d) => _f(DateFormat.jm(_locale), d);
  String dateTime(DateTime d) => '${date(d)}, ${time(d)}';
  String number(num n, {int decimals = 1}) => NumberFormat.decimalPatternDigits(
    locale: _locale,
    decimalDigits: decimals,
  ).format(n);
  String percent(double f) => NumberFormat.percentPattern(_locale).format(f);
}
