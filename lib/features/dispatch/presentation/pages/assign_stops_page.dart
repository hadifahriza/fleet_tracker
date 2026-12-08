import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/geo.dart';
import '../../../../core/widgets/base_map.dart';
import '../../../../core/widgets/place_picker_page.dart';
import '../../../../core/widgets/status_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../tracking/presentation/controllers/live_fleet_controller.dart';
import '../../../vehicles/presentation/vehicle_names.dart';
import '../../domain/entities/stop_draft.dart';
import '../controllers/stop_assignment_controller.dart';

/// "-6.175392, 106.827153", as the driver's list shows it.
String _coordinates(GeoPoint p) =>
    '${p.latitude.toStringAsFixed(6)}, ${p.longitude.toStringAsFixed(6)}';

/// The admin's editor for one vehicle's stops: pick a day (today or later),
/// add stops on the map, drag them into visiting order, remove, save.
///
/// What is saved here is what the driver of that vehicle receives as the
/// shift's destinations.
class AssignStopsPage extends ConsumerWidget {
  const AssignStopsPage({required this.vehicleId, super.key});

  final String vehicleId;

  /// True when there is nothing to lose, or the admin chose to discard.
  Future<bool> _confirmDiscard(BuildContext context, WidgetRef ref) async {
    if (!ref.read(stopAssignmentProvider(vehicleId)).dirty) return true;
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.assignStopsDiscardTitle),
        content: Text(l10n.assignStopsDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            key: const Key('discard'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _shiftDay(BuildContext context, WidgetRef ref, int days) async {
    if (!await _confirmDiscard(context, ref)) return;
    await ref.read(stopAssignmentProvider(vehicleId).notifier).shiftDay(days);
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref
        .read(stopAssignmentProvider(vehicleId).notifier)
        .save();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(failure?.message(l10n) ?? l10n.assignStopsSaved),
        ),
      );
  }

  Future<void> _addStop(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stops = ref.read(stopAssignmentProvider(vehicleId)).stops;
    final start =
        (stops.isNotEmpty ? stops.last.point : null) ??
        ref.read(liveVehicleProvider(vehicleId))?.position.point ??
        AppConstants.defaultMapCenter;
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlacePickerPage(
          start: start,
          onSave: (name, point) async {
            final trimmed = name.trim();
            if (trimmed.isEmpty) return l10n.validationEmptyStopName;
            ref
                .read(stopAssignmentProvider(vehicleId).notifier)
                .add(StopDraft(name: trimmed, point: point));
            return null;
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(stopAssignmentProvider(vehicleId));
    final controller = ref.read(stopAssignmentProvider(vehicleId).notifier);
    final name = ref.watch(vehicleNamesProvider)[vehicleId] ?? vehicleId;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final editable = !state.loading && state.loadFailure == null;

    return PopScope(
      canPop: !state.dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard(context, ref) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.assignStopsTitle(name)),
          actions: [
            TextButton(
              key: const Key('assign-save'),
              onPressed: editable && state.dirty && !state.saving
                  ? () => _save(context, ref)
                  : null,
              child: Text(l10n.save),
            ),
          ],
        ),
        floatingActionButton: editable
            ? FloatingActionButton.extended(
                heroTag: null,
                onPressed: () => _addStop(context, ref),
                icon: const Icon(Icons.add_location_alt_rounded),
                label: Text(l10n.driverAddStop),
              )
            : null,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('assign-previous-day'),
                    tooltip: l10n.reportPreviousDay,
                    onPressed: controller.canGoBack
                        ? () => _shiftDay(context, ref, -1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      DateFormat.yMMMEd(locale).format(state.day),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    key: const Key('assign-next-day'),
                    tooltip: l10n.reportNextDay,
                    onPressed: () => _shiftDay(context, ref, 1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
            if (state.saving) const LinearProgressIndicator(),
            Expanded(
              child: switch (state) {
                StopAssignmentState(loading: true) => const Center(
                  child: CircularProgressIndicator(),
                ),
                StopAssignmentState(:final loadFailure?) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    child: StatusPanel(
                      icon: Icons.cloud_off_rounded,
                      title: l10n.errorTitle,
                      message: loadFailure.message(l10n),
                      actionLabel: l10n.tryAgain,
                      onAction: controller.retry,
                    ),
                  ),
                ),
                _ => _RoundEditor(vehicleId: vehicleId, state: state),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundEditor extends ConsumerWidget {
  const _RoundEditor({required this.vehicleId, required this.state});

  final String vehicleId;
  final StopAssignmentState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(stopAssignmentProvider(vehicleId).notifier);
    final stops = state.stops;
    final points = [for (final s in stops) s.point];

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: BaseMap(
            // Fit again when another day's round has loaded.
            key: ValueKey(state.day),
            initialCenter: points.isEmpty ? null : points.first,
            initialZoom: points.length == 1 ? 15 : null,
            initialFit: points,
            children: [
              if (points.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [for (final p in points) toLatLng(p)],
                      strokeWidth: 3,
                      color: theme.colorScheme.primary.withValues(alpha: 0.6),
                      pattern: StrokePattern.dashed(segments: const [8, 6]),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final (i, stop) in stops.indexed)
                    Marker(
                      point: toLatLng(stop.point),
                      width: 28,
                      height: 28,
                      child: _NumberBadge(number: i + 1),
                    ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.m,
            AppSpacing.m,
            AppSpacing.s,
          ),
          child: Text(
            stops.isEmpty ? l10n.assignStopsEmpty : l10n.assignStopsHint,
            style: theme.textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            // Room for the floating Add stop button.
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: stops.length,
            onReorder: controller.reorder,
            itemBuilder: (context, i) {
              final stop = stops[i];
              return ListTile(
                key: ObjectKey(stop),
                leading: _NumberBadge(number: i + 1),
                title: Text(stop.name),
                subtitle: Text(_coordinates(stop.point)),
                trailing: Padding(
                  // Keep clear of the drag handle on desktop.
                  padding: const EdgeInsets.only(right: AppSpacing.l),
                  child: IconButton(
                    tooltip: l10n.assignStopsRemove(stop.name),
                    onPressed: () => controller.removeAt(i),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.surface, width: 2),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
