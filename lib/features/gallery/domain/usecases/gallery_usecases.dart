import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/validators.dart';
import '../entities/photo_item.dart';
import '../repositories/gallery_repository.dart';

class GetPhotos {
  const GetPhotos(this._repository);
  final GalleryRepository _repository;

  Future<Result<List<PhotoItem>>> call() => _repository.getPhotos();
}

class AddPhoto {
  const AddPhoto(this._repository);
  final GalleryRepository _repository;

  Future<Result<PhotoItem>> call(PhotoItem photo) => _repository.savePhoto(photo);
}

class ToggleFavoritePhoto {
  const ToggleFavoritePhoto(this._repository);
  final GalleryRepository _repository;

  Future<Result<PhotoItem>> call(String photoId) =>
      _repository.toggleFavorite(photoId);
}

class UpdatePhotoDetails {
  const UpdatePhotoDetails(this._repository);
  final GalleryRepository _repository;

  Future<Result<PhotoItem>> call({
    required String photoId,
    required String title,
    required String location,
    required String notes,
  }) async {
    final titleError = Validators.photoTitle(title);
    if (titleError != null) {
      return Error(ValidationFailure(titleError));
    }
    return _repository.updateDetails(
      photoId: photoId,
      title: title.trim(),
      location: location.trim(),
      notes: notes.trim(),
    );
  }
}

class UpdatePhotoTags {
  const UpdatePhotoTags(this._repository);
  final GalleryRepository _repository;

  Future<Result<PhotoItem>> call({
    required String photoId,
    required List<String> tags,
  }) {
    final cleaned = tags
        .map(Validators.normalizeTag)
        .where((tag) => tag.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return _repository.updateTags(photoId: photoId, tags: cleaned);
  }
}

class UpdatePhotoAlbums {
  const UpdatePhotoAlbums(this._repository);
  final GalleryRepository _repository;

  Future<Result<PhotoItem>> call({
    required String photoId,
    required List<String> albumIds,
  }) {
    final cleaned = albumIds.where((id) => id.trim().isNotEmpty).toSet().toList();
    return _repository.updateAlbums(photoId: photoId, albumIds: cleaned);
  }
}

class DeletePhoto {
  const DeletePhoto(this._repository);
  final GalleryRepository _repository;

  Future<Result<void>> call(String photoId) => _repository.deletePhoto(photoId);
}

class ResetGalleryLibrary {
  const ResetGalleryLibrary(this._repository);
  final GalleryRepository _repository;

  Future<Result<List<PhotoItem>>> call() => _repository.resetToSampleLibrary();
}
