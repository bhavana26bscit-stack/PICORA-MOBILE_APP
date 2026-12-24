import '../constants/app_constants.dart';

/// Pure input validators for albums, tags, and photo metadata.
abstract final class Validators {
  static String? albumName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter an album name';
    }
    if (trimmed.length > AppConstants.maxAlbumNameLength) {
      return 'Keep name under ${AppConstants.maxAlbumNameLength} characters';
    }
    return null;
  }

  static String? tagName(String? value) {
    final normalized = normalizeTag(value ?? '');
    if (normalized.isEmpty) {
      return 'Enter a tag name';
    }
    if (normalized.length > AppConstants.maxTagLength) {
      return 'Keep tag under ${AppConstants.maxTagLength} characters';
    }
    return null;
  }

  static String normalizeTag(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'^#+'), '')
        .replaceAll(RegExp(r'\s+'), '-');
  }

  static String? photoTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a title';
    }
    if (trimmed.length > AppConstants.maxTitleLength) {
      return 'Keep title under ${AppConstants.maxTitleLength} characters';
    }
    return null;
  }
}
