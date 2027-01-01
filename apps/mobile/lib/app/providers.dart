import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env.dart';
import '../data/local_db.dart';

/// Overridden in main() and in tests.
final localDbProvider = Provider<LocalDb>(
  (ref) => throw UnimplementedError('localDbProvider must be overridden'),
);

/// Launch languages first. Arabic is right-to-left; Flutter mirrors the
/// layout automatically from the locale.
const supportedLocales = [
  Locale('ml'),
  Locale('en'),
  Locale('hi'),
  Locale('ar'),
];
const _localeKey = 'locale';

/// Malayalam by default on first launch; the choice persists on the device.
final localeProvider = AsyncNotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    final saved = await ref.read(localDbProvider).readSetting(_localeKey);
    return supportedLocales.firstWhere(
      (l) => l.languageCode == saved,
      orElse: () => supportedLocales.first,
    );
  }

  Future<void> setLocale(Locale locale) async {
    state = AsyncData(locale);
    await ref
        .read(localDbProvider)
        .writeSetting(_localeKey, locale.languageCode);
  }
}

/// Current time; overridden in tests so screens render deterministically.
final nowProvider = Provider<DateTime>((ref) => DateTime.now());

/// The phone's time zone offset (e.g. +4:00 in the UAE, +5:30 in India).
/// Sun, moon and feeding-window times are shown in it. Overridden in tests.
final phoneUtcOffsetProvider = Provider<Duration>(
  (ref) => DateTime.now().timeZoneOffset,
);

/// [now] on the phone's clock as the wall-clock time at a place whose time
/// zone is [place]: the forecast's tides and hours are in that zone.
DateTime wallClockAt(DateTime now, Duration phone, Duration place) {
  if (place == phone) return now;
  // Shifted as UTC fields, so the phone's daylight saving can't interfere.
  final w = DateTime.utc(
    now.year,
    now.month,
    now.day,
    now.hour,
    now.minute,
    now.second,
  ).add(place - phone);
  return DateTime(w.year, w.month, w.day, w.hour, w.minute, w.second);
}

/// Prototype mode (sample data, device-only drafts). Overridable in tests.
final prototypeModeProvider = Provider<bool>((ref) => Env.prototypeMode);
