import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/live_vehicle.dart';
import 'package:fleet_tracker/features/tracking/presentation/controllers/live_fleet_controller.dart';
import 'package:fleet_tracker/features/tracking/presentation/widgets/vehicle_detail_sheet.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

void main() {
  final live = LiveVehicle(
    vehicle: truck,
    position: pos(speed: 42.4, battery: 76),
    status: VehicleStatus.moving,
  );

  Widget host(LiveVehicle? vehicle) => testApp(
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => showVehicleDetailSheet(context, 'V001'),
            child: const Text('open'),
          ),
        ),
      ),
    ),
    overrides: [
      liveVehicleProvider('V001').overrideWithValue(vehicle),
      clockProvider.overrideWithValue(() => t0.add(const Duration(minutes: 3))),
    ],
  );

  testWidgets('shows name, plate, status, speed, battery and last seen', (
    tester,
  ) async {
    await tester.pumpWidget(host(live));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Truk 001'), findsOneWidget);
    expect(find.text('B 1234 ABC'), findsOneWidget);
    expect(find.text('Moving'), findsOneWidget);
    expect(find.text('42 km/h'), findsOneWidget);
    expect(find.text('76%'), findsOneWidget);
    expect(find.text('3 minutes ago'), findsOneWidget);
    expect(find.text('View route history'), findsOneWidget);
  });

  testWidgets('shows "Not reported" when the tracker has no battery data', (
    tester,
  ) async {
    final noBattery = LiveVehicle(
      vehicle: truck,
      position: pos(battery: null),
      status: VehicleStatus.idle,
    );
    await tester.pumpWidget(host(noBattery));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Not reported'), findsOneWidget);
    expect(find.text('Idle'), findsOneWidget);
  });

  testWidgets('can be dismissed by swiping down', (tester) async {
    await tester.pumpWidget(host(live));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleDetailSheet), findsOneWidget);

    await tester.fling(find.text('Truk 001'), const Offset(0, 600), 2000);
    await tester.pumpAndSettle();
    expect(find.byType(VehicleDetailSheet), findsNothing);
  });
}
