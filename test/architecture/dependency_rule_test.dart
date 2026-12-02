import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the Clean Architecture dependency rule from
/// docs/ARCHITECTURE.md: the domain layer is pure Dart.
void main() {
  const forbidden = [
    'package:flutter/',
    'package:flutter_riverpod',
    'package:riverpod',
    'package:http',
    'package:dio',
    'package:drift',
    'package:geolocator',
    'package:flutter_map',
    'package:web_socket_channel',
    'package:flutter_secure_storage',
    '/data/',
    '/presentation/',
  ];

  final domainFiles = Directory('lib/features')
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) =>
            f.path.replaceAll(r'\', '/').contains('/domain/') &&
            f.path.endsWith('.dart'),
      )
      .toList();

  test('domain layer exists', () => expect(domainFiles, isNotEmpty));

  for (final file in domainFiles) {
    test('${file.path} imports nothing outside the domain', () {
      final imports = file
          .readAsLinesSync()
          .where((l) => l.startsWith('import '))
          .toList();
      for (final line in imports) {
        for (final bad in forbidden) {
          expect(line.contains(bad), isFalse, reason: line);
        }
      }
    });
  }

  test('core files used by the domain stay pure Dart', () {
    for (final path in [
      'lib/core/error/failures.dart',
      'lib/core/utils/geo.dart',
      'lib/core/utils/clock.dart',
      'lib/core/utils/time_range.dart',
      'lib/core/constants/app_constants.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source.contains('package:flutter'), isFalse, reason: path);
    }
  });
}
