import 'package:flutter_test/flutter_test.dart';
import 'package:picora/features/albums/data/datasources/album_local_datasource.dart';
import 'package:picora/features/albums/data/repositories/album_repository_impl.dart';
import 'package:picora/features/albums/domain/usecases/album_usecases.dart';
import 'package:picora/features/gallery/data/datasources/gallery_local_datasource.dart';
import 'package:picora/features/gallery/data/repositories/gallery_repository_impl.dart';
import 'package:picora/features/gallery/domain/usecases/gallery_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late GalleryRepositoryImpl galleryRepo;
  late AlbumRepositoryImpl albumRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    galleryRepo = GalleryRepositoryImpl(GalleryLocalDataSource(prefs));
    albumRepo = AlbumRepositoryImpl(AlbumLocalDataSource(prefs));
  });

  test('seeds starter photos and toggles favorite persistently', () async {
    final initialResult = await galleryRepo.getPhotos();
    expect(initialResult.isSuccess, isTrue);
    final photos = initialResult.dataOrNull!;
    expect(photos.length, 6);

    final target = photos.first;
    final originalFav = target.isFavorite;

    final toggleResult = await galleryRepo.toggleFavorite(target.id);
    expect(toggleResult.isSuccess, isTrue);
    expect(toggleResult.dataOrNull!.isFavorite, !originalFav);

    final reloaded = (await galleryRepo.getPhotos()).dataOrNull!;
    expect(
      reloaded.firstWhere((p) => p.id == target.id).isFavorite,
      !originalFav,
    );
  });

  test('UpdatePhotoTags normalizes, deduplicates, and sorts tags', () async {
    final photos = (await galleryRepo.getPhotos()).dataOrNull!;
    final target = photos.first;
    final useCase = UpdatePhotoTags(galleryRepo);

    final result = await useCase(
      photoId: target.id,
      tags: ['  #Golden Hour ', 'alpine', 'golden-hour', '   '],
    );
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.tags, ['alpine', 'golden-hour']);
  });

  test('UpdatePhotoDetails rejects empty titles', () async {
    final photos = (await galleryRepo.getPhotos()).dataOrNull!;
    final useCase = UpdatePhotoDetails(galleryRepo);

    final result = await useCase(
      photoId: photos.first.id,
      title: '   ',
      location: 'Rome',
      notes: 'Note',
    );
    expect(result.isFailure, isTrue);
  });

  test('DeleteAlbum removes album references from photos', () async {
    final albums = (await albumRepo.getAlbums()).dataOrNull!;
    final targetAlbum = albums.firstWhere((a) => a.id == 'album_coastal');

    final deleteUseCase = DeleteAlbum(albumRepo, galleryRepo);
    final result = await deleteUseCase(targetAlbum.id);
    expect(result.isSuccess, isTrue);

    final remainingAlbums = (await albumRepo.getAlbums()).dataOrNull!;
    expect(remainingAlbums.any((a) => a.id == targetAlbum.id), isFalse);

    final photos = (await galleryRepo.getPhotos()).dataOrNull!;
    expect(
      photos.every((p) => !p.albumIds.contains(targetAlbum.id)),
      isTrue,
    );
  });
}
