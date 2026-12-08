import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/daily_report.dart';

/// Where on screen the share sheet should point, in logical pixels. iPads
/// need it; other platforms ignore it. A record rather than Flutter's `Rect`
/// so the domain stays pure Dart.
typedef ShareAnchor = ({double left, double top, double width, double height});

abstract interface class ReportExportRepository {
  /// Writes [report] as a CSV file and opens the system share sheet with it.
  /// Closing the sheet without picking a target is not a failure.
  Future<Either<Failure, Unit>> shareCsv(
    DailyReport report, {
    ShareAnchor? anchor,
  });
}
