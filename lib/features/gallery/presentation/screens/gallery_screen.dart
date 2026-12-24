import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/route_paths.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../../../core/widgets/picora_empty_state.dart';
import '../../../../core/widgets/picora_section_header.dart';
import '../../../../core/widgets/picora_status_views.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/photo_item.dart';
import '../controllers/gallery_controller.dart';
import '../widgets/photo_grid.dart';

/// Main Picora Gallery screen with timeline grouping, filters, and device import.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  Future<void> _importPhoto(BuildContext context, WidgetRef ref) async {
    final result =
        await ref.read(galleryControllerProvider.notifier).importFromDevice();
    if (!context.mounted) return;
    result.fold(
      onSuccess: (photo) {
        if (photo != null) {
          showPicoraSnackBar(context, AppStrings.photoImported);
        }
      },
      onFailure: (failure) => showPicoraSnackBar(context, failure.message),
    );
  }

  List<_PhotoGroup> _groupByTimeline(List<PhotoItem> photos) {
    final buckets = <String, List<PhotoItem>>{};
    for (final photo in photos) {
      final key = DateFormatter.timelineLabel(photo.capturedAt);
      buckets.putIfAbsent(key, () => []).add(photo);
    }
    return buckets.entries
        .map((entry) => _PhotoGroup(label: entry.key, photos: entry.value))
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filter = ref.watch(galleryFilterProvider);
    final settings = ref.watch(settingsControllerProvider);
    final allPhotos = ref.watch(galleryControllerProvider).asData?.value ?? const [];
    final photosAsync = ref.watch(filteredGalleryPhotosProvider);

    final favoriteCount = allPhotos.where((p) => p.isFavorite).length;
    final importedCount = allPhotos.where((p) => !p.isAsset).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _importPhoto(context, ref),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text(AppStrings.importPhoto),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(galleryControllerProvider.notifier).refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.galleryTitle,
                              style: theme.textTheme.displaySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${allPhotos.length} photos • $favoriteCount favorites',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Search library',
                        onPressed: () => context.go(RoutePaths.search),
                        icon: const Icon(Icons.search_rounded),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    children: [
                      PicoraFilterChip(
                        label: AppStrings.filterAll,
                        count: allPhotos.length,
                        selected: filter == GalleryFilter.all,
                        onTap: () => ref
                            .read(galleryFilterProvider.notifier)
                            .select(GalleryFilter.all),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      PicoraFilterChip(
                        label: AppStrings.filterFavorites,
                        icon: Icons.favorite_rounded,
                        count: favoriteCount,
                        selected: filter == GalleryFilter.favorites,
                        onTap: () => ref
                            .read(galleryFilterProvider.notifier)
                            .select(GalleryFilter.favorites),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      PicoraFilterChip(
                        label: AppStrings.filterRecent,
                        icon: Icons.schedule_rounded,
                        selected: filter == GalleryFilter.recent,
                        onTap: () => ref
                            .read(galleryFilterProvider.notifier)
                            .select(GalleryFilter.recent),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      PicoraFilterChip(
                        label: AppStrings.filterDevice,
                        icon: Icons.smartphone_rounded,
                        count: importedCount,
                        selected: filter == GalleryFilter.imported,
                        onTap: () => ref
                            .read(galleryFilterProvider.notifier)
                            .select(GalleryFilter.imported),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xs)),
              photosAsync.when(
                loading: () => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: PicoraLoadingView(label: 'Opening your gallery…'),
                ),
                error: (error, _) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: PicoraErrorView(
                    message: error.toString(),
                    onRetry: () =>
                        ref.read(galleryControllerProvider.notifier).refresh(),
                  ),
                ),
                data: (photos) {
                  if (photos.isEmpty) {
                    final isFavorites = filter == GalleryFilter.favorites;
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: PicoraEmptyState(
                        icon: isFavorites
                            ? Icons.favorite_border_rounded
                            : Icons.photo_library_outlined,
                        title: isFavorites
                            ? AppStrings.emptyFavoritesTitle
                            : AppStrings.emptyGalleryTitle,
                        message: isFavorites
                            ? AppStrings.emptyFavoritesMessage
                            : AppStrings.emptyGalleryMessage,
                        actionLabel: filter == GalleryFilter.all
                            ? AppStrings.importPhoto
                            : 'Show all',
                        actionIcon: filter == GalleryFilter.all
                            ? Icons.add_photo_alternate_outlined
                            : Icons.grid_view_rounded,
                        onAction: () {
                          if (filter == GalleryFilter.all) {
                            _importPhoto(context, ref);
                          } else {
                            ref
                                .read(galleryFilterProvider.notifier)
                                .select(GalleryFilter.all);
                          }
                        },
                      ),
                    );
                  }

                  final groups = _groupByTimeline(photos);
                  final scopeIds = photos.map((p) => p.id).toList();

                  return SliverList.builder(
                    itemCount: groups.length + 1,
                    itemBuilder: (context, index) {
                      if (index == groups.length) {
                        return const SizedBox(height: 96);
                      }
                      final group = groups[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PicoraSectionHeader(
                            title: group.label,
                            trailing: Text(
                              '${group.photos.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          PhotoGridSection(
                            photos: group.photos,
                            columns: settings.gridColumns,
                            heroPrefix: 'gallery',
                            showTitles: settings.showPhotoTitles,
                            onTapPhoto: (photo) => context.push(
                              RoutePaths.photoViewerFor(photo.id),
                              extra: PhotoViewerArgs(
                                photoIds: scopeIds,
                                heroPrefix: 'gallery',
                              ),
                            ),
                            onToggleFavorite: (photo) => ref
                                .read(galleryControllerProvider.notifier)
                                .toggleFavorite(photo.id),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoGroup {
  const _PhotoGroup({required this.label, required this.photos});

  final String label;
  final List<PhotoItem> photos;
}
