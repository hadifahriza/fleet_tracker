import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/route_history.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/track_export.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/trip.dart';
import 'package:fleet_tracker/features/routes_history/domain/repositories/track_sharing_repositories.dart';
import 'package:fleet_tracker/features/routes_history/domain/usecases/share_track.dart';
import 'package:fleet_tracker/features/routes_history/presentation/controllers/route_history_controller.dart';
import 'package:fleet_tracker/features/routes_history/presentation/widgets/track_share_menu.dart';
import 'package:fleet_tracker/features/routes_history/routes_history_providers.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:fleet_tracker/features/vehicles/vehicles_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

class _MockExport extends Mock implements TrackExportRepository {}

class _MockLinks extends Mock implements ShareLinkRepository {}

void main() {
  late _MockExport export;
  late _MockLinks links;
  final route = RouteHistory(
    points: [
      pos(),
      pos(at: t0.add(const Duration(minutes: 1))),
    ],
    summary: TripSummary.empty,
  );

  setUpAll(() {
    registerFallbackValue(TrackFormat.gpx);
    registerFallbackValue(truck);
    registerFallbackValue(TimeRange(t0, t0));
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    export = _MockExport();
    links = _MockLinks();
    when(
      () => export.shareTrack(
        any(),
        any(),
        any(),
        any(),
        anchor: any(named: 'anchor'),
      ),
    ).thenAnswer((_) async => const Right(unit));
  });

  Future<void> open(
    WidgetTester tester, {
    RouteHistory? loaded,
    bool withServer = false,
  }) async {
    await tester.pumpWidget(
      testApp(
        const Scaffold(body: Center(child: TrackShareMenu())),
        overrides: [
          clockProvider.overrideWithValue(() => t0),
          vehicleListProvider.overrideWith((ref) async => [truck]),
          currentRouteProvider.overrideWith((ref) async => loaded ?? route),
          exportTrackUseCaseProvider.overrideWithValue(ExportTrack(export)),
          createShareLinkUseCaseProvider.overrideWithValue(
            withServer ? CreateShareLink(links) : null,
          ),
          shareLinkMessageUseCaseProvider.overrideWithValue(
            withServer ? ShareLinkMessage(links) : null,
          ),
        ],
      ),
    );
    ProviderScope.containerOf(
      tester.element(find.byType(TrackShareMenu)),
    ).read(historySelectionControllerProvider.notifier).selectVehicle('V001');
    await tester.pumpAndSettle();
  }

  testWidgets('exports the loaded route as GPX', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('track-share-menu')));
    await tester.pumpAndSettle();

    expect(find.text('Export GeoJSON'), findsOneWidget);
    expect(find.text('Create share link…'), findsNothing);

    await tester.tap(find.text('Export GPX'));
    await tester.pumpAndSettle();

    final captured = verify(
      () => export.shareTrack(
        TrackFormat.gpx,
        captureAny(),
        any(),
        captureAny(),
        anchor: any(named: 'anchor'),
      ),
    ).captured;
    expect((captured[0] as Vehicle).name, 'Truk 001');
    expect(captured[1], hasLength(2));
  });

  testWidgets('is disabled while there is nothing to export', (tester) async {
    await open(
      tester,
      loaded: const RouteHistory(points: [], summary: TripSummary.empty),
    );
    final button = tester.widget<IconButton>(
      find.byKey(const Key('track-share-menu')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('shows a failed export', (tester) async {
    when(
      () => export.shareTrack(
        any(),
        any(),
        any(),
        any(),
        anchor: any(named: 'anchor'),
      ),
    ).thenAnswer((_) async => const Left(ExportFailure()));
    await open(tester);
    await tester.tap(find.byKey(const Key('track-share-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export GeoJSON'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('with a fleet server, makes a link that expires', (tester) async {
    when(() => links.create(any(), any(), any())).thenAnswer(
      (_) async => Right(
        ShareLink(
          url: Uri.parse('https://fleet.test/s/abc'),
          expiresAt: t0.add(const Duration(days: 1)),
        ),
      ),
    );
    await open(tester, withServer: true);
    await tester.tap(find.byKey(const Key('track-share-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create share link…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24 hours'));
    await tester.pumpAndSettle();

    verify(
      () => links.create('V001', any(), const Duration(days: 1)),
    ).called(1);
    expect(find.text('Share link ready'), findsOneWidget);
    expect(find.text('https://fleet.test/s/abc'), findsOneWidget);
    expect(
      find.textContaining('Anyone with this link can see this route until'),
      findsOneWidget,
    );
  });
}
