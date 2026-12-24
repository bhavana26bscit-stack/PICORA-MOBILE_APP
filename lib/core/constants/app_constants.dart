/// Application-wide configuration constants for Picora.
abstract final class AppConstants {
  static const String appName = 'Picora';
  static const String appTagline = 'Your calm, curated photo library.';
  static const String appVersion = '1.0.0';

  // Local storage keys
  static const String photosStorageKey = 'picora_photos_v1';
  static const String albumsStorageKey = 'picora_albums_v1';
  static const String settingsStorageKey = 'picora_settings_v1';

  // Grid defaults & limits
  static const int minGridColumns = 2;
  static const int defaultGridColumns = 2;
  static const int maxGridColumns = 4;

  // Input validation limits
  static const int maxAlbumNameLength = 40;
  static const int maxTagLength = 24;
  static const int maxTitleLength = 80;
  static const int maxNotesLength = 500;

  // Animation durations
  static const Duration fastAnimation = Duration(milliseconds: 180);
  static const Duration standardAnimation = Duration(milliseconds: 280);
  static const Duration slowAnimation = Duration(milliseconds: 400);
}
