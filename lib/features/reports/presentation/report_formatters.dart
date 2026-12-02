import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';

/// "45 min" or "2 h 05 min".
String formatDuration(AppLocalizations l10n, Duration d) {
  final minutes = d.inMinutes;
  if (minutes < 60) return l10n.durationMinutes(minutes);
  return l10n.durationHoursMinutes(
    minutes ~/ 60,
    (minutes % 60).toString().padLeft(2, '0'),
  );
}

/// "12.3 km" with the locale's decimal separator.
String formatKm(AppLocalizations l10n, String locale, double km) =>
    l10n.distanceValue(
      NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: 1,
      ).format(km),
    );
