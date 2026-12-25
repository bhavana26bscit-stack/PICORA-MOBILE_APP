import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/picora_motion.dart';
import '../../state/picora_controller.dart';
import '../create/import_photo_sheet.dart';
import 'widgets/featured_carousel.dart';
import 'widgets/photo_masonry_card.dart';

/// Modern blue-and-white home feed with soft ambient header, quick stats card,
/// featured showcase carousel, animated category pills, and staggered photo cards.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenSearch});

  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final featured = ctrl.featuredPhotos;
    final photos = ctrl.homeFilteredPhotos;
    final greeting = Formatters.greetingForHour(DateTime.now().hour);
    final firstName = ctrl.profile.name.split(' ').first;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.md,
                AppSpacing.pageGutter,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: AppSpacing.accentGlow(alpha: 0.25),
                    ),
                    child: Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Picora',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: context.inkPrimary,
                    ),
                  ),
                  const Spacer(),
                  _HeaderIconButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Add photo',
                    highlight: true,
                    onTap: () => showImportPhotoSheet(context),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _HeaderIconButton(
                    icon: ctrl.compactGrid
                        ? Icons.view_agenda_outlined
                        : Icons.grid_view_rounded,
                    tooltip: ctrl.compactGrid ? 'Card view' : 'Compact grid',
                    onTap: () => ctrl.setCompactGrid(!ctrl.compactGrid),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _HeaderIconButton(
                    icon: Icons.search_rounded,
                    tooltip: 'Explore library',
                    onTap: onOpenSearch,
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: FadeSlideIn(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.md,
                AppSpacing.pageGutter,
                AppSpacing.lg,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: context.isDark
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF13274A), Color(0xFF0E1D36)],
                        )
                      : const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1A56DB), Color(0xFF0E3AA8)],
                        ),
                  borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
                  boxShadow: AppSpacing.accentGlow(alpha: context.isDark ? 0.18 : 0.28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.pillRadius),
                          ),
                          child: Text(
                            '$greeting, $firstName'.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Your visual journal',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        _BannerMetric(
                          value: '${ctrl.activePhotos.length}',
                          label: 'Frames',
                        ),
                        _BannerDivider(),
                        _BannerMetric(
                          value: '${ctrl.favoritePhotos.length}',
                          label: 'Favorites',
                        ),
                        _BannerDivider(),
                        _BannerMetric(
                          value: '${ctrl.albums.length}',
                          label: 'Albums',
                        ),
                        _BannerDivider(),
                        _BannerMetric(
                          value: '${ctrl.editedPhotos.length}',
                          label: 'Edited',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (featured.isNotEmpty)
          SliverToBoxAdapter(
            child: FadeSlideIn(
              delay: const Duration(milliseconds: 90),
              child: FeaturedCarousel(
                photos: featured,
                onPhotoTap: (index) => AppRouter.openPhotoDetail(
                  context,
                  photoIds: featured.map((p) => p.id).toList(),
                  initialIndex: index,
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, AppSpacing.xl, 0, AppSpacing.md),
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.pageGutter),
                itemCount: AppConstants.photoCategories.length,
                separatorBuilder: (ctx, i) => const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final cat = AppConstants.photoCategories[index];
                  final selected = ctrl.activeCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : context.inkSecondary,
                    ),
                    selectedColor: context.accentColor,
                    backgroundColor: context.surfaceColor,
                    side: BorderSide(
                      color:
                          selected ? context.accentColor : context.hairlineColor,
                    ),
                    onSelected: (_) => ctrl.setCategory(cat),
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
                    ctrl.activeCategory == 'All'
                        ? 'Recent Captures'
                        : ctrl.activeCategory,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.accentSoftColor,
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                  ),
                  child: Text(
                    '${photos.length} shown',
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
        if (photos.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.photo_outlined,
              title: 'No frames in ${ctrl.activeCategory}',
              message:
                  'Try switching categories or tap + to add a new photograph to your library.',
              actionLabel: 'Show all frames',
              onAction: () => ctrl.setCategory('All'),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.xxs,
              AppSpacing.pageGutter,
              AppSpacing.bottomNavInset,
            ),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: ctrl.compactGrid ? 3 : 2,
              mainAxisSpacing: ctrl.compactGrid ? 10 : AppSpacing.md,
              crossAxisSpacing: ctrl.compactGrid ? 10 : 14,
              childCount: photos.length,
              itemBuilder: (context, index) {
                final photo = photos[index];
                return FadeSlideIn(
                  delay: Duration(milliseconds: 50 + (index.clamp(0, 5) * 45)),
                  offsetY: 14,
                  child: PhotoMasonryCard(
                    photo: photo,
                    compact: ctrl.compactGrid,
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
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: highlight
              ? AppSpacing.accentGlow(alpha: 0.25)
              : AppSpacing.cardShadow(context),
        ),
        child: Material(
          color: highlight ? context.accentColor : context.surfaceColor,
          shape: CircleBorder(
            side: highlight
                ? BorderSide.none
                : BorderSide(color: context.hairlineColor),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                icon,
                size: 19,
                color: highlight ? Colors.white : context.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerMetric extends StatelessWidget {
  const _BannerMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.74),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      margin: const EdgeInsets.only(right: 12),
      color: Colors.white.withValues(alpha: 0.2),
    );
  }
}
