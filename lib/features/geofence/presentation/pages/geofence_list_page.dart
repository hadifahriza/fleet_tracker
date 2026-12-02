import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' show Left;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/status_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../vehicles/presentation/vehicle_names.dart';
import '../../domain/entities/geofence.dart';
import '../../domain/entities/geofence_event.dart';
import '../../geofence_providers.dart';
import '../controllers/geofence_list_controller.dart';
import '../geofence_formatters.dart';

/// Zones tab (F5): the saved zones and today's enter/exit log.
class GeofenceListPage extends StatelessWidget {
  const GeofenceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.zonesTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.zonesTabList),
              Tab(text: l10n.zonesTabActivity),
            ],
          ),
        ),
        body: const TabBarView(children: [_ZoneList(), _ActivityList()]),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => context.push(AppRoutes.newZone),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.newZone),
        ),
      ),
    );
  }
}

class _ZoneList extends ConsumerWidget {
  const _ZoneList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(geofenceListProvider)) {
      AsyncValue(:final Object error) => _Padded(
        StatusPanel(
          icon: Icons.error_outline_rounded,
          title: l10n.errorTitle,
          message: asFailure(error).message(l10n),
          actionLabel: l10n.tryAgain,
          onAction: () => ref.invalidate(geofenceListProvider),
        ),
      ),
      AsyncValue<List<Geofence>>(:final value?) when value.isEmpty => _Padded(
        StatusPanel(
          icon: Icons.fence_outlined,
          title: l10n.zonesEmptyTitle,
          message: l10n.zonesEmptyBody,
        ),
      ),
      AsyncValue<List<Geofence>>(:final value?) => ListView.builder(
        // Room for the FAB over the last row.
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: value.length,
        itemBuilder: (context, i) => _ZoneTile(value[i]),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _ZoneTile extends ConsumerWidget {
  const _ZoneTile(this.zone);
  final Geofence zone;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteZoneTitle(zone.name)),
        content: Text(l10n.deleteZoneBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await ref.read(deleteGeofenceUseCaseProvider)(zone.id);
    if (result case Left(:final value) when context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(value.message(l10n))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (icon, summary) = switch (zone) {
      CircleGeofence(:final radiusMeters) => (
        Icons.circle_outlined,
        l10n.zoneCircleSummary(formatRadius(l10n, radiusMeters)),
      ),
      PolygonGeofence(:final vertices) => (
        Icons.pentagon_outlined,
        l10n.zonePolygonSummary(vertices.length),
      ),
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(zone.name),
      subtitle: Text(summary),
      onTap: () => context.push(AppRoutes.zone(zone.id)),
      trailing: IconButton(
        tooltip: l10n.delete,
        icon: const Icon(Icons.delete_outline_rounded),
        onPressed: () => _confirmDelete(context, ref),
      ),
    );
  }
}

class _ActivityList extends ConsumerWidget {
  const _ActivityList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final zones = {
      for (final z in ref.watch(geofenceListProvider).value ?? <Geofence>[])
        z.id: z.name,
    };
    final names = ref.watch(vehicleNamesProvider);
    final time = DateFormat.Hm(Localizations.localeOf(context).toString());

    return switch (ref.watch(todayGeofenceEventsProvider)) {
      AsyncValue(:final Object error) => _Padded(
        StatusPanel(
          icon: Icons.error_outline_rounded,
          title: l10n.errorTitle,
          message: asFailure(error).message(l10n),
          actionLabel: l10n.tryAgain,
          onAction: () => ref.invalidate(todayGeofenceEventsProvider),
        ),
      ),
      AsyncValue<List<GeofenceEvent>>(:final value?) when value.isEmpty =>
        _Padded(
          StatusPanel(
            icon: Icons.timeline_rounded,
            title: l10n.activityEmptyTitle,
            message: l10n.activityEmptyBody,
          ),
        ),
      AsyncValue<List<GeofenceEvent>>(:final value?) => ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: value.length,
        itemBuilder: (context, i) {
          final e = value[i];
          final entered = e.transition == GeofenceTransition.enter;
          return ListTile(
            leading: Icon(
              entered ? Icons.login_rounded : Icons.logout_rounded,
              color: entered ? AppColors.success : AppColors.warning,
            ),
            title: Text(
              describeGeofenceEvent(
                l10n,
                e,
                vehicleName: names[e.vehicleId] ?? e.vehicleId,
                zoneName: zones[e.geofenceId] ?? e.geofenceId,
              ),
            ),
            trailing: Text(time.format(e.at)),
          );
        },
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _Padded extends StatelessWidget {
  const _Padded(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.all(AppSpacing.l), child: child);
}
