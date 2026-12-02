// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(HistorySelectionController)
final historySelectionControllerProvider =
    HistorySelectionControllerProvider._();

final class HistorySelectionControllerProvider
    extends $NotifierProvider<HistorySelectionController, HistorySelection> {
  HistorySelectionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historySelectionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historySelectionControllerHash();

  @$internal
  @override
  HistorySelectionController create() => HistorySelectionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistorySelection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistorySelection>(value),
    );
  }
}

String _$historySelectionControllerHash() =>
    r'43d8e548743b8e86eee33fca12e995858cd10530';

abstract class _$HistorySelectionController
    extends $Notifier<HistorySelection> {
  HistorySelection build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<HistorySelection, HistorySelection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HistorySelection, HistorySelection>,
              HistorySelection,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// The route for the current selection; null until a vehicle is picked.

@ProviderFor(currentRoute)
final currentRouteProvider = CurrentRouteProvider._();

/// The route for the current selection; null until a vehicle is picked.

final class CurrentRouteProvider
    extends
        $FunctionalProvider<
          AsyncValue<RouteHistory?>,
          RouteHistory?,
          FutureOr<RouteHistory?>
        >
    with $FutureModifier<RouteHistory?>, $FutureProvider<RouteHistory?> {
  /// The route for the current selection; null until a vehicle is picked.
  CurrentRouteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentRouteProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentRouteHash();

  @$internal
  @override
  $FutureProviderElement<RouteHistory?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RouteHistory?> create(Ref ref) {
    return currentRoute(ref);
  }
}

String _$currentRouteHash() => r'5e9aef6a476336c101a7906eb10e5d2d296cdcbf';

/// Playback clock for the replay. Null while there is nothing to play.
///
/// Advances on a ~30 fps timer using real elapsed time, so playback speed
/// stays correct even when frames are dropped.

@ProviderFor(ReplayController)
final replayControllerProvider = ReplayControllerProvider._();

/// Playback clock for the replay. Null while there is nothing to play.
///
/// Advances on a ~30 fps timer using real elapsed time, so playback speed
/// stays correct even when frames are dropped.
final class ReplayControllerProvider
    extends $NotifierProvider<ReplayController, ReplayState?> {
  /// Playback clock for the replay. Null while there is nothing to play.
  ///
  /// Advances on a ~30 fps timer using real elapsed time, so playback speed
  /// stays correct even when frames are dropped.
  ReplayControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'replayControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$replayControllerHash();

  @$internal
  @override
  ReplayController create() => ReplayController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReplayState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReplayState?>(value),
    );
  }
}

String _$replayControllerHash() => r'eb503f51985431c85b3ad2a57e46cc97b54bf541';

/// Playback clock for the replay. Null while there is nothing to play.
///
/// Advances on a ~30 fps timer using real elapsed time, so playback speed
/// stays correct even when frames are dropped.

abstract class _$ReplayController extends $Notifier<ReplayState?> {
  ReplayState? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ReplayState?, ReplayState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReplayState?, ReplayState?>,
              ReplayState?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Interpolated marker for the current replay time.

@ProviderFor(replayFrame)
final replayFrameProvider = ReplayFrameProvider._();

/// Interpolated marker for the current replay time.

final class ReplayFrameProvider
    extends $FunctionalProvider<ReplayFrame?, ReplayFrame?, ReplayFrame?>
    with $Provider<ReplayFrame?> {
  /// Interpolated marker for the current replay time.
  ReplayFrameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'replayFrameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$replayFrameHash();

  @$internal
  @override
  $ProviderElement<ReplayFrame?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReplayFrame? create(Ref ref) {
    return replayFrame(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReplayFrame? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReplayFrame?>(value),
    );
  }
}

String _$replayFrameHash() => r'ed2af25a61088d4a8d576cf2252e6dca7074f40e';
