import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import 'device_location.dart';
import 'home_place.dart';

/// Looks up what a position is called, so the forecast can say where it is
/// for (FR-04).
abstract class PlaceNamer {
  /// The town or area at a position in [language], or null at sea or when
  /// it can't be looked up.
  Future<String?> nameAt(double lat, double lng, String language);

  /// The town at a position, for the home location; null when it can't be
  /// looked up or there is no town there.
  Future<HomePlace?> townAt(double lat, double lng, String language);
}

/// No names (tests, platforms without a lookup).
class NoPlaceNamer implements PlaceNamer {
  const NoPlaceNamer();
  @override
  Future<String?> nameAt(double lat, double lng, String language) async => null;
  @override
  Future<HomePlace?> townAt(double lat, double lng, String language) async =>
      null;
}

/// The phone's own lookup: Apple's on iOS (AppDelegate.swift), the system
/// geocoder on Android (MainActivity.kt). No key and no cost.
class PhonePlaceNamer implements PlaceNamer {
  const PhonePlaceNamer();
  static const _channel = MethodChannel('koooi/place');

  @override
  Future<String?> nameAt(double lat, double lng, String language) async =>
      placeNameFrom(
        (await _parts(lat, lng, language)).take(3).toList(),
        separator: _separator(language),
      );

  @override
  Future<HomePlace?> townAt(double lat, double lng, String language) async =>
      homePlaceFrom(
        await _parts(lat, lng, language),
        lat,
        lng,
        separator: _separator(language),
      );

  /// Part of town, town, area, country and country code.
  Future<List<String?>> _parts(double lat, double lng, String language) async =>
      await _channel
          .invokeListMethod<String?>('nameAt', {
            'lat': lat,
            'lng': lng,
            'language': language,
          })
          .timeout(const Duration(seconds: 10)) ??
      const [];

  static String _separator(String language) => language == 'ar' ? '، ' : ', ';
}

/// The town from a phone lookup: the town (else its area) and country, never
/// the part of town, which would say too closely where someone lives.
HomePlace? homePlaceFrom(
  List<String?> parts,
  double lat,
  double lng, {
  String separator = ', ',
}) {
  if (parts.length < 5) return null;
  final [_, town, area, country, code] = parts
      .take(5)
      .map((p) => p?.trim() ?? '')
      .toList();
  final name = town.isNotEmpty ? town : area;
  if (name.isEmpty || code.length != 2) return null;
  return HomePlace(
    name: {name, if (country.isNotEmpty) country}.join(separator),
    countryCode: code.toUpperCase(),
    lat: aboutTown(lat),
    lng: aboutTown(lng),
  );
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
