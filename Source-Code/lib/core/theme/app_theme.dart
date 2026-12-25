import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.terracotta,
      onPrimary: Colors.white,
      primaryContainer: AppColors.terracottaSoft,
      onPrimaryContainer: Color(0xFF4A1D0D),
      secondary: AppColors.forest,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFDCEBE6),
      onSecondaryContainer: Color(0xFF142E27),
      error: AppColors.crimson,
      onError: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightInk,
      surfaceContainerHighest: AppColors.lightSurfaceMuted,
      onSurfaceVariant: AppColors.lightInkSecondary,
      outline: AppColors.lightBorder,
      outlineVariant: Color(0xFFF0EDE6),
    );

    return _base(
      scheme: scheme,
      canvas: AppColors.lightCanvas,
      surface: AppColors.lightSurface,
      muted: AppColors.lightSurfaceMuted,
      border: AppColors.lightBorder,
      ink: AppColors.lightInk,
      inkSecondary: AppColors.lightInkSecondary,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.terracottaLight,
      onPrimary: Color(0xFF1A0D07),
      primaryContainer: AppColors.terracottaSoftDark,
      onPrimaryContainer: Color(0xFFFAD7C8),
      secondary: AppColors.forestLight,
      onSecondary: Color(0xFF0A1D18),
      secondaryContainer: Color(0xFF1D332D),
      onSecondaryContainer: Color(0xFFCDE7DF),
      error: Color(0xFFE56868),
      onError: Color(0xFF1E0808),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkInk,
      surfaceContainerHighest: AppColors.darkSurfaceMuted,
      onSurfaceVariant: AppColors.darkInkSecondary,
      outline: AppColors.darkBorder,
      outlineVariant: Color(0xFF1E1E1B),
    );

    return _base(
      scheme: scheme,
      canvas: AppColors.darkCanvas,
      surface: AppColors.darkSurface,
      muted: AppColors.darkSurfaceMuted,
      border: AppColors.darkBorder,
      ink: AppColors.darkInk,
      inkSecondary: AppColors.darkInkSecondary,
    );
  }

  static ThemeData _base({
    required ColorScheme scheme,
    required Color canvas,
    required Color surface,
    required Color muted,
    required Color border,
    required Color ink,
    required Color inkSecondary,
  }) {
    final textTheme = AppTypography.textTheme(ink, inkSecondary);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: muted,
        selectedColor: ink,
        labelStyle: textTheme.labelMedium!,
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(color: canvas),
        side: BorderSide(color: border, width: 0.8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: muted,
        hintStyle: textTheme.bodyMedium?.copyWith(color: inkSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        showDragHandle: true,
        dragHandleColor: border,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: canvas),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: border,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.14),
        trackHeight: 3,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: canvas,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: border, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: textTheme.labelLarge,
        ),
      ),
    );
  }
}
