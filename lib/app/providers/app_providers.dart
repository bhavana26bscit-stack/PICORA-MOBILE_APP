import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/albums/data/datasources/album_local_datasource.dart';
import '../../features/albums/data/repositories/album_repository_impl.dart';
import '../../features/albums/domain/repositories/album_repository.dart';
import '../../features/albums/domain/usecases/album_usecases.dart';
import '../../features/gallery/data/datasources/gallery_local_datasource.dart';
import '../../features/gallery/data/repositories/gallery_repository_impl.dart';
import '../../features/gallery/domain/repositories/gallery_repository.dart';
import '../../features/gallery/domain/usecases/gallery_usecases.dart';
import '../../features/settings/data/settings_repository.dart';

/// Overridden inside [ProviderScope] in `main()` before `runApp`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());

// Data sources
final galleryLocalDataSourceProvider = Provider<GalleryLocalDataSource>(
  (ref) => GalleryLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final albumLocalDataSourceProvider = Provider<AlbumLocalDataSource>(
  (ref) => AlbumLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

// Repositories
final galleryRepositoryProvider = Provider<GalleryRepository>(
  (ref) => GalleryRepositoryImpl(ref.watch(galleryLocalDataSourceProvider)),
);

final albumRepositoryProvider = Provider<AlbumRepository>(
  (ref) => AlbumRepositoryImpl(ref.watch(albumLocalDataSourceProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

// Gallery use cases
final getPhotosUseCaseProvider = Provider<GetPhotos>(
  (ref) => GetPhotos(ref.watch(galleryRepositoryProvider)),
);

final addPhotoUseCaseProvider = Provider<AddPhoto>(
  (ref) => AddPhoto(ref.watch(galleryRepositoryProvider)),
);

final toggleFavoriteUseCaseProvider = Provider<ToggleFavoritePhoto>(
  (ref) => ToggleFavoritePhoto(ref.watch(galleryRepositoryProvider)),
);

final updatePhotoDetailsUseCaseProvider = Provider<UpdatePhotoDetails>(
  (ref) => UpdatePhotoDetails(ref.watch(galleryRepositoryProvider)),
);

final updatePhotoTagsUseCaseProvider = Provider<UpdatePhotoTags>(
  (ref) => UpdatePhotoTags(ref.watch(galleryRepositoryProvider)),
);

final updatePhotoAlbumsUseCaseProvider = Provider<UpdatePhotoAlbums>(
  (ref) => UpdatePhotoAlbums(ref.watch(galleryRepositoryProvider)),
);

final deletePhotoUseCaseProvider = Provider<DeletePhoto>(
  (ref) => DeletePhoto(ref.watch(galleryRepositoryProvider)),
);

final resetGalleryUseCaseProvider = Provider<ResetGalleryLibrary>(
  (ref) => ResetGalleryLibrary(ref.watch(galleryRepositoryProvider)),
);

// Album use cases
final getAlbumsUseCaseProvider = Provider<GetAlbums>(
  (ref) => GetAlbums(ref.watch(albumRepositoryProvider)),
);

final createAlbumUseCaseProvider = Provider<CreateAlbum>(
  (ref) => CreateAlbum(ref.watch(albumRepositoryProvider)),
);

final updateAlbumUseCaseProvider = Provider<UpdateAlbum>(
  (ref) => UpdateAlbum(ref.watch(albumRepositoryProvider)),
);

final deleteAlbumUseCaseProvider = Provider<DeleteAlbum>(
  (ref) => DeleteAlbum(
    ref.watch(albumRepositoryProvider),
    ref.watch(galleryRepositoryProvider),
  ),
);

final resetAlbumsUseCaseProvider = Provider<ResetAlbums>(
  (ref) => ResetAlbums(ref.watch(albumRepositoryProvider)),
);
