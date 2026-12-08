import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fleet_tracker/core/error/exceptions.dart';
import 'package:fleet_tracker/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [respond] and remembers what was sent.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(Object body, [int status = 200]) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  ApiClient client(FakeAdapter adapter, {String? token = 'tok'}) =>
      ApiClient.create(
        baseUrl: 'https://api.fleet.test/v1',
        readToken: () async => token,
        adapter: adapter,
      );

  test('resolves paths under the base path and decodes JSON', () async {
    final adapter = FakeAdapter(
      (_) => json([
        {'id': 'V001'},
      ]),
    );
    final result = await client(adapter).get('/vehicles', query: {'a': '1'});

    expect(result, [
      {'id': 'V001'},
    ]);
    expect(
      adapter.last!.uri.toString(),
      'https://api.fleet.test/v1/vehicles?a=1',
    );
  });

  test('put sends the body and query with the token', () async {
    final adapter = FakeAdapter((_) => json(const <Object>[]));
    await client(adapter).put(
      '/vehicles/V1/stops',
      body: const [
        {'name': 'Depot'},
      ],
      query: {'date': '2026-03-02'},
    );

    final sent = adapter.last!;
    expect(sent.method, 'PUT');
    expect(
      sent.uri.toString(),
      'https://api.fleet.test/v1/vehicles/V1/stops?date=2026-03-02',
    );
    expect(sent.data, [
      {'name': 'Depot'},
    ]);
    expect(sent.headers['Authorization'], 'Bearer tok');
  });

  test('adds the bearer token to authenticated requests', () async {
    final adapter = FakeAdapter((_) => json({}));
    await client(adapter).get('/vehicles');
    expect(adapter.last!.headers['Authorization'], 'Bearer tok');
  });

  test('skips the token when auth is false (login)', () async {
    final adapter = FakeAdapter((_) => json({}));
    await client(
      adapter,
    ).post('/auth/login', body: {'email': 'a'}, auth: false);
    expect(adapter.last!.headers.containsKey('Authorization'), isFalse);
    expect(adapter.last!.method, 'POST');
  });

  test('sends no header when there is no stored token', () async {
    final adapter = FakeAdapter((_) => json({}));
    await client(adapter, token: null).get('/vehicles');
    expect(adapter.last!.headers.containsKey('Authorization'), isFalse);
  });

  test('maps 401 to UnauthorizedException', () {
    final adapter = FakeAdapter((_) => json({'error': 'nope'}, 401));
    expect(
      client(adapter).get('/vehicles'),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('maps other error statuses to ServerException', () {
    final adapter = FakeAdapter((_) => json({}, 503));
    expect(
      client(adapter).get('/vehicles'),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 503),
      ),
    );
  });

  test('maps connection failures to NetworkException', () {
    final adapter = FakeAdapter(
      (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      ),
    );
    expect(client(adapter).get('/vehicles'), throwsA(isA<NetworkException>()));
  });

  test('maps timeouts to NetworkException', () {
    expect(
      mapDioException(
        DioException.receiveTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: RequestOptions(),
        ),
      ),
      isA<NetworkException>(),
    );
  });
}
