import 'package:fleet_tracker/core/error/exceptions.dart';
import 'package:fleet_tracker/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:fleet_tracker/features/auth/data/models/session_model.dart';
import 'package:fleet_tracker/features/auth/domain/entities/user_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> json({String? role}) => {
    'token': 't',
    'user_id': 'u1',
    'email': 'a@fleet.test',
    'display_name': 'A',
    'expires_at': '2026-03-02T12:00:00Z',
    'role': ?role,
  };

  group('SessionModel role', () {
    test('reads admin and driver', () {
      expect(
        SessionModel.fromJson(json(role: 'admin')).toEntity().role,
        UserRole.admin,
      );
      expect(
        SessionModel.fromJson(json(role: 'driver')).toEntity().role,
        UserRole.driver,
      );
    });

    test('a session stored before roles existed is an admin', () {
      expect(SessionModel.fromJson(json()).toEntity().role, UserRole.admin);
    });

    test('an unknown role is an error, never an admin', () {
      expect(
        () => SessionModel.fromJson(json(role: 'owner')).toEntity(),
        throwsFormatException,
      );
    });
  });

  group('DemoAuthRemoteDataSource', () {
    final demo = DemoAuthRemoteDataSource(
      accounts: const [
        DemoAccount(
          email: 'admin@fleet.test',
          password: 'fleet123',
          role: 'admin',
          userId: 'demo-admin',
          displayName: 'Fleet Admin',
        ),
        DemoAccount(
          email: 'driver@fleet.test',
          password: 'driver123',
          role: 'driver',
          userId: 'demo-driver',
          displayName: 'Demo Driver',
        ),
      ],
      clock: () => DateTime(2026, 3, 2, 8),
    );

    test('signs in each account with its role', () async {
      final admin = await demo.signIn('ADMIN@fleet.test', 'fleet123');
      expect(admin.role, 'admin');
      expect(admin.displayName, 'Fleet Admin');
      final driver = await demo.signIn('driver@fleet.test', 'driver123');
      expect(driver.role, 'driver');
      expect(driver.userId, 'demo-driver');
    });

    test("rejects one account's password for the other", () async {
      await expectLater(
        demo.signIn('driver@fleet.test', 'fleet123'),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });
}
