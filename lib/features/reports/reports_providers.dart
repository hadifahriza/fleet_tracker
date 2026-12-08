import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../routes_history/routes_history_providers.dart';
import '../vehicles/vehicles_providers.dart';
import 'data/datasources/report_file_sharer.dart';
import 'data/repositories/report_export_repository_impl.dart';
import 'domain/repositories/report_export_repository.dart';
import 'domain/usecases/build_daily_report.dart';
import 'domain/usecases/export_daily_report.dart';

part 'reports_providers.g.dart';

// Dependency wiring for the daily report (F7). The report has no data
// source of its own: it reads the same vehicle and route repositories as
// the live map and replay, so the simulator and the real backend both work.

@Riverpod(keepAlive: true)
BuildDailyReport buildDailyReportUseCase(Ref ref) => BuildDailyReport(
  ref.watch(vehicleRepositoryProvider),
  ref.watch(routeHistoryRepositoryProvider),
  clock: ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
ReportExportRepository reportExportRepository(Ref ref) =>
    ReportExportRepositoryImpl(ReportFileSharer());

@Riverpod(keepAlive: true)
ExportDailyReport exportDailyReportUseCase(Ref ref) =>
    ExportDailyReport(ref.watch(reportExportRepositoryProvider));
