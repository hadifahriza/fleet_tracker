import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/error/exceptions.dart';
import '../models/vehicle_position_model.dart';

/// Source of live position batches. Implemented by the WebSocket client and
/// by the simulator, so the rest of the app cannot tell them apart.
///
/// A dropped connection ends the stream with a [NetworkException]; the
/// repository decides whether and when to connect again. A stream that
/// simply completes has no more data and is not reopened.
abstract interface class TrackingRemoteDataSource {
  Stream<List<VehiclePositionModel>> watchPositions();
}

/// Connects to `WS_URL?token=...` and expects text frames shaped like
/// `{"positions":[<VehiclePositionModel>, ...]}`.
///
/// Each call opens one connection and reads the token again, so a reconnect
/// after a token refresh uses the new token. When the server closes the
/// socket with one of [unauthorizedCloseCodes] the stream fails with
/// [UnauthorizedException]; any other close is a [NetworkException].
///
/// Swapping to MQTT means writing another implementation of
/// [TrackingRemoteDataSource]; nothing above the data layer changes.
class WebSocketTrackingDataSource implements TrackingRemoteDataSource {
  WebSocketTrackingDataSource({
    required this.url,
    required this.readToken,
    WebSocketChannel Function(Uri uri)? connect,
  }) : _connect = connect ?? WebSocketChannel.connect;

  final String url;
  final Future<String?> Function() readToken;
  final WebSocketChannel Function(Uri uri) _connect;

  /// 1008 is the standard "policy violation"; 4001 and 4401 are the
  /// application codes servers commonly send for a rejected token.
  static const unauthorizedCloseCodes = {1008, 4001, 4401};

  @override
  Stream<List<VehiclePositionModel>> watchPositions() async* {
    final token = await readToken();
    final base = Uri.parse(url);
    final uri = base.replace(
      queryParameters: {...base.queryParameters, 'token': ?token},
    );
    final channel = _connect(uri);
    try {
      await channel.ready;
    } catch (e) {
      throw NetworkException(e);
    }
    try {
      await for (final frame in channel.stream) {
        if (frame is! String) continue;
        yield decodeFrame(frame);
      }
    } catch (e) {
      throw NetworkException(e);
    } finally {
      await channel.sink.close();
    }
    // The server closed the socket. Live positions never "finish", so this
    // is a lost connection unless the server refused the token.
    if (unauthorizedCloseCodes.contains(channel.closeCode)) {
      throw const UnauthorizedException();
    }
    throw NetworkException('closed (${channel.closeCode})');
  }

  /// Malformed frames are skipped instead of killing the stream; one bad
  /// message from the server should not blank the whole map.
  static List<VehiclePositionModel> decodeFrame(String frame) {
    try {
      final json = jsonDecode(frame);
      if (json is! Map<String, dynamic>) return const [];
      final items = json['positions'];
      if (items is! List<dynamic>) return const [];
      return [
        for (final item in items)
          if (item is Map<String, dynamic>) VehiclePositionModel.fromJson(item),
      ];
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }
}
