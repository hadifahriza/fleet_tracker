import '../../../l10n/app_localizations.dart';

/// "Just now", "5 minutes ago", "2 hours ago".
String formatLastSeen(AppLocalizations l10n, DateTime at, DateTime now) {
  final elapsed = now.difference(at);
  if (elapsed.inMinutes < 1) return l10n.lastSeenJustNow;
  if (elapsed.inHours < 1) return l10n.lastSeenMinutes(elapsed.inMinutes);
  return l10n.lastSeenHours(elapsed.inHours);
}
