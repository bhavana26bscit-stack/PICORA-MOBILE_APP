import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/empty_state.dart';
import '../../state/picora_controller.dart';
import '../home/widgets/photo_masonry_card.dart';

/// Instant library search by title, caption, location, camera, film stock, mood, and color tone.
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EXPLORE ARCHIVE', style: AppTypography.eyebrow(context)),
                  const SizedBox(height: 6),
                  Text(
                    'Discover',
                    style: AppTypography.editorialDisplay(context.inkPrimary),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: ctrl.setSearchQuery,
                    onSubmitted: ctrl.commitRecentSearch,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search places, cameras, film stocks, moods…',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: context.inkSecondary,
                      ),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 19),
                              onPressed: () => _applyQuery(ctrl, ''),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (ctrl.recentSearches.isNotEmpty && !hasFilters)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Searches',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ctrl.recentSearches
                        .map(
                          (item) => InputChip(
                            label: Text(item),
                            avatar: const Icon(Icons.history_rounded, size: 15),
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
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: Text(
              'Filter by Color Tone',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: AppColors.tonePalette.length,
              separatorBuilder: (ctx, i) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final color = AppColors.tonePalette[index];
                final hex = color.toARGB32();
                final selected = ctrl.activeToneHex == hex;
                return GestureDetector(
                  onTap: () => ctrl.toggleToneFilter(hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? context.inkPrimary : Colors.white.withValues(alpha: 0.4),
                        width: selected ? 3 : 1.5,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Text(
              'Mood & Light',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: AppConstants.moodTags.length,
              separatorBuilder: (ctx, i) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final mood = AppConstants.moodTags[index];
                final selected = ctrl.activeMoodFilter == mood;
                return FilterChip(
                  label: Text(mood),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: context.accentColor,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : context.inkSecondary,
                  ),
                  side: BorderSide(
                    color: selected ? context.accentColor : context.hairlineColor,
                  ),
                  backgroundColor: context.surfaceColor,
                  onSelected: (_) => ctrl.toggleMoodFilter(mood),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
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
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 18,
              crossAxisSpacing: 14,
              childCount: results.length,
              itemBuilder: (context, index) {
                final photo = results[index];
                return PhotoMasonryCard(
                  photo: photo,
                  onTap: () => AppRouter.openPhotoDetail(
                    context,
                    photoIds: results.map((p) => p.id).toList(),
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
