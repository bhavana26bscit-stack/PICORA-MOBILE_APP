import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Picora Material 3 theme definitions for light and dark appearance.
abstract final class AppTheme {
  static ThemeData get light => _build(
        brightness: Brightness.light,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.terracottaLight,
          onPrimary: Colors.white,
          primaryContainer: AppColors.terracottaContainerLight,
          onPrimaryContainer: Color(0xFF5D2111),
          secondary: AppColors.sageLight,
          onSecondary: Colors.white,
          secondaryContainer: AppColors.sageContainerLight,
          onSecondaryContainer: Color(0xFF173634),
          error: AppColors.dangerLight,
          onError: Colors.white,
          surface: AppColors.canvasLight,
          onSurface: AppColors.inkLight,
          surfaceContainerLowest: AppColors.surfaceLight,
          surfaceContainerLow: AppColors.surfaceLight,
          surfaceContainer: AppColors.surfaceMutedLight,
          surfaceContainerHigh: Color(0xFFECE7DF),
          surfaceContainerHighest: Color(0xFFE4DDD3),
          onSurfaceVariant: AppColors.inkMutedLight,
          outline: AppColors.outlineLight,
          outlineVariant: Color(0xFFEEEAE3),
        ),
        canvas: AppColors.canvasLight,
        surface: AppColors.surfaceLight,
        surfaceMuted: AppColors.surfaceMutedLight,
        outline: AppColors.outlineLight,
        ink: AppColors.inkLight,
        inkMuted: AppColors.inkMutedLight,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.terracottaDark,
          onPrimary: Color(0xFF2B1008),
          primaryContainer: AppColors.terracottaContainerDark,
          onPrimaryContainer: Color(0xFFFFD8CC),
          secondary: AppColors.sageDark,
          onSecondary: Color(0xFF0E2524),
          secondaryContainer: AppColors.sageContainerDark,
          onSecondaryContainer: Color(0xFFC8E5E3),
          error: AppColors.dangerDark,
          onError: Color(0xFF601410),
          surface: AppColors.canvasDark,
          onSurface: AppColors.inkDark,
          surfaceContainerLowest: Color(0xFF0D0D0F),
          surfaceContainerLow: AppColors.surfaceDark,
          surfaceContainer: AppColors.surfaceMutedDark,
          surfaceContainerHigh: Color(0xFF2D2D35),
          surfaceContainerHighest: Color(0xFF36363F),
          onSurfaceVariant: AppColors.inkMutedDark,
          outline: AppColors.outlineDark,
          outlineVariant: Color(0xFF27272E),
        ),
        canvas: AppColors.canvasDark,
        surface: AppColors.surfaceDark,
        surfaceMuted: AppColors.surfaceMutedDark,
        outline: AppColors.outlineDark,
        ink: AppColors.inkDark,
        inkMuted: AppColors.inkMutedDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color canvas,
    required Color surface,
    required Color surfaceMuted,
    required Color outline,
    required Color ink,
    required Color inkMuted,
  }) {
    final textTheme = AppTypography.buildTextTheme(ink, inkMuted);
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
          side: BorderSide(color: outline.withValues(alpha: 0.7)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        height: 68,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colorScheme.primary : inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colorScheme.primary : inkMuted,
            size: 23,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceMuted,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceMuted,
        hintStyle: textTheme.bodyMedium?.copyWith(color: inkMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: outline.withValues(alpha: 0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm + 2,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusXl,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outline.withValues(alpha: 0.65),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusMd,
        ),
      ),
    );
  }
}
