import 'dart:convert';
import 'dart:io';

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/network/api_client.dart';
import 'package:fleet_tracker/core/sharing/file_sharer.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/routes_history/data/datasources/share_link_remote_data_source.dart';
import 'package:fleet_tracker/features/routes_history/data/repositories/track_sharing_repositories_impl.dart';
import 'package:fleet_tracker/features/routes_history/data/track_formats.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/route_history.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/track_export.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/trip.dart';
import 'package:fleet_tracker/features/routes_history/domain/repositories/track_sharing_repositories.dart';
import 'package:fleet_tracker/features/routes_history/domain/usecases/share_track.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:share_plus/share_plus.dart';

import '../../helpers/fixtures.dart';

class _MockSharePlus extends Mock implements SharePlus {}

class _MockApi extends Mock implements ApiClient {}

class _MockExport extends Mock implements TrackExportRepository {}

class _MockLinks extends Mock implements ShareLinkRepository {}

void main() {
  // 08:00 in UTC+7 is 01:00 UTC; times must be written in UTC.
  final start = DateTime.utc(2026, 3, 2, 1);
  final range = TimeRange(start, start.add(const Duration(hours: 1)));
  final points = [
    pos(
      lat: -6.1753924,
      lng: 106.8271528,
      speed: 32.46,
      heading: 90.4,
      at: start,
    ),
    pos(lat: -6.18, lng: 106.83, at: start.add(const Duration(minutes: 1))),
  ];
  const odd = Vehicle(id: 'V/1', name: 'Truk <A&B>', plateNumber: 'B 1');

  setUpAll(() {
    registerFallbackValue(range);
    registerFallbackValue(Duration.zero);
  });

  group('GPX', () {
    test('writes a GPX 1.1 track with UTC times', () {
      final gpx = TrackFormats.gpx(truck, range, points);
      expect(gpx, startsWith('<?xml version="1.0" encoding="UTF-8"?>'));
      expect(gpx, contains('xmlns="http://www.topografix.com/GPX/1/1"'));
      expect(gpx, contains('<name>Truk 001 (B 1234 ABC)</name>'));
      expect(gpx, contains('<trkpt lat="-6.175392" lon="106.827153">'));
      expect(gpx, contains('<time>2026-03-02T01:00:00Z</time>'));
      expect('<trkpt'.allMatches(gpx), hasLength(2));
    });

    test('escapes names', () {
      final gpx = TrackFormats.gpx(odd, range, points);
      expect(gpx, contains('Truk &lt;A&amp;B&gt; (B 1)'));
      expect(gpx, isNot(contains('<A&B>')));
    });
  });

  group('GeoJSON', () {
    Map<String, dynamic> feature(String s) =>
        ((jsonDecode(s) as Map<String, dynamic>)['features'] as List).single
            as Map<String, dynamic>;

    test('a LineString in lng, lat order with per-point properties', () {
      final f = feature(TrackFormats.geoJson(truck, range, points));
      final geometry = f['geometry'] as Map<String, dynamic>;
      expect(geometry['type'], 'LineString');
      expect((geometry['coordinates'] as List).first, [106.827153, -6.175392]);
      final props = f['properties'] as Map<String, dynamic>;
      expect(props['vehicle_id'], 'V001');
      expect(props['from'], '2026-03-02T01:00:00Z');
      final perPoint = props['coordinateProperties'] as Map<String, dynamic>;
      expect(perPoint['times'], [
        '2026-03-02T01:00:00Z',
        '2026-03-02T01:01:00Z',
      ]);
      expect(perPoint['speed_kmh'], [32.5, 0]);
      expect(perPoint['heading_deg'], [90, 0]);
    });

    test('a single sample is a Point', () {
      final f = feature(TrackFormats.geoJson(truck, range, [points.first]));
      expect((f['geometry'] as Map)['type'], 'Point');
    });
  });

  test('file names are safe and typed per format', () {
    final gpx = TrackFormats.encode(TrackFormat.gpx, odd, range, points);
    expect(gpx.fileName, matches(RegExp(r'^track-V_1-\d{8}-\d{4}\.gpx$')));
    expect(gpx.mimeType, 'application/gpx+xml');
    final json = TrackFormats.encode(TrackFormat.geoJson, odd, range, points);
    expect(json.fileName, endsWith('.geojson'));
    expect(json.mimeType, 'application/geo+json');
  });

  group('TrackExportRepositoryImpl', () {
    late Directory temp;
    late _MockSharePlus share;

    setUpAll(() => registerFallbackValue(ShareParams(text: '')));
    setUp(() async {
      temp = await Directory.systemTemp.createTemp('track_export_test');
      share = _MockSharePlus();
    });
    tearDown(() => temp.delete(recursive: true));

    TrackExportRepositoryImpl repo() => TrackExportRepositoryImpl(
      FileSharer(tempDirectory: () async => temp, share: share),
    );

    test('shares a GeoJSON file without a byte order mark', () async {
      when(() => share.share(any())).thenAnswer(
        (_) async => const ShareResult('', ShareResultStatus.success),
      );

      final result = await repo().shareTrack(
        TrackFormat.geoJson,
        truck,
        range,
        points,
      );

      expect(result.isRight(), isTrue);
      final params =
          verify(() => share.share(captureAny())).captured.single
              as ShareParams;
      final file = params.files!.single;
      expect(file.mimeType, 'application/geo+json');
      final bytes = await File(file.path).readAsBytes();
      expect(bytes.first, '{'.codeUnitAt(0));
    });

    test('a platform without sharing is an ExportFailure', () async {
      when(() => share.share(any())).thenAnswer(
        (_) async => const ShareResult('', ShareResultStatus.unavailable),
      );
      final result = await repo().shareTrack(
        TrackFormat.gpx,
        truck,
        range,
        points,
      );
      expect(result.getLeft().toNullable(), isA<ExportFailure>());
    });
  });

  group('share links', () {
    test(
      'POST /vehicles/{id}/share-links with the range and lifetime',
      () async {
        final api = _MockApi();
        when(() => api.post(any(), body: any(named: 'body'))).thenAnswer(
          (_) async => {
            'url': 'https://fleet.test/s/abc',
            'expires_at': '2026-03-02T02:00:00Z',
          },
        );

        final link = await ShareLinkRemoteDataSource(
          api,
        ).create('V 1', range.start, range.end, const Duration(hours: 1));

        expect(link.url.toString(), 'https://fleet.test/s/abc');
        expect(link.expiresAt, DateTime.utc(2026, 3, 2, 2));
        verify(
          () => api.post(
            '/vehicles/V%201/share-links',
            body: {
              'from': '2026-03-02T01:00:00.000Z',
              'to': '2026-03-02T02:00:00.000Z',
              'expires_in_seconds': 3600,
            },
          ),
        ).called(1);
      },
    );

    test('refuses a link that is not http(s) or has no expiry', () {
      for (final bad in [
        {'url': 'javascript:alert(1)', 'expires_at': '2026-03-02T02:00:00Z'},
        {'url': 'https://fleet.test/s/abc'},
        {'url': 'https://', 'expires_at': '2026-03-02T02:00:00Z'},
        'nope',
      ]) {
        expect(
          () => ShareLinkRemoteDataSource.parse(bad),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });
  });

  group('use cases', () {
    test('ExportTrack refuses an empty track', () async {
      final export = _MockExport();
      final result = await ExportTrack(export)(
        TrackFormat.gpx,
        truck,
        range,
        const RouteHistory(points: [], summary: TripSummary.empty),
      );
      expect(
        (result.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.emptyTrack,
      );
      verifyZeroInteractions(export);
    });

    test('CreateShareLink sends the chosen lifetime', () async {
      final links = _MockLinks();
      when(() => links.create(any(), any(), any())).thenAnswer(
        (_) async =>
            Right(ShareLink(url: Uri.parse('https://x.test/s'), expiresAt: t0)),
      );
      await CreateShareLink(links)('V001', range, ShareLinkValidity.sevenDays);
      verify(
        () => links.create('V001', range, const Duration(days: 7)),
      ).called(1);
    });

    test('CreateShareLink refuses an empty range', () async {
      final links = _MockLinks();
      final result = await CreateShareLink(links)(
        'V001',
        TimeRange(start, start),
        ShareLinkValidity.oneHour,
      );
      expect(result.isLeft(), isTrue);
      verifyZeroInteractions(links);
    });
  });
}
