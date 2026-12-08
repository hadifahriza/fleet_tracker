import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../tracking/presentation/location_flow.dart';
import '../../../vehicles/presentation/vehicle_names.dart';
import '../../../vehicles/vehicles_providers.dart';
import '../controllers/driver_mode_controller.dart';
import '../driver_flow.dart';

/// Settings section for driver mode: pick a vehicle and start a shift, or
/// see what the running shift is sending and end it.
class DriverModeSection extends ConsumerWidget {
  const DriverModeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driver = ref.watch(driverModeProvider);
    if (driver.restoring) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (driver.onShift) _OnShift(driver) else const _StartShift(),
        if (driver.onShift || driver.queued > 0) _UploadStatus(driver),
        if (driver.locationFailure case final failure?)
          _Problem(
            icon: Icons.location_off_outlined,
            failure: failure,
            onTap: () => showLocationFailure(context, ref, failure),
          ),
        if (driver.uploadFailure case final failure?)
          _Problem(
            icon: Icons.cloud_off_outlined,
            failure: failure,
            detail: AppLocalizations.of(context).driverRetrying,
          ),
      ],
    );
  }
}

class _StartShift extends ConsumerStatefulWidget {
  const _StartShift();

  @override
  ConsumerState<_StartShift> createState() => _StartShiftState();
}

class _StartShiftState extends ConsumerState<_StartShift> {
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
    final vehicles = ref.watch(vehicleListProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.drive_eta_outlined),
          title: Text(l10n.driverIntro),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            0,
            AppSpacing.m,
            AppSpacing.s,
          ),
          child: Row(
            children: [
              Expanded(
                child: DropdownMenu<String>(
                  expandedInsets: EdgeInsets.zero,
                  enabled: vehicles.isNotEmpty && !_starting,
                  enableFilter: true,
                  requestFocusOnTap: true,
                  label: Text(l10n.vehicleLabel),
                  menuHeight: 320,
                  leadingIcon: const Icon(Icons.local_shipping_outlined),
                  dropdownMenuEntries: [
                    for (final v in vehicles)
                      DropdownMenuEntry(value: v.id, label: v.name),
                  ],
                  onSelected: (id) => setState(() => _vehicleId = id),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              FilledButton(
                onPressed: _vehicleId == null || _starting ? null : _start,
                child: Text(l10n.driverStart),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OnShift extends ConsumerWidget {
  const _OnShift(this.driver);

  final DriverModeState driver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final shift = driver.shift!;
    final names = ref.watch(vehicleNamesProvider);
    final background = ref.watch(driverBackgroundAccessProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(
            Icons.drive_eta_rounded,
            color: theme.colorScheme.primary,
          ),
          title: Text(
            l10n.driverOnShift(names[shift.vehicleId] ?? shift.vehicleId),
          ),
          subtitle: Text(
            l10n.driverSince(DateFormat.Hm(locale).format(shift.startedAt)),
          ),
          trailing: OutlinedButton(
            onPressed: () async {
              final failure = await ref.read(driverModeProvider.notifier).end();
              if (failure != null && context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
              }
            },
            child: Text(l10n.driverEnd),
          ),
        ),
        if (background == false)
          ListTile(
            leading: const Icon(Icons.phone_android_rounded),
            title: Text(l10n.driverForegroundOnly),
            subtitle: Text(l10n.driverForegroundOnlyBody),
            onTap: () => openDriverLocationSettings(ref),
          ),
      ],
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
