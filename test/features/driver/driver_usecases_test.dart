import 'dart:math' as math;

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/domain/entities/device_fix.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/domain/entities/queued_position.dart';
import 'package:fleet_tracker/features/driver/domain/repositories/driver_repositories.dart';
import 'package:fleet_tracker/features/driver/domain/usecases/driver_usecases.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/vehicle_position.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fixtures.dart';

/// In-memory queue with insertion-ordered ids.
class FakeQueue implements PositionQueueRepository {
  final items = <QueuedPosition>[];
  var _nextId = 1;

  List<VehiclePosition> get positions => [for (final q in items) q.position];

  @override
  Future<Either<Failure, Unit>> enqueue(VehiclePosition position) async {
    items.add(QueuedPosition(id: _nextId++, position: position));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<QueuedPosition>>> oldest(int limit) async =>
      Right(items.take(limit).toList());

  @override
  Future<Either<Failure, Unit>> remove(List<int> ids) async {
    items.removeWhere((q) => ids.contains(q.id));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, int>> count() async => Right(items.length);

  @override
  Future<Either<Failure, int>> trimTo(int max) async {
    final drop = math.max(0, items.length - max);
    items.removeRange(0, drop);
    return Right(drop);
  }
}

/// Records uploads; [respond] decides each answer.
class FakeUpload implements PositionUploadRepository {
  FakeUpload([this.respond]);

  Either<Failure, Unit> Function(String vehicleId, int call)? respond;
  final calls = <(String, List<VehiclePosition>)>[];

  @override
  Future<Either<Failure, Unit>> upload(
    String vehicleId,
    List<VehiclePosition> positions,
  ) async {
    calls.add((vehicleId, positions));
    return respond?.call(vehicleId, calls.length) ?? const Right(unit);
  }
}

class FakeShifts implements DriverShiftRepository {
  DriverShift? stored;

  @override
  Future<Either<Failure, DriverShift?>> currentShift() async => Right(stored);

  @override
  Future<Either<Failure, Unit>> saveShift(DriverShift shift) async {
    stored = shift;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> clearShift() async {
    stored = null;
    return const Right(unit);
  }
}

const depot = GeoPoint(-6.2, 106.8);

DeviceFix fix({
  int seconds = 0,
  double northMeters = 0,
  double accuracy = 10,
  double? speed = 30,
  double? heading = 0,
}) => DeviceFix(
  point: offsetKm(depot, northMeters / 1000, 0),
  accuracyMeters: accuracy,
  recordedAt: t0.add(Duration(seconds: seconds)),
  speedKmh: speed,
  headingDeg: heading,
);

void main() {
  final shift = DriverShift(vehicleId: truck.id, startedAt: t0);

  group('ThinDeviceFixes', () {
    const thin = ThinDeviceFixes();

    test('keeps the first accurate fix, drops inaccurate ones', () {
      expect(thin.shouldKeep(fix()), isTrue);
      expect(thin.shouldKeep(fix(accuracy: 80)), isFalse);
    });

    test('drops fixes too soon after the last one, or older', () {
      final last = fix(seconds: 10);
      expect(
        thin.shouldKeep(fix(seconds: 12, northMeters: 500), lastKept: last),
        isFalse,
      );
      expect(thin.shouldKeep(fix(seconds: 5), lastKept: last), isFalse);
    });

    test('keeps a fix after enough distance', () {
      final last = fix();
      expect(
        thin.shouldKeep(fix(seconds: 6, northMeters: 30), lastKept: last),
        isTrue,
      );
      expect(
        thin.shouldKeep(fix(seconds: 6, northMeters: 10), lastKept: last),
        isFalse,
      );
    });

    test('keeps a sharp turn while moving, not while parked', () {
      final last = fix(heading: 350);
      expect(
        thin.shouldKeep(fix(seconds: 6, heading: 40), lastKept: last),
        isTrue,
        reason: '50° through north',
      );
      expect(
        thin.shouldKeep(fix(seconds: 6, heading: 40, speed: 0), lastKept: last),
        isFalse,
        reason: 'compass noise on a parked phone',
      );
    });

    test('a parked vehicle still reports on the heartbeat', () {
      final last = fix(speed: 0);
      expect(
        thin.shouldKeep(fix(seconds: 29, speed: 0), lastKept: last),
        isFalse,
      );
      expect(
        thin.shouldKeep(fix(seconds: 30, speed: 0), lastKept: last),
        isTrue,
      );
    });
  });

  group('RecordDriverFix', () {
    test('queues a kept fix as the shift vehicle', () async {
      final queue = FakeQueue();
      final kept = await RecordDriverFix(queue)(
        shift,
        fix(seconds: 1, speed: null, heading: null),
        lastKept: fix(heading: 90),
      );
      // 1 s after the last kept fix: thinned out.
      expect(kept, const Right<Failure, bool>(false));

      final first = await RecordDriverFix(queue)(
        shift,
        fix(seconds: 40, speed: null, heading: null),
        lastKept: fix(heading: 90),
      );
      expect(first, const Right<Failure, bool>(true));
      final p = queue.positions.single;
      expect(p.vehicleId, truck.id);
      expect(p.speedKmh, 0, reason: 'unknown speed is sent as 0');
      expect(p.headingDeg, 90, reason: 'unknown heading keeps the last one');
    });

    test('ignores a cached fix from before the shift', () async {
      final queue = FakeQueue();
      final kept = await RecordDriverFix(queue)(
        DriverShift(
          vehicleId: truck.id,
          startedAt: t0.add(const Duration(minutes: 1)),
        ),
        fix(),
      );
      expect(kept, const Right<Failure, bool>(false));
      expect(queue.items, isEmpty);
    });

    test('drops the oldest samples beyond the queue limit', () async {
      final queue = FakeQueue();
      final record = RecordDriverFix(queue, queueLimit: 3);
      for (var i = 0; i < 5; i++) {
        await record(shift, fix(seconds: i * 30));
      }
      // The three newest of five samples, 30 s apart.
      expect(
        [
          for (final p in queue.positions)
            p.recordedAt.difference(t0).inSeconds,
        ],
        [60, 90, 120],
      );
    });
  });

  group('FlushPositionQueue', () {
    Future<FakeQueue> queueOf(List<(String, int)> samples) async {
      final queue = FakeQueue();
      for (final (vehicle, second) in samples) {
        await queue.enqueue(
          pos(
            vehicleId: vehicle,
            at: t0.add(Duration(seconds: second)),
          ),
        );
      }
      return queue;
    }

    test('sends everything oldest first, in batches, per vehicle', () async {
      final queue = await queueOf([
        for (var i = 0; i < 5; i++) ('V001', i),
        ('V002', 5),
      ]);
      final upload = FakeUpload();

      final result = await FlushPositionQueue(queue, upload, batchSize: 4)();

      expect(result.getOrElse((f) => fail('$f')).sent, 6);
      expect(queue.items, isEmpty);
      expect(
        [for (final (v, p) in upload.calls) (v, p.length)],
        [('V001', 4), ('V001', 1), ('V002', 1)],
      );
      expect(upload.calls.first.$2.first.recordedAt, t0);
    });

    test('a network error keeps the rest of the queue', () async {
      final queue = await queueOf([for (var i = 0; i < 5; i++) ('V001', i)]);
      final upload = FakeUpload(
        (_, call) =>
            call == 2 ? const Left(NetworkFailure()) : const Right(unit),
      );

      final result = await FlushPositionQueue(queue, upload, batchSize: 2)();

      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
      expect(queue.items, hasLength(3), reason: 'the first batch was sent');
    });

    test('server errors and rate limits are retried later', () async {
      for (final code in [500, 503, 408, 429]) {
        final queue = await queueOf([('V001', 0)]);
        final upload = FakeUpload((_, _) => Left(ServerFailure(code)));
        final result = await FlushPositionQueue(queue, upload)();
        expect(result.isLeft(), isTrue, reason: '$code');
        expect(queue.items, hasLength(1), reason: '$code');
      }
    });

    test(
      'a batch the server rejects is dropped, not retried forever',
      () async {
        final queue = await queueOf([('V001', 0), ('V002', 1)]);
        final upload = FakeUpload(
          (vehicle, _) => vehicle == 'V001'
              ? const Left(ServerFailure(422))
              : const Right(unit),
        );

        final result = (await FlushPositionQueue(
          queue,
          upload,
        )()).getOrElse((f) => fail('$f'));

        expect(result.sent, 1);
        expect(result.dropped, 1);
        expect(queue.items, isEmpty);
      },
    );

    test('an expired session stops the flush and keeps the samples', () async {
      final queue = await queueOf([('V001', 0)]);
      final upload = FakeUpload((_, _) => const Left(SessionExpiredFailure()));
      final result = await FlushPositionQueue(queue, upload)();
      expect(result.getLeft().toNullable(), isA<SessionExpiredFailure>());
      expect(queue.items, hasLength(1));
    });

    test('an empty queue sends nothing', () async {
      final upload = FakeUpload();
      final result = await FlushPositionQueue(FakeQueue(), upload)();
      expect(result.getOrElse((f) => fail('$f')).sent, 0);
      expect(upload.calls, isEmpty);
    });
  });

  group('UploadBackoff', () {
    test('doubles from 5 s and caps at 5 min, with ±20% jitter', () {
      final backoff = UploadBackoff(random: math.Random(1));
      expect(backoff.delayFor(0), Duration.zero);
      for (final (failures, seconds) in [
        (1, 5),
        (2, 10),
        (3, 20),
        (8, 300),
        (50, 300),
      ]) {
        final d = backoff.delayFor(failures).inMilliseconds / 1000;
        expect(
          d,
          inInclusiveRange(seconds * 0.8, seconds * 1.2),
          reason: '$failures',
        );
      }
    });
  });

  group('shifts', () {
    test('start saves the vehicle and time; end clears it', () async {
      final shifts = FakeShifts();
      final started = await StartShift(shifts, clock: () => t0)(truck.id);
      expect(started.getOrElse((f) => fail('$f')), shift);
      expect(
        (await GetCurrentShift(shifts)()).getOrElse((f) => fail('$f')),
        shift,
      );

      await EndShift(shifts)();
      expect(shifts.stored, isNull);
    });

    test('ending a shift keeps queued samples for upload', () async {
      final shifts = FakeShifts()..stored = shift;
      final queue = FakeQueue();
      await RecordDriverFix(queue)(shift, fix());
      await EndShift(shifts)();
      expect((await CountQueuedPositions(queue)()).getOrElse((f) => -1), 1);
    });
  });
}
