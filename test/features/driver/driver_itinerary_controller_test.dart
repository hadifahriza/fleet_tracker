import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/domain/entities/destination.dart';
import 'package:fleet_tracker/features/driver/domain/entities/device_fix.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/driver_providers.dart';
import 'package:fleet_tracker/features/driver/presentation/controllers/driver_itinerary_controller.dart';
import 'package:fleet_tracker/features/driver/presentation/controllers/driver_mode_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fake_driver_repositories.dart';
import '../../helpers/fixtures.dart';

void main() {
  const origin = GeoPoint(-6.2, 106.8);
  final stopA = offsetKm(origin, 1, 0);
  final stopB = offsetKm(origin, 2, 0);

  late FakeShifts shifts;
  late FakeDriverLocation gps;
  late FakeItinerary itinerary;
  late FakeRouting routing;
  late DateTime now;

  setUp(() {
    shifts = FakeShifts()
      ..stored = DriverShift(vehicleId: truck.id, startedAt: t0);
    gps = FakeDriverLocation();
    itinerary = FakeItinerary()
      ..assigned = [
        AssignedStop(id: 'A', name: 'Pasar', point: stopA),
        AssignedStop(id: 'B', name: 'Gudang', point: stopB),
      ];
    routing = FakeRouting();
    now = t0;
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer.test(
      overrides: [
        positionQueueRepositoryProvider.overrideWithValue(FakeQueue()),
        positionUploadRepositoryProvider.overrideWithValue(FakeUpload()),
        driverShiftRepositoryProvider.overrideWithValue(shifts),
        driverLocationRepositoryProvider.overrideWithValue(gps),
        itineraryRepositoryProvider.overrideWithValue(itinerary),
        routingRepositoryProvider.overrideWithValue(routing),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    container.listen(driverItineraryProvider, (_, _) {});
    return container;
  }

  DeviceFix fixAt(GeoPoint p, int seconds) => DeviceFix(
    point: p,
    accuracyMeters: 5,
    recordedAt: t0.add(Duration(seconds: seconds)),
    speedKmh: 30,
    headingDeg: 0,
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  testWidgets('loads the stops and routes from the first fix to the next', (
    tester,
  ) async {
    final container = makeContainer();
    await settle(tester);

    var state = container.read(driverItineraryProvider);
    expect([for (final s in state.stops) s.name], ['Pasar', 'Gudang']);
    expect(state.next?.id, 'a:A');
    expect(state.route, isNull, reason: 'no position yet');

    gps.controller.add(Right(fixAt(origin, 0)));
    await settle(tester);

    state = container.read(driverItineraryProvider);
    expect(state.route?.followsRoads, isTrue);
    expect(routing.calls.single, (origin, stopA));
    container.dispose();
  });

  testWidgets('reaching a stop ticks it off and routes to the next one', (
    tester,
  ) async {
    final container = makeContainer();
    await settle(tester);
    gps.controller.add(Right(fixAt(origin, 0)));
    await settle(tester);

    now = t0.add(const Duration(minutes: 3));
    final atA = offsetKm(stopA, 0.03, 90);
    gps.controller.add(Right(fixAt(atA, 180)));
    await settle(tester);

    final state = container.read(driverItineraryProvider);
    expect(state.stops.first.arrivedAt, now);
    expect(state.next?.id, 'a:B');
    expect(routing.calls.last, (atA, stopB));
    container.dispose();
  });

  testWidgets('keeps the saved list when the server cannot be reached', (
    tester,
  ) async {
    itinerary.stored.add(
      Destination(id: 'a:old', name: 'Saved', point: stopA, isOwn: false),
    );
    itinerary.refreshFailure = const NetworkFailure();
    final container = makeContainer();
    await settle(tester);

    final state = container.read(driverItineraryProvider);
    expect(state.refreshFailure, isA<NetworkFailure>());
    expect([for (final s in state.stops) s.name], ['Saved']);
    container.dispose();
  });

  testWidgets('own stops are added and removed; Arrived skips a stop', (
    tester,
  ) async {
    final container = makeContainer();
    await settle(tester);
    final notifier = container.read(driverItineraryProvider.notifier);

    expect(await notifier.addStop('  ', origin), isA<ValidationFailure>());
    expect(await notifier.addStop('Lunch', origin), isNull);
    var stops = container.read(driverItineraryProvider).stops;
    expect([for (final s in stops) s.name], ['Pasar', 'Gudang', 'Lunch']);

    await notifier.arrive(stops.first);
    expect(container.read(driverItineraryProvider).next?.name, 'Gudang');

    await notifier.removeStop(stops.last);
    stops = container.read(driverItineraryProvider).stops;
    expect([for (final s in stops) s.name], ['Pasar', 'Gudang']);
    container.dispose();
  });

  testWidgets('ending the shift forgets the destinations', (tester) async {
    final container = makeContainer();
    await settle(tester);
    expect(itinerary.stored, isNotEmpty);

    await container.read(driverModeProvider.notifier).end();
    await settle(tester);

    expect(itinerary.stored, isEmpty);
    expect(container.read(driverItineraryProvider).stops, isEmpty);
    container.dispose();
  });
}
