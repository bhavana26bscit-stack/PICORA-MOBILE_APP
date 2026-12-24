import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';

/// Persisted user preferences for appearance and gallery layout.
class PicoraSettings {
  const PicoraSettings({
    this.themeMode = ThemeMode.system,
    this.gridColumns = AppConstants.defaultGridColumns,
    this.showPhotoTitles = true,
  });

  final ThemeMode themeMode;
  final int gridColumns;
  final bool showPhotoTitles;

  PicoraSettings copyWith({
    ThemeMode? themeMode,
    int? gridColumns,
    bool? showPhotoTitles,
  }) {
    return PicoraSettings(
      themeMode: themeMode ?? this.themeMode,
      gridColumns: gridColumns ?? this.gridColumns,
      showPhotoTitles: showPhotoTitles ?? this.showPhotoTitles,
    );
  }

  factory PicoraSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final themeMode = switch (modeName) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final columns = (json['gridColumns'] as int? ?? AppConstants.defaultGridColumns)
        .clamp(AppConstants.minGridColumns, AppConstants.maxGridColumns);
    return PicoraSettings(
      themeMode: themeMode,
      gridColumns: columns,
      showPhotoTitles: json['showPhotoTitles'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': switch (themeMode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        },
        'gridColumns': gridColumns,
        'showPhotoTitles': showPhotoTitles,
      };
}

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  PicoraSettings load() {
    final raw = _prefs.getString(AppConstants.settingsStorageKey);
    if (raw == null || raw.isEmpty) return const PicoraSettings();
    try {
      return PicoraSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const PicoraSettings();
    }
  }

  Future<void> save(PicoraSettings settings) async {
    await _prefs.setString(
      AppConstants.settingsStorageKey,
      jsonEncode(settings.toJson()),
    );
  }
}
