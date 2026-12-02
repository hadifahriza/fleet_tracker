import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final overrides = await bootstrap();
  runApp(
    ProviderScope(
      overrides: overrides,
      // Errors are shown with an explicit "Try again" action instead of
      // Riverpod's silent automatic retries.
      retry: (_, _) => null,
      child: const FleetTrackerApp(),
    ),
  );
}
