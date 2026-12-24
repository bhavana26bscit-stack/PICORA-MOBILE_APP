import '../../../../core/utils/result.dart';
import '../entities/album.dart';

/// Contract for album storage and management.
abstract interface class AlbumRepository {
  Future<Result<List<Album>>> getAlbums();

  Future<Result<Album>> createAlbum({
    required String name,
    String description,
  });

  Future<Result<Album>> updateAlbum({
    required String albumId,
    required String name,
    String description,
  });

  Future<Result<void>> deleteAlbum(String albumId);

  Future<Result<List<Album>>> resetToSampleAlbums();
}
