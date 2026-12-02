// Generates lib/simulator/data/jakarta_roads.dart: the road routes the
// vehicle simulator drives on.
//
//   dart run tool/generate_sim_roads.dart
//
// It picks depots and delivery stops in Jakarta, snaps them to the nearest
// road, links every place to its nearest neighbours and asks OSRM for the
// driving route along each link (both directions, so one-way streets are
// respected). The output is plain Dart constants, so the app needs no network
// and no asset loading at runtime. See docs/SIMULATOR.md.
//
// Uses the public OSRM demo server, which allows at most one request per
// second (https://github.com/Project-OSRM/osrm-backend/wiki/Demo-server).
// A run makes ~300 requests and takes about six minutes.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/simulator/polyline.dart';
import 'package:fleet_tracker/simulator/simulation_area.dart';

const _osrm = 'https://router.project-osrm.org';
const _output = 'lib/simulator/data/jakarta_roads.dart';
const _seed = 7;
const _stopCount = 54;
const _neighbours = 4;

/// Places too close together add nothing but requests.
const _minSpacingKm = 0.6;

/// Rough centres of logistics areas; each is snapped to the nearest road.
const _depots = [
  ('Depot Pulogadung', -6.1930, 106.9080),
  ('Depot Cakung', -6.1500, 106.9350),
  ('Depot Sunter', -6.1450, 106.8700),
  ('Depot Pluit', -6.1250, 106.7900),
  ('Depot Kembangan', -6.1900, 106.7400),
  ('Depot Pasar Minggu', -6.2850, 106.8350),
];

Future<void> main() async {
  final osrm = _Osrm();
  try {
    final places = await _pickPlaces(osrm);
    final links = _links(places);
    stdout.writeln('${places.length} places, ${links.length} links');

    final roads = <_Road>[];
    for (final (a, b) in links) {
      for (final (from, to) in [(a, b), (b, a)]) {
        final road = await osrm.route(from, to, places[from], places[to]);
        if (road != null) roads.add(road);
      }
      stdout.write('.');
    }
    stdout.writeln();
    _checkConnected(places.length, roads);
    await File(_output).writeAsString(_render(places, roads));
    stdout.writeln('Wrote ${roads.length} roads to $_output');
  } finally {
    osrm.close();
  }
}

class _Place {
  _Place(this.name, this.isDepot, this.point);
  final String name;
  final bool isDepot;
  final GeoPoint point;
}

class _Road {
  _Road(this.from, this.to, this.polyline, this.speeds);
  final int from;
  final int to;
  final String polyline;
  final String speeds;
}

Future<List<_Place>> _pickPlaces(_Osrm osrm) async {
  final places = <_Place>[];
  bool farEnough(GeoPoint p) =>
      places.every((q) => haversineKm(p, q.point) >= _minSpacingKm);

  for (final (name, lat, lng) in _depots) {
    final snapped = await osrm.nearest(GeoPoint(lat, lng));
    places.add(_Place(name, true, snapped!.$1));
  }

  final random = Random(_seed);
  const area = SimulationArea.jakarta;
  var stop = 0;
  for (
    var attempt = 0;
    stop < _stopCount && attempt < _stopCount * 4;
    attempt++
  ) {
    final snapped = await osrm.nearest(area.randomPoint(random));
    if (snapped == null) continue;
    final (point, roadName) = snapped;
    // Deliveries happen on ordinary streets, not on toll roads.
    if (roadName.contains('Tol')) continue;
    if (!area.contains(point) || !farEnough(point)) continue;
    stop++;
    places.add(_Place('Stop ${stop.toString().padLeft(2, '0')}', false, point));
  }
  return places;
}

/// Each place linked to its [_neighbours] nearest places, plus extra links
/// until the graph is connected.
List<(int, int)> _links(List<_Place> places) {
  final links = <(int, int)>{};
  void link(int a, int b) => links.add(a < b ? (a, b) : (b, a));

  double dist(int a, int b) => haversineKm(places[a].point, places[b].point);

  for (var i = 0; i < places.length; i++) {
    final others = [
      for (var j = 0; j < places.length; j++)
        if (j != i) j,
    ]..sort((a, b) => dist(i, a).compareTo(dist(i, b)));
    for (final j in others.take(_neighbours)) {
      link(i, j);
    }
  }

  while (true) {
    final component = _components(places.length, links);
    if (component.toSet().length == 1) break;
    // Join the first component to the closest place outside it.
    (int, int)? best;
    for (var a = 0; a < places.length; a++) {
      if (component[a] != component[0]) continue;
      for (var b = 0; b < places.length; b++) {
        if (component[b] == component[0]) continue;
        if (best == null || dist(a, b) < dist(best.$1, best.$2)) best = (a, b);
      }
    }
    link(best!.$1, best.$2);
  }
  return links.toList()..sort((x, y) {
    final c = x.$1.compareTo(y.$1);
    return c != 0 ? c : x.$2.compareTo(y.$2);
  });
}

List<int> _components(int count, Iterable<(int, int)> links) {
  final parent = List.generate(count, (i) => i);
  int find(int i) => parent[i] == i ? i : parent[i] = find(parent[i]);
  for (final (a, b) in links) {
    parent[find(a)] = find(b);
  }
  return [for (var i = 0; i < count; i++) find(i)];
}

