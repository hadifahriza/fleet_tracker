import 'package:fpdart/fpdart.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Runs a data-layer call and converts its exceptions into domain failures.
/// Every repository goes through this, so the mapping lives in one place.
Future<Either<Failure, T>> guard<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } on UnauthorizedException {
    return const Left(SessionExpiredFailure());
  } on NetworkException {
    return const Left(NetworkFailure());
  } on ServerException catch (e) {
    return Left(ServerFailure(e.statusCode));
  } on CacheException {
    return const Left(CacheFailure());
  } on Failure catch (f) {
    return Left(f);
  } catch (e) {
    return Left(UnexpectedFailure(e));
  }
}
