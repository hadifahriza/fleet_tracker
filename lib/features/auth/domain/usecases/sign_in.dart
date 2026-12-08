import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_session.dart';
import '../repositories/auth_repository.dart';

/// Signs in on the admin or the driver sign in.
///
/// Validates credentials locally before hitting the network, so obvious
/// typos get instant feedback and never cost a round trip. The server
/// decides the account's role; an account used on the wrong sign in is
/// signed out again and reported, so a driver never lands in the admin app
/// (or the other way round).
class SignIn {
  const SignIn(this._repository);
  final AuthRepository _repository;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<Either<Failure, UserSession>> call({
    required String email,
    required String password,
    required UserRole as,
  }) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(ValidationIssue.emptyEmail));
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return const Left(ValidationFailure(ValidationIssue.invalidEmail));
    }
    if (password.isEmpty) {
      return const Left(ValidationFailure(ValidationIssue.emptyPassword));
    }
    final result = await _repository.signIn(email: trimmed, password: password);
    if (result case Right(:final value) when value.role != as) {
      await _repository.signOut();
      return Left(WrongAccountTypeFailure(isDriverAccount: value.isDriver));
    }
    return result;
  }
}
