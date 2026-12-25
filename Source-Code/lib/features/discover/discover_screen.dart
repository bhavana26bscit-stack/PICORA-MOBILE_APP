import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/picora_motion.dart';
import '../../state/picora_controller.dart';
import '../home/widgets/photo_masonry_card.dart';

/// Clean blue-and-white search & visual filter screen with elevated filter card.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyQuery(PicoraController ctrl, String value) {
    _searchCtrl.text = value;
    _searchCtrl.selection = TextSelection.collapsed(offset: value.length);
    ctrl.setSearchQuery(value);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final results = ctrl.discoverFilteredPhotos;
    final hasFilters = ctrl.searchQuery.trim().isNotEmpty ||
        ctrl.activeMoodFilter != null ||
        ctrl.activeToneHex != null;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EXPLORE ARCHIVE', style: AppTypography.eyebrow(context)),
                    const SizedBox(height: 6),
                    Text(
                      'Discover',
                      style: AppTypography.editorialDisplay(context.inkPrimary),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                        boxShadow: AppSpacing.cardShadow(context),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: ctrl.setSearchQuery,
                        onSubmitted: ctrl.commitRecentSearch,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search places, cameras, film stocks, moods…',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: context.accentColor,
                          ),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 19),
                                  onPressed: () => _applyQuery(ctrl, ''),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (ctrl.recentSearches.isNotEmpty && !hasFilters)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.xxs,
                AppSpacing.pageGutter,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Searches',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: ctrl.recentSearches
                        .map(
                          (item) => InputChip(
                            label: Text(item),
                            avatar: Icon(
                              Icons.history_rounded,
                              size: 15,
                              color: context.accentColor,
                            ),
                            onPressed: () => _applyQuery(ctrl, item),
                            onDeleted: () => ctrl.removeRecentSearch(item),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.xxs,
              AppSpacing.pageGutter,
              AppSpacing.md,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: context.hairlineColor),
                boxShadow: AppSpacing.cardShadow(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter by Color Tone',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: AppColors.tonePalette.map((color) {
                      final hex = color.toARGB32();
                      final selected = ctrl.activeToneHex == hex;
                      return GestureDetector(
                        onTap: () => ctrl.toggleToneFilter(hex),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? context.inkPrimary
                                  : Colors.white.withValues(alpha: 0.7),
                              width: selected ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: selected ? 0.45 : 0.2),
                                blurRadius: selected ? 12 : 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: selected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 17)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Mood & Light',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: AppConstants.moodTags.map((mood) {
                      final selected = ctrl.activeMoodFilter == mood;
                      return FilterChip(
                        label: Text(mood),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: context.accentColor,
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
                        backgroundColor: context.surfaceMutedColor,
                        onSelected: (_) => ctrl.toggleMoodFilter(mood),
                      );
                    }).toList(),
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
              AppSpacing.xs,
              AppSpacing.pageGutter,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasFilters
                        ? '${results.length} matching frames'
                        : 'All Archive Frames',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (hasFilters)
                  TextButton(
                    onPressed: () {
                      _searchCtrl.clear();
                      ctrl.clearDiscoverFilters();
                    },
                    child: const Text('Clear all'),
                  ),
              ],
            ),
          ),
        ),
        if (results.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matching frames',
              message:
                  'Try broadening your search keywords or resetting mood and color filters.',
              actionLabel: 'Reset filters',
              onAction: () {
                _searchCtrl.clear();
                ctrl.clearDiscoverFilters();
              },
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
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: 14,
              childCount: results.length,
              itemBuilder: (context, index) {
                final photo = results[index];
                return FadeSlideIn(
                  delay: Duration(milliseconds: index.clamp(0, 5) * 40),
                  offsetY: 14,
                  child: PhotoMasonryCard(
                    photo: photo,
                    onTap: () => AppRouter.openPhotoDetail(
                      context,
                      photoIds: results.map((p) => p.id).toList(),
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
