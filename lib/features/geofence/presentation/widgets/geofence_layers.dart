import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/base_map.dart';
import '../../domain/entities/geofence.dart';
import '../controllers/geofence_editor_controller.dart';
import '../controllers/geofence_list_controller.dart';

/// Every saved zone, drawn under the vehicle markers on the live map.
class GeofenceZonesLayer extends ConsumerWidget {
  const GeofenceZonesLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(geofenceListProvider).value ?? const [];
    if (zones.isEmpty) return const SizedBox.shrink();
    return ZoneShapes(zones: zones);
  }
}

/// Draws [zones] as translucent shapes with a solid outline.
class ZoneShapes extends StatelessWidget {
  const ZoneShapes({required this.zones, this.emphasised = false, super.key});

  final List<Geofence> zones;

  /// Stronger fill, for the zone being edited.
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final fill = color.withValues(alpha: emphasised ? 0.25 : 0.12);
    final circles = zones.whereType<CircleGeofence>().toList();
    final polygons = zones.whereType<PolygonGeofence>().toList();
    return Stack(
      children: [
        if (polygons.isNotEmpty)
          PolygonLayer(
            polygons: [
              for (final z in polygons)
                Polygon(
                  points: [for (final v in z.vertices) toLatLng(v)],
                  color: fill,
                  borderColor: color,
                  borderStrokeWidth: 2,
                ),
            ],
          ),
        if (circles.isNotEmpty)
          CircleLayer(
            circles: [
              for (final z in circles)
                CircleMarker(
                  point: toLatLng(z.center),
                  radius: z.radiusMeters,
                  useRadiusInMeter: true,
                  color: fill,
                  borderColor: color,
                  borderStrokeWidth: 2,
                ),
            ],
          ),
      ],
    );
  }
}

/// The zone being drawn: its shape so far plus a handle on every point.
class DraftLayer extends StatelessWidget {
  const DraftLayer({required this.draft, super.key});

  final GeofenceDraft draft;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final handles = switch (draft.shape) {
      GeofenceShape.circle => [?draft.center],
      GeofenceShape.polygon => draft.vertices,
    };
    final zone = draft.toGeofence();
    return Stack(
      children: [
        if (zone != null)
          ZoneShapes(zones: [zone], emphasised: true)
        else if (draft.shape == GeofenceShape.polygon &&
            draft.vertices.length == 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [for (final v in draft.vertices) toLatLng(v)],
                color: scheme.primary,
                strokeWidth: 2,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (final p in handles)
              Marker(
                point: toLatLng(p),
                width: 14,
                height: 14,
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
