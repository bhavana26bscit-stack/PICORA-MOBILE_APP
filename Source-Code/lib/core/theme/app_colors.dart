import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Picora's Gallery Ivory (light) and Darkroom Obsidian (dark) themes.
abstract final class AppColors {
  // Brand accents
  static const Color terracotta = Color(0xFFC85A32);
  static const Color terracottaLight = Color(0xFFE07348);
  static const Color terracottaSoft = Color(0xFFF6E6DF);
  static const Color terracottaSoftDark = Color(0xFF33201A);

  static const Color forest = Color(0xFF2E5B4F);
  static const Color forestLight = Color(0xFF569080);

  static const Color amber = Color(0xFFD1933A);
  static const Color slate = Color(0xFF4A6678);
  static const Color crimson = Color(0xFFB83A3A);

  // Light palette — Gallery Ivory
  static const Color lightCanvas = Color(0xFFFAF9F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF2F0EA);
  static const Color lightBorder = Color(0xFFE8E4DC);
  static const Color lightInk = Color(0xFF141413);
  static const Color lightInkSecondary = Color(0xFF6B6862);
  static const Color lightInkMuted = Color(0xFF9A968E);

  // Dark palette — Darkroom Obsidian
  static const Color darkCanvas = Color(0xFF0D0D0C);
  static const Color darkSurface = Color(0xFF171715);
  static const Color darkSurfaceMuted = Color(0xFF22221F);
  static const Color darkBorder = Color(0xFF2B2B27);
  static const Color darkInk = Color(0xFFF5F3EE);
  static const Color darkInkSecondary = Color(0xFFA09C94);
  static const Color darkInkMuted = Color(0xFF6E6B64);

  // Mood / tone swatches used in Discover
  static const List<Color> tonePalette = [
    Color(0xFFC85A32), // Warm Terracotta
    Color(0xFFD1933A), // Golden Hour
    Color(0xFF2E5B4F), // Pine Forest
    Color(0xFF4A6678), // Coastal Slate
    Color(0xFF7D6B5D), // Warm Linen
    Color(0xFF1E1E1D), // Film Noir
  ];
}

/// Extension for convenient theme-aware color lookups on BuildContext.
extension PicoraColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get canvasColor => isDark ? AppColors.darkCanvas : AppColors.lightCanvas;
  Color get surfaceColor => isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get surfaceMutedColor =>
      isDark ? AppColors.darkSurfaceMuted : AppColors.lightSurfaceMuted;
  Color get hairlineColor => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get inkPrimary => isDark ? AppColors.darkInk : AppColors.lightInk;
  Color get inkSecondary =>
      isDark ? AppColors.darkInkSecondary : AppColors.lightInkSecondary;
  Color get inkMuted => isDark ? AppColors.darkInkMuted : AppColors.lightInkMuted;
  Color get accentColor => isDark ? AppColors.terracottaLight : AppColors.terracotta;
  Color get accentSoftColor =>
      isDark ? AppColors.terracottaSoftDark : AppColors.terracottaSoft;
}
