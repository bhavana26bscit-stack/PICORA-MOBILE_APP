import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/photo_item.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../datasources/gallery_local_datasource.dart';
import '../models/photo_item_model.dart';

class GalleryRepositoryImpl implements GalleryRepository {
  GalleryRepositoryImpl(this._dataSource);

  final GalleryLocalDataSource _dataSource;

  List<PhotoItemModel> _sortByDateDesc(List<PhotoItemModel> items) {
    final sorted = List<PhotoItemModel>.from(items)
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    return sorted;
  }

  @override
  Future<Result<List<PhotoItem>>> getPhotos() async {
    try {
      final items = _sortByDateDesc(await _dataSource.loadPhotos());
      return Success(items.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Error(StorageFailure('Unable to load your photos.', e));
    }
  }

  @override
  Future<Result<PhotoItem>> savePhoto(PhotoItem photo) async {
    try {
      final items = await _dataSource.loadPhotos();
      final model = PhotoItemModel.fromEntity(photo);
      final index = items.indexWhere((element) => element.id == photo.id);
      if (index >= 0) {
        items[index] = model;
      } else {
        items.add(model);
      }
      await _dataSource.savePhotos(_sortByDateDesc(items));
      return Success(model.toEntity());
    } catch (e) {
      return Error(StorageFailure('Unable to save this photo.', e));
    }
  }

  @override
  Future<Result<PhotoItem>> toggleFavorite(String photoId) async {
    return _mutatePhoto(
      photoId,
      (photo) => photo.copyWith(isFavorite: !photo.isFavorite),
    );
  }

  @override
  Future<Result<PhotoItem>> updateDetails({
    required String photoId,
    required String title,
    required String location,
    required String notes,
  }) {
    return _mutatePhoto(
      photoId,
      (photo) => photo.copyWith(
        title: title,
        location: location,
        notes: notes,
      ),
    );
  }

  @override
  Future<Result<PhotoItem>> updateTags({
    required String photoId,
    required List<String> tags,
  }) {
    return _mutatePhoto(photoId, (photo) => photo.copyWith(tags: tags));
  }

  @override
  Future<Result<PhotoItem>> updateAlbums({
    required String photoId,
    required List<String> albumIds,
  }) {
    return _mutatePhoto(photoId, (photo) => photo.copyWith(albumIds: albumIds));
  }

  @override
  Future<Result<void>> removeAlbumFromAllPhotos(String albumId) async {
    try {
      final items = await _dataSource.loadPhotos();
      final updated = items
          .map(
            (photo) => photo.albumIds.contains(albumId)
                ? PhotoItemModel.fromEntity(
                    photo.copyWith(
                      albumIds: photo.albumIds
                          .where((id) => id != albumId)
                          .toList(),
                    ),
                  )
                : photo,
          )
          .toList();
      await _dataSource.savePhotos(updated);
      return const Success(null);
    } catch (e) {
      return Error(StorageFailure('Unable to update album references.', e));
    }
  }

  @override
  Future<Result<void>> deletePhoto(String photoId) async {
    try {
      final items = await _dataSource.loadPhotos();
      items.removeWhere((photo) => photo.id == photoId);
      await _dataSource.savePhotos(items);
      return const Success(null);
    } catch (e) {
      return Error(StorageFailure('Unable to delete this photo.', e));
    }
  }

  @override
  Future<Result<List<PhotoItem>>> resetToSampleLibrary() async {
    try {
      final items = _sortByDateDesc(await _dataSource.resetPhotos());
      return Success(items.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Error(StorageFailure('Unable to restore sample library.', e));
    }
  }

  Future<Result<PhotoItem>> _mutatePhoto(
    String photoId,
    PhotoItem Function(PhotoItem current) updater,
  ) async {
    try {
      final items = await _dataSource.loadPhotos();
      final index = items.indexWhere((photo) => photo.id == photoId);
      if (index < 0) {
        return const Error(NotFoundFailure('Photo was not found.'));
      }
      final updated = PhotoItemModel.fromEntity(updater(items[index]));
      items[index] = updated;
      await _dataSource.savePhotos(items);
      return Success(updated.toEntity());
    } catch (e) {
      return Error(StorageFailure('Unable to update photo metadata.', e));
    }
  }
}
