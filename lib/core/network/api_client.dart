import 'package:dio/dio.dart';

import '../error/exceptions.dart';

/// Reads the bearer token for authenticated calls.
typedef TokenReader = Future<String?> Function();

/// REST client for the fleet backend, built on Dio.
///
/// Dio gives us interceptors (the auth header lives in one place instead of
/// every call), typed timeouts and a pluggable adapter for tests. This class
/// keeps Dio out of the data sources: they get decoded JSON or one of the
/// data-layer exceptions, never a `DioException`.
class ApiClient {
  ApiClient(this._dio);

  /// [adapter] replaces the network layer in tests.
  factory ApiClient.create({
    required String baseUrl,
    required TokenReader readToken,
    Duration timeout = const Duration(seconds: 15),
    HttpClientAdapter? adapter,
  }) {
    final dio = Dio(
      BaseOptions(
        // A trailing slash makes relative paths resolve *under* the base
        // path (`/v1/` + `vehicles`), not replace it.
        baseUrl: baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
        connectTimeout: timeout,
        sendTimeout: timeout,
        receiveTimeout: timeout,
        responseType: ResponseType.json,
        headers: {Headers.acceptHeader: Headers.jsonContentType},
      ),
    )..interceptors.add(AuthInterceptor(readToken));
    if (adapter != null) dio.httpClientAdapter = adapter;
    return ApiClient(dio);
  }

  final Dio _dio;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send(() => _dio.get<Object?>(_relative(path), queryParameters: query));

  /// Set [auth] to false for endpoints called before login.
  Future<Object?> post(String path, {Object? body, bool auth = true}) => _send(
    () => _dio.post<Object?>(
      _relative(path),
      data: body,
      options: Options(extra: {AuthInterceptor.skipAuthKey: !auth}),
    ),
  );

  /// Replaces the resource at [path] with [body].
  Future<Object?> put(
    String path, {
    Object? body,
    Map<String, String>? query,
  }) => _send(
    () =>
        _dio.put<Object?>(_relative(path), data: body, queryParameters: query),
  );

  void close() => _dio.close(force: true);

  Future<Object?> _send(Future<Response<Object?>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  static String _relative(String path) =>
      path.startsWith('/') ? path.substring(1) : path;
}

/// Adds `Authorization: Bearer <token>` unless the request opts out.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._readToken);

  static const skipAuthKey = 'skipAuth';
  final TokenReader _readToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] != true) {
      final token = await _readToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Translates Dio's error types into the data-layer exceptions that
/// repositories already map to domain failures (see `guard()`).
Exception mapDioException(DioException e) => switch (e.type) {
  DioExceptionType.badResponse => switch (e.response?.statusCode) {
    401 => const UnauthorizedException(),
    final code => ServerException(code ?? 0),
  },
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.transformTimeout ||
  DioExceptionType.connectionError ||
  DioExceptionType.badCertificate ||
  DioExceptionType.cancel ||
  DioExceptionType.unknown => NetworkException(e),
};
