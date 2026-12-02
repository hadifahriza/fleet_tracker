import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  /// Stored settings, or [defaults] for anything never saved.
  Future<Either<Failure, AppSettings>> load(AppSettings defaults);
  Future<Either<Failure, Unit>> save(AppSettings settings);
}
