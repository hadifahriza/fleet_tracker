import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/status_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../routes_history/presentation/controllers/route_history_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/daily_report.dart';
import '../controllers/daily_report_controller.dart';
import '../report_formatters.dart';

/// Distance, active time, stops and average speed per vehicle for one day,
/// with CSV export (F7). Opened from the History tab.
class DailyReportPage extends ConsumerWidget {
  const DailyReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dailyReportTitle),
        actions: const [
          _ExportButton(),
          SizedBox(width: AppSpacing.s),
        ],
      ),
      body: const Column(
        children: [
          _DayBar(),
          Divider(height: 1),
          Expanded(child: _ReportBody()),
        ],
      ),
    );
  }
}

class _DayBar extends ConsumerWidget {
  const _DayBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = ref.watch(reportDayProvider);
    final controller = ref.read(reportDayProvider.notifier);

    Future<void> pickDay() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: day,
        firstDate: controller.firstDay,
        lastDate: controller.lastDay,
      );
      if (picked != null) controller.select(picked);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.reportPreviousDay,
            onPressed: controller.canGoBack ? controller.previous : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: pickDay,
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(DateFormat.yMMMEd(locale).format(day)),
            ),
          ),
          IconButton(
            tooltip: l10n.reportNextDay,
            onPressed: controller.canGoForward ? controller.next : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _ReportBody extends ConsumerWidget {
  const _ReportBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final report = ref.watch(dailyReportProvider);

    // A new day shows the spinner, never the previous day's numbers.
    if (report.isLoading) {
      return StatusPanel.loading(message: l10n.reportLoading);
    }
    if (report.error case final error?) {
      final failure = asFailure(error);
      final notConfigured = failure is RealtimeNotConfiguredFailure;
      return StatusPanel(
        icon: Icons.error_outline_rounded,
        title: l10n.errorTitle,
        message: failure.message(l10n),
        actionLabel: notConfigured ? l10n.turnOnSimulator : l10n.tryAgain,
        onAction: notConfigured
            ? () {
                final s = ref.read(settingsControllerProvider);
                ref
                    .read(settingsControllerProvider.notifier)
                    .update(s.copyWith(simulatorEnabled: true));
              }
            : () => ref.invalidate(dailyReportProvider),
      );
    }
    final value = report.requireValue;
    if (value.isEmpty) {
      return StatusPanel(
        icon: Icons.local_shipping_outlined,
        title: l10n.reportEmptyTitle,
        message: l10n.reportEmptyBody,
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.refresh(dailyReportProvider.future),
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.m),
        itemCount: value.vehicles.length + 1,
        itemBuilder: (context, i) => i == 0
            ? Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.m),
                child: _FleetCard(value),
              )
            : _VehicleTile(report: value, row: value.vehicles[i - 1]),
      ),
    );
  }
}

class _FleetCard extends StatelessWidget {
  const _FleetCard(this.report);

  final DailyReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final avg = report.averageSpeedKmh;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.reportFleetTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.m),
            Row(
              children: [
                _Stat(
                  label: l10n.distanceLabel,
                  value: formatKm(l10n, locale, report.totalDistanceKm),
                ),
                _Stat(
                  label: l10n.reportActiveTime,
                  value: formatDuration(l10n, report.totalActiveTime),
                ),
                _Stat(label: l10n.stopsLabel, value: '${report.totalStops}'),
                _Stat(
                  label: l10n.reportAvgSpeed,
                  value: avg == null ? '–' : l10n.speedValue(avg.round()),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              l10n.reportReporting(
                report.reportingVehicles,
                report.vehicles.length,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.titleMedium),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleTile extends ConsumerWidget {
  const _VehicleTile({required this.report, required this.row});

  final DailyReport report;
  final VehicleDayReport row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final avg = row.averageSpeedKmh;

    final String summary;
    if (!row.hasData) {
      summary = l10n.reportNoData;
    } else if (row.tripCount == 0) {
      summary = l10n.reportParked;
    } else {
      summary = [
        l10n.reportActive(formatDuration(l10n, row.activeTime)),
        l10n.reportTrips(row.tripCount),
        l10n.reportStops(row.stopCount),
        if (avg != null) l10n.speedValue(avg.round()),
      ].join(' · ');
    }

    /// Replays this vehicle's day in the History tab underneath.
    void openReplay() {
      ref.read(historySelectionControllerProvider.notifier)
        ..selectVehicle(row.vehicle.id)
        ..selectPreset(RangePreset.day, day: report.day);
      context.go(AppRoutes.history);
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      enabled: row.hasData,
      onTap: row.hasData ? openReplay : null,
      title: Text(row.vehicle.name),
      subtitle: Text('${row.vehicle.plateNumber}\n$summary'),
      isThreeLine: true,
      trailing: Text(
        row.hasData ? formatKm(l10n, locale, row.distanceKm) : '–',
        style: theme.textTheme.titleMedium,
      ),
    );
  }
}

class _ExportButton extends ConsumerWidget {
  const _ExportButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final report = ref.watch(dailyReportProvider);
    final exporting = ref.watch(reportExportProvider);
    // Only a loaded report for this day with vehicles in it; never the
    // previous day's data while the new one loads.
    final ready =
        !report.isLoading && !report.hasError && report.value?.isEmpty == false;

    if (exporting) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.m),
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    Future<void> export() async {
      final messenger = ScaffoldMessenger.of(context);
      // iPad shows the share sheet as a popover pointing at this button.
      final box = context.findRenderObject() as RenderBox?;
      final origin = box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size;
      final failure = await ref
          .read(reportExportProvider.notifier)
          .share(
            report.requireValue,
            anchor: origin == null
                ? null
                : (
                    left: origin.left,
                    top: origin.top,
                    width: origin.width,
                    height: origin.height,
                  ),
          );
      if (failure != null) {
        messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
      }
    }

    return TextButton.icon(
      onPressed: ready ? export : null,
      icon: const Icon(Icons.ios_share_rounded),
      label: Text(l10n.exportCsv),
    );
  }
}
