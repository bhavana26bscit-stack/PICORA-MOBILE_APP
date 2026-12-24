import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/album.dart';
import '../../domain/repositories/album_repository.dart';
import '../datasources/album_local_datasource.dart';
import '../models/album_model.dart';

class AlbumRepositoryImpl implements AlbumRepository {
  AlbumRepositoryImpl(this._dataSource);

  final AlbumLocalDataSource _dataSource;

  List<AlbumModel> _sortByCreatedDesc(List<AlbumModel> albums) {
    return List<AlbumModel>.from(albums)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Result<List<Album>>> getAlbums() async {
    try {
      final albums = _sortByCreatedDesc(await _dataSource.loadAlbums());
      return Success(albums.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Error(StorageFailure('Unable to load albums.', e));
    }
  }

  @override
  Future<Result<Album>> createAlbum({
    required String name,
    String description = '',
  }) async {
    try {
      final albums = await _dataSource.loadAlbums();
      final model = AlbumModel(
        id: 'album_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        description: description,
        createdAt: DateTime.now(),
      );
      albums.add(model);
      await _dataSource.saveAlbums(_sortByCreatedDesc(albums));
      return Success(model.toEntity());
    } catch (e) {
      return Error(StorageFailure('Unable to create album.', e));
    }
  }

  @override
  Future<Result<Album>> updateAlbum({
    required String albumId,
    required String name,
    String description = '',
  }) async {
    try {
      final albums = await _dataSource.loadAlbums();
      final index = albums.indexWhere((album) => album.id == albumId);
      if (index < 0) {
        return const Error(NotFoundFailure('Album was not found.'));
      }
      final updated = AlbumModel.fromEntity(
        albums[index].copyWith(name: name, description: description),
      );
      albums[index] = updated;
      await _dataSource.saveAlbums(albums);
      return Success(updated.toEntity());
    } catch (e) {
      return Error(StorageFailure('Unable to rename album.', e));
    }
  }

  @override
  Future<Result<void>> deleteAlbum(String albumId) async {
    try {
      final albums = await _dataSource.loadAlbums();
      albums.removeWhere((album) => album.id == albumId);
      await _dataSource.saveAlbums(albums);
      return const Success(null);
    } catch (e) {
      return Error(StorageFailure('Unable to delete album.', e));
    }
  }

  @override
  Future<Result<List<Album>>> resetToSampleAlbums() async {
    try {
      final albums = _sortByCreatedDesc(await _dataSource.resetAlbums());
      return Success(albums.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Error(StorageFailure('Unable to restore sample albums.', e));
    }
  }
}
