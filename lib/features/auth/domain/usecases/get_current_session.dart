import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/clock.dart';
import '../entities/user_session.dart';
import '../repositories/auth_repository.dart';

/// Restores the session on app start. An expired session is cleared and
/// reported as "signed out" rather than as an error: from the user's point
/// of view they simply need to log in again.
class GetCurrentSession {
  const GetCurrentSession(this._repository, {Clock clock = systemClock})
    : _clock = clock;

  final AuthRepository _repository;
  final Clock _clock;

  Future<Either<Failure, UserSession?>> call() async {
    final result = await _repository.currentSession();
    if (result case Right(
      value: final session?,
    ) when session.isExpiredAt(_clock())) {
      await _repository.signOut();
      return const Right(null);
    }
    return result;
  }
}
