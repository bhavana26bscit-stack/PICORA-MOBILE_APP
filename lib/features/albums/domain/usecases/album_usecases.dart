import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/validators.dart';
import '../../../gallery/domain/repositories/gallery_repository.dart';
import '../entities/album.dart';
import '../repositories/album_repository.dart';

class GetAlbums {
  const GetAlbums(this._repository);
  final AlbumRepository _repository;

  Future<Result<List<Album>>> call() => _repository.getAlbums();
}

class CreateAlbum {
  const CreateAlbum(this._repository);
  final AlbumRepository _repository;

  Future<Result<Album>> call({
    required String name,
    String description = '',
  }) async {
    final error = Validators.albumName(name);
    if (error != null) {
      return Error(ValidationFailure(error));
    }
    return _repository.createAlbum(
      name: name.trim(),
      description: description.trim(),
    );
  }
}

class UpdateAlbum {
  const UpdateAlbum(this._repository);
  final AlbumRepository _repository;

  Future<Result<Album>> call({
    required String albumId,
    required String name,
    String description = '',
  }) async {
    final error = Validators.albumName(name);
    if (error != null) {
      return Error(ValidationFailure(error));
    }
    return _repository.updateAlbum(
      albumId: albumId,
      name: name.trim(),
      description: description.trim(),
    );
  }
}

class DeleteAlbum {
  const DeleteAlbum(this._albumRepository, this._galleryRepository);

  final AlbumRepository _albumRepository;
  final GalleryRepository _galleryRepository;

  Future<Result<void>> call(String albumId) async {
    final deleteResult = await _albumRepository.deleteAlbum(albumId);
    if (deleteResult.isFailure) return deleteResult;
    return _galleryRepository.removeAlbumFromAllPhotos(albumId);
  }
}

class ResetAlbums {
  const ResetAlbums(this._repository);
  final AlbumRepository _repository;

  Future<Result<List<Album>>> call() => _repository.resetToSampleAlbums();
}
