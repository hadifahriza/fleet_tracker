import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/base_map.dart';
import '../controllers/live_fleet_controller.dart';
import 'vehicle_marker.dart';

/// Only this layer listens to the live stream, so a tick rebuilds the
/// markers and nothing else: tiles, camera and gestures are untouched (F1:
/// "markers update without reloading the map").
class VehicleMarkersLayer extends ConsumerWidget {
  const VehicleMarkersLayer({required this.onVehicleTap, super.key});

  final ValueChanged<String> onVehicleTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fleet = ref.watch(liveFleetProvider).value ?? const [];
    return MarkerLayer(
      markers: [
        for (final v in fleet)
          Marker(
            key: ValueKey(v.id),
            point: toLatLng(v.position.point),
            width: AppSpacing.minTouchTarget,
            height: AppSpacing.minTouchTarget,
            child: VehicleMarker(
              name: v.vehicle.name,
              status: v.status,
              headingDeg: v.position.headingDeg,
              onTap: () => onVehicleTap(v.id),
            ),
          ),
      ],
    );
  }
}
