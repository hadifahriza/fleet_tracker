import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../vehicles/presentation/widgets/vehicle_status_chip.dart';
import '../controllers/live_fleet_controller.dart';
import '../formatters.dart';

/// Opens the detail sheet (F2). Dismissible by swiping down or tapping the
/// map behind it.
Future<void> showVehicleDetailSheet(BuildContext context, String vehicleId) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      enableDrag: true,
      useSafeArea: true,
      builder: (_) => VehicleDetailSheet(vehicleId: vehicleId),
    );

/// Name, status, speed, battery and last-seen time. Stays live while open
/// because it watches the same stream as the map.
class VehicleDetailSheet extends ConsumerWidget {
  const VehicleDetailSheet({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final live = ref.watch(liveVehicleProvider(vehicleId));
    if (live == null) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final now = ref.watch(clockProvider)();
    final position = live.position;
    final battery = position.batteryPercent;

    // Scrolls rather than overflowing at large system text scales.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.l,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(live.vehicle.name, style: theme.textTheme.titleMedium),
                    Text(
                      live.vehicle.plateNumber,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              VehicleStatusChip(status: live.status),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          Row(
            children: [
              _Metric(
                icon: Icons.speed_rounded,
                label: l10n.speedLabel,
                value: l10n.speedValue(position.speedKmh.round()),
              ),
              _Metric(
                icon: Icons.battery_std_rounded,
                label: l10n.batteryLabel,
                value: battery == null
                    ? l10n.notReported
                    : l10n.batteryValue(battery),
              ),
              _Metric(
                icon: Icons.schedule_rounded,
                label: l10n.lastSeenLabel,
                value: formatLastSeen(l10n, position.recordedAt, now),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          // Side by side, so the sheet stays short enough to swipe away.
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.go(AppRoutes.historyFor(vehicleId));
                  },
                  icon: const Icon(Icons.route_rounded),
                  label: Text(l10n.viewRouteHistory),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('assign-stops'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push(AppRoutes.assignStops(vehicleId));
                  },
                  icon: const Icon(Icons.pin_drop_outlined),
                  label: Text(l10n.assignStops),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: AppSpacing.xs),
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
