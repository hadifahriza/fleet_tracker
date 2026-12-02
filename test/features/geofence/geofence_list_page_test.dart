import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence_event.dart';
import 'package:fleet_tracker/features/geofence/presentation/controllers/geofence_monitor.dart';
import 'package:fleet_tracker/features/geofence/presentation/pages/geofence_list_page.dart';
import 'package:fleet_tracker/features/vehicles/presentation/vehicle_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_geofence_repository.dart';
import '../../helpers/test_app.dart';

const depot = CircleGeofence(
  id: 'c1',
  name: 'Depot',
  center: GeoPoint(-6.2, 106.8),
  radiusMeters: 1500,
);
final yard = PolygonGeofence(
  id: 'p1',
  name: 'Yard',
  vertices: const [
    GeoPoint(-6.1, 106.6),
    GeoPoint(-6.1, 106.7),
    GeoPoint(-6.15, 106.7),
    GeoPoint(-6.15, 106.6),
  ],
);

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    FakeGeofenceRepository repo,
  ) async {
    await tester.pumpWidget(
      testApp(
        const GeofenceListPage(),
        geofences: repo,
        overrides: [
          // No live stream in this test; the monitor stays quiet.
          geofenceMonitorProvider.overrideWithBuild((ref, _) => const []),
          vehicleNamesProvider.overrideWithValue({'V001': 'Truk 001'}),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists zones with their shape summary', (tester) async {
    await pumpPage(tester, FakeGeofenceRepository([depot, yard]));
    expect(find.text('Depot'), findsOneWidget);
    expect(find.text('Circle · 1.5 km'), findsOneWidget);
    expect(find.text('Yard'), findsOneWidget);
    expect(find.text('Polygon · 4 points'), findsOneWidget);
  });

  testWidgets('shows the empty state without zones', (tester) async {
    await pumpPage(tester, FakeGeofenceRepository());
    expect(find.text('No zones yet'), findsOneWidget);
  });

  testWidgets('delete asks first, then removes the zone', (tester) async {
    final repo = FakeGeofenceRepository([depot, yard]);
    await pumpPage(tester, repo);

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete "Depot"?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.zones, hasLength(2));

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(repo.zones, [yard]);
    expect(find.text('Depot'), findsNothing);
  });

  testWidgets("today's activity names vehicle and zone", (tester) async {
    final repo = FakeGeofenceRepository([depot]);
    final now = DateTime.now();
    await repo.saveEvents([
      GeofenceEvent(
        geofenceId: 'c1',
        vehicleId: 'V001',
        transition: GeofenceTransition.enter,
        at: now.subtract(const Duration(minutes: 1)),
        point: depot.center,
      ),
    ]);
    await pumpPage(tester, repo);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();

    expect(find.text('Truk 001 entered Depot'), findsOneWidget);
  });
}
