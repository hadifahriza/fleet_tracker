import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/auth/domain/entities/user_session.dart';
import 'package:fleet_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:fleet_tracker/features/auth/domain/usecases/get_current_session.dart';
import 'package:fleet_tracker/features/auth/domain/usecases/sign_in.dart';
import 'package:fleet_tracker/features/auth/domain/usecases/sign_out.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  final now = DateTime(2026, 1, 1, 12);
  final session = UserSession(
    userId: 'u1',
    email: 'admin@fleet.test',
    displayName: 'Admin',
    role: UserRole.admin,
    expiresAt: now.add(const Duration(hours: 1)),
  );

  setUp(() => repo = MockAuthRepository());

  group('SignIn', () {
    Future<Either<Failure, UserSession>> signIn(String email, String pw) =>
        SignIn(repo)(email: email, password: pw, as: UserRole.admin);

    test('rejects empty email without calling the repository', () async {
      final r = await signIn('  ', 'secret');
      expect(r.getLeft().toNullable(), isA<ValidationFailure>());
      expect(
        (r.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.emptyEmail,
      );
      verifyZeroInteractions(repo);
    });

    test('rejects malformed email', () async {
      final r = await signIn('not-an-email', 'secret');
      expect(
        (r.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.invalidEmail,
      );
    });

    test('rejects empty password', () async {
      final r = await signIn('admin@fleet.test', '');
      expect(
        (r.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.emptyPassword,
      );
    });

    test('trims email and delegates to the repository', () async {
      when(
        () => repo.signIn(email: 'admin@fleet.test', password: 'pw'),
      ).thenAnswer((_) async => Right(session));
      final r = await signIn('  admin@fleet.test ', 'pw');
      expect(r, Right<Failure, UserSession>(session));
    });

    test('passes repository failures through', () async {
      when(
        () => repo.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Left(InvalidCredentialsFailure()));
      final r = await signIn('admin@fleet.test', 'wrong');
      expect(r.getLeft().toNullable(), isA<InvalidCredentialsFailure>());
    });

    test('signs a driver account out again on the admin sign in', () async {
      final driver = UserSession(
        userId: 'd1',
        email: 'driver@fleet.test',
        displayName: 'Driver',
        role: UserRole.driver,
        expiresAt: session.expiresAt,
      );
      when(
        () => repo.signIn(email: 'driver@fleet.test', password: 'pw'),
      ).thenAnswer((_) async => Right(driver));
      when(() => repo.signOut()).thenAnswer((_) async => const Right(unit));

      final r = await signIn('driver@fleet.test', 'pw');

      final failure = r.getLeft().toNullable();
      expect(failure, isA<WrongAccountTypeFailure>());
      expect((failure! as WrongAccountTypeFailure).isDriverAccount, isTrue);
      verify(() => repo.signOut()).called(1);
    });

    test('signs an admin account out again on the driver sign in', () async {
      when(
        () => repo.signIn(email: 'admin@fleet.test', password: 'pw'),
      ).thenAnswer((_) async => Right(session));
      when(() => repo.signOut()).thenAnswer((_) async => const Right(unit));

      final r = await SignIn(repo)(
        email: 'admin@fleet.test',
        password: 'pw',
        as: UserRole.driver,
      );

      final failure = r.getLeft().toNullable()! as WrongAccountTypeFailure;
      expect(failure.isDriverAccount, isFalse);
      verify(() => repo.signOut()).called(1);
    });
  });

  group('GetCurrentSession', () {
    test('returns a valid stored session', () async {
      when(() => repo.currentSession()).thenAnswer((_) async => Right(session));
      final r = await GetCurrentSession(repo, clock: () => now)();
      expect(r.getRight().toNullable(), session);
      verifyNever(() => repo.signOut());
    });

    test('clears an expired session and reports signed out', () async {
      when(() => repo.currentSession()).thenAnswer((_) async => Right(session));
      when(() => repo.signOut()).thenAnswer((_) async => const Right(unit));
      final later = now.add(const Duration(hours: 2));
      final r = await GetCurrentSession(repo, clock: () => later)();
      expect(r, const Right<Failure, UserSession?>(null));
      verify(() => repo.signOut()).called(1);
    });

    test('returns null when signed out', () async {
      when(
        () => repo.currentSession(),
      ).thenAnswer((_) async => const Right(null));
      final r = await GetCurrentSession(repo, clock: () => now)();
      expect(r.getRight().toNullable(), isNull);
    });
  });

  test('SignOut delegates to the repository', () async {
    when(() => repo.signOut()).thenAnswer((_) async => const Right(unit));
    expect(await SignOut(repo)(), const Right<Failure, Unit>(unit));
  });
}
