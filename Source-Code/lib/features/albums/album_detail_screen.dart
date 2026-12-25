import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/photo_image.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';
import '../home/widgets/photo_masonry_card.dart';

/// Detail screen for both Smart Albums (Favorites, Edited, Trash) and custom Collections.
class AlbumDetailScreen extends StatelessWidget {
  const AlbumDetailScreen({
    super.key,
    required this.title,
    this.albumId,
    this.smartKind,
  });

  final String title;
  final String? albumId;
  final SmartAlbumKind? smartKind;

  List<PhotoItem> _resolvePhotos(PicoraController ctrl) {
    if (smartKind != null) {
      return switch (smartKind!) {
        SmartAlbumKind.favorites => ctrl.favoritePhotos,
        SmartAlbumKind.edited => ctrl.editedPhotos,
        SmartAlbumKind.thisMonth => ctrl.recentMonthPhotos,
        SmartAlbumKind.trash => ctrl.trashedPhotos,
      };
    }
    if (albumId != null) return ctrl.photosInAlbum(albumId!);
    return const [];
  }

  Future<void> _showAddPhotosSheet(
    BuildContext context,
    PicoraController ctrl,
    String targetAlbumId,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (ctx, scrollCtrl) {
          return Consumer<PicoraController>(
            builder: (ctx, c, child) {
              final all = c.activePhotos;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
                    child: Text(
                      'Curate Collection',
                      style: AppTypography.editorialHeadline(ctx.inkPrimary),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: all.length,
                      itemBuilder: (ctx, i) {
                        final photo = all[i];
                        final inside = photo.albumIds.contains(targetAlbumId);
                        return GestureDetector(
                          onTap: () => c.togglePhotoInAlbum(photo.id, targetAlbumId),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                PhotoImage(photo: photo),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  color: inside
                                      ? ctx.accentColor.withValues(alpha: 0.28)
                                      : Colors.transparent,
                                ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: inside
                                          ? ctx.accentColor
                                          : Colors.black.withValues(alpha: 0.45),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: inside
                                        ? const Icon(Icons.check,
                                            size: 14, color: Colors.white)
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final album = albumId != null ? ctrl.albumById(albumId!) : null;
    final photos = _resolvePhotos(ctrl);
    final isTrash = smartKind == SmartAlbumKind.trash;

    return Scaffold(
      appBar: AppBar(
        title: Text(album?.title ?? title),
        actions: [
          if (album != null) ...[
            IconButton(
              tooltip: album.isPinned ? 'Unpin' : 'Pin to top',
              icon: Icon(
                album.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              ),
              onPressed: () => ctrl.updateAlbum(
                albumId: album.id,
                title: album.title,
                subtitle: album.subtitle,
                isPinned: !album.isPinned,
              ),
            ),
            IconButton(
              tooltip: 'Add or remove frames',
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: () => _showAddPhotosSheet(context, ctrl, album.id),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  ctrl.deleteAlbum(album.id);
                  Navigator.of(context).pop();
                }
              },
              itemBuilder: (ctx) => const [
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete collection'),
                ),
              ],
            ),
          ],
          if (isTrash && photos.isNotEmpty)
            TextButton(
              onPressed: () {
                ctrl.emptyTrash();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Trash emptied')),
                );
              },
              child: const Text('Empty'),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (album != null && album.subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text(
                album.subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          Expanded(
            child: photos.isEmpty
                ? EmptyState(
                    icon: isTrash
                        ? Icons.delete_outline_rounded
                        : Icons.photo_library_outlined,
                    title: isTrash ? 'Trash is empty' : 'No frames here yet',
                    message: isTrash
                        ? 'Deleted frames remain here so you can restore them anytime.'
                        : album != null
                            ? 'Tap the + icon above to curate photographs into this collection.'
                            : 'Frames matching this smart collection will appear automatically.',
                    actionLabel: album != null ? 'Add frames' : null,
                    onAction: album != null
                        ? () => _showAddPhotosSheet(context, ctrl, album.id)
                        : null,
                  )
                : isTrash
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        itemCount: photos.length,
                        separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final photo = photos[index];
                          return Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: context.surfaceColor,
                              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                              border: Border.all(color: context.hairlineColor),
                              boxShadow: AppSpacing.cardShadow(context),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: PhotoImage(
                                    photo: photo,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        photo.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        photo.location,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    ctrl.restoreFromTrash(photo.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Restored "${photo.title}"'),
                                      ),
                                    );
                                  },
                                  child: const Text('Restore'),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_forever_outlined,
                                    color: context.inkMuted,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      ctrl.deletePermanently(photo.id),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : MasonryGridView.count(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                        crossAxisCount: 2,
                        mainAxisSpacing: 18,
                        crossAxisSpacing: 14,
                        itemCount: photos.length,
                        itemBuilder: (context, index) {
                          final photo = photos[index];
                          return PhotoMasonryCard(
                            photo: photo,
                            heroTagPrefix: 'album',
                            onTap: () => AppRouter.openPhotoDetail(
                              context,
                              photoIds: photos.map((p) => p.id).toList(),
                              initialIndex: index,
                            ),
                            onFavoriteTap: () => ctrl.toggleFavorite(photo.id),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
