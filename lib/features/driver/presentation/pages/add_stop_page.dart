import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/utils/geo.dart';
import '../../../../core/widgets/place_picker_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../controllers/driver_itinerary_controller.dart';
import '../controllers/driver_mode_controller.dart';

/// Adds a stop of the driver's own. Starts at the driver's position.
class AddStopPage extends ConsumerWidget {
  const AddStopPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final start =
        ref.read(driverModeProvider).position ??
        ref.read(driverItineraryProvider).next?.point ??
        const GeoPoint(-6.2, 106.83);
    return PlacePickerPage(
      start: start,
      onSave: (name, point) async {
        final failure = await ref
            .read(driverItineraryProvider.notifier)
            .addStop(name, point);
        return failure?.message(l10n);
      },
    );
  }
}
