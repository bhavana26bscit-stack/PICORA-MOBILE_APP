import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/picora_logo.dart';
import '../../core/widgets/picora_motion.dart';
import '../../state/picora_controller.dart';
import '../create/import_photo_sheet.dart';
import 'widgets/featured_carousel.dart';
import 'widgets/photo_masonry_card.dart';
import 'widgets/popular_places_strip.dart';

/// Flagship Picora Home page combining personalized welcome message, search bar,
/// categories, Featured Destinations, Popular Places, and Recommended Content
/// using bundled real high-resolution photographs.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenSearch,
    this.onOpenMap,
  });

  final VoidCallback onOpenSearch;
  final VoidCallback? onOpenMap;

  static const Map<String, IconData> _categoryIcons = {
    'All': Icons.apps_rounded,
    'Dance': Icons.accessibility_new_rounded,
    'Music': Icons.music_note_rounded,
    'Festivals': Icons.celebration_outlined,
    'Clothing': Icons.checkroom_outlined,
    'Paintings': Icons.palette_outlined,
    'Sculptures': Icons.account_balance_outlined,
    'Handicrafts': Icons.handyman_outlined,
    'Architecture': Icons.temple_hindu_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final featured = ctrl.featuredPhotos;
    final allPhotos = ctrl.activePhotos;
    final recommended = ctrl.homeFilteredPhotos;
    final tr = context.tr;
    final greeting = tr.greetingForHour(DateTime.now().hour);
    final firstName = ctrl.profile.name.split(' ').first;

    // Curate unique-location popular places with distinct real photographs.
    final seenLocations = <String>{};
    final popularPlaces = allPhotos.where((p) {
      final key = p.location.split(',').first.trim().toLowerCase();
      if (seenLocations.contains(key)) return false;
      seenLocations.add(key);
      return true;
    }).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        // Top brand bar
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter(context),
                AppSpacing.md,
                AppSpacing.gutter(context),
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  const PicoraLogo(size: 34),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'PICORA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppSpacing.isCompact(context) ? 18 : 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            height: 1.0,
                            color: context.inkPrimary,
                          ),
                        ),
                        Text(
                          AppConstants.appSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            color: context.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _NotificationBellButton(
                    unreadCount: ctrl.unreadNotificationCount,
                    tooltip: tr.notificationsTitle,
                    onTap: () => AppRouter.openNotifications(context),
                  ),
                  SizedBox(width: AppSpacing.isCompact(context) ? 6 : AppSpacing.xs),
                  _HeaderIconButton(
                    icon: Icons.add_rounded,
                    tooltip: tr.addPhoto,
                    highlight: true,
                    onTap: () => showImportPhotoSheet(context),
                  ),
                  SizedBox(width: AppSpacing.isCompact(context) ? 6 : AppSpacing.xs),
                  _HeaderIconButton(
                    icon: ctrl.compactGrid
                        ? Icons.view_agenda_outlined
                        : Icons.grid_view_rounded,
                    tooltip: ctrl.compactGrid ? 'Card view' : 'Compact grid',
                    onTap: () => ctrl.setCompactGrid(!ctrl.compactGrid),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Welcome Message Banner
        SliverToBoxAdapter(
          child: FadeSlideIn(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.md,
                AppSpacing.pageGutter,
                AppSpacing.md,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: context.isDark
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF142B54), Color(0xFF0E1D36)],
                        )
                      : const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1E60EB), Color(0xFF0E3AA8)],
                        ),
                  borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
                  boxShadow:
                      AppSpacing.accentGlow(alpha: context.isDark ? 0.18 : 0.28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.pillRadius),
                            ),
                            child: Text(
                              '$greeting, $firstName'.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      tr.homeHeroTitle,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.65,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr.homeHeroSubtitle,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Colors.white.withValues(alpha: 0.84),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Interactive Global Search Bar inside welcome hero
                    GestureDetector(
                      onTap: () => AppRouter.openGlobalSearch(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.inputRadius),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppColors.royalBlue,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tr.homeSearchHint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.lightInkSecondary,
                                ),
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.blueSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.tune_rounded,
                                size: 16,
                                color: AppColors.royalBlue,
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
          ),
        ),
        // Categories Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              0,
              AppSpacing.xs,
              0,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageGutter,
                    0,
                    AppSpacing.pageGutter,
                    AppSpacing.sm,
                  ),
                  child: _SectionHeader(title: tr.categories),
                ),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageGutter,
                    ),
                    itemCount: AppConstants.photoCategories.length,
                    separatorBuilder: (ctx, i) =>
                        const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final cat = AppConstants.photoCategories[index];
                      final selected = ctrl.activeCategory == cat;
                      final icon = _categoryIcons[cat] ?? Icons.photo_outlined;
                      return ChoiceChip(
                        avatar: Icon(
                          icon,
                          size: 16,
                          color: selected ? Colors.white : context.accentColor,
                        ),
                        label: Text(tr.categoryLabel(cat)),
                        selected: selected,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : context.inkPrimary,
                        ),
                        selectedColor: context.accentColor,
                        backgroundColor: context.surfaceColor,
                        side: BorderSide(
                          color: selected
                              ? context.accentColor
                              : context.hairlineColor,
                        ),
                        onSelected: (_) => ctrl.setCategory(cat),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        // Featured Destinations Section
        if (featured.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.sm,
                AppSpacing.pageGutter,
                AppSpacing.sm,
              ),
              child: _SectionHeader(
                title: tr.featuredDestinations,
                actionLabel: tr.navExplore,
                onAction: onOpenSearch,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeSlideIn(
              delay: const Duration(milliseconds: 80),
              child: FeaturedCarousel(
                photos: featured,
                onPhotoTap: (index) => AppRouter.openPlaceDetail(
                  context,
                  featured[index].id,
                ),
                onFavoriteTap: (photo) => ctrl.toggleFavorite(photo.id),
              ),
            ),
          ),
        ],
        // Popular Places Section
        if (popularPlaces.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.xl,
                AppSpacing.pageGutter,
                AppSpacing.sm,
              ),
              child: _SectionHeader(
                title: tr.popularPlaces,
                actionLabel: tr.viewMap,
                onAction: onOpenMap ?? onOpenSearch,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeSlideIn(
              delay: const Duration(milliseconds: 110),
              child: PopularPlacesStrip(
                photos: popularPlaces,
                onPhotoTap: (index) => AppRouter.openPlaceDetail(
                  context,
                  popularPlaces[index].id,
                ),
                onFavoriteTap: (photo) => ctrl.toggleFavorite(photo.id),
              ),
            ),
          ),
        ],
        // Recommended Content Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.xl,
              AppSpacing.pageGutter,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    ctrl.activeCategory == 'All'
                        ? tr.recommendedForYou
                        : tr.categoryLabel(ctrl.activeCategory),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: context.accentSoftColor,
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                  ),
                  child: Text(
                    tr.curatedCount(recommended.length),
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
        if (recommended.isEmpty)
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
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter(context),
              AppSpacing.xxs,
              AppSpacing.gutter(context),
              AppSpacing.bottomNavInset,
            ),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: AppSpacing.gridColumns(
                context,
                compact: ctrl.compactGrid,
              ),
              mainAxisSpacing: ctrl.compactGrid ? 10 : AppSpacing.md,
              crossAxisSpacing: ctrl.compactGrid ? 10 : 14,
              childCount: recommended.length,
              itemBuilder: (context, index) {
                final photo = recommended[index];
                return FadeSlideIn(
                  delay: Duration(milliseconds: 50 + (index.clamp(0, 5) * 40)),
                  offsetY: 14,
                  child: PhotoMasonryCard(
                    photo: photo,
                    compact: ctrl.compactGrid,
                    onTap: () => AppRouter.openPlaceDetail(
                      context,
                      photo.id,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right_rounded, size: 17),
              ],
            ),
          ),
      ],
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    required this.unreadCount,
    required this.tooltip,
    required this.onTap,
  });

  final int unreadCount;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: AppSpacing.cardShadow(context),
        ),
        child: Material(
          color: context.surfaceColor,
          shape: CircleBorder(side: BorderSide(color: context.hairlineColor)),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    unreadCount > 0
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_none_rounded,
                    size: 19,
                    color: unreadCount > 0
                        ? context.accentColor
                        : context.inkPrimary,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: AppColors.royalBlue,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: context.surfaceColor,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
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
