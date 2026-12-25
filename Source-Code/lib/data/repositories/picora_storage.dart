import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/album_collection.dart';
import '../models/photo_item.dart';
import '../models/user_profile.dart';

/// Offline-first local persistence backed by SharedPreferences.
class PicoraStorage {
  PicoraStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kPhotos = 'picora_photos_v1';
  static const _kAlbums = 'picora_albums_v1';
  static const _kProfile = 'picora_profile_v1';
  static const _kThemeMode = 'picora_theme_mode_v1';
  static const _kCompactGrid = 'picora_compact_grid_v1';
  static const _kOnboardingDone = 'picora_onboarding_done_v1';
  static const _kSignedIn = 'picora_signed_in_v1';
  static const _kLanguageCode = 'picora_language_code_v1';
  static const _kNotifications = 'picora_notifications_v1';
  static const _kAutoSaveExif = 'picora_auto_save_exif_v1';
  static const _kWifiOnlyBackup = 'picora_wifi_only_backup_v1';
  static const _kRecentSearches = 'picora_recent_searches_v1';

  static Future<PicoraStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PicoraStorage(prefs);
  }

  List<PhotoItem>? loadPhotos() {
    final raw = _prefs.getString(_kPhotos);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PhotoItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> savePhotos(List<PhotoItem> photos) async {
    final encoded = jsonEncode(photos.map((p) => p.toJson()).toList());
    await _prefs.setString(_kPhotos, encoded);
  }

  List<AlbumCollection>? loadAlbums() {
    final raw = _prefs.getString(_kAlbums);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AlbumCollection.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAlbums(List<AlbumCollection> albums) async {
    final encoded = jsonEncode(albums.map((a) => a.toJson()).toList());
    await _prefs.setString(_kAlbums, encoded);
  }

  UserProfile loadProfile() {
    final raw = _prefs.getString(_kProfile);
    if (raw == null || raw.isEmpty) return const UserProfile();
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const UserProfile();
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  int loadThemeModeIndex() => _prefs.getInt(_kThemeMode) ?? 0;
  Future<void> saveThemeModeIndex(int index) => _prefs.setInt(_kThemeMode, index);

  bool loadCompactGrid() => _prefs.getBool(_kCompactGrid) ?? false;
  Future<void> saveCompactGrid(bool value) => _prefs.setBool(_kCompactGrid, value);

  bool loadOnboardingDone() => _prefs.getBool(_kOnboardingDone) ?? false;
  Future<void> saveOnboardingDone(bool value) =>
      _prefs.setBool(_kOnboardingDone, value);

  bool loadSignedIn() => _prefs.getBool(_kSignedIn) ?? false;
  Future<void> saveSignedIn(bool value) => _prefs.setBool(_kSignedIn, value);

  String loadLanguageCode() => _prefs.getString(_kLanguageCode) ?? 'en';
  Future<void> saveLanguageCode(String code) =>
      _prefs.setString(_kLanguageCode, code);

  bool loadNotificationsEnabled() => _prefs.getBool(_kNotifications) ?? true;
  Future<void> saveNotificationsEnabled(bool value) =>
      _prefs.setBool(_kNotifications, value);

  bool loadAutoSaveExif() => _prefs.getBool(_kAutoSaveExif) ?? true;
  Future<void> saveAutoSaveExif(bool value) =>
      _prefs.setBool(_kAutoSaveExif, value);

  bool loadWifiOnlyBackup() => _prefs.getBool(_kWifiOnlyBackup) ?? true;
  Future<void> saveWifiOnlyBackup(bool value) =>
      _prefs.setBool(_kWifiOnlyBackup, value);

  List<String> loadRecentSearches() =>
      _prefs.getStringList(_kRecentSearches) ?? ['Lisbon', 'Golden Hour', 'Leica'];

  Future<void> saveRecentSearches(List<String> items) =>
      _prefs.setStringList(_kRecentSearches, items);
}
