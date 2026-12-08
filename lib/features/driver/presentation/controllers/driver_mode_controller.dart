import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/core_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/device_fix.dart';
import '../../domain/entities/driver_shift.dart';
import '../../driver_providers.dart';

part 'driver_mode_controller.g.dart';

/// What the Driver mode section shows.
class DriverModeState {
  const DriverModeState({
    this.restoring = true,
    this.shift,
    this.queued = 0,
    this.lastUploadAt,
    this.locationFailure,
    this.uploadFailure,
    this.position,
  });

  /// True until the saved shift and queue size have been read at startup.
  final bool restoring;
  final DriverShift? shift;

  /// Samples recorded but not yet accepted by the server.
  final int queued;
  final DateTime? lastUploadAt;

  /// GPS (or recording) problem, cleared by the next good fix.
  final Failure? locationFailure;

  /// Last upload problem, cleared by the next successful upload.
  final Failure? uploadFailure;

  /// Where the phone was at the last recorded fix. Null until the first
  /// fix of the shift.
  final GeoPoint? position;

  bool get onShift => shift != null;

  DriverModeState copyWith({
    bool? restoring,
    DriverShift? Function()? shift,
    int? queued,
    DateTime? lastUploadAt,
    Failure? Function()? locationFailure,
    Failure? Function()? uploadFailure,
    GeoPoint? Function()? position,
  }) => DriverModeState(
    restoring: restoring ?? this.restoring,
    shift: shift != null ? shift() : this.shift,
    queued: queued ?? this.queued,
    lastUploadAt: lastUploadAt ?? this.lastUploadAt,
    locationFailure: locationFailure != null
        ? locationFailure()
        : this.locationFailure,
    uploadFailure: uploadFailure != null ? uploadFailure() : this.uploadFailure,
    position: position != null ? position() : this.position,
  );
}

/// Runs driver mode: records GPS while on shift and sends the queue.
///
/// Watched by `appGateProvider` only while a driver is signed in, so it
/// runs exactly then, whichever screen is open, and never for an admin.
/// Signing out disposes it: GPS and uploads stop (ADR-004: "send only while
/// signed in and on shift"). A driver's sign out ends the shift first
/// (`signOutDriver`); if the session expires instead, the shift stays saved
/// and resumes at the next driver sign in.
///
/// - Fixes are recorded one at a time, in arrival order.
/// - Every [AppConstants.driverFlushInterval] the queue is sent if it has
///   anything in it, including after the shift ended. After a failure the
///   next attempt waits for [UploadBackoff].
@riverpod
class DriverMode extends _$DriverMode {
  StreamSubscription<void>? _fixes;
  Timer? _timer;
  DeviceFix? _lastKept;
  Future<void> _recording = Future.value();
  bool _flushing = false;
  int _failures = 0;
  DateTime? _nextAttempt;

  @override
  DriverModeState build() {
    ref.onDispose(() {
      _stopGps();
      _timer?.cancel();
    });
    unawaited(_restore());
    return const DriverModeState();
  }

  DateTime _now() => ref.read(clockProvider)();

  Future<void> _restore() async {
    final shift = (await ref.read(
      getCurrentShiftUseCaseProvider,
    )()).getOrElse((_) => null);
    final queued = (await ref.read(
      countQueuedPositionsUseCaseProvider,
    )()).getOrElse((_) => 0);
    if (!ref.mounted) return;
    state = state.copyWith(
      restoring: false,
      shift: () => shift,
      queued: queued,
    );
    if (shift != null) _startGps(shift);
    _timer = Timer.periodic(AppConstants.driverFlushInterval, (_) {
      unawaited(_flush());
    });
    if (queued > 0) unawaited(_flush());
  }

  /// Starts a shift as [vehicleId]. The caller has already dealt with
  /// location permission. Returns the failure to show, if any.
  Future<Failure?> start(String vehicleId) async {
    if (state.shift?.vehicleId == vehicleId) return null;
    final result = await ref.read(startShiftUseCaseProvider)(vehicleId);
    if (!ref.mounted) return null;
    switch (result) {
      case Left(:final value):
        return value;
      case Right(:final value):
        _stopGps();
        // A new shift starts with a new list of destinations.
        await ref.read(clearItineraryUseCaseProvider)();
        if (!ref.mounted) return null;
        state = state.copyWith(
          shift: () => value,
          locationFailure: () => null,
          position: () => null,
        );
        _startGps(value);
        return null;
    }
  }

  /// Ends the shift and sends what is left right away.
  Future<Failure?> end() async {
    final result = await ref.read(endShiftUseCaseProvider)();
    if (!ref.mounted) return null;
    if (result case Left(:final value)) return value;
    _stopGps();
    state = state.copyWith(
      shift: () => null,
      locationFailure: () => null,
      position: () => null,
    );
    // The destinations belonged to this shift.
    await ref.read(clearItineraryUseCaseProvider)();
    await sendNow();
    return null;
  }

  /// Sends the queue now, ignoring the retry wait ("Send now").
  Future<void> sendNow() {
    _nextAttempt = null;
    return _flush();
  }

  void _startGps(DriverShift shift) {
    _lastKept = null;
    _fixes = ref
        .read(driverLocationRepositoryProvider)
        .watchFixes()
        .listen(
          (event) => event.fold(
            (failure) => state = state.copyWith(locationFailure: () => failure),
            // Serialised, so a slow write cannot reorder samples.
            (fix) => _recording = _recording.then((_) => _record(shift, fix)),
          ),
        );
  }

  void _stopGps() {
    unawaited(_fixes?.cancel());
    _fixes = null;
  }

  Future<void> _record(DriverShift shift, DeviceFix fix) async {
    if (!ref.mounted || state.shift != shift) return;
    final result = await ref.read(recordDriverFixUseCaseProvider)(
      shift,
      fix,
      lastKept: _lastKept,
    );
    if (!ref.mounted) return;
    switch (result) {
      case Left(:final value):
        state = state.copyWith(locationFailure: () => value);
      case Right(value: true):
        _lastKept = fix;
        state = state.copyWith(
          queued: state.queued + 1,
          locationFailure: () => null,
          position: () => fix.point,
        );
      case Right():
        if (state.locationFailure != null) {
          state = state.copyWith(locationFailure: () => null);
        }
    }
  }

  Future<void> _flush() async {
    if (_flushing || state.queued == 0) return;
    final now = _now();
    if (_nextAttempt != null && now.isBefore(_nextAttempt!)) return;
    _flushing = true;
    try {
      await _recording; // do not race a write in progress
      final result = await ref.read(flushPositionQueueUseCaseProvider)();
      if (!ref.mounted) return;
      final queued = (await ref.read(
        countQueuedPositionsUseCaseProvider,
      )()).getOrElse((_) => state.queued);
      if (!ref.mounted) return;
      switch (result) {
        case Left(:final value):
          _failures++;
          _nextAttempt = _now().add(
            ref.read(uploadBackoffProvider).delayFor(_failures),
          );
          state = state.copyWith(queued: queued, uploadFailure: () => value);
        case Right():
          _failures = 0;
          _nextAttempt = null;
          state = state.copyWith(
            queued: queued,
            lastUploadAt: _now(),
            uploadFailure: () => null,
          );
      }
    } finally {
      _flushing = false;
    }
  }
}

/// Whether this phone may send location in the background. False means
/// driver mode only sends while the app is open. Re-read after asking.
@riverpod
Future<bool> driverBackgroundAccess(Ref ref) =>
    ref.watch(driverLocationRepositoryProvider).hasBackgroundAccess();
