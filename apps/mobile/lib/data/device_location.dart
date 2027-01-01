import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'nav.dart';

/// A position from the phone, used only on the device and for one-off
/// lookups (district name, forecast). The exact position is never stored on
/// the server; a catch may carry its [roundedArea].
typedef DevicePosition = ({double lat, double lng});

/// [at] rounded to 0.1 degree (about 11 km): enough for a district, too
/// coarse to give a fishing spot away.
DevicePosition roundedArea(DevicePosition at) =>
    (lat: (at.lat * 10).round() / 10, lng: (at.lng * 10).round() / 10);

/// Why the phone's position isn't available.
enum LocationProblem { serviceOff, denied, deniedForever, unavailable }

class LocationException implements Exception {
  const LocationException(this.problem);
  final LocationProblem problem;
}

/// The outcome of one position read: a position or the reason there is none.
class DeviceFix {
  const DeviceFix.at(DevicePosition this.position) : problem = null;
  const DeviceFix.none(LocationProblem this.problem) : position = null;
  final DevicePosition? position;
  final LocationProblem? problem;
}

abstract class DeviceLocation {
  /// Current position, asking for permission the first time. Throws
  /// [LocationException] when location can't be read.
  Future<DevicePosition> current();

  /// Current position if it can be read without asking for anything; null
  /// otherwise. Never opens a permission dialog, so it is safe to call each
  /// time the app comes back to the foreground.
  Future<DevicePosition?> currentIfAllowed();

  /// Opens the phone's settings for this app (to allow location).
  Future<void> openSettings();

  /// Live high-accuracy positions while listened to (map, track
  /// recording). With [background], updates continue with the screen
  /// locked: [backgroundNotice] shows in a notification on Android, and
  /// iOS shows its blue location pill.
  Stream<NavFix> watch({bool background = false, String backgroundNotice = ''});
}

/// No location (tests, platforms without GPS).
class NoDeviceLocation implements DeviceLocation {
  const NoDeviceLocation();
  @override
  Future<DevicePosition> current() async =>
      throw const LocationException(LocationProblem.unavailable);
  @override
  Future<DevicePosition?> currentIfAllowed() async => null;
  @override
  Future<void> openSettings() async {}
  @override
  Stream<NavFix> watch({
    bool background = false,
    String backgroundNotice = '',
  }) => const Stream.empty();
}

class GeolocatorDeviceLocation implements DeviceLocation {
  const GeolocatorDeviceLocation();

  /// A last known position older than this is not "here": a boat or car has
  /// moved on, and its forecast would be for another place.
  static const maxLastKnownAge = Duration(minutes: 30);

  Future<void> _requireAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationProblem.serviceOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationProblem.deniedForever);
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      throw const LocationException(LocationProblem.denied);
    }
  }

  @override
  Future<DevicePosition> current() async {
    await _requireAccess();
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: defaultTargetPlatform == TargetPlatform.android
            // The plain Android location manager doesn't pop Google's
            // "improve location accuracy" dialog; district-level is enough.
            ? AndroidSettings(
                accuracy: LocationAccuracy.medium,
                forceLocationManager: true,
                timeLimit: const Duration(seconds: 15),
              )
            : const LocationSettings(
                accuracy: LocationAccuracy.medium,
                timeLimit: Duration(seconds: 15),
              ),
      );
      return (lat: p.latitude, lng: p.longitude);
    } on Exception {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null &&
          DateTime.now().difference(last.timestamp) <= maxLastKnownAge) {
        return (lat: last.latitude, lng: last.longitude);
      }
      throw const LocationException(LocationProblem.unavailable);
    }
  }

  @override
  Future<DevicePosition?> currentIfAllowed() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      return await current();
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Stream<NavFix> watch({
    bool background = false,
    String backgroundNotice = '',
  }) async* {
    // Permission only. Waiting for a first position here would give up after
    // 15 seconds, and GPS far from any mobile signal can need minutes.
    await _requireAccess();
    final settings = switch (defaultTargetPlatform) {
      TargetPlatform.android => AndroidSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
        intervalDuration: const Duration(seconds: 2),
        foregroundNotificationConfig: background
            ? ForegroundNotificationConfig(
                notificationTitle: 'Koooi',
                notificationText: backgroundNotice,
                setOngoing: true,
                enableWakeLock: true,
              )
            : null,
      ),
      TargetPlatform.iOS => AppleSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        activityType: ActivityType.otherNavigation,
        distanceFilter: 5,
        pauseLocationUpdatesAutomatically: false,
        allowBackgroundLocationUpdates: background,
        showBackgroundLocationIndicator: background,
      ),
      _ => const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    };
    yield* Geolocator.getPositionStream(locationSettings: settings).map(
      (p) => NavFix(
        lat: p.latitude,
        lng: p.longitude,
        at: p.timestamp,
        accuracyM: p.accuracy > 0 ? p.accuracy : null,
        speedMs: p.speed >= 0 && p.speedAccuracy >= 0 ? p.speed : null,
        // Course is only meaningful while moving (about 1 knot or more).
        courseDeg: p.heading >= 0 && p.speed > 0.5 ? p.heading : null,
        altitudeM: p.altitude,
      ),
    );
  }
}
