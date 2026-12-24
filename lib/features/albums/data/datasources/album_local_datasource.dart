import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../gallery/data/datasources/seed_catalog.dart';
import '../models/album_model.dart';

/// Local persistence data source for Picora albums.
class AlbumLocalDataSource {
  AlbumLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  Future<List<AlbumModel>> loadAlbums() async {
    final raw = _prefs.getString(AppConstants.albumsStorageKey);
    if (raw == null || raw.isEmpty) {
      final seeded = SeedCatalog.initialAlbums()
          .map(AlbumModel.fromEntity)
          .toList();
      await saveAlbums(seeded);
      return seeded;
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => AlbumModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAlbums(List<AlbumModel> albums) async {
    final encoded = jsonEncode(albums.map((album) => album.toJson()).toList());
    await _prefs.setString(AppConstants.albumsStorageKey, encoded);
  }

  Future<List<AlbumModel>> resetAlbums() async {
    final seeded = SeedCatalog.initialAlbums()
        .map(AlbumModel.fromEntity)
        .toList();
    await saveAlbums(seeded);
    return seeded;
  }
}
