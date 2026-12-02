import 'package:flutter/material.dart';

import '../config/app_flavor.dart';
import '../theme/app_colors.dart';

/// Corner ribbon ("DEV", "STAGING") so a tester never mistakes a
/// non-production build for the real app, even in a screenshot. Production
/// builds render [child] untouched.
class FlavorBanner extends StatelessWidget {
  const FlavorBanner({required this.flavor, required this.child, super.key});

  final AppFlavor flavor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (flavor.isProduction) return child;
    return Banner(
      message: flavor.label,
      location: BannerLocation.topEnd,
      color: flavor == AppFlavor.dev ? AppColors.primary : AppColors.warning,
      child: child,
    );
  }
}
