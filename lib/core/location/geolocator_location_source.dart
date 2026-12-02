import 'package:geolocator/geolocator.dart';

import '../utils/geo.dart';

/// The only file in the app that talks to `geolocator`. Kept in core so the
/// tracking data layer (and later the driver mode) can share one wrapper.
class GeolocatorLocationSource {
  const GeolocatorLocationSource();

  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  /// Shows the OS prompt. Only called after the app has shown its own
  /// explanation (see `LocationRationaleDialog`).
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<GeoPoint> currentPosition() async {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return GeoPoint(p.latitude, p.longitude);
  }
}
