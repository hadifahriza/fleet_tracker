import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/geo.dart';
import '../../../../core/widgets/base_map.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/destination.dart';
import '../controllers/driver_itinerary_controller.dart';
import '../controllers/driver_mode_controller.dart';

/// The driver's map: their position, every destination (numbered in
/// visiting order) and the route to the next one. Fits the route whenever a
/// new one arrives, and on "Show the route".
class ItineraryMap extends ConsumerStatefulWidget {
  const ItineraryMap({super.key});

  @override
  ConsumerState<ItineraryMap> createState() => _ItineraryMapState();
}

class _ItineraryMapState extends ConsumerState<ItineraryMap> {
  final _controller = MapController();
  bool _ready = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// What should be in view: the route, or else the position and the stops.
  List<GeoPoint> _focus() {
    final itinerary = ref.read(driverItineraryProvider);
    final position = ref.read(driverModeProvider).position;
    final route = itinerary.route;
    if (route != null) return [...route.points, ?position];
    return [
      ?position,
      for (final s in itinerary.stops)
        if (!s.isDone) s.point,
    ];
  }

  void _fit() {
    if (!_ready || !mounted) return;
    final points = _focus();
    if (points.isEmpty) return;
    if (points.length == 1) {
      _controller.move(toLatLng(points.single), 15);
      return;
    }
    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: [for (final p in points) toLatLng(p)],
        padding: const EdgeInsets.all(48),
        maxZoom: 17,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final itinerary = ref.watch(driverItineraryProvider);
    final position = ref.watch(driverModeProvider.select((d) => d.position));
    ref.listen(driverItineraryProvider.select((s) => s.route), (
      previous,
      next,
    ) {
      if (next != null && next != previous) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
      }
    });
    final route = itinerary.route;
    final next = itinerary.next;

    return Stack(
      children: [
        BaseMap(
          controller: _controller,
          initialFit: _focus(),
          initialCenter: position ?? next?.point,
          initialZoom: 14,
          onMapReady: () => _ready = true,
          children: [
            if (route != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [for (final p in route.points) toLatLng(p)],
                    strokeWidth: 5,
                    color: theme.colorScheme.primary,
                    pattern: route.followsRoads
                        ? const StrokePattern.solid()
                        : StrokePattern.dashed(segments: const [12, 8]),
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                for (final (i, stop) in itinerary.stops.indexed)
                  Marker(
                    point: toLatLng(stop.point),
                    width: 32,
                    height: 32,
                    child: DestinationBadge(
                      number: i + 1,
                      stop: stop,
                      isNext: stop.id == next?.id,
                    ),
                  ),
                if (position != null)
                  Marker(
                    point: toLatLng(position),
                    width: 22,
                    height: 22,
                    child: Container(
                      key: const Key('driver-position'),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          right: 12,
          bottom: 28,
          child: FloatingActionButton.small(
            heroTag: null,
            tooltip: l10n.driverShowRoute,
            onPressed: _fit,
            child: const Icon(Icons.center_focus_strong_rounded),
          ),
        ),
      ],
    );
  }
}

/// Numbered circle for a destination: highlighted when it is next, ticked
/// when reached, a different colour for the driver's own stops.
class DestinationBadge extends StatelessWidget {
  const DestinationBadge({
    required this.number,
    required this.stop,
    required this.isNext,
    this.size = 32,
    super.key,
  });

  final int number;
  final Destination stop;
  final bool isNext;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = stop.isDone
        ? (scheme.surfaceContainerHighest, scheme.onSurfaceVariant)
        : isNext
        ? (scheme.primary, scheme.onPrimary)
        : stop.isOwn
        ? (scheme.tertiaryContainer, scheme.onTertiaryContainer)
        : (scheme.secondaryContainer, scheme.onSecondaryContainer);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.surface, width: 2),
      ),
      child: stop.isDone
          ? Icon(Icons.check_rounded, size: size * 0.55, color: foreground)
          : Text(
              '$number',
              style: TextStyle(
                color: foreground,
                fontWeight: FontWeight.bold,
                fontSize: size * 0.4,
              ),
            ),
    );
  }
}
