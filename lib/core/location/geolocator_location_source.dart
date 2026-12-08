import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../utils/geo.dart';

/// The only file in the app that calls `geolocator`. Kept in core so the
/// tracking and driver data layers share one wrapper.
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

  /// Continuous fixes for driver mode, configured to keep running in the
  /// background (ADR-004): an Android foreground service with a persistent
  /// notification ([notificationTitle]/[notificationText]), and background
  /// updates with the blue status-bar indicator on iOS. Thinning happens in
  /// the domain (`ThinDeviceFixes`), so the platform delivers every fix.
  Stream<Position> positionStream({
    required String notificationTitle,
    required String notificationText,
  }) {
    final LocationSettings settings = switch (defaultTargetPlatform) {
      TargetPlatform.android => AndroidSettings(
        intervalDuration: const Duration(seconds: 1),
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: notificationTitle,
          notificationText: notificationText,
          notificationChannelName: notificationTitle,
          enableWakeLock: true,
          setOngoing: true,
        ),
      ),
      TargetPlatform.iOS || TargetPlatform.macOS => AppleSettings(
        activityType: ActivityType.automotiveNavigation,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        allowBackgroundLocationUpdates: true,
      ),
      _ => const LocationSettings(),
    };
    return Geolocator.getPositionStream(locationSettings: settings);
  }
}
