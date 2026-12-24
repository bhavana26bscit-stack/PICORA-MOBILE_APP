import '../../../../core/utils/result.dart';
import '../entities/photo_item.dart';

/// Contract for reading and mutating photos in Picora.
abstract interface class GalleryRepository {
  Future<Result<List<PhotoItem>>> getPhotos();

  Future<Result<PhotoItem>> savePhoto(PhotoItem photo);

  Future<Result<PhotoItem>> toggleFavorite(String photoId);

  Future<Result<PhotoItem>> updateDetails({
    required String photoId,
    required String title,
    required String location,
    required String notes,
  });

  Future<Result<PhotoItem>> updateTags({
    required String photoId,
    required List<String> tags,
  });

  Future<Result<PhotoItem>> updateAlbums({
    required String photoId,
    required List<String> albumIds,
  });

  Future<Result<void>> removeAlbumFromAllPhotos(String albumId);

  Future<Result<void>> deletePhoto(String photoId);

  Future<Result<List<PhotoItem>>> resetToSampleLibrary();
}
