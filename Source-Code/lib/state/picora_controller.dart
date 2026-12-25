import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../data/models/album_collection.dart';
import '../data/models/app_notification.dart';
import '../data/models/auth_account.dart';
import '../data/models/photo_edit_params.dart';
import '../data/models/photo_item.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/picora_storage.dart';
import '../data/repositories/sample_gallery_data.dart';
import '../data/services/local_auth_service.dart';

/// Central reactive application state for Picora, backed by offline-first storage.
class PicoraController extends ChangeNotifier {
  PicoraController({required this._storage}) : _auth = LocalAuthService(_storage) {
    _hydrate();
  }

  final PicoraStorage _storage;
  final LocalAuthService _auth;
  final _uuid = const Uuid();

  AuthAccount? _currentAccount;
  List<PhotoItem> _photos = [];
  List<AlbumCollection> _albums = [];
  List<AppNotification> _notifications = [];
  Set<String> _favoriteIds = {};
  UserProfile _profile = const UserProfile();
  ThemeMode _themeMode = ThemeMode.system;
  bool _compactGrid = false;
  bool _onboardingDone = false;
  bool _showSplash = true;
  String _languageCode = 'en';
  bool _notificationsEnabled = true;
  bool _autoSaveExif = true;
  bool _wifiOnlyBackup = true;
  bool _privateProfile = false;
  bool _locationEnabled = true;
  bool _analyticsEnabled = false;
  List<String> _recentSearches = [];

  String _activeCategory = 'All';
  String _searchQuery = '';
  String? _activeMoodFilter;
  int? _activeToneHex;

  void _hydrate() {
    _photos = _storage.loadPhotos() ?? SampleGalleryData.initialPhotos();
    _albums = _storage.loadAlbums() ?? SampleGalleryData.initialAlbums();
    _notifications =
        _storage.loadNotifications() ?? AppNotification.initialSeed();
    _currentAccount = _auth.restoreSession();
    _hydrateFavoritesForAccount(_currentAccount);
    _profile = _currentAccount != null
        ? _loadOrBuildProfile(_currentAccount!)
        : _storage.loadProfile();
    final modeIdx = _storage.loadThemeModeIndex();
    _themeMode = ThemeMode.values[modeIdx.clamp(0, ThemeMode.values.length - 1)];
    _compactGrid = _storage.loadCompactGrid();
    _onboardingDone = _storage.loadOnboardingDone();
    final savedLang = _storage.loadLanguageCode();
    _languageCode = const ['en', 'ta', 'hi'].contains(savedLang) ? savedLang : 'en';
    _notificationsEnabled = _storage.loadNotificationsEnabled();
    _autoSaveExif = _storage.loadAutoSaveExif();
    _wifiOnlyBackup = _storage.loadWifiOnlyBackup();
    _privateProfile = _storage.loadPrivateProfile();
    _locationEnabled = _storage.loadLocationEnabled();
    _analyticsEnabled = _storage.loadAnalyticsEnabled();
    _recentSearches = _storage.loadRecentSearches();
  }

