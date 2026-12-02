import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/theme/app_theme.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/reports/domain/entities/daily_report.dart';
import 'package:fleet_tracker/features/reports/domain/usecases/build_daily_report.dart';
import 'package:fleet_tracker/features/reports/domain/usecases/export_daily_report.dart';
import 'package:fleet_tracker/features/reports/presentation/pages/daily_report_page.dart';
import 'package:fleet_tracker/features/reports/reports_providers.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/trip.dart';
import 'package:fleet_tracker/features/routes_history/presentation/controllers/route_history_controller.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:fleet_tracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

class MockBuildDailyReport extends Mock implements BuildDailyReport {}

class MockExportDailyReport extends Mock implements ExportDailyReport {}

final now = DateTime(2026, 3, 2, 18);
final today = DateTime(2026, 3, 2);
final yesterday = DateTime(2026, 3, 1);
const parkedVan = Vehicle(id: 'V003', name: 'Van 003', plateNumber: 'B 3');

/// Truck: 2 trips, 1 stop, 45 km in 1 h. Van 002: silent. Van 003: parked.
DailyReport reportFor(DateTime day) => DailyReport(
  day: day,
  vehicles: [
    VehicleDayReport(
      vehicle: truck,
      sampleCount: 120,
      summary: TripSummary(
        trips: [
          Trip(
            start: day.add(const Duration(hours: 8)),
            end: day.add(const Duration(hours: 8, minutes: 30)),
            distanceKm: 20,
            maxSpeedKmh: 60,
            pointCount: 60,
          ),
          Trip(
            start: day.add(const Duration(hours: 9)),
            end: day.add(const Duration(hours: 9, minutes: 30)),
            distanceKm: 25,
            maxSpeedKmh: 70,
            pointCount: 60,
          ),
        ],
        stops: [
          Stop(
            start: day.add(const Duration(hours: 8, minutes: 30)),
            end: day.add(const Duration(hours: 9)),
            location: const GeoPoint(-6.2, 106.8),
          ),
        ],
      ),
    ),
    const VehicleDayReport(
      vehicle: van,
      summary: TripSummary.empty,
      sampleCount: 0,
    ),
    VehicleDayReport(
      vehicle: parkedVan,
      sampleCount: 40,
      summary: TripSummary(
        trips: const [],
        stops: [
          Stop(
            start: day,
            end: day.add(const Duration(hours: 10)),
            location: const GeoPoint(-6.2, 106.8),
          ),
        ],
      ),
    ),
  ],
);

void main() {
  late MockBuildDailyReport build;
  late MockExportDailyReport export;
  late GoRouter router;

  setUpAll(() => registerFallbackValue(reportFor(today)));
  setUp(() {
    build = MockBuildDailyReport();
    export = MockExportDailyReport();
    when(() => build(any())).thenAnswer(
      (i) async => Right(reportFor(i.positionalArguments.first as DateTime)),
    );
    router = GoRouter(
      initialLocation: '/history/report',
      routes: [
        GoRoute(
          path: '/history',
          builder: (_, _) => const Scaffold(body: Text('history tab')),
          routes: [
            GoRoute(path: 'report', builder: (_, _) => const DailyReportPage()),
          ],
        ),
      ],
    );
  });
  tearDown(() => router.dispose());

  Future<ProviderContainer> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(),
          clockProvider.overrideWithValue(() => now),
          buildDailyReportUseCaseProvider.overrideWithValue(build),
          exportDailyReportUseCaseProvider.overrideWithValue(export),
        ],
        retry: (_, _) => null,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(DailyReportPage)),
    );
  }

  testWidgets('shows fleet totals and one row per vehicle', (tester) async {
    await pumpPage(tester);

    expect(find.text('Mon, Mar 2, 2026'), findsOneWidget);
    expect(find.text('Fleet total'), findsOneWidget);
    expect(find.text('45.0 km'), findsNWidgets(2)); // fleet and truck
    expect(find.text('1 h 00 min'), findsOneWidget);
    expect(find.text('45 km/h'), findsOneWidget);
    expect(find.text('2 of 3 vehicles reported'), findsOneWidget);

    expect(
      find.text('B 1234 ABC\n1 h 00 min active · 2 trips · 1 stop · 45 km/h'),
      findsOneWidget,
    );
    expect(find.text('B 5678 DEF\nNo data for this day'), findsOneWidget);
    expect(find.text('B 3\nParked all day'), findsOneWidget);
  });

  testWidgets('steps back a day but not past today', (tester) async {
    await pumpPage(tester);

    final next = find.ancestor(
      of: find.byIcon(Icons.chevron_right_rounded),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(next).onPressed, isNull);

    await tester.tap(find.byTooltip('Previous day'));
    await tester.pumpAndSettle();

    expect(find.text('Sun, Mar 1, 2026'), findsOneWidget);
    verify(() => build(yesterday)).called(1);
    expect(tester.widget<IconButton>(next).onPressed, isNotNull);
  });

  testWidgets('shows an error with Try again', (tester) async {
    when(
      () => build(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);

    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );
    when(() => build(any())).thenAnswer((_) async => Right(reportFor(today)));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Fleet total'), findsOneWidget);
  });

  testWidgets('shows the empty state for a fleet without vehicles', (
    tester,
  ) async {
    when(() => build(any())).thenAnswer(
      (_) async => Right(DailyReport(day: today, vehicles: const [])),
    );
    await pumpPage(tester);
    expect(find.text('No vehicles'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(
            find.ancestor(
              of: find.text('Export CSV'),
              matching: find.byWidgetPredicate((w) => w is TextButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('exports the report and reports a failure', (tester) async {
    when(
      () => export(any(), anchor: any(named: 'anchor')),
    ).thenAnswer((_) async => const Left(ExportFailure()));
    await pumpPage(tester);

    await tester.tap(find.text('Export CSV'));
    await tester.pumpAndSettle();

    final exported =
        verify(
              () => export(captureAny(), anchor: any(named: 'anchor')),
            ).captured.single
            as DailyReport;
    expect(exported.day, today);
    expect(find.text("Couldn't export the report on this device."), findsOne);
  });

  testWidgets('tapping a vehicle opens its replay for that day', (
    tester,
  ) async {
    final container = await pumpPage(tester);

    await tester.tap(find.text('Truk 001'));
    await tester.pumpAndSettle();

    expect(find.text('history tab'), findsOneWidget);
    final selection = container.read(historySelectionControllerProvider);
    expect(selection.vehicleId, truck.id);
    expect(selection.preset, RangePreset.day);
    expect(selection.range.start, today);
  });

  testWidgets('vehicles without data cannot be opened', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Van 002'));
    await tester.pumpAndSettle();
    expect(find.text('history tab'), findsNothing);
  });
}
