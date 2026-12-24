import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/utils/result.dart';
import '../../../gallery/domain/entities/photo_item.dart';
import '../../../gallery/presentation/controllers/gallery_controller.dart';
import '../../domain/entities/album.dart';

/// Manages persisted user albums and keeps gallery album references in sync.
class AlbumsController extends AsyncNotifier<List<Album>> {
  @override
  Future<List<Album>> build() async {
    final result = await ref.watch(getAlbumsUseCaseProvider)();
    return result.fold(
      onSuccess: (albums) => albums,
      onFailure: (failure) => throw failure,
    );
  }

  Future<Result<Album>> createAlbum({
    required String name,
    String description = '',
  }) async {
    final result = await ref.read(createAlbumUseCaseProvider)(
      name: name,
      description: description,
    );
    result.fold(
      onSuccess: (album) {
        final current = state.asData?.value ?? const <Album>[];
        state = AsyncData([album, ...current]);
      },
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<Album>> updateAlbum({
    required String albumId,
    required String name,
    String description = '',
  }) async {
    final result = await ref.read(updateAlbumUseCaseProvider)(
      albumId: albumId,
      name: name,
      description: description,
    );
    result.fold(
      onSuccess: (updated) {
        final current = state.asData?.value ?? const <Album>[];
        state = AsyncData(
          current.map((a) => a.id == albumId ? updated : a).toList(),
        );
      },
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<void>> deleteAlbum(String albumId) async {
    final result = await ref.read(deleteAlbumUseCaseProvider)(albumId);
    if (result.isSuccess) {
      final current = state.asData?.value ?? const <Album>[];
      state = AsyncData(current.where((a) => a.id != albumId).toList());
      await ref.read(galleryControllerProvider.notifier).refresh();
    }
    return result;
  }

  Future<Result<void>> resetToSampleAlbums() async {
    final result = await ref.read(resetAlbumsUseCaseProvider)();
    return result.fold(
      onSuccess: (albums) {
        state = AsyncData(albums);
        return const Success(null);
      },
      onFailure: Error.new,
    );
  }
}

final albumsControllerProvider =
    AsyncNotifierProvider<AlbumsController, List<Album>>(
  AlbumsController.new,
);

/// Helper returning all photos assigned to a specific [albumId].
final photosInAlbumProvider = Provider.family<List<PhotoItem>, String>(
  (ref, albumId) {
    final photos = ref.watch(galleryControllerProvider).asData?.value ?? const [];
    return photos.where((photo) => photo.albumIds.contains(albumId)).toList();
  },
);
