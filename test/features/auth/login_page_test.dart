import 'package:fleet_tracker/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fleet_tracker/features/auth/presentation/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows a validation message for a malformed email', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const LoginPage()));
    await tester.enterText(find.byKey(const Key('login-email')), 'nope');
    await tester.enterText(find.byKey(const Key('login-password')), 'x');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('rejects wrong demo credentials', (tester) async {
    await tester.pumpWidget(testApp(const LoginPage()));
    await tester.enterText(
      find.byKey(const Key('login-email')),
      testConfig.demoEmail,
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'wrong');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('signs in with the demo account', (tester) async {
    await tester.pumpWidget(testApp(const LoginPage()));
    await tester.tap(find.byKey(const Key('login-use-demo')));
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump(const Duration(seconds: 1));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginPage)),
    );
    expect(container.read(authControllerProvider).isSignedIn, isTrue);
  });
}
