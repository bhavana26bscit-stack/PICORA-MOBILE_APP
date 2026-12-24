import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/route_paths.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../../../core/widgets/picora_empty_state.dart';
import '../../../../core/widgets/picora_search_bar.dart';
import '../../../../core/widgets/picora_section_header.dart';
import '../../../gallery/presentation/controllers/gallery_controller.dart';
import '../../../gallery/presentation/widgets/photo_grid.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../controllers/search_controller.dart';

/// Dedicated search and tag discovery screen across titles, places, notes, and albums.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchController.clear();
    ref.read(searchControllerProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final searchState = ref.watch(searchControllerProvider);
    final results = ref.watch(searchResultsProvider);
    final tagCounts = ref.watch(libraryTagCountsProvider);
    final settings = ref.watch(settingsControllerProvider);
    final scopeIds = results.map((photo) => photo.id).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.searchTitle,
                            style: theme.textTheme.displaySmall,
                          ),
                        ),
                        if (searchState.hasActiveFilters)
                          TextButton(
                            onPressed: _clearAll,
                            child: const Text(AppStrings.clearFilters),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PicoraSearchBar(
                      controller: _searchController,
                      hintText: AppStrings.searchHint,
                      onChanged: (value) =>
                          ref.read(searchControllerProvider.notifier).setQuery(value),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        PicoraFilterChip(
                          label: 'Favorites only',
                          icon: Icons.favorite_rounded,
                          selected: searchState.favoritesOnly,
                          onTap: () => ref
                              .read(searchControllerProvider.notifier)
                              .toggleFavoritesOnly(),
                        ),
                        if (searchState.selectedTag != null)
                          PicoraFilterChip(
                            label: '#${searchState.selectedTag}',
                            selected: true,
                            icon: Icons.close_rounded,
                            onTap: () => ref
                                .read(searchControllerProvider.notifier)
                                .toggleTag(searchState.selectedTag!),
                          ),
                      ],
                    ),
                    if (tagCounts.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.browseByTag,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: tagCounts
                            .map(
                              (entry) => PicoraFilterChip(
                                label: '#${entry.key}',
                                count: entry.value,
                                selected: searchState.selectedTag == entry.key,
                                onTap: () => ref
                                    .read(searchControllerProvider.notifier)
                                    .toggleTag(entry.key),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: PicoraSectionHeader(
                title: searchState.hasActiveFilters
                    ? 'Matching photos'
                    : 'Everything in Picora',
                trailing: Text(
                  '${results.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: PicoraEmptyState(
                  icon: Icons.search_off_rounded,
                  title: AppStrings.noSearchResultsTitle,
                  message: AppStrings.noSearchResultsMessage,
                  actionLabel: AppStrings.clearFilters,
                  actionIcon: Icons.refresh_rounded,
                  onAction: _clearAll,
                ),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  child: PhotoGridSection(
                    photos: results,
                    columns: settings.gridColumns,
                    heroPrefix: 'search',
                    showTitles: true,
                    onTapPhoto: (photo) => context.push(
                      RoutePaths.photoViewerFor(photo.id),
                      extra: PhotoViewerArgs(
                        photoIds: scopeIds,
                        heroPrefix: 'search',
                      ),
                    ),
                    onToggleFavorite: (photo) => ref
                        .read(galleryControllerProvider.notifier)
                        .toggleFavorite(photo.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
