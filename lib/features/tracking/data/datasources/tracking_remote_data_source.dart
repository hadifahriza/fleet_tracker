import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/error/exceptions.dart';
import '../models/vehicle_position_model.dart';

/// Source of live position batches. Implemented by the WebSocket client and
/// by the simulator, so the rest of the app cannot tell them apart.
abstract interface class TrackingRemoteDataSource {
  Stream<List<VehiclePositionModel>> watchPositions();
}

/// Connects to `WS_URL?token=...` and expects text frames shaped like
/// `{"positions":[<VehiclePositionModel>, ...]}`.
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
    } on WebSocketChannelException catch (e) {
      throw NetworkException(e);
    } finally {
      await channel.sink.close();
    }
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
