// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geofence_editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Editor for a new zone ([initial] null) or an existing one.

@ProviderFor(GeofenceEditor)
final geofenceEditorProvider = GeofenceEditorFamily._();

/// Editor for a new zone ([initial] null) or an existing one.
final class GeofenceEditorProvider
    extends $NotifierProvider<GeofenceEditor, GeofenceDraft> {
  /// Editor for a new zone ([initial] null) or an existing one.
  GeofenceEditorProvider._({
    required GeofenceEditorFamily super.from,
    required Geofence? super.argument,
  }) : super(
         retry: null,
         name: r'geofenceEditorProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$geofenceEditorHash();

  @override
  String toString() {
    return r'geofenceEditorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GeofenceEditor create() => GeofenceEditor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeofenceDraft value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeofenceDraft>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GeofenceEditorProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$geofenceEditorHash() => r'cf3d62f6447781d040a16d9efdabb250bb7ff391';

/// Editor for a new zone ([initial] null) or an existing one.

final class GeofenceEditorFamily extends $Family
    with
        $ClassFamilyOverride<
          GeofenceEditor,
          GeofenceDraft,
          GeofenceDraft,
          GeofenceDraft,
          Geofence?
        > {
  GeofenceEditorFamily._()
    : super(
        retry: null,
        name: r'geofenceEditorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Editor for a new zone ([initial] null) or an existing one.

  GeofenceEditorProvider call(Geofence? initial) =>
      GeofenceEditorProvider._(argument: initial, from: this);

  @override
  String toString() => r'geofenceEditorProvider';
}

/// Editor for a new zone ([initial] null) or an existing one.

abstract class _$GeofenceEditor extends $Notifier<GeofenceDraft> {
  late final _$args = ref.$arg as Geofence?;
  Geofence? get initial => _$args;

  GeofenceDraft build(Geofence? initial);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<GeofenceDraft, GeofenceDraft>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GeofenceDraft, GeofenceDraft>,
              GeofenceDraft,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
