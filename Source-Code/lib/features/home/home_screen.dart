import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../state/picora_controller.dart';
import 'widgets/featured_carousel.dart';
import 'widgets/photo_masonry_card.dart';

/// Main editorial home feed with greeting, featured showcase, categories, and masonry grid.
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
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: context.accentColor,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Center(
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'picora',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 22,
                      letterSpacing: 0.2,
                      color: context.inkPrimary,
                    ),
                  ),
                  const Spacer(),
                  _HeaderIconButton(
                    icon: ctrl.compactGrid
                        ? Icons.view_agenda_outlined
                        : Icons.dashboard_outlined,
                    tooltip: ctrl.compactGrid ? 'Editorial view' : 'Compact grid',
                    onTap: () => ctrl.setCompactGrid(!ctrl.compactGrid),
                  ),
                  const SizedBox(width: 8),
                  _HeaderIconButton(
                    icon: Icons.search_rounded,
                    tooltip: 'Search library',
                    onTap: onOpenSearch,
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, $firstName'.toUpperCase(),
                  style: AppTypography.eyebrow(context),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        'Your visual journal',
                        style: AppTypography.editorialDisplay(context.inkPrimary)
                            .copyWith(fontSize: 29),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.surfaceMutedColor,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: context.hairlineColor),
                      ),
                      child: Text(
                        '${ctrl.activePhotos.length} frames',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: context.inkSecondary,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (featured.isNotEmpty)
          SliverToBoxAdapter(
            child: FeaturedCarousel(
              photos: featured,
              onPhotoTap: (index) => AppRouter.openPhotoDetail(
                context,
                photoIds: featured.map((p) => p.id).toList(),
                initialIndex: index,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 22, 0, 14),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: AppConstants.photoCategories.length,
                separatorBuilder: (ctx, i) => const SizedBox(width: 8),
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
                      color: selected ? context.canvasColor : context.inkSecondary,
                    ),
                    selectedColor: context.inkPrimary,
                    backgroundColor: context.surfaceColor,
                    side: BorderSide(
                      color: selected ? context.inkPrimary : context.hairlineColor,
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
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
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
                const SizedBox(width: 8),
                Text(
                  '${photos.length} shown',
                  style: Theme.of(context).textTheme.bodySmall,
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
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: ctrl.compactGrid ? 3 : 2,
              mainAxisSpacing: ctrl.compactGrid ? 8 : 18,
              crossAxisSpacing: ctrl.compactGrid ? 8 : 14,
              childCount: photos.length,
              itemBuilder: (context, index) {
                final photo = photos[index];
                return PhotoMasonryCard(
                  photo: photo,
                  compact: ctrl.compactGrid,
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
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: context.surfaceColor,
        shape: CircleBorder(side: BorderSide(color: context.hairlineColor)),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 19, color: context.inkPrimary),
          ),
        ),
      ),
    );
  }
}
