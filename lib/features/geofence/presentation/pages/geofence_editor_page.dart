import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/base_map.dart';
import '../../../../core/widgets/status_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/geofence.dart';
import '../controllers/geofence_editor_controller.dart';
import '../controllers/geofence_list_controller.dart';
import '../geofence_formatters.dart';
import '../widgets/geofence_layers.dart';

/// Opens the editor for the zone with [zoneId], or for a new zone.
class GeofenceEditorPage extends ConsumerWidget {
  const GeofenceEditorPage({this.zoneId, super.key});

  final String? zoneId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = zoneId;
    if (id == null) return const GeofenceForm(initial: null);
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(geofenceByIdProvider(id))) {
      AsyncValue(value: final Geofence zone) => GeofenceForm(initial: zone),
      AsyncValue(:final Object error) => _Message(
        child: StatusPanel(
          icon: Icons.error_outline_rounded,
          title: l10n.errorTitle,
          message: asFailure(error).message(l10n),
        ),
      ),
      AsyncValue(hasValue: true) => _Message(
        child: StatusPanel(
          icon: Icons.fence_outlined,
          title: l10n.zoneNotFound,
        ),
      ),
      _ => const _Message(child: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(), body: child);
}

/// The geofence form (F5): name, shape, and the shape drawn on the map.
class GeofenceForm extends ConsumerStatefulWidget {
  const GeofenceForm({required this.initial, super.key});

  final Geofence? initial;

  @override
  ConsumerState<GeofenceForm> createState() => _GeofenceFormState();
}

class _GeofenceFormState extends ConsumerState<GeofenceForm> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  GeofenceEditorProvider get _provider =>
      geofenceEditorProvider(widget.initial);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final failure = await ref.read(_provider.notifier).save();
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
    } else if (failure is! ValidationFailure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(_provider);
    final editor = ref.read(_provider.notifier);
    final issue = draft.issue;
    String? errorFor(Set<ValidationIssue> issues) =>
        issue != null && issues.contains(issue)
        ? ValidationFailure(issue).message(l10n)
        : null;

    final initialCenter = switch (widget.initial) {
      CircleGeofence(:final center) => center,
      PolygonGeofence(:final vertices) => vertices.first,
      null => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(draft.isNew ? l10n.newZone : l10n.editZone),
        actions: [
          TextButton(
            onPressed: draft.canSave ? _save : null,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.s,
              AppSpacing.m,
              0,
            ),
            child: TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.zoneNameLabel,
                errorText: errorFor({ValidationIssue.emptyGeofenceName}),
              ),
              onChanged: editor.setName,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<GeofenceShape>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: GeofenceShape.circle,
                    icon: const Icon(Icons.circle_outlined),
                    label: Text(l10n.zoneShapeCircle),
                  ),
                  ButtonSegment(
                    value: GeofenceShape.polygon,
                    icon: const Icon(Icons.pentagon_outlined),
                    label: Text(l10n.zoneShapePolygon),
                  ),
                ],
                selected: {draft.shape},
                onSelectionChanged: (s) => editor.setShape(s.first),
              ),
            ),
          ),
          Expanded(
            child: BaseMap(
              initialCenter: initialCenter,
              initialZoom: initialCenter == null ? null : 15,
              onTap: editor.tapMap,
              children: [DraftLayer(draft: draft)],
            ),
          ),
          _ShapeControls(
            editor: editor,
            draft: draft,
            error: errorFor({
              ValidationIssue.geofenceRadiusOutOfRange,
              ValidationIssue.polygonTooFewVertices,
              ValidationIssue.polygonSelfIntersecting,
            }),
          ),
        ],
      ),
    );
  }
}

class _ShapeControls extends StatelessWidget {
  const _ShapeControls({required this.draft, required this.editor, this.error});

  final GeofenceDraft draft;
  final GeofenceEditor editor;
  final String? error;

  /// The slider covers the useful range; validation allows 10 m to 50 km
  /// for zones created by other clients.
  static const _minRadius = 50.0;
  static const _maxRadius = 5000.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          AppSpacing.s,
          AppSpacing.m,
          AppSpacing.m,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            switch (draft.shape) {
              GeofenceShape.circle => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.center == null
                        ? l10n.zoneCircleHint
                        : l10n.zoneRadiusLabel(
                            formatRadius(l10n, draft.radiusMeters),
                          ),
                  ),
                  Slider(
                    value: draft.radiusMeters.clamp(_minRadius, _maxRadius),
                    min: _minRadius,
                    max: _maxRadius,
                    divisions: 99,
                    label: formatRadius(l10n, draft.radiusMeters),
                    onChanged: editor.setRadius,
                  ),
                ],
              ),
              GeofenceShape.polygon => Row(
                children: [
                  Expanded(
                    child: Text(l10n.zonePolygonHint(draft.vertices.length)),
                  ),
                  IconButton(
                    tooltip: l10n.undoPoint,
                    onPressed: draft.vertices.isEmpty
                        ? null
                        : editor.undoVertex,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton(
                    tooltip: l10n.clearPoints,
                    onPressed: draft.vertices.isEmpty
                        ? null
                        : editor.clearVertices,
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
                ],
              ),
            },
            if (error != null)
              Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