  // --- Getters ---
  AuthAccount? get currentAccount => _currentAccount;
  UserProfile get profile => _profile;
  ThemeMode get themeMode => _themeMode;
  bool get compactGrid => _compactGrid;
  bool get onboardingDone => _onboardingDone;
  bool get isSignedIn => _currentAccount != null;
  bool get showSplash => _showSplash;
  String get languageCode => _languageCode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get autoSaveExif => _autoSaveExif;
  bool get wifiOnlyBackup => _wifiOnlyBackup;
  bool get privateProfile => _privateProfile;
  bool get locationEnabled => _locationEnabled;
  bool get analyticsEnabled => _analyticsEnabled;
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  List<AppNotification> get notifications {
    final sorted = [..._notifications]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;
  String get activeCategory => _activeCategory;
  String get searchQuery => _searchQuery;
  String? get activeMoodFilter => _activeMoodFilter;
  int? get activeToneHex => _activeToneHex;

  List<PhotoItem> get activePhotos {
    final list = _photos.where((p) => !p.isTrashed).toList()
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    return list;
  }

  List<PhotoItem> get trashedPhotos => _photos.where((p) => p.isTrashed).toList();

  List<PhotoItem> get featuredPhotos {
    final featured = activePhotos.where((p) => p.isFeatured).toList();
    return featured.isNotEmpty ? featured : activePhotos.take(4).toList();
  }

  List<PhotoItem> get favoritePhotos =>
      activePhotos.where((p) => _favoriteIds.contains(p.id)).toList();

  bool isFavorite(String photoId) => _favoriteIds.contains(photoId);

  List<PhotoItem> get editedPhotos =>
      activePhotos.where((p) => p.edits.isEdited).toList();

  List<PhotoItem> get recentMonthPhotos {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return activePhotos.where((p) => p.capturedAt.isAfter(cutoff)).toList();
  }

  List<PhotoItem> get homeFilteredPhotos {
    if (_activeCategory == 'All') return activePhotos;
    return activePhotos
        .where((p) => p.category.toLowerCase() == _activeCategory.toLowerCase())
        .toList();
  }

  List<PhotoItem> get discoverFilteredPhotos {
    final q = _searchQuery.trim().toLowerCase();
    return activePhotos.where((p) {
      final matchesQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.caption.toLowerCase().contains(q) ||
          p.location.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.exif.camera.toLowerCase().contains(q) ||
          (p.exif.filmStock?.toLowerCase().contains(q) ?? false) ||
          p.tags.any((t) => t.toLowerCase().contains(q));
      final matchesMood = _activeMoodFilter == null ||
          p.tags.any((t) => t.toLowerCase() == _activeMoodFilter!.toLowerCase());
      final matchesTone = _activeToneHex == null || p.toneHex == _activeToneHex;
      return matchesQuery && matchesMood && matchesTone;
    }).toList();
  }

  List<AlbumCollection> get albums {
    final list = [..._albums]..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    return list;
  }

  PhotoItem? photoById(String id) {
    for (final p in _photos) {
      if (p.id == id) return p;
    }
    return null;
  }

  AlbumCollection? albumById(String id) {
    for (final a in _albums) {
      if (a.id == id) return a;
    }
    return null;
  }

  List<PhotoItem> photosInAlbum(String albumId) =>
      activePhotos.where((p) => p.albumIds.contains(albumId)).toList();

  // --- Filters & Search ---
  void setCategory(String category) {
    if (_activeCategory == category) return;
    _activeCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void commitRecentSearch(String query) {
    final clean = query.trim();
    if (clean.isEmpty) return;
    _recentSearches = [
      clean,
      ..._recentSearches.where((e) => e.toLowerCase() != clean.toLowerCase()),
    ].take(6).toList();
    _storage.saveRecentSearches(_recentSearches);
    notifyListeners();
  }

  void removeRecentSearch(String query) {
    _recentSearches = _recentSearches.where((e) => e != query).toList();
    _storage.saveRecentSearches(_recentSearches);
    notifyListeners();
  }

  void toggleMoodFilter(String mood) {
    _activeMoodFilter = _activeMoodFilter == mood ? null : mood;
    notifyListeners();
  }

  void toggleToneFilter(int? toneHex) {
    _activeToneHex = _activeToneHex == toneHex ? null : toneHex;
    notifyListeners();
  }

  void clearDiscoverFilters() {
    _searchQuery = '';
    _activeMoodFilter = null;
    _activeToneHex = null;
    notifyListeners();
  }

  // --- Photo Mutations ---
  void _hydrateFavoritesForAccount(AuthAccount? account) {
    final stored = _storage.loadFavoriteIds(accountId: account?.id);
    if (stored != null) {
      _favoriteIds = stored;
    } else if (account == null || account.email == LocalAuthService.demoEmail) {
      final global = _storage.loadFavoriteIds();
      _favoriteIds = global ??
          _photos.where((p) => p.isFavorite).map((p) => p.id).toSet();
      _storage.saveFavoriteIds(_favoriteIds, accountId: account?.id);
    } else {
      _favoriteIds = <String>{};
      _storage.saveFavoriteIds(_favoriteIds, accountId: account.id);
    }
    _syncFavoriteFlags();
  }

  void _syncFavoriteFlags() {
    _photos = _photos
        .map((p) => p.copyWith(isFavorite: _favoriteIds.contains(p.id)))
        .toList();
  }

  void _persistFavorites() {
    _storage.saveFavoriteIds(_favoriteIds, accountId: _currentAccount?.id);
  }

  /// Toggles saved/favourite status for a place and persists immediately.
  /// Returns the new favorite state (`true` if saved, `false` if removed).
  bool toggleFavorite(String photoId) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return false;
    final nextState = !_favoriteIds.contains(photoId);
    setFavorite(photoId, nextState);
    return nextState;
  }

  /// Explicitly sets saved/favourite status for a place and persists immediately.
  void setFavorite(String photoId, bool saved) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    if (saved) {
      _favoriteIds.add(photoId);
    } else {
      _favoriteIds.remove(photoId);
    }
    _photos[idx] = _photos[idx].copyWith(isFavorite: saved);
    _persistFavorites();
    _persistPhotos();
    notifyListeners();
  }

