import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Shared spacing, radius, and ambient shadow tokens for consistent modern rhythm.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const double pageGutter = 20;
  static const double sectionGap = 24;
  static const double bottomNavInset = 112;

  static const double cardRadius = 20;
  static const double featureRadius = 24;
  static const double inputRadius = 16;
  static const double pillRadius = 999;

  /// Soft blue-tinted elevation for crisp white cards on the glacier canvas.
  static List<BoxShadow> cardShadow(BuildContext context) {
    if (context.isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.30),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
    }
    return [
      BoxShadow(
        color: AppColors.navyShadow.withValues(alpha: 0.055),
        blurRadius: 22,
        spreadRadius: -2,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: AppColors.navyShadow.withValues(alpha: 0.025),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }

  /// Stronger ambient shadow for floating pills and primary CTAs.
  static List<BoxShadow> floatingShadow(BuildContext context) {
    if (context.isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.48),
          blurRadius: 30,
          offset: const Offset(0, 14),
        ),
      ];
    }
    return [
      BoxShadow(
        color: AppColors.navyShadow.withValues(alpha: 0.12),
        blurRadius: 30,
        spreadRadius: -4,
        offset: const Offset(0, 14),
      ),
    ];
  }

  /// Subtle glowing accent shadow for primary blue action buttons.
  static List<BoxShadow> accentGlow({double alpha = 0.28}) => [
        BoxShadow(
          color: AppColors.royalBlue.withValues(alpha: alpha),
          blurRadius: 18,
          spreadRadius: -2,
          offset: const Offset(0, 8),
        ),
      ];
}
