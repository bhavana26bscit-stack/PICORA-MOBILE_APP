import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/photo_item_model.dart';
import 'seed_catalog.dart';

/// Local persistence data source for photo metadata stored as JSON.
class GalleryLocalDataSource {
  GalleryLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  Future<List<PhotoItemModel>> loadPhotos() async {
    final raw = _prefs.getString(AppConstants.photosStorageKey);
    if (raw == null || raw.isEmpty) {
      final seeded = SeedCatalog.initialPhotos()
          .map(PhotoItemModel.fromEntity)
          .toList();
      await savePhotos(seeded);
      return seeded;
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => PhotoItemModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePhotos(List<PhotoItemModel> photos) async {
    final encoded = jsonEncode(photos.map((photo) => photo.toJson()).toList());
    await _prefs.setString(AppConstants.photosStorageKey, encoded);
  }

  Future<List<PhotoItemModel>> resetPhotos() async {
    final seeded = SeedCatalog.initialPhotos()
        .map(PhotoItemModel.fromEntity)
        .toList();
    await savePhotos(seeded);
    return seeded;
  }
}
