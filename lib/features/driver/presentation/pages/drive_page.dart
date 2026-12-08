import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../tracking/presentation/location_flow.dart';
import '../../../vehicles/vehicles_providers.dart';
import '../controllers/driver_itinerary_controller.dart';
import '../controllers/driver_mode_controller.dart';
import '../driver_flow.dart';
import '../widgets/destination_list.dart';
import '../widgets/itinerary_map.dart';

/// The driver app while on shift: which vehicle this phone reports as, what
/// it has sent, any problem, and End shift. Settings is the only other
/// screen a driver can open.
class DrivePage extends ConsumerWidget {
  const DrivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final driver = ref.watch(driverModeProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.driveTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            onPressed: () => context.go(AppRoutes.driveSettings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: driver.shift == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) => Column(
                children: [
                  // Map on top, the list under it scrolls.
                  SizedBox(
                    height: constraints.maxHeight * 0.4,
                    child: const ItineraryMap(),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () =>
                          ref.read(driverItineraryProvider.notifier).refresh(),
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: AppSpacing.l),
                        children: [
                          _ShiftCard(driver),
                          const NextDestinationCard(),
                          const DestinationList(),
                          const Divider(height: AppSpacing.l),
                          _UploadStatus(driver),
                          const _ForegroundOnly(),
                          if (driver.locationFailure case final failure?)
                            _Problem(
                              icon: Icons.location_off_outlined,
                              failure: failure,
                              onTap: () =>
                                  showLocationFailure(context, failure),
                            ),
                          if (driver.uploadFailure case final failure?)
                            _Problem(
                              icon: Icons.cloud_off_outlined,
                              failure: failure,
                              detail: l10n.driverRetrying,
                            ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.m),
                            child: OutlinedButton.icon(
                              key: const Key('driver-end'),
                              onPressed: () => _end(context, ref),
                              icon: const Icon(Icons.stop_rounded),
                              label: Text(l10n.driverEnd),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _end(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.driverEndConfirmTitle),
        content: Text(l10n.driverEndConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.driverEnd),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    // Ending the shift sends the driver back to the vehicle step.
    final failure = await ref.read(driverModeProvider.notifier).end();
    if (failure != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    }
  }
}

class _ShiftCard extends ConsumerWidget {
  const _ShiftCard(this.driver);

  final DriverModeState driver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final shift = driver.shift!;
    final vehicle = ref
        .watch(vehicleListProvider)
        .value
        ?.where((v) => v.id == shift.vehicleId)
        .firstOrNull;
    return Card(
      margin: const EdgeInsets.all(AppSpacing.m),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.local_shipping_rounded,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.driverOnShift(vehicle?.name ?? shift.vehicleId),
                    style: theme.textTheme.titleMedium,
                  ),
                  if (vehicle != null)
                    Text(
                      vehicle.plateNumber,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.driverSince(
                      DateFormat.Hm(locale).format(shift.startedAt),
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadStatus extends ConsumerWidget {
  const _UploadStatus(this.driver);

  final DriverModeState driver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final last = driver.lastUploadAt;
    return ListTile(
      leading: Icon(
        driver.queued == 0
            ? Icons.cloud_done_outlined
            : Icons.cloud_upload_outlined,
      ),
      title: Text(l10n.driverQueued(driver.queued)),
      subtitle: Text(
        last == null
            ? l10n.driverNothingSent
            : l10n.driverLastSent(DateFormat.Hms(locale).format(last)),
      ),
      trailing: driver.queued == 0
          ? null
          : TextButton(
              onPressed: () => ref.read(driverModeProvider.notifier).sendNow(),
              child: Text(l10n.driverSendNow),
            ),
    );
  }
}

/// Shown when the phone may not send in the background.
class _ForegroundOnly extends ConsumerWidget {
  const _ForegroundOnly();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (ref.watch(driverBackgroundAccessProvider).value != false) {
      return const SizedBox.shrink();
    }
    return ListTile(
      leading: const Icon(Icons.phone_android_rounded),
      title: Text(l10n.driverForegroundOnly),
      subtitle: Text(l10n.driverForegroundOnlyBody),
      onTap: () => openDriverLocationSettings(
        ProviderScope.containerOf(context, listen: false),
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({
    required this.icon,
    required this.failure,
    this.detail,
    this.onTap,
  });

  final IconData icon;
  final Failure failure;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return ListTile(
      leading: Icon(icon, color: error),
      title: Text(failure.message(l10n)),
      subtitle: detail == null ? null : Text(detail!),
      onTap: onTap,
    );
  }
}
