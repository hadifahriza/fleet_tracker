import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/user_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Either<Failure, UserSession>> signIn({
    required String email,
    required String password,
  }) => guard(() async {
    try {
      final session = await _remote.signIn(email, password);
      await _local.save(session);
      return session.toEntity();
    } on UnauthorizedException {
      // On the login endpoint a 401 means wrong credentials, not an expired
      // session. guard() turns a thrown Failure into Left.
      throw const InvalidCredentialsFailure();
    }
  });

  @override
  Future<Either<Failure, UserSession?>> currentSession() =>
      guard(() async => (await _local.read())?.toEntity());

  @override
  Future<Either<Failure, Unit>> signOut() => guard(() async {
    await _local.clear();
    return unit;
  });
}
