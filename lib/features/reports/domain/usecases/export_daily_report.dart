import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/share_anchor.dart';
import '../entities/daily_report.dart';
import '../repositories/report_export_repository.dart';

/// Shares a built [DailyReport] as CSV (F7).
class ExportDailyReport {
  const ExportDailyReport(this._repository);

  final ReportExportRepository _repository;

  Future<Either<Failure, Unit>> call(
    DailyReport report, {
    ShareAnchor? anchor,
  }) => _repository.shareCsv(report, anchor: anchor);
}
