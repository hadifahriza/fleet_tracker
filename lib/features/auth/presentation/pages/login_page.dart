import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/user_session.dart';
import '../widgets/sign_in_form.dart';

/// The main sign in, for fleet admins. Drivers switch to their own sign in
/// with the button at the bottom.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SignInLayout(
      icon: Icons.local_shipping_rounded,
      title: l10n.appTitle,
      subtitle: l10n.loginSubtitle,
      children: [
        const SignInForm(as: UserRole.admin),
        const SizedBox(height: AppSpacing.m),
        const Divider(),
        const SizedBox(height: AppSpacing.m),
        Text(
          l10n.loginDriverPrompt,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.s),
        OutlinedButton.icon(
          key: const Key('login-as-driver'),
          onPressed: () => context.go(AppRoutes.driverLogin),
          icon: const Icon(Icons.drive_eta_outlined),
          label: Text(l10n.loginAsDriver),
        ),
      ],
    );
  }
}
