import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/dispatch/dispatch_providers.dart';
import 'package:fleet_tracker/features/dispatch/domain/entities/stop_draft.dart';
import 'package:fleet_tracker/features/dispatch/presentation/controllers/stop_assignment_controller.dart';
import 'package:fleet_tracker/features/dispatch/presentation/pages/assign_stops_page.dart';
import 'package:fleet_tracker/features/tracking/presentation/controllers/live_fleet_controller.dart';
import 'package:fleet_tracker/features/vehicles/presentation/vehicle_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_stop_assignment_repository.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

void main() {
  const pasar = StopDraft(
    id: 'a1',
    name: 'Pasar Senen',
    point: GeoPoint(-6.175392, 106.827153),
  );
  const gudang = StopDraft(
    id: 'a2',
    name: 'Gudang Cakung',
    point: GeoPoint(-6.18, 106.93),
  );

  late FakeStopAssignmentRepository repo;

  setUp(() => repo = FakeStopAssignmentRepository(round: [pasar, gudang]));

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        const AssignStopsPage(vehicleId: 'V001'),
        overrides: [
          stopAssignmentRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(() => t0),
          vehicleNamesProvider.overrideWithValue({'V001': 'Truk 001'}),
          liveFleetProvider.overrideWith((ref) => Stream.value(const [])),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  bool saveEnabled(WidgetTester tester) =>
      tester
          .widget<TextButton>(find.byKey(const Key('assign-save')))
          .onPressed !=
      null;

  testWidgets("shows the vehicle's round for today in order", (tester) async {
    await open(tester);

    expect(find.text('Stops for Truk 001'), findsOneWidget);
    expect(find.text('Pasar Senen'), findsOneWidget);
    expect(find.text('-6.175392, 106.827153'), findsOneWidget);
    expect(find.text('Gudang Cakung'), findsOneWidget);
    expect(repo.requestedDay, DateTime(2026, 3, 2));
    expect(saveEnabled(tester), isFalse);
  });

  testWidgets('removing a stop and saving sends the rest', (tester) async {
    await open(tester);

    await tester.tap(find.byTooltip('Remove Pasar Senen'));
    await tester.pump();
    expect(find.text('Pasar Senen'), findsNothing);
    expect(saveEnabled(tester), isTrue);

    await tester.tap(find.byKey(const Key('assign-save')));
    await tester.pumpAndSettle();

    expect(repo.saved, [gudang]);
    expect(
      find.text('Stops saved. The driver gets them when their list refreshes.'),
      findsOneWidget,
    );
    expect(saveEnabled(tester), isFalse);
  });

  testWidgets('adds a named stop picked on the map', (tester) async {
    repo.round = const [];
    await open(tester);
    expect(
      find.text('No stops for this day yet. Add the first with Add stop.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Add stop'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stop-save')));
    await tester.pump();
    expect(find.text('Give the stop a name.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('stop-name')), 'Kantor');
    await tester.tap(find.byKey(const Key('stop-save')));
    await tester.pumpAndSettle();

    expect(find.text('Kantor'), findsOneWidget);
    await tester.tap(find.byKey(const Key('assign-save')));
    await tester.pumpAndSettle();
    expect(repo.saved!.single.name, 'Kantor');
    expect(repo.saved!.single.id, isNull);
  });

  testWidgets('cannot go before today; later days load their own round', (
    tester,
  ) async {
    await open(tester);
    final back = tester.widget<IconButton>(
      find.byKey(const Key('assign-previous-day')),
    );
    expect(back.onPressed, isNull);

    repo.round = const [];
    await tester.tap(find.byKey(const Key('assign-next-day')));
    await tester.pumpAndSettle();
    expect(repo.requestedDay, DateTime(2026, 3, 3));
    expect(find.text('Pasar Senen'), findsNothing);
  });

  testWidgets('asks before dropping unsaved changes on a day change', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Remove Pasar Senen'));
    await tester.pump();

    await tester.tap(find.byKey(const Key('assign-next-day')));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(repo.requestedDay, DateTime(2026, 3, 2));
    expect(find.text('Pasar Senen'), findsNothing);

    await tester.tap(find.byKey(const Key('assign-next-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('discard')));
    await tester.pumpAndSettle();
    expect(repo.requestedDay, DateTime(2026, 3, 3));
  });

  testWidgets('a failed load offers Try again', (tester) async {
    repo.loadFailure = const NetworkFailure();
    await open(tester);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Add stop'), findsNothing);

    repo.loadFailure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Pasar Senen'), findsOneWidget);
  });

  testWidgets('a failed save keeps the edits and says why', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Remove Pasar Senen'));
    await tester.pump();
    repo.saveFailure = const NetworkFailure();

    await tester.tap(find.byKey(const Key('assign-save')));
    await tester.pumpAndSettle();

    expect(find.textContaining('connection'), findsOneWidget);
    expect(find.text('Pasar Senen'), findsNothing);
    expect(saveEnabled(tester), isTrue);
  });

  test('reorder follows ReorderableListView indices', () async {
    final container = ProviderContainer(
      overrides: [
        stopAssignmentRepositoryProvider.overrideWithValue(
          FakeStopAssignmentRepository(round: [pasar, gudang]),
        ),
        clockProvider.overrideWithValue(() => t0),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(stopAssignmentProvider('V001'), (_, _) {});
    addTearDown(sub.close);
    await Future<void>.delayed(Duration.zero);
    final controller = container.read(stopAssignmentProvider('V001').notifier);

    controller.reorder(0, 2); // drag the first below the second
    expect(container.read(stopAssignmentProvider('V001')).stops, [
      gudang,
      pasar,
    ]);
    controller.reorder(1, 0);
    expect(container.read(stopAssignmentProvider('V001')).stops, [
      pasar,
      gudang,
    ]);
    expect(container.read(stopAssignmentProvider('V001')).dirty, isFalse);
  });
}
