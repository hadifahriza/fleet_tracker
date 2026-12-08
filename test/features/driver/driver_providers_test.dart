import 'package:drift/native.dart';
import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/domain/entities/device_fix.dart';
import 'package:fleet_tracker/features/driver/driver_providers.dart';
import 'package:fleet_tracker/simulator/fleet_simulator.dart';
import 'package:fleet_tracker/simulator/simulator_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  test(
    'a recorded fix reaches the simulator through the real wiring',
    () async {
      final now = DateTime(2026, 3, 2, 9);
      final db = AppDatabase(NativeDatabase.memory());
      final simulator = FleetSimulator(vehicleCount: 3, clock: () => now);
      addTearDown(db.close);
      addTearDown(simulator.dispose);
      final container = ProviderContainer.test(
        overrides: [
          ...baseOverrides(),
          appDatabaseProvider.overrideWithValue(db),
          fleetSimulatorProvider.overrideWithValue(simulator),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      T read<T>(ProviderListenable<T> p) => container.read(p);

      final shift = (await read(startShiftUseCaseProvider)(
        'V002',
      )).getOrElse((f) => fail('$f'));
      final fix = DeviceFix(
        point: const GeoPoint(-6.21, 106.82),
        accuracyMeters: 5,
        recordedAt: now,
        speedKmh: 25,
        headingDeg: 180,
      );
      expect(
        (await read(recordDriverFixUseCaseProvider)(
          shift,
          fix,
        )).getOrElse((f) => fail('$f')),
        isTrue,
      );
      expect(
        (await read(
          countQueuedPositionsUseCaseProvider,
        )()).getOrElse((_) => -1),
        1,
      );

      final flushed = (await read(
        flushPositionQueueUseCaseProvider,
      )()).getOrElse((f) => fail('$f'));
      expect(flushed.sent, 1);
      expect(
        (await read(
          countQueuedPositionsUseCaseProvider,
        )()).getOrElse((_) => -1),
        0,
      );

      final route = await simulator.fetchRoute(
        'V002',
        now.subtract(const Duration(hours: 1)),
        now,
      );
      expect(route.last.lat, -6.21);
      expect(route.last.speedKmh, 25);

      // The shift survives a "restart" (a fresh read from storage).
      expect(
        (await read(
          getCurrentShiftUseCaseProvider,
        )()).getOrElse((f) => fail('$f')),
        shift,
      );
    },
  );
}
