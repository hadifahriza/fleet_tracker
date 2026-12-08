import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/share_anchor.dart';
import '../entities/daily_report.dart';

abstract interface class ReportExportRepository {
  /// Writes [report] as a CSV file and opens the system share sheet with it.
  /// Closing the sheet without picking a target is not a failure.
  Future<Either<Failure, Unit>> shareCsv(
    DailyReport report, {
    ShareAnchor? anchor,
  });
}
