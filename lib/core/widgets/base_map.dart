import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../constants/app_constants.dart';
import '../core_providers.dart';
import '../utils/geo.dart';

/// Converts the domain coordinate to the map package's type. The only place
/// `GeoPoint` meets `LatLng`.
LatLng toLatLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

/// OpenStreetMap base map shared by the live and history screens.
///
/// Tiles are darkened in dark mode with flutter_map's tile builder instead of
/// a second tile provider, which keeps the app free of API keys.
class BaseMap extends ConsumerWidget {
  const BaseMap({
    required this.children,
    this.controller,
    this.initialCenter,
    this.initialZoom,
    this.onTap,
    this.initialFit,
    this.onMapReady,
    super.key,
  });

  final List<Widget> children;
  final MapController? controller;
  final GeoPoint? initialCenter;
  final double? initialZoom;

  /// Called with the tapped coordinate, e.g. to place a geofence point.
  final ValueChanged<GeoPoint>? onTap;

  /// Points to fit in view at start, instead of [initialCenter].
  final List<GeoPoint>? initialFit;

  /// Called once the map can be moved through [controller].
  final VoidCallback? onMapReady;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tileUrl = ref.watch(appConfigProvider.select((c) => c.tileUrl));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tap = onTap;
    final fit = initialFit;
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: toLatLng(initialCenter ?? AppConstants.defaultMapCenter),
        initialZoom: initialZoom ?? AppConstants.defaultMapZoom,
        initialCameraFit: fit != null && fit.length >= 2
            ? CameraFit.coordinates(
                coordinates: [for (final p in fit) toLatLng(p)],
                padding: const EdgeInsets.all(48),
                maxZoom: 17,
              )
            : null,
        onMapReady: onMapReady,
        onTap: tap == null
            ? null
            : (_, latLng) => tap(GeoPoint(latLng.latitude, latLng.longitude)),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        if (tileUrl.isNotEmpty)
          TileLayer(
            urlTemplate: tileUrl,
            userAgentPackageName: 'dev.fleettracker.app',
            tileBuilder: isDark ? darkModeTileBuilder : null,
          ),
        ...children,
        const SimpleAttributionWidget(source: Text('OpenStreetMap')),
      ],
    );
  }
}
