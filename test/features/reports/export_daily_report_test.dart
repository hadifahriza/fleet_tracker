import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/reports/domain/entities/daily_report.dart';
import 'package:fleet_tracker/features/reports/domain/repositories/report_export_repository.dart';
import 'package:fleet_tracker/features/reports/domain/usecases/export_daily_report.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockReportExportRepository extends Mock
    implements ReportExportRepository {}

void main() {
  test('shares the report as CSV and passes the result on', () async {
    final repo = MockReportExportRepository();
    final report = DailyReport(day: DateTime(2026, 3, 2), vehicles: const []);
    const anchor = (left: 1.0, top: 2.0, width: 3.0, height: 4.0);
    when(
      () => repo.shareCsv(report, anchor: anchor),
    ).thenAnswer((_) async => const Left(ExportFailure()));

    final result = await ExportDailyReport(repo)(report, anchor: anchor);

    expect(result.getLeft().toNullable(), isA<ExportFailure>());
    verify(() => repo.shareCsv(report, anchor: anchor)).called(1);
  });
}
