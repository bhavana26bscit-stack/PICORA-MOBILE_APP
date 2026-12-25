import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography scale pairing crisp modern sans-serif copy with refined display headings.
abstract final class AppTypography {
  static TextStyle editorialDisplay(Color color) => TextStyle(
        fontSize: 30,
        height: 1.14,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.9,
        color: color,
      );

  static TextStyle editorialHeadline(Color color) => TextStyle(
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.55,
        color: color,
      );

  static TextStyle exifMono(Color color, {double fontSize = 11.5}) => TextStyle(
        fontFamily: 'monospace',
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: color,
      );

  static TextTheme textTheme(Color primary, Color secondary) => TextTheme(
        displayLarge: editorialDisplay(primary),
        headlineLarge: TextStyle(
          fontSize: 28,
          height: 1.15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: primary,
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: primary,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          height: 1.25,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          color: primary,
        ),
        titleMedium: TextStyle(
          fontSize: 15.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: primary,
        ),
        titleSmall: TextStyle(
          fontSize: 13.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: primary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.5,
          fontWeight: FontWeight.w400,
          color: primary,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          height: 1.45,
          fontWeight: FontWeight.w400,
          color: secondary,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          height: 1.35,
          fontWeight: FontWeight.w400,
          color: secondary,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.05,
          color: primary,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
          color: secondary,
        ),
        labelSmall: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.45,
          color: secondary,
        ),
      );

  static TextStyle eyebrow(BuildContext context) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        color: context.accentColor,
      );
}