void _checkConnected(int count, List<_Road> roads) {
  final component = _components(count, [for (final r in roads) (r.from, r.to)]);
  if (component.toSet().length != 1) {
    throw StateError('OSRM failed some routes and the network is split; rerun');
  }
}

String _render(List<_Place> places, List<_Road> roads) {
  String coord(double v) => v.toStringAsFixed(5);
  final out = StringBuffer()
    ..writeln(
      '// GENERATED by tool/generate_sim_roads.dart. Do not edit by hand.',
    )
    ..writeln('//')
    ..writeln('// Road geometry © OpenStreetMap contributors (ODbL 1.0),')
    ..writeln('// https://www.openstreetmap.org/copyright. Routed with OSRM.')
    ..writeln()
    ..writeln('/// Depots and delivery stops: (name, isDepot, lat, lng).')
    ..writeln('const jakartaPlaces = <(String, bool, double, double)>[');
  for (final p in places) {
    out.writeln(
      "  ('${p.name}', ${p.isDepot}, "
      '${coord(p.point.latitude)}, ${coord(p.point.longitude)}),',
    );
  }
  out
    ..writeln('];')
    ..writeln()
    ..writeln(
      '/// Driving routes between places: (from, to, polyline, speeds).',
    )
    ..writeln('///')
    ..writeln(
      '/// `polyline` is an encoded polyline (precision 5). `speeds` has',
    )
    ..writeln('/// one character per segment: typical speed in km/h is')
    ..writeln("/// `(char - 'A') * 5`.")
    ..writeln('const jakartaRoads = <(int, int, String, String)>[');
  for (final r in roads) {
    out.writeln("  (${r.from}, ${r.to}, r'${r.polyline}', '${r.speeds}'),");
  }
  out.writeln('];');
  return out.toString();
}

/// Minimal OSRM client that keeps to the demo server's one request per second.
class _Osrm {
  final _client = HttpClient()..userAgent = 'fleet-tracker-simulator-generator';
  DateTime _last = DateTime(2000);

  void close() => _client.close();

  Future<Map<String, dynamic>?> _get(String path) async {
    final wait =
        const Duration(milliseconds: 1100) - DateTime.now().difference(_last);
    if (!wait.isNegative) await Future<void>.delayed(wait);
    _last = DateTime.now();
    final request = await _client.getUrl(Uri.parse('$_osrm$path'));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      stderr.writeln('HTTP ${response.statusCode} for $path');
      return null;
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    return json['code'] == 'Ok' ? json : null;
  }

  static String _lngLat(GeoPoint p) =>
      '${p.longitude.toStringAsFixed(6)},${p.latitude.toStringAsFixed(6)}';

  Future<(GeoPoint, String)?> nearest(GeoPoint p) async {
    final json = await _get('/nearest/v1/driving/${_lngLat(p)}?number=1');
    if (json == null) return null;
    final waypoint =
        (json['waypoints'] as List<dynamic>).first as Map<String, dynamic>;
    final location = (waypoint['location'] as List<dynamic>).cast<num>();
    return (
      GeoPoint(location[1].toDouble(), location[0].toDouble()),
      waypoint['name'] as String? ?? '',
    );
  }

  Future<_Road?> route(int from, int to, _Place a, _Place b) async {
    final json = await _get(
      '/route/v1/driving/${_lngLat(a.point)};${_lngLat(b.point)}'
      '?overview=full&geometries=polyline&annotations=speed&steps=false',
    );
    if (json == null) {
      stderr.writeln('No route ${a.name} -> ${b.name}');
      return null;
    }
    final route =
        (json['routes'] as List<dynamic>).first as Map<String, dynamic>;
    final polyline = route['geometry'] as String;
    final leg = (route['legs'] as List<dynamic>).first as Map<String, dynamic>;
    final annotation = leg['annotation'] as Map<String, dynamic>;
    final rawSpeeds = (annotation['speed'] as List<dynamic>).cast<num>();
    final segments = decodePolyline(polyline).length - 1;
    final average =
        (route['distance'] as num) / max(1, route['duration'] as num);
    final speeds = rawSpeeds.length == segments
        ? [for (final s in rawSpeeds) s.toDouble()]
        : List.filled(max(0, segments), average.toDouble());
    return _Road(from, to, polyline, _encodeSpeeds(speeds));
  }
}

/// Smooths OSRM's per-segment speeds (m/s; noisy on very short segments)
/// and packs them one character per segment.
String _encodeSpeeds(List<double> metresPerSecond) {
  const window = 3;
  final codes = <int>[];
  for (var i = 0; i < metresPerSecond.length; i++) {
    final lo = max(0, i - window);
    final hi = min(metresPerSecond.length, i + window + 1);
    var sum = 0.0;
    for (var j = lo; j < hi; j++) {
      sum += metresPerSecond[j];
    }
    final kmh = (sum / (hi - lo) * 3.6).clamp(10, 95);
    codes.add(65 + (kmh / 5).round());
  }
  return String.fromCharCodes(codes);
}
