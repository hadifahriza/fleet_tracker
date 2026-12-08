import 'dart:io';
import 'dart:ui';

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/reports/data/datasources/report_file_sharer.dart';
import 'package:fleet_tracker/features/reports/data/repositories/report_export_repository_impl.dart';
import 'package:fleet_tracker/features/reports/domain/entities/daily_report.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/trip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:share_plus/share_plus.dart';

import '../../helpers/fixtures.dart';

class MockSharePlus extends Mock implements SharePlus {}

void main() {
  late Directory temp;
  late MockSharePlus share;
  late ReportExportRepositoryImpl repo;
  final report = DailyReport(
    day: DateTime(2026, 3, 2),
    vehicles: const [
      VehicleDayReport(
        vehicle: truck,
        summary: TripSummary.empty,
        sampleCount: 0,
      ),
    ],
  );

  void shareAnswers(ShareResultStatus status) => when(
    () => share.share(any()),
  ).thenAnswer((_) async => ShareResult('', status));

  ShareParams sharedParams() =>
      verify(() => share.share(captureAny())).captured.single as ShareParams;

  setUpAll(() => registerFallbackValue(ShareParams(text: '')));
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('report_export_test');
    share = MockSharePlus();
    repo = ReportExportRepositoryImpl(
      ReportFileSharer(tempDirectory: () async => temp, share: share),
    );
  });
  tearDown(() => temp.delete(recursive: true));

  test('writes a dated CSV with a UTF-8 BOM and shares it', () async {
    shareAnswers(ShareResultStatus.success);

    final result = await repo.shareCsv(report);

    expect(result.isRight(), isTrue);
    final params = sharedParams();
    final file = params.files!.single;
    expect(file.path, endsWith('fleet-report-2026-03-02.csv'));
    expect(file.mimeType, 'text/csv');
    expect(params.subject, 'Fleet report 2026-03-02');

    final bytes = await File(file.path).readAsBytes();
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(String.fromCharCodes(bytes.skip(3)), startsWith('date,vehicle_id,'));
  });

  test('passes the anchor through for iPad', () async {
    shareAnswers(ShareResultStatus.success);
    await repo.shareCsv(
      report,
      anchor: (left: 10, top: 20, width: 30, height: 40),
    );
    expect(
      sharedParams().sharePositionOrigin,
      const Rect.fromLTWH(10, 20, 30, 40),
    );
  });

  test('closing the share sheet is not a failure', () async {
    shareAnswers(ShareResultStatus.dismissed);
    expect((await repo.shareCsv(report)).isRight(), isTrue);
  });

  test('a platform without file sharing is an export failure', () async {
    shareAnswers(ShareResultStatus.unavailable);
    final result = await repo.shareCsv(report);
    expect(result.getLeft().toNullable(), isA<ExportFailure>());
  });

  test('a share error is an export failure', () async {
    when(() => share.share(any())).thenThrow(UnimplementedError());
    final result = await repo.shareCsv(report);
    expect(result.getLeft().toNullable(), isA<ExportFailure>());
  });
}
