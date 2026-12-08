import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/geo.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../entities/device_fix.dart';
import '../entities/driver_shift.dart';
import '../entities/queued_position.dart';
import '../repositories/driver_repositories.dart';

/// Starts reporting this device as [vehicleId].
class StartShift {
  const StartShift(this._shifts, {Clock clock = systemClock}) : _clock = clock;

  final DriverShiftRepository _shifts;
  final Clock _clock;

  Future<Either<Failure, DriverShift>> call(String vehicleId) async {
    final shift = DriverShift(vehicleId: vehicleId, startedAt: _clock());
    final saved = await _shifts.saveShift(shift);
    return saved.map((_) => shift);
  }
}

/// Stops reporting. Samples already queued stay queued and are still sent:
/// they belong to the shift that just ended.
class EndShift {
  const EndShift(this._shifts);
  final DriverShiftRepository _shifts;

  Future<Either<Failure, Unit>> call() => _shifts.clearShift();
}

class GetCurrentShift {
  const GetCurrentShift(this._shifts);
  final DriverShiftRepository _shifts;

  Future<Either<Failure, DriverShift?>> call() => _shifts.currentShift();
}

/// Samples recorded but not yet sent, for the "waiting to upload" counter.
class CountQueuedPositions {
  const CountQueuedPositions(this._queue);
  final PositionQueueRepository _queue;

  Future<Either<Failure, int>> call() => _queue.count();
}

/// Decides which GPS fixes are worth sending.
///
/// Phones deliver a fix every second or so. Sending all of them would cost
/// battery and data, and replay gains nothing from them. A fix is kept when
/// it is accurate enough, at least [minInterval] after the last kept one,
/// and either:
/// - the vehicle moved [minDistanceMeters], or
/// - it turned [minHeadingChangeDeg] while moving (corners stay sharp), or
/// - [heartbeat] passed (a parked vehicle still reports, so it does not
///   show as offline).
class ThinDeviceFixes {
  const ThinDeviceFixes({
    this.maxAccuracyMeters = AppConstants.driverMaxFixAccuracyMeters,
    this.minInterval = AppConstants.driverMinFixInterval,
    this.minDistanceMeters = AppConstants.driverMinFixDistanceMeters,
    this.minHeadingChangeDeg = AppConstants.driverMinHeadingChangeDeg,
    this.heartbeat = AppConstants.driverHeartbeat,
  });

  final double maxAccuracyMeters;
  final Duration minInterval;
  final double minDistanceMeters;
  final double minHeadingChangeDeg;
  final Duration heartbeat;

  bool shouldKeep(DeviceFix fix, {DeviceFix? lastKept}) {
    if (fix.accuracyMeters > maxAccuracyMeters) return false;
    if (lastKept == null) return true;
    final elapsed = fix.recordedAt.difference(lastKept.recordedAt);
    if (elapsed < minInterval) return false; // also drops stale fixes
    if (elapsed >= heartbeat) return true;
    if (haversineKm(lastKept.point, fix.point) * 1000 >= minDistanceMeters) {
      return true;
    }
    final (a, b) = (lastKept.headingDeg, fix.headingDeg);
    final moving = (fix.speedKmh ?? 0) >= AppConstants.stationarySpeedKmh;
    return moving &&
        a != null &&
        b != null &&
        _angleBetween(a, b) >= minHeadingChangeDeg;
  }

  static double _angleBetween(double a, double b) {
    final d = (a - b).abs() % 360;
    return d > 180 ? 360 - d : d;
  }
}

/// Turns a GPS fix into a queued sample for the vehicle on shift.
///
/// Returns whether the fix was kept, so the caller can remember it as the
/// last kept fix for [ThinDeviceFixes].
class RecordDriverFix {
  const RecordDriverFix(
    this._queue, {
    ThinDeviceFixes thin = const ThinDeviceFixes(),
    int queueLimit = AppConstants.driverQueueLimit,
  }) : _thin = thin,
       _queueLimit = queueLimit;

  final PositionQueueRepository _queue;
  final ThinDeviceFixes _thin;
  final int _queueLimit;

