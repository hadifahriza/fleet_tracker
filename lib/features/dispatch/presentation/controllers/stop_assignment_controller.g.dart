// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stop_assignment_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Edits one vehicle's stops, a day at a time, from today onwards.
///
/// Edits stay local until [save], so an admin can reorder freely and the
/// driver never sees a half-made round.

@ProviderFor(StopAssignment)
final stopAssignmentProvider = StopAssignmentFamily._();

/// Edits one vehicle's stops, a day at a time, from today onwards.
///
/// Edits stay local until [save], so an admin can reorder freely and the
/// driver never sees a half-made round.
final class StopAssignmentProvider
    extends $NotifierProvider<StopAssignment, StopAssignmentState> {
  /// Edits one vehicle's stops, a day at a time, from today onwards.
  ///
  /// Edits stay local until [save], so an admin can reorder freely and the
  /// driver never sees a half-made round.
  StopAssignmentProvider._({
    required StopAssignmentFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stopAssignmentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stopAssignmentHash();

  @override
  String toString() {
    return r'stopAssignmentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  StopAssignment create() => StopAssignment();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StopAssignmentState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StopAssignmentState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StopAssignmentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stopAssignmentHash() => r'd6d825e1e8e46f270e5c74ca3e0dfcfa4be036c9';

/// Edits one vehicle's stops, a day at a time, from today onwards.
///
/// Edits stay local until [save], so an admin can reorder freely and the
/// driver never sees a half-made round.

final class StopAssignmentFamily extends $Family
    with
        $ClassFamilyOverride<
          StopAssignment,
          StopAssignmentState,
          StopAssignmentState,
          StopAssignmentState,
          String
        > {
  StopAssignmentFamily._()
    : super(
        retry: null,
        name: r'stopAssignmentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Edits one vehicle's stops, a day at a time, from today onwards.
  ///
  /// Edits stay local until [save], so an admin can reorder freely and the
  /// driver never sees a half-made round.

  StopAssignmentProvider call(String vehicleId) =>
      StopAssignmentProvider._(argument: vehicleId, from: this);

  @override
  String toString() => r'stopAssignmentProvider';
}

/// Edits one vehicle's stops, a day at a time, from today onwards.
///
/// Edits stay local until [save], so an admin can reorder freely and the
/// driver never sees a half-made round.

abstract class _$StopAssignment extends $Notifier<StopAssignmentState> {
  late final _$args = ref.$arg as String;
  String get vehicleId => _$args;

  StopAssignmentState build(String vehicleId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<StopAssignmentState, StopAssignmentState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StopAssignmentState, StopAssignmentState>,
              StopAssignmentState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
