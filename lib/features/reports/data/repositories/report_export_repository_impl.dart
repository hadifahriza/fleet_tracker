import 'dart:ui' show Rect;

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/sharing/file_sharer.dart';
import '../../../../core/utils/share_anchor.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/repositories/report_export_repository.dart';
import '../daily_report_csv.dart';

class ReportExportRepositoryImpl implements ReportExportRepository {
  const ReportExportRepositoryImpl(this._sharer);

  final FileSharer _sharer;

  /// Any error here (disk full, a platform without file sharing) means the
  /// same thing to the user, so all of them become [ExportFailure] instead
  /// of going through `guard`'s generic mapping.
  @override
  Future<Either<Failure, Unit>> shareCsv(
    DailyReport report, {
    ShareAnchor? anchor,
  }) async {
    final date = DailyReportCsv.isoDate(report.day);
    try {
      await _sharer.shareText(
        fileName: 'fleet-report-$date.csv',
        mimeType: 'text/csv',
        byteOrderMark: true,
        content: DailyReportCsv.encode(report),
        subject: 'Fleet report $date',
        origin: anchor == null
            ? null
            : Rect.fromLTWH(
                anchor.left,
                anchor.top,
                anchor.width,
                anchor.height,
              ),
      );
      return const Right(unit);
    } catch (e) {
      return Left(ExportFailure(e));
    }
  }
}
