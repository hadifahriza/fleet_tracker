import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/repositories/report_export_repository.dart';
import '../../reports_providers.dart';

part 'daily_report_controller.g.dart';

/// How far back the report can go; the same window as the history picker.
const reportHistoryDays = 90;

DateTime _midnight(DateTime t) => DateTime(t.year, t.month, t.day);

/// The day on screen, as local midnight. Starts at today.
@riverpod
class ReportDay extends _$ReportDay {
  @override
  DateTime build() => _today;

  DateTime get _today => _midnight(ref.read(clockProvider)());

  DateTime get firstDay =>
      _today.subtract(const Duration(days: reportHistoryDays));

  DateTime get lastDay => _today;

  bool get canGoBack => state.isAfter(firstDay);
  bool get canGoForward => state.isBefore(_today);

  void select(DateTime day) {
    final d = _midnight(day);
    if (d.isBefore(firstDay) || d.isAfter(_today)) return;
    state = d;
  }

  // Calendar arithmetic, not 24 h steps, so DST changes cannot skip a day.
  void previous() => select(DateTime(state.year, state.month, state.day - 1));
  void next() => select(DateTime(state.year, state.month, state.day + 1));
}

/// The report for [reportDayProvider]. Failures are thrown so the page can
/// show them with `asFailure`, like every other screen.
@riverpod
Future<DailyReport> dailyReport(Ref ref) async {
  final day = ref.watch(reportDayProvider);
  final result = await ref.watch(buildDailyReportUseCaseProvider)(day);
  return result.fold((failure) => throw failure, (report) => report);
}

/// True while a CSV export is being written and shared.
@riverpod
class ReportExport extends _$ReportExport {
  @override
  bool build() => false;

  /// Returns the failure to show, or null on success or a dismissed sheet.
  Future<Failure?> share(DailyReport report, {ShareAnchor? anchor}) async {
    if (state) return null;
    state = true;
    final result = await ref.read(exportDailyReportUseCaseProvider)(
      report,
      anchor: anchor,
    );
    if (ref.mounted) state = false;
    return result.fold((failure) => failure, (_) => null);
  }
}
