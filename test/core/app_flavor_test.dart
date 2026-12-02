import 'package:fleet_tracker/core/config/app_flavor.dart';
import 'package:fleet_tracker/core/widgets/flavor_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppFlavor.parse', () {
    test('recognises each flavor and common aliases', () {
      expect(AppFlavor.parse('dev'), AppFlavor.dev);
      expect(AppFlavor.parse('staging'), AppFlavor.staging);
      expect(AppFlavor.parse('stg'), AppFlavor.staging);
      expect(AppFlavor.parse('prod'), AppFlavor.prod);
      expect(AppFlavor.parse(' Production '), AppFlavor.prod);
    });

    test('falls back to dev, never to prod', () {
      expect(AppFlavor.parse(null), AppFlavor.dev);
      expect(AppFlavor.parse(''), AppFlavor.dev);
      expect(AppFlavor.parse('qa'), AppFlavor.dev);
    });

    test('only prod is production', () {
      expect(AppFlavor.values.where((f) => f.isProduction), [AppFlavor.prod]);
      expect(AppFlavor.staging.label, 'STAGING');
    });
  });

  group('FlavorBanner', () {
    Widget host(AppFlavor flavor) => Directionality(
      textDirection: TextDirection.ltr,
      child: FlavorBanner(flavor: flavor, child: const SizedBox.expand()),
    );

    testWidgets('marks non-production builds', (tester) async {
      await tester.pumpWidget(host(AppFlavor.staging));
      final banner = tester.widget<Banner>(find.byType(Banner));
      expect(banner.message, 'STAGING');
    });

    testWidgets('leaves production untouched', (tester) async {
      await tester.pumpWidget(host(AppFlavor.prod));
      expect(find.byType(Banner), findsNothing);
    });
  });
}
