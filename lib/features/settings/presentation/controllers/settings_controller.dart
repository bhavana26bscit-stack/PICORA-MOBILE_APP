import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/settings_repository.dart';

/// Persisted settings state controlling theme mode and gallery layout density.
class SettingsController extends Notifier<PicoraSettings> {
  @override
  PicoraSettings build() {
    return ref.watch(settingsRepositoryProvider).load();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setGridColumns(int columns) async {
    final clamped = columns.clamp(
      AppConstants.minGridColumns,
      AppConstants.maxGridColumns,
    );
    final next = state.copyWith(gridColumns: clamped);
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setShowPhotoTitles(bool value) async {
    final next = state.copyWith(showPhotoTitles: value);
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, PicoraSettings>(
  SettingsController.new,
);