  Future<Either<Failure, bool>> call(
    DriverShift shift,
    DeviceFix fix, {
    DeviceFix? lastKept,
  }) async {
    // A cached fix from before the shift is not part of it.
    if (fix.recordedAt.isBefore(shift.startedAt)) return const Right(false);
    if (!_thin.shouldKeep(fix, lastKept: lastKept)) return const Right(false);

    final position = VehiclePosition(
      vehicleId: shift.vehicleId,
      point: fix.point,
      headingDeg: fix.headingDeg ?? lastKept?.headingDeg ?? 0,
      speedKmh: math.max(0, fix.speedKmh ?? 0),
      recordedAt: fix.recordedAt,
    );
    final queued = await _queue.enqueue(position);
    if (queued.isLeft()) return queued.map((_) => false);
    final trimmed = await _queue.trimTo(_queueLimit);
    return trimmed.map((_) => true);
  }
}

/// What one flush achieved.
class FlushResult {
  const FlushResult({required this.sent, required this.dropped});

  static const nothing = FlushResult(sent: 0, dropped: 0);

  /// Samples the server accepted.
  final int sent;

  /// Samples the server rejected as invalid; removed so they cannot block
  /// the queue forever.
  final int dropped;

  FlushResult operator +(FlushResult other) =>
      FlushResult(sent: sent + other.sent, dropped: dropped + other.dropped);
}

/// Sends the offline queue to the server, oldest first, in batches.
///
/// - Each batch is split per vehicle (the endpoint is per vehicle). A
///   sample is removed from the queue only after the server accepted it,
///   so a crash or lost connection never loses data; at worst a batch is
///   sent twice, which the server ignores (uploads are idempotent).
/// - A network or server error (5xx, 408, 429) stops the flush and keeps
///   everything for the next attempt.
/// - Any other 4xx means the server will never accept that batch. It is
///   dropped and counted, otherwise one bad sample would block every later
///   one.
class FlushPositionQueue {
  const FlushPositionQueue(
    this._queue,
    this._upload, {
    int batchSize = AppConstants.driverUploadBatchSize,
  }) : _batchSize = batchSize;

  final PositionQueueRepository _queue;
  final PositionUploadRepository _upload;
  final int _batchSize;

  Future<Either<Failure, FlushResult>> call() async {
    var total = FlushResult.nothing;
    while (true) {
      final List<QueuedPosition> batch;
      switch (await _queue.oldest(_batchSize)) {
        case Left(:final value):
          return Left(value);
        case Right(:final value):
          batch = value;
      }
      if (batch.isEmpty) return Right(total);

      final byVehicle = <String, List<QueuedPosition>>{};
      for (final q in batch) {
        (byVehicle[q.position.vehicleId] ??= []).add(q);
      }
      for (final MapEntry(key: vehicleId, value: items) in byVehicle.entries) {
        final result = await _upload.upload(vehicleId, [
          for (final q in items) q.position,
        ]);
        final FlushResult done;
        switch (result) {
          case Left(:final value) when _isPermanentRejection(value):
            done = FlushResult(sent: 0, dropped: items.length);
          case Left(:final value):
            return Left(value);
          case Right():
            done = FlushResult(sent: items.length, dropped: 0);
        }
        final removed = await _queue.remove([for (final q in items) q.id]);
        if (removed case Left(:final value)) return Left(value);
        total += done;
      }
    }
  }

  static bool _isPermanentRejection(Failure failure) => switch (failure) {
    ServerFailure(:final statusCode?) =>
      statusCode >= 400 &&
          statusCode < 500 &&
          statusCode != 408 &&
          statusCode != 429,
    _ => false,
  };
}

/// How long to wait before the next upload attempt after [failures]
/// failures in a row: 5 s, 10 s, 20 s ... capped at 5 min.
///
/// ±20% random jitter keeps a fleet of phones that lost the network at the
/// same moment from all retrying at the same second.
class UploadBackoff {
  UploadBackoff({
    this.base = AppConstants.uploadRetryBase,
    this.max = AppConstants.uploadRetryMax,
    math.Random? random,
  }) : _random = random ?? math.Random();

  final Duration base;
  final Duration max;
  final math.Random _random;

  Duration delayFor(int failures) {
    if (failures <= 0) return Duration.zero;
    final exponent = math.min(failures - 1, 20);
    final raw = math.min(
      base.inMilliseconds * math.pow(2, exponent),
      max.inMilliseconds.toDouble(),
    );
    final jitter = 0.8 + _random.nextDouble() * 0.4;
    return Duration(milliseconds: (raw * jitter).round());
  }
}
