import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/base_map.dart';
import '../controllers/route_history_controller.dart';

/// The full track. Watches only the route, never the replay clock, so the
/// (potentially 20k-point) polyline is not rebuilt on every animation frame.
class RoutePolylineLayer extends ConsumerWidget {
  const RoutePolylineLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(currentRouteProvider).value;
    if (route == null || route.isEmpty) return const SizedBox.shrink();
    return PolylineLayer(
      polylines: [
        Polyline(
          points: [for (final p in route.points) toLatLng(p.point)],
          strokeWidth: 4,
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }
}

/// Start, end and detected stops.
class RouteLandmarksLayer extends ConsumerWidget {
  const RouteLandmarksLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(currentRouteProvider).value;
    if (route == null || route.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return MarkerLayer(
      markers: [
        for (final stop in route.summary.stops)
          Marker(
            point: toLatLng(stop.location),
            width: 14,
            height: 14,
            child: const _Dot(color: AppColors.warning, size: 14),
          ),
        Marker(
          point: toLatLng(route.points.first.point),
          width: 16,
          height: 16,
          child: _Dot(color: scheme.surface, size: 16, border: scheme.primary),
        ),
        Marker(
          point: toLatLng(route.points.last.point),
          width: 16,
          height: 16,
          child: _Dot(color: scheme.primary, size: 16, border: scheme.surface),
        ),
      ],
    );
  }
}

/// The moving replay marker. The only layer that rebuilds per frame.
class ReplayMarkerLayer extends ConsumerWidget {
  const ReplayMarkerLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frame = ref.watch(replayFrameProvider);
    if (frame == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final moving = frame.speedKmh >= AppConstants.stationarySpeedKmh;
    return MarkerLayer(
      markers: [
        Marker(
          point: toLatLng(frame.point),
          width: 36,
          height: 36,
          child: Container(
            decoration: BoxDecoration(
              color: moving ? AppColors.success : AppColors.warning,
              shape: BoxShape.circle,
              border: Border.all(color: scheme.surface, width: 3),
            ),
            child: moving
                ? Transform.rotate(
                    angle: frame.headingDeg * math.pi / 180,
                    child: const Icon(
                      Icons.navigation_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.pause_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size, this.border});

  final Color color;
  final double size;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(
        color: border ?? Theme.of(context).colorScheme.surface,
        width: 3,
      ),
    ),
  );
}
