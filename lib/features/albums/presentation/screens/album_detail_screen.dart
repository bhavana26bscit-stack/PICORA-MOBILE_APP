import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/route_paths.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/picora_button.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../../../core/widgets/picora_empty_state.dart';
import '../../../gallery/domain/entities/photo_item.dart';
import '../../../gallery/presentation/controllers/gallery_controller.dart';
import '../../../gallery/presentation/widgets/photo_grid.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/album.dart';
import '../controllers/albums_controller.dart';
import '../widgets/album_form_dialog.dart';

/// Detail view for a single album supporting rename, delete, and adding photos.
class AlbumDetailScreen extends ConsumerWidget {
  const AlbumDetailScreen({required this.albumId, super.key});

  final String albumId;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Album album,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${album.name}"?'),
        content: const Text(AppStrings.deleteAlbumMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result =
        await ref.read(albumsControllerProvider.notifier).deleteAlbum(album.id);
    if (!context.mounted) return;
    result.fold(
      onSuccess: (_) {
        context.pop();
        showPicoraSnackBar(context, 'Album deleted');
      },
      onFailure: (failure) => showPicoraSnackBar(context, failure.message),
    );
  }

  void _openAddPhotosSheet(BuildContext context, Album album) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddPhotosToAlbumSheet(album: album),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final albums = ref.watch(albumsControllerProvider).asData?.value ?? const [];
    final album = albums.where((a) => a.id == albumId).firstOrNull;
    final settings = ref.watch(settingsControllerProvider);

    if (album == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const PicoraEmptyState(
          icon: Icons.photo_album_outlined,
          title: 'Album not found',
          message: 'This album may have been removed.',
        ),
      );
    }

    final photos = ref.watch(photosInAlbumProvider(albumId));
    final scopeIds = photos.map((p) => p.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(album.name),
        actions: [
          IconButton(
            tooltip: AppStrings.addPhotosToAlbum,
            onPressed: () => _openAddPhotosSheet(context, album),
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'rename') {
                showAlbumFormDialog(context, ref, existing: album);
              } else if (value == 'delete') {
                _confirmDelete(context, ref, album);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'rename',
                child: Text(AppStrings.renameAlbum),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(AppStrings.deleteAlbum),
              ),
            ],
          ),
        ],
      ),
      body: photos.isEmpty
          ? PicoraEmptyState(
              icon: Icons.collections_outlined,
              title: AppStrings.emptyAlbumDetailTitle,
              message: AppStrings.emptyAlbumDetailMessage,
              actionLabel: AppStrings.addPhotosToAlbum,
              actionIcon: Icons.add_rounded,
              onAction: () => _openAddPhotosSheet(context, album),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (album.description.isNotEmpty) ...[
                        Text(album.description, style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 6),
                      ],
                      Text(
                        photos.length == 1
                            ? '1 photo in this album'
                            : '${photos.length} photos in this album',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PhotoGridSection(
                  photos: photos,
                  columns: settings.gridColumns,
                  heroPrefix: 'album_$albumId',
                  showTitles: settings.showPhotoTitles,
                  onTapPhoto: (photo) => context.push(
                    RoutePaths.photoViewerFor(photo.id),
                    extra: PhotoViewerArgs(
                      photoIds: scopeIds,
                      heroPrefix: 'album_$albumId',
                    ),
                  ),
                  onToggleFavorite: (photo) => ref
                      .read(galleryControllerProvider.notifier)
                      .toggleFavorite(photo.id),
                ),
              ],
            ),
    );
  }
}

class _AddPhotosToAlbumSheet extends ConsumerStatefulWidget {
  const _AddPhotosToAlbumSheet({required this.album});

  final Album album;

  @override
  ConsumerState<_AddPhotosToAlbumSheet> createState() =>
      _AddPhotosToAlbumSheetState();
}

class _AddPhotosToAlbumSheetState
    extends ConsumerState<_AddPhotosToAlbumSheet> {
  late Set<String> _selectedIds;
  bool _initialized = false;
  bool _saving = false;

  void _initFromPhotos(List<PhotoItem> allPhotos) {
    if (_initialized) return;
    _selectedIds = allPhotos
        .where((photo) => photo.albumIds.contains(widget.album.id))
        .map((photo) => photo.id)
        .toSet();
    _initialized = true;
  }

  Future<void> _save(List<PhotoItem> allPhotos) async {
    setState(() => _saving = true);
    final notifier = ref.read(galleryControllerProvider.notifier);

    for (final photo in allPhotos) {
      final currentlyIn = photo.albumIds.contains(widget.album.id);
      final shouldBeIn = _selectedIds.contains(photo.id);
      if (currentlyIn == shouldBeIn) continue;

      final nextIds = List<String>.from(photo.albumIds);
      if (shouldBeIn) {
        nextIds.add(widget.album.id);
      } else {
        nextIds.remove(widget.album.id);
      }
      await notifier.updateAlbums(photoId: photo.id, albumIds: nextIds);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    showPicoraSnackBar(context, 'Updated "${widget.album.name}"');
  }

  @override
  Widget build(BuildContext context) {
    final allPhotos =
        ref.watch(galleryControllerProvider).asData?.value ?? const [];
    _initFromPhotos(allPhotos);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Curate "${widget.album.name}"',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Select which photos belong in this album.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  itemCount: allPhotos.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final photo = allPhotos[index];
                    final selected = _selectedIds.contains(photo.id);
                    return PicoraPhotoTile(
                      heroTag: 'picker_${photo.id}',
                      imagePath: photo.imagePath,
                      isAsset: photo.isAsset,
                      title: photo.title,
                      isFavorite: photo.isFavorite,
                      selected: selected,
                      showSelectionOverlay: true,
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedIds.remove(photo.id);
                          } else {
                            _selectedIds.add(photo.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PicoraButton(
                label: _saving
                    ? 'Saving…'
                    : '${AppStrings.save} (${_selectedIds.length})',
                icon: Icons.check_rounded,
                isExpanded: true,
                onPressed: _saving ? null : () => _save(allPhotos),
              ),
            ],
          ),
        );
      },
    );
  }
}
