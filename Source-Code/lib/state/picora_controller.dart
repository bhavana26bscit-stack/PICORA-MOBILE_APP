import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../data/models/album_collection.dart';
import '../data/models/photo_edit_params.dart';
import '../data/models/photo_item.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/picora_storage.dart';
import '../data/repositories/sample_gallery_data.dart';

/// Central reactive application state for Picora, backed by offline-first storage.
class PicoraController extends ChangeNotifier {
  PicoraController({required this._storage}) {
    _hydrate();
  }

  final PicoraStorage _storage;
  final _uuid = const Uuid();

  List<PhotoItem> _photos = [];
  List<AlbumCollection> _albums = [];
  UserProfile _profile = const UserProfile();
  ThemeMode _themeMode = ThemeMode.system;
  bool _compactGrid = false;
  bool _onboardingDone = false;
  bool _signedIn = false;
  bool _showSplash = true;
  String _languageCode = 'en';
  bool _notificationsEnabled = true;
  bool _autoSaveExif = true;
  bool _wifiOnlyBackup = true;
  List<String> _recentSearches = [];

  String _activeCategory = 'All';
  String _searchQuery = '';
  String? _activeMoodFilter;
  int? _activeToneHex;

  void _hydrate() {
    _photos = _storage.loadPhotos() ?? SampleGalleryData.initialPhotos();
    _albums = _storage.loadAlbums() ?? SampleGalleryData.initialAlbums();
    _profile = _storage.loadProfile();
    final modeIdx = _storage.loadThemeModeIndex();
    _themeMode = ThemeMode.values[modeIdx.clamp(0, ThemeMode.values.length - 1)];
    _compactGrid = _storage.loadCompactGrid();
    _onboardingDone = _storage.loadOnboardingDone();
    _signedIn = _storage.loadSignedIn();
    _languageCode = _storage.loadLanguageCode();
    _notificationsEnabled = _storage.loadNotificationsEnabled();
    _autoSaveExif = _storage.loadAutoSaveExif();
    _wifiOnlyBackup = _storage.loadWifiOnlyBackup();
    _recentSearches = _storage.loadRecentSearches();
  }

  // --- Getters ---
  UserProfile get profile => _profile;
  ThemeMode get themeMode => _themeMode;
  bool get compactGrid => _compactGrid;
  bool get onboardingDone => _onboardingDone;
  bool get isSignedIn => _signedIn;
  bool get showSplash => _showSplash;
  String get languageCode => _languageCode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get autoSaveExif => _autoSaveExif;
  bool get wifiOnlyBackup => _wifiOnlyBackup;
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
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
      activePhotos.where((p) => p.isFavorite).toList();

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
  void toggleFavorite(String photoId) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx == -1) return;
    _photos[idx] = _photos[idx].copyWith(isFavorite: !_photos[idx].isFavorite);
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
  void updateProfile(UserProfile updated) {
    _profile = updated;
    _storage.saveProfile(updated);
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
    if (_languageCode == code) return;
    _languageCode = code;
    _storage.saveLanguageCode(code);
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

  void signIn({required String name, required String email}) {
    final cleanName = name.trim();
    if (cleanName.isNotEmpty) {
      final handleSlug = cleanName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '.');
      _profile = _profile.copyWith(
        name: cleanName,
        handle: '@$handleSlug',
      );
      _storage.saveProfile(_profile);
    }
    _signedIn = true;
    _onboardingDone = true;
    _storage.saveSignedIn(true);
    _storage.saveOnboardingDone(true);
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    _showSplash = false;
    _storage.saveSignedIn(false);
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
    _persistPhotos();
    _persistAlbums();
    notifyListeners();
  }

  void _persistPhotos() => _storage.savePhotos(_photos);
  void _persistAlbums() => _storage.saveAlbums(_albums);
}
