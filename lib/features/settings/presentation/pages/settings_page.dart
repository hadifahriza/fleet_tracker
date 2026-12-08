import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_session.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../driver/presentation/driver_flow.dart';
import '../../../tracking/domain/entities/location_access.dart';
import '../../../tracking/presentation/controllers/device_location_controller.dart';
import '../../../tracking/presentation/location_flow.dart';
import '../../domain/entities/app_settings.dart';
import '../controllers/settings_controller.dart';

/// Settings for the signed-in role. Admins: simulator, theme, privacy and
/// account. Drivers: theme, location permission and account, where signing
/// out ends the shift.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const vehicleCountOptions = [10, 50, 200, 500];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final session = ref.watch(authControllerProvider).session;
    final isDriver = session?.role == UserRole.driver;
    final retentionDays = ref.watch(
      appConfigProvider.select((c) => c.locationRetentionDays),
    );

    Future<void> update(AppSettings next) async {
      final failure = await ref
          .read(settingsControllerProvider.notifier)
          .update(next);
      if (failure != null && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.l),
        children: [
          // The simulator and retention are about the fleet's data, which
          // only admins see.
          if (!isDriver) ...[
            _SectionHeader(l10n.sectionDemo),
            SwitchListTile(
              secondary: const Icon(Icons.science_outlined),
              title: Text(l10n.simulatorTitle),
              subtitle: Text(l10n.simulatorSubtitle),
              value: settings.simulatorEnabled,
              onChanged: (on) =>
                  update(settings.copyWith(simulatorEnabled: on)),
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping_outlined),
              title: Text(l10n.simulatedVehiclesTitle),
              enabled: settings.simulatorEnabled,
              trailing: DropdownButton<int>(
                value:
                    vehicleCountOptions.contains(settings.simulatedVehicleCount)
                    ? settings.simulatedVehicleCount
                    : null,
                hint: Text('${settings.simulatedVehicleCount}'),
                underline: const SizedBox.shrink(),
                onChanged: settings.simulatorEnabled
                    ? (n) {
                        if (n != null) {
                          update(settings.copyWith(simulatedVehicleCount: n));
                        }
                      }
                    : null,
                items: [
                  for (final n in vehicleCountOptions)
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
              ),
            ),
          ],
          _SectionHeader(l10n.sectionAppearance),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.s,
            ),
            child: SegmentedButton<AppThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: AppThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_outlined),
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: AppThemeMode.light,
                  icon: const Icon(Icons.light_mode_outlined),
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: AppThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_outlined),
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) =>
                  update(settings.copyWith(themeMode: s.first)),
            ),
          ),
          _SectionHeader(l10n.sectionPrivacy),
          const _LocationTile(),
          if (!isDriver)
            ListTile(
              leading: const Icon(Icons.history_toggle_off_rounded),
              title: Text(l10n.retentionTitle),
              subtitle: Text(l10n.retentionValue(retentionDays)),
            ),
          _SectionHeader(l10n.sectionAccount),
          if (session != null)
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: Text(session.displayName),
              subtitle: Text(l10n.signedInAs(session.email)),
            ),
          ListTile(
            key: const Key('settings-sign-out'),
            leading: const Icon(Icons.logout_rounded),
            title: Text(l10n.signOut),
            subtitle: isDriver ? Text(l10n.signOutEndsShift) : null,
            onTap: () => isDriver
                ? signOutDriver(ref)
                : ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}

class _LocationTile extends ConsumerWidget {
  const _LocationTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final access = ref.watch(locationAccessProvider).value;
    final subtitle = switch (access) {
      LocationAccess.granted => l10n.locationAllowed,
      LocationAccess.deniedForever => l10n.locationBlocked,
      LocationAccess.serviceDisabled => l10n.locationServiceOff,
      LocationAccess.notDetermined ||
      LocationAccess.denied => l10n.locationNotAllowed,
      null => '',
    };

    Future<void> onTap() async {
      final controller = ref.read(deviceLocationControllerProvider.notifier);
      switch (access) {
        case LocationAccess.deniedForever:
          await controller.openSettingsFor(
            const LocationPermissionFailure(permanent: true),
          );
        case LocationAccess.serviceDisabled:
          await controller.openSettingsFor(
            const LocationServiceDisabledFailure(),
          );
        case LocationAccess.notDetermined || LocationAccess.denied:
          await askForLocationAccess(context, ref);
        case LocationAccess.granted || null:
          break;
      }
    }

    return ListTile(
      leading: const Icon(Icons.my_location_rounded),
      title: Text(l10n.locationTitle),
      subtitle: Text(subtitle),
      onTap: access == LocationAccess.granted ? null : onTap,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.s,
      ),
      child: Text(
        title,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
