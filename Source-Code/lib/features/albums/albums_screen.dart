import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/album_collection.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';

/// Pure white smart album tiles + elevated curated collection cards in sapphire theme.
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
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              bottomInset + 28,
            ),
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
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Collection title',
                    hintText: 'e.g. Chola Bronze & Stone',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: subCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Short note',
                    hintText: 'Optional description or mood',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Accent tone', style: Theme.of(ctx).textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: AppColors.tonePalette.map((color) {
                    final hex = color.toARGB32();
                    final active = selectedColor == hex;
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = hex),
                      child: Container(
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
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
                const SizedBox(height: AppSpacing.xl),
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
            child: FadeSlideIn(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageGutter,
                  AppSpacing.lg,
                  AppSpacing.pageGutter,
                  AppSpacing.md,
                ),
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
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                        boxShadow: AppSpacing.accentGlow(alpha: 0.24),
                      ),
                      child: FilledButton.icon(
                        onPressed: () => _showCreateAlbumDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('New'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                0,
                AppSpacing.pageGutter,
                AppSpacing.lg,
              ),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.82,
                children: [
                  _SmartAlbumTile(
                    icon: Icons.favorite_rounded,
                    iconColor: AppColors.royalBlue,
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
                    iconColor: AppColors.skyAccent,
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
                    iconColor: AppColors.tealBadge,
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
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.xxs,
              AppSpacing.pageGutter,
              AppSpacing.sm,
            ),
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
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${albums.length} albums',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageGutter,
            AppSpacing.xxs,
            AppSpacing.pageGutter,
            AppSpacing.bottomNavInset,
          ),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final album = albums[index];
                final photos = ctrl.photosInAlbum(album.id);
                return FadeSlideIn(
                  delay: Duration(milliseconds: 80 + (index.clamp(0, 5) * 45)),
                  offsetY: 14,
                  child: _AlbumCard(
                    album: album,
                    photos: photos,
                    onTap: () => AppRouter.openAlbumDetail(
                      context,
                      title: album.title,
                      albumId: album.id,
                      album: album,
                    ),
                  ),
                );
              },
              childCount: albums.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: 14,
              childAspectRatio: 0.78,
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
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 19),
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
    return PressableScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.cardRadius),
                ),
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
                              accent.withValues(alpha: 0.20),
                              context.accentSoftColor,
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
                            color: AppColors.royalBlue.withValues(alpha: 0.90),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.pillRadius),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.push_pin_rounded,
                                  size: 10.5, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'PINNED',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration:
                            BoxDecoration(color: accent, shape: BoxShape.circle),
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
                  const SizedBox(height: 3),
                  Text(
                    '${photos.length} ${photos.length == 1 ? 'frame' : 'frames'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
