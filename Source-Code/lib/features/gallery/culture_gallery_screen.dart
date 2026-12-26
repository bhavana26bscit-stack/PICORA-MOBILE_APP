import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';
import '../discover/place_detail_screen.dart';

/// Dedicated Culture Gallery replacing travel maps: displays authentic,
/// high-resolution cultural heritage plates with titles, origins, historical
/// backgrounds, traditions, cultural significance, category filtering,
/// view-mode switching, full-screen viewing, and persistent bookmarking.
class CultureGalleryScreen extends StatefulWidget {
  const CultureGalleryScreen({super.key});

  @override
  State<CultureGalleryScreen> createState() => _CultureGalleryScreenState();
}

class _CultureGalleryScreenState extends State<CultureGalleryScreen> {
  String _selectedCategory = 'All';
  bool _compactPlates = false;

  static const Map<String, IconData> _categoryIcons = {
    'All': Icons.auto_awesome_mosaic_outlined,
    'Dance': Icons.accessibility_new_rounded,
    'Music': Icons.music_note_rounded,
    'Festivals': Icons.celebration_outlined,
    'Clothing': Icons.checkroom_outlined,
    'Paintings': Icons.palette_outlined,
    'Sculptures': Icons.account_balance_outlined,
    'Handicrafts': Icons.handyman_outlined,
    'Architecture': Icons.temple_hindu_outlined,
  };

