import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_session.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/sign_in_form.dart';
import '../../../vehicles/vehicles_providers.dart';
import '../controllers/driver_mode_controller.dart';
import '../driver_flow.dart';

/// The driver sign in, in two steps on one page:
/// 1. Email and password of a driver account.
/// 2. The vehicle they are driving, from a searchable list, which starts
///    the shift.
///
/// The vehicle list belongs to the fleet, so it loads only after step 1.
/// A driver who ends a shift comes back to step 2 to pick the next vehicle
/// or sign out.
class DriverLoginPage extends ConsumerWidget {
  const DriverLoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authControllerProvider).session;

    if (session == null || !session.isDriver) {
      return SignInLayout(
        icon: Icons.drive_eta_rounded,
        title: l10n.driverLoginTitle,
        subtitle: l10n.driverLoginSubtitle,
        children: [
          const SignInForm(as: UserRole.driver),
          const SizedBox(height: AppSpacing.m),
          const Divider(),
          const SizedBox(height: AppSpacing.s),
          TextButton.icon(
            key: const Key('login-as-admin'),
            onPressed: () => context.go(AppRoutes.login),
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: Text(l10n.loginAsAdmin),
          ),
        ],
      );
    }

    return SignInLayout(
      icon: Icons.drive_eta_rounded,
      title: l10n.driverGreeting(session.displayName),
      subtitle: l10n.driverChooseVehicle,
      children: [
        if (ref.watch(driverModeProvider).restoring)
          const Center(child: CircularProgressIndicator())
        else
          const _ChooseVehicle(),
        const SizedBox(height: AppSpacing.m),
        TextButton.icon(
          key: const Key('driver-sign-out'),
          onPressed: () => signOutDriver(ref),
          icon: const Icon(Icons.logout_rounded),
          label: Text(l10n.signOut),
        ),
      ],
    );
  }
}

/// Step 2: a searchable vehicle list and Start shift.
class _ChooseVehicle extends ConsumerStatefulWidget {
  const _ChooseVehicle();

  @override
  ConsumerState<_ChooseVehicle> createState() => _ChooseVehicleState();
}

class _ChooseVehicleState extends ConsumerState<_ChooseVehicle> {
  String? _vehicleId;
  bool _starting = false;

  Future<void> _start() async {
    final id = _vehicleId;
    if (id == null) return;
    setState(() => _starting = true);
    try {
      await startDriverShift(context, ref, id);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vehicles = ref.watch(vehicleListProvider);

    if (vehicles case AsyncError(:final error)) {
      final failure = error is Failure ? error : const UnexpectedFailure();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            failure.message(l10n),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s),
          OutlinedButton(
            onPressed: () => ref.invalidate(vehicleListProvider),
            child: Text(l10n.tryAgain),
          ),
        ],
      );
    }

    final list = vehicles.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (list == null)
          const LinearProgressIndicator()
        else
          DropdownMenu<String>(
            key: const Key('driver-vehicle'),
            expandedInsets: EdgeInsets.zero,
            enabled: list.isNotEmpty && !_starting,
            enableFilter: true,
            requestFocusOnTap: true,
            label: Text(l10n.vehicleLabel),
            hintText: l10n.driverSearchVehicle,
            menuHeight: 320,
            leadingIcon: const Icon(Icons.search_rounded),
            dropdownMenuEntries: [
              for (final v in list)
                // Plate in the label, so drivers can search by either.
                DropdownMenuEntry(
                  value: v.id,
                  label: '${v.name} · ${v.plateNumber}',
                ),
            ],
            onSelected: (id) => setState(() => _vehicleId = id),
          ),
        const SizedBox(height: AppSpacing.l),
        FilledButton.icon(
          key: const Key('driver-start'),
          onPressed: _vehicleId == null || _starting ? null : _start,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(l10n.driverStart),
        ),
      ],
    );
  }
}
