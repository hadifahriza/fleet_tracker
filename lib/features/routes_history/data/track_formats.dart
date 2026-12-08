import 'dart:convert';

import '../../../core/utils/time_range.dart';
import '../../tracking/domain/entities/vehicle_position.dart';
import '../../vehicles/domain/entities/vehicle.dart';
import '../domain/entities/track_export.dart';

/// File name, MIME type and content for one exported track.
class EncodedTrack {
  const EncodedTrack({
    required this.fileName,
    required this.mimeType,
    required this.content,
  });

  final String fileName;
  final String mimeType;
  final String content;
}

/// Encodes a vehicle's track as GPX 1.1 or GeoJSON (RFC 7946).
///
/// Times are written in UTC, coordinates with 6 decimals (about 10 cm),
/// which is far below GPS error and keeps files small.
abstract final class TrackFormats {
  static EncodedTrack encode(
    TrackFormat format,
    Vehicle vehicle,
    TimeRange range,
    List<VehiclePosition> points,
  ) {
    final base = 'track-${_slug(vehicle.id)}-${_stamp(range.start)}';
    return switch (format) {
      TrackFormat.gpx => EncodedTrack(
        fileName: '$base.gpx',
        mimeType: 'application/gpx+xml',
        content: gpx(vehicle, range, points),
      ),
      TrackFormat.geoJson => EncodedTrack(
        fileName: '$base.geojson',
        mimeType: 'application/geo+json',
        content: geoJson(vehicle, range, points),
      ),
    };
  }

  /// One `<trk>` with one `<trkseg>`, a `<trkpt>` per sample. GPX 1.1 has
  /// no speed or heading on a point, so those stay in the GeoJSON export.
  static String gpx(
    Vehicle vehicle,
    TimeRange range,
    List<VehiclePosition> points,
  ) {
    final name = _xml('${vehicle.name} (${vehicle.plateNumber})');
    final out = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln(
        '<gpx version="1.1" creator="Fleet Tracker" '
        'xmlns="http://www.topografix.com/GPX/1/1">',
      )
      ..writeln('  <metadata>')
      ..writeln('    <name>$name</name>')
      ..writeln('    <time>${_iso(range.start)}</time>')
      ..writeln('  </metadata>')
      ..writeln('  <trk>')
      ..writeln('    <name>$name</name>')
      ..writeln('    <trkseg>');
    for (final p in points) {
      out
        ..writeln(
          '      <trkpt lat="${_coord(p.point.latitude)}" '
          'lon="${_coord(p.point.longitude)}">',
        )
        ..writeln('        <time>${_iso(p.recordedAt)}</time>')
        ..writeln('      </trkpt>');
    }
    out
      ..writeln('    </trkseg>')
      ..writeln('  </trk>')
      ..writeln('</gpx>');
    return out.toString();
  }

  /// A FeatureCollection with one feature: a LineString of the track (a
  /// Point when there is a single sample). Per-point times, speeds and
  /// headings go in `coordinateProperties`, the convention mapping tools
  /// such as togeojson use.
  static String geoJson(
    Vehicle vehicle,
    TimeRange range,
    List<VehiclePosition> points,
  ) {
    final coordinates = [
      for (final p in points)
        [_round(p.point.longitude), _round(p.point.latitude)],
    ];
    final feature = {
      'type': 'Feature',
      'geometry': points.length == 1
          ? {'type': 'Point', 'coordinates': coordinates.single}
          : {'type': 'LineString', 'coordinates': coordinates},
      'properties': {
        'vehicle_id': vehicle.id,
        'name': vehicle.name,
        'plate_number': vehicle.plateNumber,
        'from': _iso(range.start),
        'to': _iso(range.end),
        'coordinateProperties': {
          'times': [for (final p in points) _iso(p.recordedAt)],
          'speed_kmh': [for (final p in points) _round(p.speedKmh, 1)],
          'heading_deg': [for (final p in points) _round(p.headingDeg, 0)],
        },
      },
    };
    return const JsonEncoder.withIndent('  ').convert({
      'type': 'FeatureCollection',
      'features': [feature],
    });
  }

  static String _iso(DateTime t) =>
      t.toUtc().toIso8601String().replaceFirst(RegExp(r'\.\d+Z$'), 'Z');

  static String _stamp(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}'
      '${t.month.toString().padLeft(2, '0')}'
      '${t.day.toString().padLeft(2, '0')}-'
      '${t.hour.toString().padLeft(2, '0')}'
      '${t.minute.toString().padLeft(2, '0')}';

  static String _coord(double v) => _round(v).toString();

  static num _round(double v, [int decimals = 6]) {
    final rounded = double.parse(v.toStringAsFixed(decimals));
    return decimals == 0 ? rounded.round() : rounded;
  }

  /// Safe for a file name on every platform.
  static String _slug(String s) => s.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

  static String _xml(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}