  /// Removes all saved/favourite places atomically and persists the empty list.
  void clearAllFavorites() {
    if (_favoriteIds.isEmpty) return;
    _favoriteIds.clear();
    _syncFavoriteFlags();
    _persistFavorites();
    _persistPhotos();
    notifyListeners();
  }

  void updatePhotoEdits(String photoId, PhotoEditParams edits) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    _photos[idx] = _photos[idx].copyWith(edits: edits);
    _persistPhotos();
    notifyListeners();
  }

  void updatePhotoDetails({
    required String photoId,
    required String title,
    required String caption,
    required String location,
    required String category,
    required List<String> tags,
  }) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    _photos[idx] = _photos[idx].copyWith(
      title: title.trim().isEmpty ? _photos[idx].title : title.trim(),
      caption: caption.trim(),
      location: location.trim(),
      category: category,
      tags: tags,
    );
    _persistPhotos();
    notifyListeners();
  }

  PhotoItem addPhoto({
    required String title,
    required String caption,
    required String location,
    required String category,
    required List<String> tags,
    String? albumId,
    String? assetPath,
    String? imageBase64,
    double aspectRatio = 0.8,
    int toneHex = 0xFF1A56DB,
    PhotoExif? exif,
  }) {
    final item = PhotoItem(
      id: 'ph-${_uuid.v4().substring(0, 8)}',
      title: title.trim().isEmpty ? 'Untitled Frame' : title.trim(),
      caption: caption.trim(),
      location: location.trim().isEmpty ? 'Captured on mobile' : location.trim(),
      category: category,
      capturedAt: DateTime.now(),
      aspectRatio: aspectRatio,
      assetPath: assetPath,
      imageBase64: imageBase64,
      toneHex: toneHex,
      tags: tags,
      albumIds: albumId != null ? [albumId] : const [],
      isFeatured: false,
      exif: exif ??
          const PhotoExif(
            camera: 'Picora Mobile',
            lens: '26mm f/1.8',
            aperture: 'f/1.8',
            shutter: '1/250s',
            iso: '100',
            focalLength: '26mm',
          ),
    );
    _photos = [item, ..._photos];
    _persistPhotos();
    notifyListeners();
    return item;
  }

  void moveToTrash(String photoId) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    _photos[idx] = _photos[idx].copyWith(isTrashed: true);
    _persistPhotos();
    notifyListeners();
  }

  void restoreFromTrash(String photoId) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    _photos[idx] = _photos[idx].copyWith(isTrashed: false);
    _persistPhotos();
    notifyListeners();
  }

  void deletePermanently(String photoId) {
    _photos.removeWhere((p) => p.id == photoId);
    _persistPhotos();
    notifyListeners();
  }

  void emptyTrash() {
    _photos.removeWhere((p) => p.isTrashed);
    _persistPhotos();
    notifyListeners();
  }

  void togglePhotoInAlbum(String photoId, String albumId) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    final current = List<String>.from(_photos[idx].albumIds);
    if (current.contains(albumId)) {
      current.remove(albumId);
    } else {
      current.add(albumId);
    }
    _photos[idx] = _photos[idx].copyWith(albumIds: current);
    _persistPhotos();
    notifyListeners();
  }

  // --- Album Mutations ---
  AlbumCollection createAlbum({
    required String title,
    required String subtitle,
    required int accentHex,
    bool isPinned = false,
  }) {
    final album = AlbumCollection(
      id: 'alb-${_uuid.v4().substring(0, 8)}',
      title: title.trim(),
      subtitle: subtitle.trim(),
      createdAt: DateTime.now(),
      accentHex: accentHex,
      isPinned: isPinned,
    );
    _albums = [album, ..._albums];
    _persistAlbums();
    notifyListeners();
    return album;
  }

  void updateAlbum({
    required String albumId,
    required String title,
    required String subtitle,
    bool? isPinned,
  }) {
    final idx = _albums.indexWhere((a) => a.id == albumId);
    if (idx == -1) return;
    _albums[idx] = _albums[idx].copyWith(
      title: title.trim().isEmpty ? _albums[idx].title : title.trim(),
      subtitle: subtitle.trim(),
      isPinned: isPinned ?? _albums[idx].isPinned,
    );
    _persistAlbums();
    notifyListeners();
  }

  void deleteAlbum(String albumId) {
    _albums.removeWhere((a) => a.id == albumId);
    _photos = _photos
        .map((p) => p.albumIds.contains(albumId)
            ? p.copyWith(
                albumIds: p.albumIds.where((id) => id != albumId).toList(),
              )
            : p)
        .toList();
    _persistAlbums();
    _persistPhotos();
    notifyListeners();
  }

  // --- Profile & Settings ---
  UserProfile _loadOrBuildProfile(AuthAccount account) {
    final stored = _storage.loadProfileForAccount(account.id);
    if (stored != null) return stored;
    if (account.email == LocalAuthService.demoEmail) {
      return UserProfile(
        name: account.name,
        handle: account.username,
      );
    }
    return UserProfile(
      name: account.name,
      handle: account.username,
      bio: 'Picora creator capturing light, places, and everyday moments.',
      location: 'On the move',
      primaryCamera: 'Picora Mobile',
    );
  }

  void updateProfile(UserProfile updated) {
    _profile = updated;
    _storage.saveProfile(updated, accountId: _currentAccount?.id);
    if (_currentAccount != null) {
      _currentAccount = _currentAccount!.copyWith(
        name: updated.name,
        username: updated.handle,
      );
      _auth.updateAccountMetadata(
        accountId: _currentAccount!.id,
        name: updated.name,
        username: updated.handle,
      );
    }
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _storage.saveThemeModeIndex(mode.index);
    notifyListeners();
  }

  void setCompactGrid(bool compact) {
    if (_compactGrid == compact) return;
    _compactGrid = compact;
    _storage.saveCompactGrid(compact);
    notifyListeners();
  }

  void setLanguageCode(String code) {
    final normalized = const ['en', 'ta', 'hi'].contains(code) ? code : 'en';
    if (_languageCode == normalized) return;
    _languageCode = normalized;
    _storage.saveLanguageCode(normalized);
    notifyListeners();
  }

  void setNotificationsEnabled(bool enabled) {
    if (_notificationsEnabled == enabled) return;
    _notificationsEnabled = enabled;
    _storage.saveNotificationsEnabled(enabled);
    notifyListeners();
  }

  void setAutoSaveExif(bool enabled) {
    if (_autoSaveExif == enabled) return;
    _autoSaveExif = enabled;
    _storage.saveAutoSaveExif(enabled);
    notifyListeners();
  }

  void setWifiOnlyBackup(bool enabled) {
    if (_wifiOnlyBackup == enabled) return;
    _wifiOnlyBackup = enabled;
    _storage.saveWifiOnlyBackup(enabled);
    notifyListeners();
  }

  void setPrivateProfile(bool enabled) {
    if (_privateProfile == enabled) return;
    _privateProfile = enabled;
    _storage.savePrivateProfile(enabled);
    notifyListeners();
  }

  void setLocationEnabled(bool enabled) {
    if (_locationEnabled == enabled) return;
    _locationEnabled = enabled;
    _storage.saveLocationEnabled(enabled);
    notifyListeners();
  }

  void setAnalyticsEnabled(bool enabled) {
    if (_analyticsEnabled == enabled) return;
    _analyticsEnabled = enabled;
    _storage.saveAnalyticsEnabled(enabled);
    notifyListeners();
  }

  void clearSearchHistory() {
    _recentSearches = [];
    _storage.saveRecentSearches(_recentSearches);
    notifyListeners();
  }

  void completeOnboarding() {
    _onboardingDone = true;
    _storage.saveOnboardingDone(true);
    notifyListeners();
  }

  void completeSplash() {
    if (!_showSplash) return;
    _showSplash = false;
    notifyListeners();
  }

  void replaySplash() {
    _showSplash = true;
    notifyListeners();
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final result = await _auth.signIn(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    if (result.isSuccess && result.account != null) {
      _currentAccount = result.account!;
      _hydrateFavoritesForAccount(_currentAccount);
      _profile = _loadOrBuildProfile(_currentAccount!);
      _onboardingDone = true;
      await _storage.saveOnboardingDone(true);
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> registerAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _auth.signUp(
      name: name,
      email: email,
      password: password,
      startSession: false,
    );
    if (result.isSuccess && result.account != null) {
      final initialProfile = _loadOrBuildProfile(result.account!);
      await _storage.saveProfile(initialProfile, accountId: result.account!.id);
    }
    return result;
  }

  Future<void> enterSessionForAccount(AuthAccount account) async {
    await _auth.activateSession(account.id, rememberMe: true);
    _currentAccount = account;
    _hydrateFavoritesForAccount(_currentAccount);
    _profile = _loadOrBuildProfile(account);
    _onboardingDone = true;
    await _storage.saveOnboardingDone(true);
    notifyListeners();
  }

  Future<AuthResult> signInWithProvider({
    required String provider,
    required String name,
    required String email,
  }) async {
    final result = await _auth.signInWithProvider(
      provider: provider,
      name: name,
      email: email,
    );
    if (result.isSuccess && result.account != null) {
      _currentAccount = result.account!;
      _hydrateFavoritesForAccount(_currentAccount);
      _profile = _loadOrBuildProfile(_currentAccount!);
      _onboardingDone = true;
      await _storage.saveOnboardingDone(true);
      notifyListeners();
    }
    return result;
  }

  bool accountEmailExists(String email) => _auth.emailExists(email);

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final account = _currentAccount;
    if (account == null) {
      return const AuthResult.failure('Please log in to update your password.');
    }
    final result = await _auth.changePassword(
      accountId: account.id,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (result.isSuccess && result.account != null) {
      _currentAccount = result.account!;
      notifyListeners();
    }
    return result;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _currentAccount = null;
    _hydrateFavoritesForAccount(null);
    _showSplash = false;
    notifyListeners();
  }

  void replayOnboarding() {
    _onboardingDone = false;
    _storage.saveOnboardingDone(false);
    notifyListeners();
  }

  void resetDemoLibrary() {
    _photos = SampleGalleryData.initialPhotos();
    _albums = SampleGalleryData.initialAlbums();
    _favoriteIds = _photos.where((p) => p.isFavorite).map((p) => p.id).toSet();
    _persistFavorites();
    _persistPhotos();
    _persistAlbums();
    notifyListeners();
  }

  void _persistPhotos() => _storage.savePhotos(_photos);
  void _persistAlbums() => _storage.saveAlbums(_albums);
  void _persistNotifications() => _storage.saveNotifications(_notifications);

  // --- Notifications ---
  void addNotification({
    required String title,
    required String body,
    NotificationCategory category = NotificationCategory.system,
    String? relatedPhotoId,
    String? actionLabel,
  }) {
    if (!_notificationsEnabled) return;
    final item = AppNotification(
      id: 'ntf-${_uuid.v4().substring(0, 8)}',
      title: title,
      body: body,
      createdAt: DateTime.now(),
      category: category,
      isRead: false,
      relatedPhotoId: relatedPhotoId,
      actionLabel: actionLabel,
    );
    _notifications = [item, ..._notifications].take(30).toList();
    _persistNotifications();
    notifyListeners();
  }

  void markNotificationRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx == -1 || _notifications[idx].isRead) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    _persistNotifications();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    if (unreadNotificationCount == 0) return;
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    _persistNotifications();
    notifyListeners();
  }

  AppNotification? removeNotification(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx == -1) return null;
    final removed = _notifications.removeAt(idx);
    _persistNotifications();
    notifyListeners();
    return removed;
  }

  void restoreNotification(AppNotification notification) {
    if (_notifications.any((n) => n.id == notification.id)) return;
    _notifications = [notification, ..._notifications]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _persistNotifications();
    notifyListeners();
  }

  void clearAllNotifications() {
    if (_notifications.isEmpty) return;
    _notifications = [];
    _persistNotifications();
    notifyListeners();
  }
}
