import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_session.dart';
import '../repositories/auth_repository.dart';

/// Validates credentials locally before hitting the network, so obvious
/// typos get instant feedback and never cost a round trip.
class SignIn {
  const SignIn(this._repository);
  final AuthRepository _repository;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<Either<Failure, UserSession>> call({
    required String email,
    required String password,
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
    return _repository.signIn(email: trimmed, password: password);
  }
}
