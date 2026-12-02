import '../../../l10n/app_localizations.dart';
import '../domain/entities/geofence_event.dart';

/// "150 m" below 1 km, "2.5 km" above.
String formatRadius(AppLocalizations l10n, double meters) => meters < 1000
    ? l10n.distanceMeters(meters.round())
    : l10n.distanceKilometers(
        (meters / 1000).toStringAsFixed(meters % 1000 == 0 ? 0 : 1),
      );

/// "Truk 001 entered Depot" / "Truk 001 left Depot".
String describeGeofenceEvent(
  AppLocalizations l10n,
  GeofenceEvent event, {
  required String vehicleName,
  required String zoneName,
}) => event.transition == GeofenceTransition.enter
    ? l10n.geofenceEntered(vehicleName, zoneName)
    : l10n.geofenceExited(vehicleName, zoneName);
