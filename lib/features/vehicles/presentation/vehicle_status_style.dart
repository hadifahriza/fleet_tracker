import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/vehicle.dart';

/// Colour, icon and label for each status. Every status has a distinct
/// *shape* as well as colour, so it reads correctly for colour-blind users
/// and in greyscale.
extension VehicleStatusStyle on VehicleStatus {
  Color color(Brightness brightness) => switch (this) {
    VehicleStatus.moving => AppColors.success,
    VehicleStatus.idle => AppColors.warning,
    VehicleStatus.offline =>
      brightness == Brightness.dark
          ? AppColors.offlineDark
          : AppColors.offlineLight,
  };

  IconData get icon => switch (this) {
    VehicleStatus.moving => Icons.navigation_rounded,
    VehicleStatus.idle => Icons.pause_rounded,
    VehicleStatus.offline => Icons.cloud_off_rounded,
  };

  String label(AppLocalizations l10n) => switch (this) {
    VehicleStatus.moving => l10n.statusMoving,
    VehicleStatus.idle => l10n.statusIdle,
    VehicleStatus.offline => l10n.statusOffline,
  };
}
