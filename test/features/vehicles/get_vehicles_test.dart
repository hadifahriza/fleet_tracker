import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:fleet_tracker/features/vehicles/domain/usecases/get_vehicles.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class MockVehicleRepository extends Mock implements VehicleRepository {}

void main() {
  late MockVehicleRepository repo;
  setUp(() => repo = MockVehicleRepository());

  test('sorts vehicles by name', () async {
    when(
      () => repo.getVehicles(),
    ).thenAnswer((_) async => const Right([van, truck]));
    final r = await GetVehicles(repo)();
    expect(r.getRight().toNullable()!.map((v) => v.id), ['V001', 'V002']);
  });

  test('passes failures through', () async {
    when(
      () => repo.getVehicles(),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    final r = await GetVehicles(repo)();
    expect(r.isLeft(), isTrue);
    expect(r.getLeft().toNullable(), isA<NetworkFailure>());
    expect(r.getRight().toNullable(), isNull);
  });
}
