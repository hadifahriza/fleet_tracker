import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/driver/data/repositories/driver_location_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

Position position({double speed = 10, double heading = 90}) => Position(
  latitude: -6.2,
  longitude: 106.8,
  timestamp: DateTime.utc(2026, 3, 2, 1),
  accuracy: 8,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: heading,
  headingAccuracy: 5,
  speed: speed,
  speedAccuracy: 1,
);

void main() {
  test('converts m/s to km/h and keeps accuracy and time', () {
    final fix = DriverLocationRepositoryImpl.fixFrom(position());
    expect(fix.speedKmh, closeTo(36, 1e-9));
    expect(fix.headingDeg, 90);
    expect(fix.accuracyMeters, 8);
    expect(
      fix.recordedAt.isAtSameMomentAs(DateTime.utc(2026, 3, 2, 1)),
      isTrue,
    );
    expect(fix.recordedAt.isUtc, isFalse, reason: 'local, like the domain');
  });

  test('unknown speed and heading become null', () {
    final fix = DriverLocationRepositoryImpl.fixFrom(
      position(speed: -1, heading: -1),
    );
    expect(fix.speedKmh, isNull);
    expect(fix.headingDeg, isNull);
  });

  test('platform errors become failures the UI can act on', () {
    expect(
      DriverLocationRepositoryImpl.failureFrom(
        const LocationServiceDisabledException(),
      ),
      isA<LocationServiceDisabledFailure>(),
    );
    expect(
      DriverLocationRepositoryImpl.failureFrom(
        const PermissionDeniedException('no'),
      ),
      isA<LocationPermissionFailure>(),
    );
    expect(
      DriverLocationRepositoryImpl.failureFrom(StateError('x')),
      isA<UnexpectedFailure>(),
    );
  });
}
