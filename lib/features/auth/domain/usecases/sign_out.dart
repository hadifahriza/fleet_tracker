import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

/// Clears the stored token. Live tracking providers depend on the session, so
/// the realtime connection closes as a consequence.
class SignOut {
  const SignOut(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.signOut();
}
