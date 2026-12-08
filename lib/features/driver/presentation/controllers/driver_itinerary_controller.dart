import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/destination.dart';
import '../../domain/entities/driver_shift.dart';
import '../../domain/entities/route_plan.dart';
import '../../domain/usecases/itinerary_usecases.dart';
import '../../driver_providers.dart';
import 'driver_mode_controller.dart';

part 'driver_itinerary_controller.g.dart';

/// What the drive screen shows about the shift's destinations.
class ItineraryState {
  const ItineraryState({
    this.loading = false,
    this.stops = const [],
    this.refreshFailure,
    this.route,
    this.routing = false,
  });

  /// True until the stored list has been read.
  final bool loading;

  /// Assigned stops (server order), then the driver's own.
  final List<Destination> stops;

  /// The assigned stops could not be fetched; the list is what was stored
  /// on the phone.
  final Failure? refreshFailure;

  /// The way to [next], when known.
  final RoutePlan? route;

  /// A route is being planned.
  final bool routing;

  Destination? get next => ItineraryRules.next(stops);

  ItineraryState copyWith({
    bool? loading,
    List<Destination>? stops,
    Failure? Function()? refreshFailure,
    RoutePlan? Function()? route,
    bool? routing,
  }) => ItineraryState(
    loading: loading ?? this.loading,
    stops: stops ?? this.stops,
    refreshFailure: refreshFailure != null
        ? refreshFailure()
        : this.refreshFailure,
    route: route != null ? route() : this.route,
    routing: routing ?? this.routing,
  );
}

/// The shift's destinations and the route to the next one.
///
/// - Loads the list stored on the phone, then refreshes the assigned stops
///   from the server (or the simulator).
/// - Follows driver mode's position: a destination within
///   `driverArrivalRadiusMeters` is marked arrived, and the route to the
///   next one is planned again when the next destination changes or the
///   driver has moved away from where it was planned.
@riverpod
class DriverItinerary extends _$DriverItinerary {
  DateTime? _plannedAt;
  String? _plannedTo;
  bool _arriving = false;

  @override
  ItineraryState build() {
    final shift = ref.watch(driverModeProvider.select((d) => d.shift));
    if (shift == null) return const ItineraryState();
    ref.listen(driverModeProvider.select((d) => d.position), (_, position) {
      if (position != null) unawaited(_onPosition(position));
    });
    unawaited(_load(shift));
    return const ItineraryState(loading: true);
  }

  DateTime _now() => ref.read(clockProvider)();

  GeoPoint? get _position => ref.read(driverModeProvider).position;

  Future<void> _load(DriverShift shift) async {
    final stored = await ref.read(getItineraryUseCaseProvider)();
    if (!ref.mounted) return;
    state = state.copyWith(
      loading: false,
      stops: stored.getOrElse((_) => state.stops),
    );
    await refresh();
  }

  /// Fetches the assigned stops again ("pull to refresh").
  Future<void> refresh() async {
    final shift = ref.read(driverModeProvider).shift;
    if (shift == null) return;
    final result = await ref.read(refreshItineraryUseCaseProvider)(
      shift.vehicleId,
      shift.startedAt,
    );
    if (!ref.mounted) return;
    state = switch (result) {
      Left(:final value) => state.copyWith(refreshFailure: () => value),
      Right(:final value) => state.copyWith(
        stops: value,
        refreshFailure: () => null,
      ),
    };
    await _route();
  }

  /// Adds a stop of the driver's own. Returns the failure to show, if any.
  Future<Failure?> addStop(String name, GeoPoint point) async {
    final result = await ref.read(addOwnStopUseCaseProvider)(name, point);
    if (!ref.mounted) return null;
    if (result case Left(:final value)) return value;
    await _reload();
    return null;
  }

  Future<void> removeStop(Destination stop) async {
    await ref.read(removeOwnStopUseCaseProvider)(stop);
    if (!ref.mounted) return;
    await _reload();
  }

  /// "Arrived": the driver says they reached [stop] (or skips it).
  Future<void> arrive(Destination stop) async {
    await ref.read(markArrivedUseCaseProvider)(stop);
    if (!ref.mounted) return;
    await _reload();
  }

  /// Plans the route again now, e.g. after a wrong turn.
  Future<void> reroute() => _route(force: true);

  Future<void> _reload() async {
    final stored = await ref.read(getItineraryUseCaseProvider)();
    if (!ref.mounted) return;
    state = state.copyWith(stops: stored.getOrElse((_) => state.stops));
    await _route();
  }

  Future<void> _onPosition(GeoPoint position) async {
    if (_arriving) return;
    final reached = ItineraryRules.arrivedAt(state.stops, position);
    if (reached != null) {
      _arriving = true;
      try {
        await arrive(reached);
      } finally {
        _arriving = false;
      }
      return;
    }
    await _route();
  }

  Future<void> _route({bool force = false}) async {
    final next = state.next;
    final position = _position;
    if (next == null || position == null) {
      _plannedTo = null;
      if (state.route != null) state = state.copyWith(route: () => null);
      return;
    }
    if (state.routing) return;
    final now = _now();
    if (!force &&
        !ItineraryRules.shouldReroute(
          plan: state.route,
          plannedTo: _plannedTo,
          plannedAt: _plannedAt,
          next: next,
          position: position,
          now: now,
        )) {
      return;
    }
    // Keep showing the old line while the new one is planned, unless it
    // led somewhere else.
    final sameTarget = _plannedTo == next.id;
    _plannedTo = next.id;
    _plannedAt = now;
    state = state.copyWith(
      routing: true,
      route: sameTarget ? null : () => null,
    );
    final plan = await ref.read(planRouteUseCaseProvider)(position, next.point);
    if (!ref.mounted) return;
    // The next destination may have changed while planning.
    final stillNext = state.next?.id == next.id;
    state = state.copyWith(
      routing: false,
      route: stillNext ? () => plan : null,
    );
    if (!stillNext) unawaited(_route());
  }
}
