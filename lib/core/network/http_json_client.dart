import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/exceptions.dart';

/// Reads the bearer token for authenticated calls.
typedef TokenReader = Future<String?> Function();

/// Thin wrapper around `package:http` that turns transport problems into the
/// data-layer exceptions repositories expect.
class HttpJsonClient {
  HttpJsonClient({
    required http.Client client,
    required String baseUrl,
    required TokenReader readToken,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client,
       _baseUri = Uri.parse(baseUrl),
       _readToken = readToken;

  final http.Client _client;
  final Uri _baseUri;
  final TokenReader _readToken;
  final Duration timeout;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, {Object? body, bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
  }) async {
    final uri = _baseUri.replace(
      path: '${_baseUri.path}$path'.replaceAll('//', '/'),
      queryParameters: query,
    );
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (auth) {
      final token = await _readToken();
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    try {
      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode == 401) throw const UnauthorizedException();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ServerException(response.statusCode);
      }
      return response.body.isEmpty ? null : jsonDecode(response.body);
    } on http.ClientException catch (e) {
      throw NetworkException(e);
    } on TimeoutException catch (e) {
      throw NetworkException(e);
    }
  }
}
