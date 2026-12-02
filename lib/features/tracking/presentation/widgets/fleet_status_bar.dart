import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../../vehicles/presentation/vehicle_status_style.dart';
import '../controllers/live_fleet_controller.dart';

/// Floating summary: how many vehicles are moving, idle and offline.
class FleetStatusBar extends ConsumerWidget {
  const FleetStatusBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(fleetStatusCountsProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, status) in VehicleStatus.values.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.m),
              _StatusCount(status: status, count: counts[status] ?? 0),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusCount extends StatelessWidget {
  const _StatusCount({required this.status, required this.count});

  final VehicleStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: status.label(l10n),
      child: Semantics(
        label: l10n.statusCount(count, status.label(l10n)),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: 16, color: status.color(theme.brightness)),
            const SizedBox(width: AppSpacing.xs),
            Text('$count', style: theme.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
