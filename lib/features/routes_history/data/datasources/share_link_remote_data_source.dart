import '../../../../core/network/api_client.dart';
import '../../domain/entities/track_export.dart';

/// `POST /vehicles/{id}/share-links` with
/// `{"from": ISO, "to": ISO, "expires_in_seconds": n}` ->
/// `{"url": "https://...", "expires_at": ISO}`.
class ShareLinkRemoteDataSource {
  const ShareLinkRemoteDataSource(this._api);
  final ApiClient _api;

  Future<ShareLink> create(
    String vehicleId,
    DateTime from,
    DateTime to,
    Duration validFor,
  ) async {
    final json = await _api.post(
      '/vehicles/${Uri.encodeComponent(vehicleId)}/share-links',
      body: {
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
        'expires_in_seconds': validFor.inSeconds,
      },
    );
    return parse(json);
  }

  /// Throws [FormatException] unless the answer has an http(s) URL and an
  /// expiry time: the app must never share a link it cannot vouch for.
  static ShareLink parse(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw FormatException('Expected an object', json);
    }
    final url = Uri.tryParse(json['url'] as String? ?? '');
    final expiresAt = DateTime.tryParse(json['expires_at'] as String? ?? '');
    if (url == null ||
        !(url.isScheme('https') || url.isScheme('http')) ||
        url.host.isEmpty ||
        expiresAt == null) {
      throw FormatException('Malformed share link', json);
    }
    return ShareLink(url: url, expiresAt: expiresAt);
  }
}
