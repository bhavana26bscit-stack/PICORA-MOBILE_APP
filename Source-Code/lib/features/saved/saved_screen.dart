import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/album_collection.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';
import '../home/widgets/photo_masonry_card.dart';

/// Unified Saved Hub combining Favorites, Curated Collections, Edited proofs, and Trash access.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _segment = 0; // 0 = Favorites, 1 = Collections, 2 = Edited

  Future<void> _showCreateAlbumDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    int selectedColor = AppColors.tonePalette.first.toARGB32();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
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
                  'Organize your saved frames into a custom collection.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Collection title',
                    hintText: 'e.g. Blue Hour Series',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: subCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Short note',
                    hintText: 'Optional description',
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
                      onTap: () => setSheetState(() => selectedColor = hex),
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
    final favorites = ctrl.favoritePhotos;
    final edited = ctrl.editedPhotos;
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
                          Text('YOUR LIBRARY', style: AppTypography.eyebrow(context)),
                          const SizedBox(height: 6),
                          Text(
                            'Saved',
                            style: AppTypography.editorialDisplay(context.inkPrimary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Recently Deleted',
                      onPressed: () => AppRouter.openAlbumDetail(
                        context,
                        title: 'Recently Deleted',
                        smartKind: SmartAlbumKind.trash,
                      ),
                      icon: Badge(
                        isLabelVisible: ctrl.trashedPhotos.isNotEmpty,
                        label: Text('${ctrl.trashedPhotos.length}'),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: context.inkSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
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
                            horizontal: 16,
                            vertical: 10,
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
        // Segmented switcher pill
        SliverToBoxAdapter(
          child: FadeSlideIn(
            delay: const Duration(milliseconds: 50),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                0,
                AppSpacing.pageGutter,
                AppSpacing.lg,
              ),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.hairlineColor),
                  boxShadow: AppSpacing.cardShadow(context),
                ),
                child: Row(
                  children: [
                    _SegmentButton(
                      label: 'Favorites',
                      count: favorites.length,
                      selected: _segment == 0,
                      onTap: () => setState(() => _segment = 0),
                    ),
                    _SegmentButton(
                      label: 'Albums',
                      count: albums.length,
                      selected: _segment == 1,
                      onTap: () => setState(() => _segment = 1),
                    ),
                    _SegmentButton(
                      label: 'Edited',
                      count: edited.length,
                      selected: _segment == 2,
                      onTap: () => setState(() => _segment = 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Dynamic content
        if (_segment == 0)
          ..._buildPhotoGridSlivers(
            context,
            ctrl,
            favorites,
            emptyIcon: Icons.bookmark_border_rounded,
            emptyTitle: 'No saved favorites yet',
            emptyMessage: 'Tap the heart icon on any frame to save it here.',
          )
        else if (_segment == 1)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              0,
              AppSpacing.pageGutter,
              AppSpacing.bottomNavInset,
            ),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final album = albums[index];
                  final photos = ctrl.photosInAlbum(album.id);
                  return FadeSlideIn(
                    delay: Duration(milliseconds: index.clamp(0, 5) * 45),
                    offsetY: 14,
                    child: _SavedAlbumCard(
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
          )
        else
          ..._buildPhotoGridSlivers(
            context,
            ctrl,
            edited,
            emptyIcon: Icons.auto_fix_high_rounded,
            emptyTitle: 'No edited frames yet',
            emptyMessage: 'Open any photo and tap Studio to create a film grade.',
          ),
      ],
    );
  }

  List<Widget> _buildPhotoGridSlivers(
    BuildContext context,
    PicoraController ctrl,
    List<PhotoItem> photos, {
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptyMessage,
  }) {
    if (photos.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: emptyIcon,
            title: emptyTitle,
            message: emptyMessage,
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageGutter,
          0,
          AppSpacing.pageGutter,
          AppSpacing.bottomNavInset,
        ),
        sliver: SliverMasonryGrid.count(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: 14,
          childCount: photos.length,
          itemBuilder: (context, index) {
            final photo = photos[index];
            return FadeSlideIn(
              delay: Duration(milliseconds: index.clamp(0, 5) * 40),
              offsetY: 14,
              child: PhotoMasonryCard(
                photo: photo,
                heroTagPrefix: 'saved',
                onTap: () => AppRouter.openPhotoDetail(
                  context,
                  photoIds: photos.map((p) => p.id).toList(),
                  initialIndex: index,
                ),
                onFavoriteTap: () => ctrl.toggleFavorite(photo.id),
              ),
            );
          },
        ),
      ),
    ];
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? context.accentColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected ? AppSpacing.accentGlow(alpha: 0.20) : null,
          ),
          child: Text(
            '$label ($count)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? Colors.white : context.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedAlbumCard extends StatelessWidget {
  const _SavedAlbumCard({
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
                            size: 30,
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
