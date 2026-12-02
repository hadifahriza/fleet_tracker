/// Exceptions thrown inside the data layer only. Repositories translate them
/// into domain `Failure`s.
class ServerException implements Exception {
  const ServerException(this.statusCode);
  final int statusCode;
}

class NetworkException implements Exception {
  const NetworkException([this.cause]);
  final Object? cause;
}

class UnauthorizedException implements Exception {
  const UnauthorizedException();
}

class CacheException implements Exception {
  const CacheException([this.cause]);
  final Object? cause;
}
