import 'package:fleet_tracker/core/constants/app_constants.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/dispatch/data/repositories/stop_assignment_repository_impl.dart';
import 'package:fleet_tracker/features/dispatch/domain/entities/stop_draft.dart';
import 'package:fleet_tracker/features/dispatch/domain/usecases/stop_assignment_usecases.dart';
import 'package:fleet_tracker/simulator/fleet_simulator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_stop_assignment_repository.dart';
import '../../helpers/fixtures.dart';

void main() {
  const here = GeoPoint(-6.2, 106.8);
  late FakeStopAssignmentRepository repo;
  late SaveAssignedStops save;

  setUp(() {
    repo = FakeStopAssignmentRepository();
    save = SaveAssignedStops(repo, clock: () => t0);
  });

  group('SaveAssignedStops', () {
    test('trims names and saves the whole day in order', () async {
      final result = await save('V001', DateTime(2026, 3, 2, 17), const [
        StopDraft(id: 'a1', name: '  Pasar ', point: here),
        StopDraft(name: 'Gudang', point: here),
      ]);

      expect(result.isRight(), isTrue);
      expect(repo.savedDay, DateTime(2026, 3, 2));
      expect(repo.saved, const [
        StopDraft(id: 'a1', name: 'Pasar', point: here),
        StopDraft(name: 'Gudang', point: here),
      ]);
    });

    test('allows an empty round, which clears the day', () async {
      final result = await save('V001', t0, const []);
      expect(result.isRight(), isTrue);
      expect(repo.saved, isEmpty);
    });

    test('refuses a stop without a name', () async {
      final result = await save('V001', t0, const [
        StopDraft(name: '   ', point: here),
      ]);
      expect(
        result.getLeft().toNullable(),
        isA<ValidationFailure>().having(
          (f) => f.issue,
          'issue',
          ValidationIssue.emptyStopName,
        ),
      );
      expect(repo.saved, isNull);
    });

    test('refuses a day that has passed', () async {
      final result = await save('V001', DateTime(2026, 3, 1, 23), const [
        StopDraft(name: 'Pasar', point: here),
      ]);
      expect(
        (result.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.assignDayInPast,
      );
    });

    test('refuses more stops than a day can hold', () async {
      final result = await save('V001', t0, [
        for (var i = 0; i <= AppConstants.maxStopsPerRound; i++)
          StopDraft(name: 'Stop $i', point: here),
      ]);
      expect(
        (result.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.tooManyStops,
      );
    });
  });

  test('GetAssignedStops asks for the whole day', () async {
    await GetAssignedStops(repo)('V001', DateTime(2026, 3, 2, 15, 30));
    expect(repo.requestedDay, DateTime(2026, 3, 2));
  });

  test('the repository round-trips through the simulator', () async {
    final sim = FleetSimulator(vehicleCount: 3);
    addTearDown(sim.dispose);
    final repository = StopAssignmentRepositoryImpl(sim);
    final day = DateTime(2026, 3, 2);

    final before = (await repository.stopsFor(
      'V001',
      day,
    )).getOrElse((_) => const []);
    expect(before, isNotEmpty);
    expect(before.every((s) => s.id != null), isTrue);

    final saved = (await repository.save('V001', day, [
      before.last,
      const StopDraft(name: 'Pasar', point: here),
    ])).getOrElse((_) => const []);
    expect(saved.first, before.last);
    expect(saved.last.id, isNotNull);

    final after = (await repository.stopsFor(
      'V001',
      day,
    )).getOrElse((_) => const []);
    expect(after, saved);
  });
}
