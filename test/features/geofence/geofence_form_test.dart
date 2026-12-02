import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:fleet_tracker/features/geofence/geofence_providers.dart';
import 'package:fleet_tracker/features/geofence/presentation/pages/geofence_editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_geofence_repository.dart';
import '../../helpers/test_app.dart';

/// Widget tests for the geofence form (F5, from the test minimum).
void main() {
  late FakeGeofenceRepository repo;
  setUp(() => repo = FakeGeofenceRepository());

  /// Opens the form from a launcher route, so saving can pop back to it.
  Future<void> openForm(WidgetTester tester, {Geofence? initial}) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GeofenceForm(initial: initial),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        geofences: repo,
        overrides: [
          geofenceIdGeneratorProvider.overrideWithValue(() => 'new-id'),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// Taps the map at [dx], [dy] from its top-left corner.
  Future<void> tapMap(WidgetTester tester, double dx, double dy) async {
    final topLeft = tester.getTopLeft(find.byType(FlutterMap));
    await tester.tapAt(topLeft + Offset(dx, dy));
    // Let the map's double-tap window pass so the tap is delivered.
    await tester.pump(const Duration(milliseconds: 500));
  }

  TextButton saveButton(WidgetTester tester) =>
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Save'));

  testWidgets('save stays disabled until the centre is placed', (tester) async {
    await openForm(tester);
    expect(find.text('New zone'), findsOneWidget);
    expect(find.text('Tap the map to place the centre.'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);

    await tapMap(tester, 150, 150);

    expect(saveButton(tester).onPressed, isNotNull);
    expect(find.text('Radius: 200 m'), findsOneWidget);
  });

  testWidgets('an empty name is rejected and nothing is stored', (
    tester,
  ) async {
    await openForm(tester);
    await tapMap(tester, 150, 150);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name for the zone.'), findsOneWidget);
    expect(repo.zones, isEmpty);
    expect(find.byType(GeofenceForm), findsOneWidget);
  });

  testWidgets('a valid circle is saved and the form closes', (tester) async {
    await openForm(tester);
    await tester.enterText(find.byType(TextField), '  Depot Cakung ');
    await tapMap(tester, 150, 150);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = repo.zones.single as CircleGeofence;
    expect(saved.id, 'new-id');
    expect(saved.name, 'Depot Cakung');
    expect(saved.radiusMeters, 200);
    expect(find.byType(GeofenceForm), findsNothing);
  });

  testWidgets('polygon points can be added and undone', (tester) async {
    await openForm(tester);
    await tester.tap(find.text('Polygon'));
    await tester.pump();
    expect(find.text('Tap the map to add points (0 so far).'), findsOneWidget);

    await tapMap(tester, 100, 100);
    await tapMap(tester, 250, 100);
    await tapMap(tester, 250, 250);
    expect(find.text('Tap the map to add points (3 so far).'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);

    await tester.tap(find.byTooltip('Undo last point'));
    await tester.pump();
    expect(find.text('Tap the map to add points (2 so far).'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('a crossing polygon shows an error instead of saving', (
    tester,
  ) async {
    await openForm(tester);
    await tester.enterText(find.byType(TextField), 'Bow tie');
    await tester.tap(find.text('Polygon'));
    await tester.pump();
    // Corners visited in Z order make two edges cross.
    await tapMap(tester, 100, 100);
    await tapMap(tester, 250, 250);
    await tapMap(tester, 250, 100);
    await tapMap(tester, 100, 250);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text("The zone's edges must not cross each other."),
      findsOneWidget,
    );
    expect(repo.zones, isEmpty);
  });

  testWidgets('editing keeps the id and shows the stored values', (
    tester,
  ) async {
    const zone = CircleGeofence(
      id: 'z1',
      name: 'Warehouse',
      center: GeoPoint(-6.2, 106.8),
      radiusMeters: 1500,
    );
    await openForm(tester, initial: zone);

    expect(find.text('Edit zone'), findsOneWidget);
    expect(find.text('Warehouse'), findsOneWidget);
    expect(find.text('Radius: 1.5 km'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Warehouse North');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repo.zones.single.id, 'z1');
    expect(repo.zones.single.name, 'Warehouse North');
  });

  testWidgets('a storage failure is shown and the form stays open', (
    tester,
  ) async {
    repo.saveFailure = const CacheFailure();
    await openForm(tester);
    await tester.enterText(find.byType(TextField), 'Depot');
    await tapMap(tester, 150, 150);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(GeofenceForm), findsOneWidget);
  });
}
