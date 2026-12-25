import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography scale pairing crisp sans-serif UI copy with editorial serif headings.
abstract final class AppTypography {
  static const String _serifFamily = 'Georgia';

  static TextStyle editorialDisplay(Color color) => TextStyle(
        fontFamily: _serifFamily,
        fontSize: 32,
        height: 1.12,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.6,
        color: color,
      );

  static TextStyle editorialHeadline(Color color) => TextStyle(
        fontFamily: _serifFamily,
        fontSize: 24,
        height: 1.18,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.35,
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
          height: 1.16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.7,
          color: primary,
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.45,
          color: primary,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          height: 1.25,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: primary,
        ),
        titleMedium: TextStyle(
          fontSize: 15.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
          color: primary,
        ),
        titleSmall: TextStyle(
          fontSize: 13.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: primary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.48,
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
          letterSpacing: 0.1,
          color: primary,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: secondary,
        ),
        labelSmall: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: secondary,
        ),
      );

  static TextStyle eyebrow(BuildContext context) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.35,
        color: context.accentColor,
      );
}
