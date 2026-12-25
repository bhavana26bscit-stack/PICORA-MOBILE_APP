import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/album_collection.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';
import '../discover/place_detail_screen.dart';
import '../home/widgets/photo_masonry_card.dart';

/// Unified blue-and-white Saved Hub where users bookmark favourite places,
/// manage save/unsave with Undo, browse elevated saved-item cards, organize
/// collections, and enjoy a bespoke empty-state design.
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    this.onExplore,
  });

  final VoidCallback? onExplore;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _segment = 0; // 0 = Saved Places, 1 = Albums, 2 = Edited
  String _selectedCategory = 'All';

  void _unsaveWithUndo(
    BuildContext context,
    PicoraController ctrl,
    PhotoItem place,
  ) {
    HapticFeedback.lightImpact();
    ctrl.toggleFavorite(place.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${place.title}" from Saved'),
          action: SnackBarAction(
            label: context.tr.undo,
            textColor: AppColors.royalBlueLight,
            onPressed: () {
              final live = ctrl.photoById(place.id);
              if (live != null && !live.isFavorite) {
                ctrl.toggleFavorite(place.id);
              }
            },
          ),
        ),
      );
  }

  Future<void> _showCreateAlbumDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    int selectedColor = AppColors.tonePalette.first.toARGB32();
    String? titleError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
          return SingleChildScrollView(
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
                  'Group bookmarked places into a themed trip or moodboard.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) {
                    if (titleError != null) {
                      setSheetState(() => titleError = null);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Collection title',
                    hintText: 'e.g. Blue Hour Escapes',
                    errorText: titleError,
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
                      if (name.isEmpty) {
                        setSheetState(
                          () => titleError = ctx.tr.enterCollectionName,
                        );
                        return;
                      }
                      if (name.length < 2) {
                        setSheetState(
                          () => titleError = ctx.tr.collectionNameTooShort,
                        );
                        return;
                      }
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

  Future<void> _confirmClearAllSaved(
    BuildContext context,
    PicoraController ctrl,
    List<PhotoItem> favorites,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        title: const Text('Clear all saved places?'),
        content: Text(
          'This will remove all ${favorites.length} bookmarked places from your Saved list. Your photos remain safe in your library.',
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ctrl.clearAllFavorites();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cleared all saved places')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final allFavorites = ctrl.favoritePhotos;
    final edited = ctrl.editedPhotos;
    final albums = ctrl.albums;

    final favoriteCategories = <String>{
      'All',
      ...allFavorites.map((p) => p.category),
    }.toList();
    final activeCat = favoriteCategories.contains(_selectedCategory)
        ? _selectedCategory
        : 'All';
    final filteredFavorites = activeCat == 'All'
        ? allFavorites
        : allFavorites
            .where((p) => p.category.toLowerCase() == activeCat.toLowerCase())
            .toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        // Header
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
                          Text(context.tr.savedEyebrow, style: AppTypography.eyebrow(context)),
                          const SizedBox(height: 6),
                          Text(
                            context.tr.savedTitle,
                            style: AppTypography.editorialDisplay(context.inkPrimary),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            context.tr.savedPlacesSubtitle(allFavorites.length),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.tr.globalSearchTitle,
                      onPressed: () => AppRouter.openGlobalSearch(context),
                      icon: Icon(
                        Icons.search_rounded,
                        color: context.accentColor,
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
                        label: Text(context.tr.newLabel),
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
                AppSpacing.md,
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
                      label: context.tr.tabPlaces,
                      count: allFavorites.length,
                      selected: _segment == 0,
                      onTap: () => setState(() => _segment = 0),
                    ),
                    _SegmentButton(
                      label: context.tr.tabAlbums,
                      count: albums.length,
                      selected: _segment == 1,
                      onTap: () => setState(() => _segment = 1),
                    ),
                    _SegmentButton(
                      label: context.tr.tabEdited,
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
        // Segment 0 — Bookmarked Places
        if (_segment == 0) ...[
          if (allFavorites.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _SavedEmptyState(
                title: context.tr.noSavedPlaces,
                message: context.tr.noSavedPlacesMsg,
                actionLabel: context.tr.exploreDestinations,
                onExplore: widget.onExplore,
              ),
            )
          else ...[
            if (favoriteCategories.length > 2)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageGutter,
                      ),
                      itemCount: favoriteCategories.length,
                      separatorBuilder: (ctx, i) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemBuilder: (context, idx) {
                        final cat = favoriteCategories[idx];
                        final selected = activeCat == cat;
                        return ChoiceChip(
                          label: Text(context.tr.categoryLabel(cat)),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: context.accentColor,
                          backgroundColor: context.surfaceColor,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : context.inkSecondary,
                          ),
                          side: BorderSide(
                            color: selected
                                ? context.accentColor
                                : context.hairlineColor,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        );
                      },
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
                        activeCat == 'All'
                            ? context.tr.bookmarkedPlaces
                            : '${context.tr.savedTitle} · ${context.tr.categoryLabel(activeCat)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _confirmClearAllSaved(
                        context,
                        ctrl,
                        allFavorites,
                      ),
                      child: Text(context.tr.clearAll),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                0,
                AppSpacing.pageGutter,
                AppSpacing.bottomNavInset,
              ),
              sliver: SliverList.separated(
                itemCount: filteredFavorites.length,
                separatorBuilder: (ctx, i) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final place = filteredFavorites[index];
                  final meta = PlaceMetadata.forPhoto(place);
                  return FadeSlideIn(
                    key: ValueKey('saved-card-${place.id}'),
                    delay: Duration(milliseconds: index.clamp(0, 4) * 40),
                    offsetY: 12,
                    child: _SavedPlaceCard(
                      photo: place,
                      meta: meta,
                      onTap: () => AppRouter.openPlaceDetail(context, place.id),
                      onUnsave: () => _unsaveWithUndo(context, ctrl, place),
                    ),
                  );
                },
              ),
            ),
          ],
        ]
        // Segment 1 — Curated Albums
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
        // Segment 2 — Edited Proofs
        else if (edited.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _SavedEmptyState(
              icon: Icons.auto_fix_high_rounded,
              title: 'No edited frames yet',
              message:
                  'Open any photograph and tap Edit Studio to apply custom film color grades.',
              actionLabel: 'Browse Places',
              onExplore: widget.onExplore,
            ),
          )
        else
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
              childCount: edited.length,
              itemBuilder: (context, index) {
                final photo = edited[index];
                return FadeSlideIn(
                  delay: Duration(milliseconds: index.clamp(0, 5) * 40),
                  offsetY: 14,
                  child: PhotoMasonryCard(
                    photo: photo,
                    heroTagPrefix: 'saved',
                    onTap: () => AppRouter.openPhotoDetail(
                      context,
                      photoIds: edited.map((p) => p.id).toList(),
                      initialIndex: index,
                    ),
                    onFavoriteTap: () => _unsaveWithUndo(context, ctrl, photo),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Elevated landscape saved-place card with photo preview, rating, light window,
/// instant bookmark unsave control, and direct link to Place Details.
class _SavedPlaceCard extends StatelessWidget {
  const _SavedPlaceCard({
    required this.photo,
    required this.meta,
    required this.onTap,
    required this.onUnsave,
  });

  final PhotoItem photo;
  final PlaceMetadata meta;
  final VoidCallback onTap;
  final VoidCallback onUnsave;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      scaleFactor: 0.985,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left real photo preview
              SizedBox(
                width: 122,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PhotoImage(photo: photo),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.pillRadius),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${meta.rating}',
                              style: const TextStyle(
                                color: AppColors.lightInk,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Right destination metadata
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.accentSoftColor,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.pillRadius,
                                    ),
                                  ),
                                  child: Text(
                                    photo.category.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: context.accentColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  photo.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: context.accentSoftColor,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: onUnsave,
                              child: Tooltip(
                                message: context.tr.removeBookmark,
                                child: Padding(
                                  padding: const EdgeInsets.all(7),
                                  child: Icon(
                                    Icons.bookmark_rounded,
                                    size: 18,
                                    color: context.accentColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13.5,
                            color: context.inkMuted,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              photo.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        photo.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: context.inkSecondary,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.wb_twilight_rounded,
                            size: 13,
                            color: context.accentColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${meta.lightWindow} · ${meta.bestTime}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: context.inkSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr.view,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: context.accentColor,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: context.accentColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bespoke blue-and-white illustrated empty state for Saved Places.
class _SavedEmptyState extends StatelessWidget {
  const _SavedEmptyState({
    this.icon = Icons.bookmark_border_rounded,
    this.title = 'No saved places yet',
    this.message =
        'Tap the heart or bookmark icon on any destination in Home, Explore, or Map to keep it ready for your next journey.',
    this.actionLabel = 'Explore Destinations',
    this.onExplore,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.bottomNavInset,
        ),
        child: FadeSlideIn(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
              border: Border.all(color: context.hairlineColor),
              boxShadow: AppSpacing.cardShadow(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Layered blue halo icon illustration
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.accentSoftColor.withValues(alpha: 0.6),
                        ),
                      ),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.brandGradient,
                          boxShadow: AppSpacing.accentGlow(alpha: 0.28),
                        ),
                        child: Icon(icon, size: 32, color: Colors.white),
                      ),
                      Positioned(
                        top: 8,
                        right: 10,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: context.hairlineColor),
                          ),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 13,
                            color: context.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.editorialHeadline(context.inkPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (onExplore != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                      boxShadow: AppSpacing.accentGlow(alpha: 0.28),
                    ),
                    child: FilledButton.icon(
                      onPressed: onExplore,
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                      ),
                      label: Text(actionLabel),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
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
