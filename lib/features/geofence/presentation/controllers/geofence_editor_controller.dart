import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/geofence.dart';
import '../../geofence_providers.dart';

part 'geofence_editor_controller.g.dart';

enum GeofenceShape { circle, polygon }

/// What the editor holds while the user draws. Both shapes keep their own
/// data, so switching shape and back loses nothing.
class GeofenceDraft {
  const GeofenceDraft({
    required this.id,
    required this.isNew,
    this.name = '',
    this.shape = GeofenceShape.circle,
    this.center,
    this.radiusMeters = defaultRadiusMeters,
    this.vertices = const [],
    this.issue,
    this.saving = false,
  });

  factory GeofenceDraft.from(Geofence zone) => switch (zone) {
    CircleGeofence(:final center, :final radiusMeters) => GeofenceDraft(
      id: zone.id,
      isNew: false,
      name: zone.name,
      center: center,
      radiusMeters: radiusMeters,
    ),
    PolygonGeofence(:final vertices) => GeofenceDraft(
      id: zone.id,
      isNew: false,
      name: zone.name,
      shape: GeofenceShape.polygon,
      vertices: vertices,
    ),
  };

  static const double defaultRadiusMeters = 200;

  final String id;
  final bool isNew;
  final String name;
  final GeofenceShape shape;
  final GeoPoint? center;
  final double radiusMeters;
  final List<GeoPoint> vertices;

  /// The last validation problem, shown next to the field it concerns.
  final ValidationIssue? issue;
  final bool saving;

  /// Enough has been drawn to build a zone; the rest is up to validation.
  bool get canSave =>
      !saving &&
      switch (shape) {
        GeofenceShape.circle => center != null,
        GeofenceShape.polygon => vertices.length >= 3,
      };

  /// Null until [canSave].
  Geofence? toGeofence() {
    if (!canSave) return null;
    final trimmed = name.trim();
    return switch (shape) {
      GeofenceShape.circle => CircleGeofence(
        id: id,
        name: trimmed,
        center: center!,
        radiusMeters: radiusMeters,
      ),
      GeofenceShape.polygon => PolygonGeofence(
        id: id,
        name: trimmed,
        vertices: vertices,
      ),
    };
  }

  GeofenceDraft copyWith({
    String? name,
    GeofenceShape? shape,
    GeoPoint? center,
    double? radiusMeters,
    List<GeoPoint>? vertices,
    ValidationIssue? Function()? issue,
    bool? saving,
  }) => GeofenceDraft(
    id: id,
    isNew: isNew,
    name: name ?? this.name,
    shape: shape ?? this.shape,
    center: center ?? this.center,
    radiusMeters: radiusMeters ?? this.radiusMeters,
    vertices: vertices ?? this.vertices,
    issue: issue == null ? this.issue : issue(),
    saving: saving ?? this.saving,
  );
}

/// Editor for a new zone ([initial] null) or an existing one.
@riverpod
class GeofenceEditor extends _$GeofenceEditor {
  @override
  GeofenceDraft build(Geofence? initial) => initial == null
      ? GeofenceDraft(id: ref.read(geofenceIdGeneratorProvider)(), isNew: true)
      : GeofenceDraft.from(initial);

  void setName(String name) => state = state.copyWith(
    name: name,
    issue: () =>
        state.issue == ValidationIssue.emptyGeofenceName ? null : state.issue,
  );

  void setShape(GeofenceShape shape) =>
      state = state.copyWith(shape: shape, issue: () => null);

  void setRadius(double meters) =>
      state = state.copyWith(radiusMeters: meters, issue: () => null);

  /// A tap places the circle's centre or adds the next polygon point.
  void tapMap(GeoPoint point) => state = switch (state.shape) {
    GeofenceShape.circle => state.copyWith(center: point, issue: () => null),
    GeofenceShape.polygon => state.copyWith(
      vertices: [...state.vertices, point],
      issue: () => null,
    ),
  };

  void undoVertex() {
    if (state.vertices.isEmpty) return;
    state = state.copyWith(
      vertices: state.vertices.sublist(0, state.vertices.length - 1),
      issue: () => null,
    );
  }

  void clearVertices() =>
      state = state.copyWith(vertices: const [], issue: () => null);

  /// Saves the draft. Returns null on success, otherwise the failure. A
  /// validation failure is also kept in [GeofenceDraft.issue].
  Future<Failure?> save() async {
    final zone = state.toGeofence();
    if (zone == null) return null;
    state = state.copyWith(saving: true, issue: () => null);
    final result = await ref.read(saveGeofenceUseCaseProvider)(zone);
    if (!ref.mounted) return result.getLeft().toNullable();
    return result.fold(
      (failure) {
        state = state.copyWith(
          saving: false,
          issue: () => failure is ValidationFailure ? failure.issue : null,
        );
        return failure;
      },
      (_) {
        state = state.copyWith(saving: false);
        return null;
      },
    );
  }
}
