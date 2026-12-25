import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/photo_image.dart';
import '../../data/models/album_collection.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';

/// Smart collections + user-curated albums with instant album creation modal.
class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});

  Future<void> _showCreateAlbumDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    int selectedColor = AppColors.tonePalette.first.toARGB32();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, bottomInset + 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Collection',
                  style: AppTypography.editorialHeadline(ctx.inkPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Curate a themed series from your gallery.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Collection title',
                    hintText: 'e.g. Summer in Lisbon',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Short note',
                    hintText: 'Optional description or mood',
                  ),
                ),
                const SizedBox(height: 16),
                Text('Accent tone', style: Theme.of(ctx).textTheme.labelMedium),
                const SizedBox(height: 10),
                Row(
                  children: AppColors.tonePalette.map((color) {
                    final hex = color.toARGB32();
                    final active = selectedColor == hex;
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = hex),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active ? ctx.inkPrimary : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: active
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final name = titleCtrl.text.trim();
                      if (name.isEmpty) return;
                      context.read<PicoraController>().createAlbum(
                            title: name,
                            subtitle: subCtrl.text.trim(),
                            accentHex: selectedColor,
                          );
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Create Collection'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final albums = ctrl.albums;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('LIBRARY', style: AppTypography.eyebrow(context)),
                        const SizedBox(height: 6),
                        Text(
                          'Albums',
                          style: AppTypography.editorialDisplay(context.inkPrimary),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showCreateAlbumDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('New'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.9,
              children: [
                _SmartAlbumTile(
                  icon: Icons.favorite_rounded,
                  iconColor: const Color(0xFFD9534F),
                  title: 'Favorites',
                  count: ctrl.favoritePhotos.length,
                  onTap: () => AppRouter.openAlbumDetail(
                    context,
                    title: 'Favorites',
                    smartKind: SmartAlbumKind.favorites,
                  ),
                ),
                _SmartAlbumTile(
                  icon: Icons.auto_fix_high_rounded,
                  iconColor: context.accentColor,
                  title: 'Edited',
                  count: ctrl.editedPhotos.length,
                  onTap: () => AppRouter.openAlbumDetail(
                    context,
                    title: 'Edited',
                    smartKind: SmartAlbumKind.edited,
                  ),
                ),
                _SmartAlbumTile(
                  icon: Icons.calendar_today_rounded,
                  iconColor: AppColors.forest,
                  title: 'This Month',
                  count: ctrl.recentMonthPhotos.length,
                  onTap: () => AppRouter.openAlbumDetail(
                    context,
                    title: 'This Month',
                    smartKind: SmartAlbumKind.thisMonth,
                  ),
                ),
                _SmartAlbumTile(
                  icon: Icons.delete_outline_rounded,
                  iconColor: context.inkSecondary,
                  title: 'Recently Deleted',
                  count: ctrl.trashedPhotos.length,
                  onTap: () => AppRouter.openAlbumDetail(
                    context,
                    title: 'Recently Deleted',
                    smartKind: SmartAlbumKind.trash,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Curated Collections',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${albums.length} albums',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final album = albums[index];
                final photos = ctrl.photosInAlbum(album.id);
                return _AlbumCard(
                  album: album,
                  photos: photos,
                  onTap: () => AppRouter.openAlbumDetail(
                    context,
                    title: album.title,
                    albumId: album.id,
                    album: album,
                  ),
                );
              },
              childCount: albums.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 18,
              crossAxisSpacing: 14,
              childAspectRatio: 0.80,
            ),
          ),
        ),
      ],
    );
  }
}

class _SmartAlbumTile extends StatelessWidget {
  const _SmartAlbumTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surfaceColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.hairlineColor),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$count ${count == 1 ? 'frame' : 'frames'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.album,
    required this.photos,
    required this.onTap,
  });

  final AlbumCollection album;
  final List<PhotoItem> photos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(album.accentHex);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (photos.isEmpty)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accent.withValues(alpha: 0.28),
                            context.surfaceMutedColor,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.collections_outlined,
                          size: 32,
                          color: accent,
                        ),
                      ),
                    )
                  else
                    PhotoImage(photo: photos.first),
                  if (album.isPinned)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.48),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.push_pin_rounded,
                                size: 11, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'PINNED',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  album.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${photos.length} ${photos.length == 1 ? 'frame' : 'frames'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
