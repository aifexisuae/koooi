import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// A position from the phone, used only on the device and for one-off
/// lookups (district name, forecast). Never stored on the server.
typedef DevicePosition = ({double lat, double lng});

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

  /// Opens the phone's settings for this app (to allow location).
  Future<void> openSettings();
}

/// No location (tests, platforms without GPS).
class NoDeviceLocation implements DeviceLocation {
  const NoDeviceLocation();
  @override
  Future<DevicePosition> current() async =>
      throw const LocationException(LocationProblem.unavailable);
  @override
  Future<void> openSettings() async {}
}

class GeolocatorDeviceLocation implements DeviceLocation {
  const GeolocatorDeviceLocation();

  @override
  Future<DevicePosition> current() async {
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
      if (last != null) return (lat: last.latitude, lng: last.longitude);
      throw const LocationException(LocationProblem.unavailable);
    }
  }

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }
}
