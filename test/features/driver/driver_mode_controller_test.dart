import 'dart:math' as math;

import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/domain/entities/device_fix.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/domain/usecases/driver_usecases.dart';
import 'package:fleet_tracker/features/driver/driver_providers.dart';
import 'package:fleet_tracker/features/driver/presentation/controllers/driver_mode_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fake_driver_repositories.dart';
import '../../helpers/fixtures.dart';

/// Always returns the middle of the range, so jitter is exactly 1.0.
class _MidRandom implements math.Random {
  @override
  double nextDouble() => 0.5;
  @override
  bool nextBool() => false;
  @override
  int nextInt(int max) => 0;
}

void main() {
  late FakeQueue queue;
  late FakeUpload upload;
  late FakeShifts shifts;
  late FakeItinerary itinerary;
  late FakeDriverLocation gps;
  late DateTime now;

  setUp(() {
    queue = FakeQueue();
    upload = FakeUpload();
    shifts = FakeShifts();
    itinerary = FakeItinerary();
    gps = FakeDriverLocation();
    now = t0;
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer.test(
      overrides: [
        positionQueueRepositoryProvider.overrideWithValue(queue),
        positionUploadRepositoryProvider.overrideWithValue(upload),
        driverShiftRepositoryProvider.overrideWithValue(shifts),
        itineraryRepositoryProvider.overrideWithValue(itinerary),
        driverLocationRepositoryProvider.overrideWithValue(gps),
        clockProvider.overrideWithValue(() => now),
        uploadBackoffProvider.overrideWithValue(
          UploadBackoff(random: _MidRandom()),
        ),
      ],
    );
    container.listen(driverModeProvider, (_, _) {});
    return container;
  }

  /// Moves fake time and the clock forward together, a second at a time.
  Future<void> wait(WidgetTester tester, Duration d) async {
    for (var i = 0; i < d.inSeconds; i++) {
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump();
  }

  DeviceFix fixAt(int seconds, {double northMeters = 0}) => DeviceFix(
    point: offsetKm(const GeoPoint(-6.2, 106.8), northMeters / 1000, 0),
    accuracyMeters: 5,
    recordedAt: t0.add(Duration(seconds: seconds)),
    speedKmh: 30,
    headingDeg: 0,
  );

  testWidgets('restores a saved shift, records fixes and uploads them', (
    tester,
  ) async {
    shifts.stored = DriverShift(vehicleId: 'V001', startedAt: t0);
    final container = makeContainer();
    await tester.pump();

    final restored = container.read(driverModeProvider);
    expect(restored.restoring, isFalse);
    expect(restored.onShift, isTrue);
    expect(gps.hasListener, isTrue, reason: 'GPS resumes with the shift');

    gps.controller.add(Right(fixAt(1)));
    gps.controller.add(Right(fixAt(2))); // 1 s later: thinned out
    gps.controller.add(Right(fixAt(8, northMeters: 50)));
    await tester.pump();
    expect(container.read(driverModeProvider).queued, 2);
    expect(upload.calls, isEmpty, reason: 'uploads wait for the interval');

    await wait(tester, const Duration(seconds: 15));

    final state = container.read(driverModeProvider);
    expect(upload.calls.single.$2, hasLength(2));
    expect(state.queued, 0);
    expect(state.lastUploadAt, isNotNull);
    container.dispose();
  });

  testWidgets('start begins GPS; end stops it and sends the rest', (
    tester,
  ) async {
    final container = makeContainer();
    await tester.pump();
    expect(gps.hasListener, isFalse);

    final notifier = container.read(driverModeProvider.notifier);
    expect(await notifier.start('V002'), isNull);
    expect(shifts.stored?.vehicleId, 'V002');
    expect(gps.hasListener, isTrue);

    gps.controller.add(Right(fixAt(1)));
    await tester.pump();
    expect(container.read(driverModeProvider).queued, 1);

    await notifier.end();
    await tester.pump();

    expect(gps.hasListener, isFalse);
    expect(shifts.stored, isNull);
    expect(upload.calls.single.$1, 'V002');
    expect(container.read(driverModeProvider).queued, 0);
    container.dispose();
  });

  testWidgets('failed uploads back off: 5 s, 10 s, 20 s ...', (tester) async {
    await queue.enqueue(pos());
    upload.respond = (_, _) => const Left(NetworkFailure());
    final container = makeContainer();
    await tester.pump(); // restore sends at once: attempt 1 fails

    expect(upload.calls, hasLength(1));
    expect(
      container.read(driverModeProvider).uploadFailure,
      isA<NetworkFailure>(),
    );

    // Ticks every 15 s; attempt 2 waits 5 s (due at the first tick), attempt
    // 3 waits 10 s (second tick), attempt 4 waits 20 s (skips one tick).
    final attemptsAt = <int>[];
    for (var tick = 1; tick <= 5; tick++) {
      await wait(tester, const Duration(seconds: 15));
      attemptsAt.add(upload.calls.length);
    }
    expect(attemptsAt, [2, 3, 3, 4, 4]);

    upload.respond = null;
    await container.read(driverModeProvider.notifier).sendNow();
    final state = container.read(driverModeProvider);
    expect(state.uploadFailure, isNull);
    expect(state.queued, 0);
    container.dispose();
  });

  testWidgets('a GPS problem is shown until the next good fix', (tester) async {
    shifts.stored = DriverShift(vehicleId: 'V001', startedAt: t0);
    final container = makeContainer();
    await tester.pump();

    gps.controller.add(const Left(LocationServiceDisabledFailure()));
    await tester.pump();
    expect(
      container.read(driverModeProvider).locationFailure,
      isA<LocationServiceDisabledFailure>(),
    );

    gps.controller.add(Right(fixAt(1)));
    await tester.pump();
    expect(container.read(driverModeProvider).locationFailure, isNull);
    container.dispose();
  });

  testWidgets('signing out stops GPS but keeps the shift saved', (
    tester,
  ) async {
    shifts.stored = DriverShift(vehicleId: 'V001', startedAt: t0);
    final container = makeContainer();
    await tester.pump();
    expect(gps.hasListener, isTrue);

    container.dispose(); // the signed-in shell going away
    await tester.pump();

    expect(gps.hasListener, isFalse);
    expect(shifts.stored, isNotNull);
  });
}
