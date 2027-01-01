import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import 'device_location.dart';

/// Looks up what a position is called, so the forecast can say where it is
/// for (FR-04).
abstract class PlaceNamer {
  /// The town or area at a position in [language], or null at sea or when
  /// it can't be looked up.
  Future<String?> nameAt(double lat, double lng, String language);
}

/// No names (tests, platforms without a lookup).
class NoPlaceNamer implements PlaceNamer {
  const NoPlaceNamer();
  @override
  Future<String?> nameAt(double lat, double lng, String language) async => null;
}

/// The phone's own lookup: Apple's on iOS (AppDelegate.swift), the system
/// geocoder on Android (MainActivity.kt). No key and no cost.
class PhonePlaceNamer implements PlaceNamer {
  const PhonePlaceNamer();
  static const _channel = MethodChannel('koooi/place');

  @override
  Future<String?> nameAt(double lat, double lng, String language) async {
    final parts = await _channel
        .invokeListMethod<String?>('nameAt', {
          'lat': lat,
          'lng': lng,
          'language': language,
        })
        .timeout(const Duration(seconds: 10));
    return placeNameFrom(
      parts ?? const [],
      separator: language == 'ar' ? '، ' : ', ',
    );
  }
}

/// The first two different names from smallest to largest area, such as
/// "Al Bateen, Abu Dhabi"; null without any.
String? placeNameFrom(List<String?> parts, {String separator = ', '}) {
  final names = <String>{
    for (final p in parts)
      if (p != null && p.trim().isNotEmpty && !_sector.hasMatch(p.trim()))
        p.trim(),
  };
  return names.isEmpty ? null : names.take(2).join(separator);
}

/// Apple names parts of Dubai just "Sector" (Arabic: "9 القطاع"), which tells
/// no one where they are. A numbered one such as Noida's "Sector 21" stays.
final _sector = RegExp(
  r'^(sector|सेक्टर|സെക്ടർ|\d*\s*القطاع)$',
  caseSensitive: false,
);

/// Overridden in main() with [PhonePlaceNamer].
final placeNamerProvider = Provider<PlaceNamer>((ref) => const NoPlaceNamer());

/// The name of a position, or null. Only the position to about 1 km leaves
/// the app, never the exact one.
final placeNameProvider = FutureProvider.autoDispose
    .family<String?, DevicePosition>((ref, at) async {
      final language = (await ref.watch(localeProvider.future)).languageCode;
      try {
        return await ref
            .watch(placeNamerProvider)
            .nameAt(_about1km(at.lat), _about1km(at.lng), language);
      } on Exception {
        return null;
      }
    });

double _about1km(double degrees) => (degrees * 100).round() / 100;
