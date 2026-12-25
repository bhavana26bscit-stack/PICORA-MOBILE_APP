import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Picora's Pure White & Royal Sapphire theme (light + dark).
abstract final class AppColors {
  // Brand sapphire & cerulean blues
  static const Color royalBlue = Color(0xFF1A56DB);
  static const Color royalBlueDeep = Color(0xFF0E3AA8);
  static const Color royalBlueLight = Color(0xFF4F8BFF);
  static const Color skyAccent = Color(0xFF0EA5E9);

  static const Color blueSoft = Color(0xFFEBF2FF);
  static const Color blueSoftDark = Color(0xFF142A52);
  static const Color navyShadow = Color(0xFF0C234A);

  static const Color tealBadge = Color(0xFF0B7285);
  static const Color amber = Color(0xFFD97706);
  static const Color crimson = Color(0xFFDC2626);

  // Light palette — Porcelain White & Glacier Mist
  static const Color lightCanvas = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFEDF2FA);
  static const Color lightBorder = Color(0xFFE2E9F4);
  static const Color lightInk = Color(0xFF0C1B33);
  static const Color lightInkSecondary = Color(0xFF4E607D);
  static const Color lightInkMuted = Color(0xFF8494AD);

  // Dark palette — Midnight Sapphire
  static const Color darkCanvas = Color(0xFF081120);
  static const Color darkSurface = Color(0xFF101D33);
  static const Color darkSurfaceMuted = Color(0xFF172742);
  static const Color darkBorder = Color(0xFF1F3354);
  static const Color darkInk = Color(0xFFF4F7FC);
  static const Color darkInkSecondary = Color(0xFF99ACC9);
  static const Color darkInkMuted = Color(0xFF617595);

  // Signature brand gradient
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalBlue, royalBlueDeep],
  );

  // Curated blue-anchored palette for albums & Discover tone filters
  static const List<Color> tonePalette = [
    Color(0xFF1A56DB), // Royal Sapphire
    Color(0xFF0EA5E9), // Cerulean Sky
    Color(0xFF0E3AA8), // Deep Cobalt
    Color(0xFF0B7285), // Ocean Teal
    Color(0xFF4A6678), // Coastal Slate
    Color(0xFF0C1B33), // Midnight Ink
  ];
}

/// Extension for concise theme-aware color lookups on BuildContext.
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
  Color get accentColor => isDark ? AppColors.royalBlueLight : AppColors.royalBlue;
  Color get accentSoftColor =>
      isDark ? AppColors.blueSoftDark : AppColors.blueSoft;
}
