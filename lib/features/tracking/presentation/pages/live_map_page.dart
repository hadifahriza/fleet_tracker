import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/base_map.dart';
import '../../../../core/widgets/status_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../geofence/domain/entities/geofence.dart';
import '../../../geofence/domain/entities/geofence_event.dart';
import '../../../geofence/presentation/controllers/geofence_list_controller.dart';
import '../../../geofence/presentation/controllers/geofence_monitor.dart';
import '../../../geofence/presentation/geofence_formatters.dart';
import '../../../geofence/presentation/widgets/geofence_layers.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/live_vehicle.dart';
import '../controllers/device_location_controller.dart';
import '../controllers/live_fleet_controller.dart';
import '../location_flow.dart';
import '../widgets/fleet_status_bar.dart';
import '../widgets/vehicle_detail_sheet.dart';
import '../widgets/vehicle_markers_layer.dart';

/// Home screen (F1): the map fills the screen; everything else floats.
class LiveMapPage extends ConsumerStatefulWidget {
  const LiveMapPage({super.key});

  @override
  ConsumerState<LiveMapPage> createState() => _LiveMapPageState();
}

class _LiveMapPageState extends ConsumerState<LiveMapPage> {
  final _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// One snackbar per batch: the first event, plus a count of the rest.
  void _announce(List<GeofenceEvent> events) {
    final l10n = AppLocalizations.of(context);
    final first = events.first;
    final vehicle = ref.read(liveVehicleProvider(first.vehicleId));
    String zoneName = first.geofenceId;
    for (final z
        in ref.read(geofenceListProvider).value ?? const <Geofence>[]) {
      if (z.id == first.geofenceId) zoneName = z.name;
    }
    final message = describeGeofenceEvent(
      l10n,
      first,
      vehicleName: vehicle?.vehicle.name ?? first.vehicleId,
      zoneName: zoneName,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            events.length == 1
                ? message
                : l10n.geofenceMoreEvents(message, events.length - 1),
          ),
        ),
      );
  }

  Future<void> _locateMe() async {
    final point = await locateDevice(context, ref);
    if (point != null) _mapController.move(toLatLng(point), 15);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myLocation = ref.watch(deviceLocationControllerProvider);

    ref
      ..listen(liveFleetProvider, (_, next) {
        if (next.error is SessionExpiredFailure) {
          ref.read(authControllerProvider.notifier).onSessionExpired();
        }
      })
      // Listening also keeps geofence detection running with the map.
      ..listen(geofenceMonitorProvider, (_, events) {
        if (events.isNotEmpty) _announce(events);
      });

    return Scaffold(
      body: Stack(
        children: [
          BaseMap(
            controller: _mapController,
            children: [
              const GeofenceZonesLayer(),
              VehicleMarkersLayer(
                onVehicleTap: (id) => showVehicleDetailSheet(context, id),
              ),
              if (myLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: toLatLng(myLocation),
                      child: const _MyLocationDot(),
                    ),
                  ],
                ),
            ],
          ),
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.m),
              child: Align(
                alignment: Alignment.topCenter,
                child: FleetStatusBar(),
              ),
            ),
          ),
          const _FleetStateOverlay(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.myLocation,
        onPressed: _locateMe,
        child: const Icon(Icons.my_location_rounded),
      ),
    );
  }
}

/// Loading, empty and error states for the live map, each with one fix.
class _FleetStateOverlay extends ConsumerWidget {
  const _FleetStateOverlay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fleet = ref.watch(liveFleetProvider);
    final simulatorOn = ref.watch(
      settingsControllerProvider.select((s) => s.simulatorEnabled),
    );

    void retry() => ref.invalidate(liveFleetProvider);
    void enableSimulator() {
      final settings = ref.read(settingsControllerProvider);
      ref
          .read(settingsControllerProvider.notifier)
          .update(settings.copyWith(simulatorEnabled: true));
    }

    final Widget? panel = switch (fleet) {
      // The connection dropped after the map had data: keep the last
      // positions on screen while the repository reconnects by itself.
      AsyncValue(error: NetworkFailure(), hasValue: true) => const Align(
        alignment: Alignment.bottomCenter,
        child: _ReconnectingBanner(),
      ),
      AsyncValue(:final Object error) when error is! SessionExpiredFailure =>
        StatusPanel(
          icon: Icons.wifi_off_rounded,
          title: l10n.errorTitle,
          message: asFailure(error).message(l10n),
          actionLabel: error is RealtimeNotConfiguredFailure
              ? l10n.turnOnSimulator
              : l10n.tryAgain,
          onAction: error is RealtimeNotConfiguredFailure
              ? enableSimulator
              : retry,
        ),
      AsyncValue(hasValue: false) => StatusPanel.loading(
        message: l10n.mapConnecting,
      ),
      AsyncValue<List<LiveVehicle>>(:final value?) when value.isEmpty =>
        StatusPanel(
          icon: Icons.local_shipping_outlined,
          title: l10n.mapEmptyTitle,
          message: l10n.mapEmptyBody,
          actionLabel: simulatorOn ? l10n.tryAgain : l10n.turnOnSimulator,
          onAction: simulatorOn ? retry : enableSimulator,
        ),
      _ => null,
    };
    if (panel == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.all(AppSpacing.l), child: panel);
  }
}

class _ReconnectingBanner extends StatelessWidget {
  const _ReconnectingBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpacing.s),
            Flexible(child: Text(l10n.mapReconnecting)),
          ],
        ),
      ),
    );
  }
}

class _MyLocationDot extends StatelessWidget {
  const _MyLocationDot();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: scheme.primary,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.surface, width: 3),
        ),
      ),
    );
  }
}