  void _toggleBookmark(BuildContext context, PicoraController ctrl, PhotoItem photo) {
    HapticFeedback.lightImpact();
    final wasSaved = photo.isFavorite;
    ctrl.toggleFavorite(photo.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasSaved
                ? 'Removed "${photo.title}" from Saved'
                : 'Saved "${photo.title}" to your study archive',
          ),
          action: SnackBarAction(
            label: context.tr.undo,
            textColor: AppColors.royalBlueLight,
            onPressed: () => ctrl.toggleFavorite(photo.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final tr = context.tr;
    final all = ctrl.activePhotos;
    final filtered = _selectedCategory == 'All'
        ? all
        : all
            .where((p) =>
                p.category.toLowerCase() == _selectedCategory.toLowerCase())
            .toList();
    final gutter = AppSpacing.gutter(context);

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
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  AppSpacing.lg,
                  gutter,
                  AppSpacing.sm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr.galleryEyebrow,
                            style: AppTypography.eyebrow(context),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr.galleryTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.editorialDisplay(
                              context.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: AppSpacing.cardShadow(context),
                      ),
                      child: Material(
                        color: context.surfaceColor,
                        shape: CircleBorder(
                          side: BorderSide(color: context.hairlineColor),
                        ),
                        child: IconButton(
                          tooltip: tr.globalSearchTitle,
                          onPressed: () => AppRouter.openGlobalSearch(context),
                          icon: Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: context.accentColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: AppSpacing.cardShadow(context),
                      ),
                      child: Material(
                        color: context.surfaceColor,
                        shape: CircleBorder(
                          side: BorderSide(color: context.hairlineColor),
                        ),
                        child: IconButton(
                          tooltip: _compactPlates ? tr.mapClean : tr.mapStreet,
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            setState(() => _compactPlates = !_compactPlates);
                          },
                          icon: Icon(
                            _compactPlates
                                ? Icons.view_agenda_outlined
                                : Icons.grid_view_rounded,
                            size: 19,
                            color: context.accentColor,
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
        // Count + subtitle bar
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Authentic archival photographs with historical context and significance.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: context.accentSoftColor,
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                  ),
                  child: Text(
                    tr.placesCount(filtered.length),
                    style: AppTypography.exifMono(
                      context.accentColor,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Category filter chips
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: gutter),
              itemCount: AppConstants.photoCategories.length,
              separatorBuilder: (ctx, i) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, idx) {
                final cat = AppConstants.photoCategories[idx];
                final selected = _selectedCategory == cat;
                return ChoiceChip(
                  avatar: Icon(
                    _categoryIcons[cat] ?? Icons.museum_outlined,
                    size: 15,
                    color: selected ? Colors.white : context.accentColor,
                  ),
                  label: Text(tr.categoryLabel(cat)),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: context.accentColor,
                  backgroundColor: context.surfaceColor,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : context.inkPrimary,
                  ),
                  side: BorderSide(
                    color:
                        selected ? context.accentColor : context.hairlineColor,
                  ),
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCategory = cat);
                  },
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        // Empty state or curated plates
        if (filtered.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.museum_outlined,
              title: tr.noMatchingDestinations,
              message:
                  'Try selecting another cultural category to explore more heritage photographs.',
              actionLabel: tr.resetFilters,
              onAction: () => setState(() => _selectedCategory = 'All'),
            ),
          )
        else if (_compactPlates)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              0,
              gutter,
              AppSpacing.bottomNavInset,
            ),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AppSpacing.isTablet(context) ? 3 : 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final photo = filtered[index];
                  final meta = PlaceMetadata.forPhoto(photo);
                  return FadeSlideIn(
                    delay: Duration(milliseconds: (index.clamp(0, 6) * 35)),
                    child: _CompactGalleryPlate(
                      photo: photo,
                      meta: meta,
                      onOpen: () => AppRouter.openPlaceDetail(context, photo.id),
                      onBookmark: () => _toggleBookmark(context, ctrl, photo),
                    ),
                  );
                },
                childCount: filtered.length,
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              0,
              gutter,
              AppSpacing.bottomNavInset,
            ),
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (ctx, i) =>
                  const SizedBox(height: AppSpacing.lg),
              itemBuilder: (context, index) {
                final photo = filtered[index];
                final meta = PlaceMetadata.forPhoto(photo);
                return FadeSlideIn(
                  delay: Duration(milliseconds: (index.clamp(0, 4) * 45)),
                  child: _ExhibitionPlateCard(
                    photo: photo,
                    meta: meta,
                    plateNumber: index + 1,
                    onInspectPhoto: () => AppRouter.openPhotoDetail(
                      context,
                      photoIds: filtered.map((p) => p.id).toList(),
                      initialIndex: index,
                    ),
                    onReadDetails: () =>
                        AppRouter.openPlaceDetail(context, photo.id),
                    onBookmark: () => _toggleBookmark(context, ctrl, photo),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ExhibitionPlateCard extends StatelessWidget {
  const _ExhibitionPlateCard({
    required this.photo,
    required this.meta,
    required this.plateNumber,
    required this.onInspectPhoto,
    required this.onReadDetails,
    required this.onBookmark,
  });

  final PhotoItem photo;
  final PlaceMetadata meta;
  final int plateNumber;
  final VoidCallback onInspectPhoto;
  final VoidCallback onReadDetails;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final plateCode = 'PLATE ${plateNumber.toString().padLeft(2, '0')}';

    return PressableScale(
      scaleFactor: 0.985,
      onTap: onReadDetails,
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Genuine full-bleed exhibition photograph
            GestureDetector(
              onTap: onInspectPhoto,
              child: SizedBox(
                height: 240,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'gallery-${photo.id}',
                      child: PhotoImage(photo: photo),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.navyShadow.withValues(alpha: 0.16),
                            Colors.transparent,
                            AppColors.navyShadow.withValues(alpha: 0.72),
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.navyShadow.withValues(alpha: 0.72),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.pillRadius),
                        ),
                        child: Text(
                          plateCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.94),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onBookmark,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: PicoraAnimatedIconToggle(
                              active: photo.isFavorite,
                              activeIcon: Icons.bookmark_rounded,
                              inactiveIcon: Icons.bookmark_border_rounded,
                              size: 18,
                              activeColor: AppColors.royalBlue,
                              inactiveColor: AppColors.lightInkSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.royalBlue
                                    .withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.pillRadius,
                                ),
                              ),
                              child: Text(
                                tr.categoryLabel(photo.category).toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.94),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.pillRadius,
                                ),
                              ),
                              child: Text(
                                meta.idealStay,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.lightInk,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Educational text block
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    photo.title,
                    style: AppTypography.editorialHeadline(context.inkPrimary)
                        .copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.public_rounded,
                        size: 14,
                        color: context.accentColor,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          photo.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: context.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    photo.caption,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.inkPrimary.withValues(alpha: 0.88),
                        ),
                  ),
                  const SizedBox(height: 12),
                  // Historical background & cultural significance summary
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.surfaceMutedColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.hairlineColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.history_edu_rounded,
                              size: 15,
                              color: context.accentColor,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                tr.culturalSignificance.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                  color: context.accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          meta.photoTip,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: context.inkPrimary,
                                    height: 1.45,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onReadDetails,
                          icon: const Icon(Icons.menu_book_rounded, size: 17),
                          label: Text(
                            tr.galleryReadMore,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: onInspectPhoto,
                        icon: const Icon(Icons.zoom_in_rounded, size: 18),
                        label: Text(tr.view),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ],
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

class _CompactGalleryPlate extends StatelessWidget {
  const _CompactGalleryPlate({
    required this.photo,
    required this.meta,
    required this.onOpen,
    required this.onBookmark,
  });

  final PhotoItem photo;
  final PlaceMetadata meta;
  final VoidCallback onOpen;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return PressableScale(
      onTap: onOpen,
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: context.hairlineColor),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'gallery-compact-${photo.id}',
                    child: PhotoImage(photo: photo),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onBookmark,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: PicoraAnimatedIconToggle(
                            active: photo.isFavorite,
                            activeIcon: Icons.bookmark_rounded,
                            inactiveIcon: Icons.bookmark_border_rounded,
                            size: 15,
                            activeColor: AppColors.royalBlue,
                            inactiveColor: AppColors.lightInkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr.categoryLabel(photo.category).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: context.accentColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    photo.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta.idealStay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
