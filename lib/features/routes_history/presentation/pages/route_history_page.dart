import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/base_map.dart';
import '../../../../core/widgets/status_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../../vehicles/vehicles_providers.dart';
import '../../domain/entities/route_history.dart';
import '../controllers/route_history_controller.dart';
import '../widgets/history_filter_bar.dart';
import '../widgets/replay_panel.dart';
import '../widgets/route_layers.dart';

/// Route history with replay (F3).
class RouteHistoryPage extends ConsumerStatefulWidget {
  const RouteHistoryPage({this.initialVehicleId, super.key});

  /// Pre-selects a vehicle, e.g. when opened from the detail sheet.
  final String? initialVehicleId;

  @override
  ConsumerState<RouteHistoryPage> createState() => _RouteHistoryPageState();
}

class _RouteHistoryPageState extends ConsumerState<RouteHistoryPage> {
  final _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _applyInitialVehicle();
  }

  @override
  void didUpdateWidget(RouteHistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialVehicleId != widget.initialVehicleId) {
      _applyInitialVehicle();
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _applyInitialVehicle() {
    final id = widget.initialVehicleId;
    if (id == null) return;
    // Providers cannot be modified during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(historySelectionControllerProvider.notifier).selectVehicle(id);
      }
    });
  }

  void _fitRoute(RouteHistory route) {
    try {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: [for (final p in route.points) toLatLng(p.point)],
          padding: const EdgeInsets.all(AppSpacing.xl * 2),
          maxZoom: 16,
        ),
      );
    } on Object {
      // Map not laid out yet; it keeps its default camera.
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentRouteProvider, (_, next) {
      final route = next.value;
      if (route != null && !route.isEmpty) _fitRoute(route);
    });
    final hasRoute = ref.watch(
      currentRouteProvider.select((r) => r.value?.isEmpty == false),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            BaseMap(
              controller: _mapController,
              children: const [
                RoutePolylineLayer(),
                RouteLandmarksLayer(),
                ReplayMarkerLayer(),
              ],
            ),
            const Padding(
              padding: EdgeInsets.all(AppSpacing.m),
              child: HistoryFilterBar(),
            ),
            const Positioned.fill(top: 160, child: _HistoryStateOverlay()),
            if (hasRoute)
              const Positioned(
                left: AppSpacing.m,
                right: AppSpacing.m,
                bottom: AppSpacing.m,
                child: ReplayPanel(),
              ),
          ],
        ),
      ),
    );
  }
}

class _HistoryStateOverlay extends ConsumerWidget {
  const _HistoryStateOverlay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(historySelectionControllerProvider);
    final vehicles = ref.watch(vehicleListProvider);
    final route = ref.watch(currentRouteProvider);

    StatusPanel errorPanel(Object error, VoidCallback retry) {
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
            : retry,
      );
    }

    final Widget? panel;
    if (vehicles.error case final error?) {
      panel = errorPanel(error, () => ref.invalidate(vehicleListProvider));
    } else if (selection.vehicleId == null) {
      panel = StatusPanel(
        icon: Icons.route_rounded,
        title: l10n.historyPickTitle,
        message: l10n.historyPickBody,
      );
    } else if (route.error case final error?) {
      panel = errorPanel(error, () => ref.invalidate(currentRouteProvider));
    } else if (route.isLoading) {
      panel = StatusPanel.loading(message: l10n.historyLoading);
    } else if (route.value?.isEmpty ?? false) {
      panel = StatusPanel(
        icon: Icons.location_off_outlined,
        title: l10n.historyEmptyTitle,
        message: l10n.historyEmptyBody,
        actionLabel: l10n.changeRange,
        onAction: () => ref
            .read(historySelectionControllerProvider.notifier)
            .selectPreset(RangePreset.last24Hours),
      );
    } else {
      panel = null;
    }
    if (panel == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.all(AppSpacing.l), child: panel);
  }
}
