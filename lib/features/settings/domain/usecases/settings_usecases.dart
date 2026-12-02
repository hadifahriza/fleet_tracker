import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

/// Loads settings once at startup. Storage errors fall back to [defaults]
/// because a broken preference must never block the app from opening.
class GetSettings {
  const GetSettings(this._repository);
  final SettingsRepository _repository;

  Future<AppSettings> call(AppSettings defaults) async {
    final result = await _repository.load(defaults);
    return result.getOrElse((_) => defaults);
  }
}

/// Persists a settings change after validating it.
class UpdateSettings {
  const UpdateSettings(this._repository);
  final SettingsRepository _repository;

  Future<Either<Failure, AppSettings>> call(AppSettings settings) async {
    final count = settings.simulatedVehicleCount;
    if (count < 1 || count > AppConstants.maxSimulatedVehicles) {
      return const Left(
        ValidationFailure(ValidationIssue.vehicleCountOutOfRange),
      );
    }
    final result = await _repository.save(settings);
    return result.map((_) => settings);
  }
}
