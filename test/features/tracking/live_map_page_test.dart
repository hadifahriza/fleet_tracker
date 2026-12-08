import 'dart:async';

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/live_vehicle.dart';
import 'package:fleet_tracker/features/tracking/presentation/controllers/live_fleet_controller.dart';
import 'package:fleet_tracker/features/tracking/presentation/pages/live_map_page.dart';
import 'package:fleet_tracker/features/tracking/presentation/widgets/vehicle_detail_sheet.dart';
import 'package:fleet_tracker/features/tracking/presentation/widgets/vehicle_marker.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

void main() {
  /// [count] vehicles packed around the map centre so all are on screen.
  List<LiveVehicle> fleet(int count) => [
    for (var i = 0; i < count; i++)
      LiveVehicle(
        vehicle: Vehicle(id: 'V$i', name: 'Vehicle $i', plateNumber: 'B $i'),
        position: pos(
          vehicleId: 'V$i',
          lat: -6.2 + (i % 25 - 12) * 0.002,
          lng: 106.83 + (i ~/ 25 - 10) * 0.002,
          speed: i.isEven ? 30 : 0,
        ),
        status: i.isEven ? VehicleStatus.moving : VehicleStatus.idle,
      ),
  ];

  testWidgets('renders 500 markers and the status summary', (tester) async {
    await tester.pumpWidget(
      testApp(
        const LiveMapPage(),
        overrides: [
          liveFleetProvider.overrideWith((ref) => Stream.value(fleet(500))),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(VehicleMarker), findsNWidgets(500));
    expect(find.text('250'), findsNWidgets(2)); // 250 moving, 250 idle
  });

  testWidgets('tapping a marker opens the detail sheet', (tester) async {
    final vehicles = fleet(1);
    await tester.pumpWidget(
      testApp(
        const LiveMapPage(),
        overrides: [
          liveFleetProvider.overrideWith((ref) => Stream.value(vehicles)),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byType(VehicleMarker));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleDetailSheet), findsOneWidget);
    expect(find.text('Vehicle 0'), findsOneWidget);
  });

  testWidgets('keeps the markers while reconnecting after a drop', (
    tester,
  ) async {
    final controller = StreamController<List<LiveVehicle>>();
    addTearDown(controller.close);
    await tester.pumpWidget(
      testApp(
        const LiveMapPage(),
        overrides: [liveFleetProvider.overrideWith((ref) => controller.stream)],
      ),
    );
    controller.add(fleet(3));
    await tester.pump();
    await tester.pump();
    controller.addError(const NetworkFailure());
    await tester.pump();
    await tester.pump();

    expect(find.byType(VehicleMarker), findsNWidgets(3));
    expect(find.text('Connection lost. Reconnecting…'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);

    controller.add(fleet(3));
    await tester.pump();
    await tester.pump();
    expect(find.text('Connection lost. Reconnecting…'), findsNothing);
  });

  testWidgets('offers to turn on the simulator when nothing is configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const LiveMapPage(),
        overrides: [
          liveFleetProvider.overrideWith(
            (ref) => Stream.error(const RealtimeNotConfiguredFailure()),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Turn on simulator'), findsOneWidget);
  });

  testWidgets('shows an empty state when no vehicle reports', (tester) async {
    await tester.pumpWidget(
      testApp(
        const LiveMapPage(),
        overrides: [
          liveFleetProvider.overrideWith((ref) => Stream.value(const [])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('No vehicles reporting'), findsOneWidget);
  });
}
