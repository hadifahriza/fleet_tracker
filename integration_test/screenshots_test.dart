import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:fleet_tracker/app.dart';
import 'package:fleet_tracker/core/config/app_config.dart';
import 'package:fleet_tracker/core/config/app_flavor.dart';
import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:fleet_tracker/features/settings/settings_providers.dart';
import 'package:fleet_tracker/features/tracking/presentation/widgets/vehicle_marker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/test_app.dart';

/// Regenerates the README screenshots in docs/screenshots/ (not part of CI).
///
/// Runs the real app with the simulator and real map tiles at a phone-sized
/// viewport, then saves PNGs of each MVP screen:
///
/// `flutter test integration_test/screenshots_test.dart -d windows
///  --dart-define=SCREENSHOT_DIR=$PWD/docs/screenshots` (see docs/SIMULATOR.md)
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const outDir = String.fromEnvironment('SCREENSHOT_DIR');

  testWidgets('capture MVP screens', (tester) async {
    if (outDir.isEmpty) {
      markTestSkipped('Set --dart-define=SCREENSHOT_DIR to capture.');
      return;
    }
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final boundary = GlobalKey();
    Future<void> settle(int seconds) async {
      for (var i = 0; i < seconds * 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> capture(String name) async {
      await settle(1);
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        '$outDir/$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          overrides: [
            // Prod flavor: README screenshots without the DEV ribbon.
            ...baseOverrides(
              config: AppConfig.fromEnvironment().copyWith(
                flavor: AppFlavor.prod,
              ),
            ),
            appDatabaseProvider.overrideWithValue(
              AppDatabase(NativeDatabase.memory()),
            ),
            initialSettingsProvider.overrideWithValue(
              const AppSettings(
                simulatorEnabled: true,
                simulatedVehicleCount: 50,
                themeMode: AppThemeMode.light,
              ),
            ),
          ],
          retry: (_, _) => null,
          child: const FleetTrackerApp(),
        ),
      ),
    );
    await settle(1);
    await capture('01_login');

    await tester.tap(find.byKey(const Key('login-use-demo')));
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(6); // login + tiles
    await capture('02_live_map');

    // Pick a marker comfortably inside the viewport (390 x 844 logical).
    final marker = find.byType(VehicleMarker).evaluate().firstWhere((e) {
      final c = tester.getCenter(find.byWidget(e.widget));
      return c.dx > 60 && c.dx < 330 && c.dy > 150 && c.dy < 600;
    });
    await tester.tap(find.byWidget(marker.widget));
    await settle(2);
    await capture('03_vehicle_detail');

    await tester.tap(find.text('View route history'));
    await settle(6);
    await tester.tap(find.byTooltip('Play'));
    await settle(3);
    await capture('04_route_replay');

    await tester.tap(find.text('Settings'));
    await settle(1);
    await capture('05_settings');

    await tester.tap(find.text('Dark'));
    await tester.tap(find.text('Map'));
    await settle(5);
    await capture('06_live_map_dark');
  });
}
