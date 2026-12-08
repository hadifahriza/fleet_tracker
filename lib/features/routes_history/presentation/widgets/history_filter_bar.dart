import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../vehicles/vehicles_providers.dart';
import '../controllers/route_history_controller.dart';
import 'track_share_menu.dart';

/// Vehicle picker and time range presets.
class HistoryFilterBar extends ConsumerWidget {
  const HistoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vehicles = ref.watch(vehicleListProvider).value ?? const [];
    final selection = ref.watch(historySelectionControllerProvider);
    final controller = ref.read(historySelectionControllerProvider.notifier);
    final locale = Localizations.localeOf(context).toLanguageTag();

    Future<void> pickDay() async {
      final now = ref.read(clockProvider)();
      final picked = await showDatePicker(
        context: context,
        initialDate: selection.range.start,
        firstDate: now.subtract(const Duration(days: 90)),
        lastDate: now,
      );
      if (picked != null) controller.selectPreset(RangePreset.day, day: picked);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownMenu<String>(
                    // Rebuild when the selection changes from outside (e.g.
                    // the detail sheet's "View route history").
                    key: ValueKey(selection.vehicleId),
                    expandedInsets: EdgeInsets.zero,
                    enabled: vehicles.isNotEmpty,
                    enableFilter: true,
                    requestFocusOnTap: true,
                    label: Text(l10n.vehicleLabel),
                    initialSelection: selection.vehicleId,
                    menuHeight: 320,
                    leadingIcon: const Icon(Icons.local_shipping_outlined),
                    dropdownMenuEntries: [
                      for (final v in vehicles)
                        DropdownMenuEntry(value: v.id, label: v.name),
                    ],
                    onSelected: (id) {
                      if (id != null) controller.selectVehicle(id);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                IconButton.filledTonal(
                  tooltip: l10n.dailyReportTitle,
                  onPressed: () => context.push(AppRoutes.dailyReport),
                  icon: const Icon(Icons.summarize_outlined),
                ),
                const SizedBox(width: AppSpacing.xs),
                const TrackShareMenu(),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            SegmentedButton<RangePreset>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: RangePreset.today,
                  label: Text(l10n.rangeToday),
                ),
                ButtonSegment(
                  value: RangePreset.last24Hours,
                  label: Text(l10n.rangeLast24h),
                ),
                ButtonSegment(
                  value: RangePreset.day,
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text(
                    selection.preset == RangePreset.day
                        ? DateFormat.MMMd(locale).format(selection.range.start)
                        : l10n.rangePickDate,
                  ),
                ),
              ],
              selected: {selection.preset},
              onSelectionChanged: (s) {
                final preset = s.first;
                if (preset == RangePreset.day) {
                  pickDay();
                } else {
                  controller.selectPreset(preset);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
