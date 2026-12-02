import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../../vehicles/presentation/vehicle_status_style.dart';

/// A vehicle on the map: status colour + status icon, with the arrow
/// rotated to the heading while moving.
///
/// Kept to a handful of cheap widgets (no shadows, no images) because the
/// live map draws up to 500 of them every tick.
class VehicleMarker extends StatelessWidget {
  const VehicleMarker({
    required this.name,
    required this.status,
    required this.headingDeg,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final String name;
  final VehicleStatus status;
  final double headingDeg;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = status.color(theme.brightness);
    Widget icon = Icon(status.icon, size: 16, color: Colors.white);
    if (status == VehicleStatus.moving) {
      icon = Transform.rotate(angle: headingDeg * math.pi / 180, child: icon);
    }
    return Semantics(
      button: true,
      label: AppLocalizations.of(
        context,
      ).vehicleMarkerLabel(name, status.label(AppLocalizations.of(context))),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // The visible dot is 28 dp; the hit area is the full 48 dp marker.
        child: SizedBox.square(
          dimension: AppSpacing.minTouchTarget,
          child: Center(
            child: Container(
              width: selected ? 34 : 28,
              height: selected ? 34 : 28,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: theme.colorScheme.surface, width: 2),
              ),
              child: Center(child: icon),
            ),
          ),
        ),
      ),
    );
  }
}
