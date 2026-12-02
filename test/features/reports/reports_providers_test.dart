import 'package:drift/native.dart';
import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/features/reports/data/repositories/report_export_repository_impl.dart';
import 'package:fleet_tracker/features/reports/reports_providers.dart';
import 'package:fleet_tracker/simulator/fleet_simulator.dart';
import 'package:fleet_tracker/simulator/simulator_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  test('builds a report from the simulator through the real wiring', () async {
    final now = DateTime(2026, 3, 3, 9);
    final db = AppDatabase(NativeDatabase.memory());
    final simulator = FleetSimulator(vehicleCount: 3, clock: () => now);
    addTearDown(db.close);
    addTearDown(simulator.dispose);

    final container = ProviderContainer.test(
      overrides: [
        ...baseOverrides(),
        appDatabaseProvider.overrideWithValue(db),
        fleetSimulatorProvider.overrideWithValue(simulator),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    final result = await container.read(buildDailyReportUseCaseProvider)(
      DateTime(2026, 3, 2),
    );
    final report = result.getOrElse((f) => fail('$f'));

    expect(report.day, DateTime(2026, 3, 2));
    expect(report.vehicles, hasLength(3));
    expect(report.reportingVehicles, 3);
    // A simulated working day has driving in it.
    expect(report.totalDistanceKm, greaterThan(1));
    expect(report.averageSpeedKmh, isNotNull);

    expect(
      container.read(reportExportRepositoryProvider),
      isA<ReportExportRepositoryImpl>(),
    );
    expect(container.read(exportDailyReportUseCaseProvider), isNotNull);
  });
}
