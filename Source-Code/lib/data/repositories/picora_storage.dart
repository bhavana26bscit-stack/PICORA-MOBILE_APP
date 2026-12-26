import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/album_collection.dart';
import '../models/app_notification.dart';
import '../models/auth_account.dart';
import '../models/photo_item.dart';
import '../models/user_profile.dart';

/// Offline-first local persistence backed by SharedPreferences.
class PicoraStorage {
  PicoraStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kPhotos = 'picora_culture_photos_v1';
  static const _kAlbums = 'picora_culture_albums_v1';
  static const _kProfile = 'picora_profile_v1';
  static const _kThemeMode = 'picora_theme_mode_v1';
  static const _kCompactGrid = 'picora_compact_grid_v1';
  static const _kOnboardingDone = 'picora_onboarding_done_v1';
  static const _kSignedIn = 'picora_signed_in_v1';
  static const _kAuthAccounts = 'picora_auth_accounts_v1';
  static const _kAuthSession = 'picora_auth_session_v1';
  static const _kProfilePrefix = 'picora_profile_account_';
  static const _kFavoriteIds = 'picora_culture_favorite_ids_v1';
  static const _kFavoritesPrefix = 'picora_culture_favorites_account_';
  static const _kLanguageCode = 'picora_language_code_v1';
  static const _kNotifications = 'picora_notifications_v1';
  static const _kAutoSaveExif = 'picora_auto_save_exif_v1';
  static const _kWifiOnlyBackup = 'picora_wifi_only_backup_v1';
  static const _kPrivateProfile = 'picora_private_profile_v1';
  static const _kLocationEnabled = 'picora_location_enabled_v1';
  static const _kAnalyticsEnabled = 'picora_analytics_enabled_v1';
  static const _kRecentSearches = 'picora_recent_searches_v1';
  static const _kNotificationsList = 'picora_notifications_list_v1';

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

  Future<void> _safeWrite(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Gracefully swallow storage quota/platform errors so UI stays responsive.
    }
  }

  Future<void> savePhotos(List<PhotoItem> photos) async {
    await _safeWrite(() async {
      final encoded = jsonEncode(photos.map((p) => p.toJson()).toList());
      await _prefs.setString(_kPhotos, encoded);
    });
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
    await _safeWrite(() async {
      final encoded = jsonEncode(albums.map((a) => a.toJson()).toList());
      await _prefs.setString(_kAlbums, encoded);
    });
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

  Future<void> saveProfile(UserProfile profile, {String? accountId}) async {
    await _safeWrite(() async {
      final key = accountId != null ? '$_kProfilePrefix$accountId' : _kProfile;
      await _prefs.setString(key, jsonEncode(profile.toJson()));
    });
  }

  UserProfile? loadProfileForAccount(String accountId) {
    final raw = _prefs.getString('$_kProfilePrefix$accountId');
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  List<AuthAccount> loadAccounts() {
    final raw = _prefs.getString(_kAuthAccounts);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AuthAccount.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAccounts(List<AuthAccount> accounts) async {
    final encoded = jsonEncode(accounts.map((a) => a.toJson()).toList());
    await _prefs.setString(_kAuthAccounts, encoded);
  }

  AuthSession? loadAuthSession() {
    final raw = _prefs.getString(_kAuthSession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final session =
          AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      return session.accountId.isEmpty ? null : session;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAuthSession(AuthSession session) async {
    await _prefs.setString(_kAuthSession, jsonEncode(session.toJson()));
    await _prefs.setBool(_kSignedIn, true);
  }

  Future<void> clearAuthSession() async {
    await _prefs.remove(_kAuthSession);
    await _prefs.setBool(_kSignedIn, false);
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

  bool loadPrivateProfile() => _prefs.getBool(_kPrivateProfile) ?? false;
  Future<void> savePrivateProfile(bool value) =>
      _prefs.setBool(_kPrivateProfile, value);

  bool loadLocationEnabled() => _prefs.getBool(_kLocationEnabled) ?? true;
  Future<void> saveLocationEnabled(bool value) =>
      _prefs.setBool(_kLocationEnabled, value);

  bool loadAnalyticsEnabled() => _prefs.getBool(_kAnalyticsEnabled) ?? false;
  Future<void> saveAnalyticsEnabled(bool value) =>
      _prefs.setBool(_kAnalyticsEnabled, value);

  List<String> loadRecentSearches() =>
      _prefs.getStringList(_kRecentSearches) ??
      ['Bharatanatyam', 'Thanjavur', 'Nataraja'];

  Future<void> saveRecentSearches(List<String> items) =>
      _prefs.setStringList(_kRecentSearches, items);

  /// Loads persisted favorite/saved place IDs for the given account (or global).
  /// Returns `null` only when favorites have never been initialized yet.
  Set<String>? loadFavoriteIds({String? accountId}) {
    final key = accountId != null ? '$_kFavoritesPrefix$accountId' : _kFavoriteIds;
    if (!_prefs.containsKey(key)) return null;
    final list = _prefs.getStringList(key) ?? const [];
    return Set<String>.from(list);
  }

  Future<void> saveFavoriteIds(Set<String> ids, {String? accountId}) async {
    final key = accountId != null ? '$_kFavoritesPrefix$accountId' : _kFavoriteIds;
    await _prefs.setStringList(key, ids.toList());
  }

  List<AppNotification>? loadNotifications() {
    final raw = _prefs.getString(_kNotificationsList);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveNotifications(List<AppNotification> items) async {
    await _safeWrite(() async {
      final encoded = jsonEncode(items.map((n) => n.toJson()).toList());
      await _prefs.setString(_kNotificationsList, encoded);
    });
  }
}
