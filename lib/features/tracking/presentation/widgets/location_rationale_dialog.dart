import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Explains why the app wants location *before* the OS prompt appears.
/// Returns true when the user chose to continue.
Future<bool> showLocationRationale(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.my_location_rounded),
      title: Text(l10n.locationRationaleTitle),
      content: Text(l10n.locationRationaleBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.notNow),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.continueLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
