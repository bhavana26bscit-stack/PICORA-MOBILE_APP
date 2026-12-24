import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/photo_item.dart';

/// Quick filter chips shown on the main Gallery screen.
enum GalleryFilter { all, favorites, recent, imported }

class GalleryFilterController extends Notifier<GalleryFilter> {
  @override
  GalleryFilter build() => GalleryFilter.all;

  void select(GalleryFilter filter) => state = filter;
}

final galleryFilterProvider =
    NotifierProvider<GalleryFilterController, GalleryFilter>(
  GalleryFilterController.new,
);

/// Manages the persisted photo library and exposes clean mutation methods.
class GalleryController extends AsyncNotifier<List<PhotoItem>> {
  @override
  Future<List<PhotoItem>> build() async {
    final result = await ref.watch(getPhotosUseCaseProvider)();
    return result.fold(
      onSuccess: (photos) => photos,
      onFailure: (failure) => throw failure,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<Result<PhotoItem>> toggleFavorite(String photoId) async {
    final result = await ref.read(toggleFavoriteUseCaseProvider)(photoId);
    result.fold(
      onSuccess: _replacePhoto,
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<PhotoItem>> updateDetails({
    required String photoId,
    required String title,
    required String location,
    required String notes,
  }) async {
    final result = await ref.read(updatePhotoDetailsUseCaseProvider)(
      photoId: photoId,
      title: title,
      location: location,
      notes: notes,
    );
    result.fold(
      onSuccess: _replacePhoto,
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<PhotoItem>> updateTags({
    required String photoId,
    required List<String> tags,
  }) async {
    final result = await ref.read(updatePhotoTagsUseCaseProvider)(
      photoId: photoId,
      tags: tags,
    );
    result.fold(
      onSuccess: _replacePhoto,
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<PhotoItem>> updateAlbums({
    required String photoId,
    required List<String> albumIds,
  }) async {
    final result = await ref.read(updatePhotoAlbumsUseCaseProvider)(
      photoId: photoId,
      albumIds: albumIds,
    );
    result.fold(
      onSuccess: _replacePhoto,
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<PhotoItem?>> importFromDevice({String? initialAlbumId}) async {
    try {
      final picker = ref.read(imagePickerProvider);
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
      );
      if (file == null) return const Success(null);

      final fileName = file.name.trim();
      final rawTitle = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;
      final cleanTitle = rawTitle
          .replaceAll(RegExp(r'[_-]+'), ' ')
          .trim();

      final photo = PhotoItem(
        id: 'photo_${DateTime.now().microsecondsSinceEpoch}',
        title: cleanTitle.isEmpty ? 'Imported Photo' : cleanTitle,
        imagePath: file.path,
        isAsset: false,
        capturedAt: DateTime.now(),
        location: 'Device Library',
        tags: const ['imported'],
        albumIds: initialAlbumId == null ? const [] : [initialAlbumId],
      );

      final result = await ref.read(addPhotoUseCaseProvider)(photo);
      final Result<PhotoItem?> finalResult = result.fold(
        onSuccess: (saved) {
          final current = state.asData?.value ?? const <PhotoItem>[];
          state = AsyncData([saved, ...current]);
          return Success(saved);
        },
        onFailure: Error.new,
      );
      return finalResult;
    } catch (e) {
      return Error(MediaPickerFailure('Unable to open your photo library.', e));
    }
  }

  Future<Result<void>> restorePhoto(PhotoItem photo) async {
    final result = await ref.read(addPhotoUseCaseProvider)(photo);
    return result.fold(
      onSuccess: (saved) {
        final current = List<PhotoItem>.from(state.asData?.value ?? const [])
          ..removeWhere((item) => item.id == saved.id)
          ..add(saved)
          ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
        state = AsyncData(current);
        return const Success(null);
      },
      onFailure: Error.new,
    );
  }

  Future<Result<void>> deletePhoto(String photoId) async {
    final result = await ref.read(deletePhotoUseCaseProvider)(photoId);
    result.fold(
      onSuccess: (_) {
        final current = state.asData?.value ?? const <PhotoItem>[];
        state = AsyncData(current.where((item) => item.id != photoId).toList());
      },
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<void>> resetToSampleLibrary() async {
    final result = await ref.read(resetGalleryUseCaseProvider)();
    return result.fold(
      onSuccess: (photos) {
        state = AsyncData(photos);
        return const Success(null);
      },
      onFailure: Error.new,
    );
  }

  void _replacePhoto(PhotoItem updated) {
    final current = state.asData?.value ?? const <PhotoItem>[];
    final next = current
        .map((photo) => photo.id == updated.id ? updated : photo)
        .toList();
    state = AsyncData(next);
  }
}

final galleryControllerProvider =
    AsyncNotifierProvider<GalleryController, List<PhotoItem>>(
  GalleryController.new,
);

/// Filtered list matching the active [GalleryFilter].
final filteredGalleryPhotosProvider = Provider<AsyncValue<List<PhotoItem>>>((ref) {
  final photosAsync = ref.watch(galleryControllerProvider);
  final filter = ref.watch(galleryFilterProvider);
  final cutoff = DateTime.now().subtract(const Duration(days: 7));

  return photosAsync.whenData((photos) {
    return switch (filter) {
      GalleryFilter.all => photos,
      GalleryFilter.favorites => photos.where((p) => p.isFavorite).toList(),
      GalleryFilter.recent =>
        photos.where((p) => p.capturedAt.isAfter(cutoff)).toList(),
      GalleryFilter.imported => photos.where((p) => !p.isAsset).toList(),
    };
  });
});

/// Sorted tag frequency map across the whole photo library.
final libraryTagCountsProvider = Provider<List<MapEntry<String, int>>>((ref) {
  final photos = ref.watch(galleryControllerProvider).asData?.value ?? const [];
  final counts = <String, int>{};
  for (final photo in photos) {
    for (final tag in photo.tags) {
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  final entries = counts.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  return entries;
});
