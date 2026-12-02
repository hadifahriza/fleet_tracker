import 'package:flutter/material.dart';

/// Palette from docs/UI_GUIDE.md. Two accents only: [primary] for actions and
/// selection, and the status trio which always pairs with an icon.
abstract final class AppColors {
  static const primary = Color(0xFF1F6FEB);
  static const success = Color(0xFF2DA44E);
  static const warning = Color(0xFFD29922);
  static const danger = Color(0xFFCF222E);

  static const neutralBackground = Color(0xFFF6F8FA);
  static const neutralText = Color(0xFF1F2328);
  static const neutralMuted = Color(0xFF656D76);
  static const neutralBorder = Color(0xFFD0D7DE);

  static const darkBackground = Color(0xFF0D1117);
  static const darkSurface = Color(0xFF161B22);
  static const darkText = Color(0xFFE6EDF3);
  static const darkMuted = Color(0xFF8D96A0);
  static const darkBorder = Color(0xFF30363D);

  /// Offline is deliberately grey: it is "unknown", not "bad".
  static const offlineLight = Color(0xFF8C959F);
  static const offlineDark = Color(0xFF6E7681);
}
