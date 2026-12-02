import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:fleet_tracker/features/settings/domain/repositories/settings_repository.dart';
import 'package:fleet_tracker/features/settings/domain/usecases/settings_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  const defaults = AppSettings(
    simulatorEnabled: true,
    simulatedVehicleCount: 50,
    themeMode: AppThemeMode.system,
  );
  late MockSettingsRepository repo;
  setUpAll(() => registerFallbackValue(defaults));
  setUp(() => repo = MockSettingsRepository());

  test('GetSettings returns stored settings', () async {
    final stored = defaults.copyWith(themeMode: AppThemeMode.dark);
    when(() => repo.load(defaults)).thenAnswer((_) async => Right(stored));
    expect(await GetSettings(repo)(defaults), stored);
  });

  test('GetSettings falls back to defaults on storage failure', () async {
    when(
      () => repo.load(defaults),
    ).thenAnswer((_) async => const Left(CacheFailure()));
    expect(await GetSettings(repo)(defaults), defaults);
  });

  test('UpdateSettings saves valid settings', () async {
    when(() => repo.save(any())).thenAnswer((_) async => const Right(unit));
    final next = defaults.copyWith(simulatedVehicleCount: 500);
    expect(await UpdateSettings(repo)(next), Right<Failure, AppSettings>(next));
  });

  for (final count in [0, 501]) {
    test('UpdateSettings rejects $count simulated vehicles', () async {
      final r = await UpdateSettings(repo)(
        defaults.copyWith(simulatedVehicleCount: count),
      );
      expect(
        (r.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.vehicleCountOutOfRange,
      );
      verifyZeroInteractions(repo);
    });
  }
}
