import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_paths.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/picora_empty_state.dart';
import '../../../../core/widgets/picora_section_header.dart';
import '../../../../core/widgets/picora_status_views.dart';
import '../../../gallery/presentation/controllers/gallery_controller.dart';
import '../controllers/albums_controller.dart';
import '../widgets/album_card.dart';
import '../widgets/album_form_dialog.dart';

/// Albums overview showing smart collections and user-created albums.
class AlbumsScreen extends ConsumerWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final albumsAsync = ref.watch(albumsControllerProvider);
    final photos = ref.watch(galleryControllerProvider).asData?.value ?? const [];
    final favoritesCount = photos.where((p) => p.isFavorite).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAlbumFormDialog(context, ref),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text(AppStrings.newAlbum),
      ),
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
                    Text(
                      AppStrings.albumsTitle,
                      style: theme.textTheme.displaySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Curate collections across your library',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: _SmartAlbumTile(
                        title: AppStrings.smartFavorites,
                        countLabel: '$favoritesCount',
                        icon: Icons.favorite_rounded,
                        iconColor: AppColors.favorite,
                        backgroundColor: colors.primaryContainer.withValues(alpha: 0.65),
                        onTap: () {
                          ref
                              .read(galleryFilterProvider.notifier)
                              .select(GalleryFilter.favorites);
                          context.go(RoutePaths.gallery);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _SmartAlbumTile(
                        title: AppStrings.smartAllPhotos,
                        countLabel: '${photos.length}',
                        icon: Icons.photo_library_rounded,
                        iconColor: colors.secondary,
                        backgroundColor:
                            colors.secondaryContainer.withValues(alpha: 0.7),
                        onTap: () {
                          ref
                              .read(galleryFilterProvider.notifier)
                              .select(GalleryFilter.all);
                          context.go(RoutePaths.gallery);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xs)),
            albumsAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: PicoraLoadingView(),
              ),
              error: (error, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: PicoraErrorView(message: error.toString()),
              ),
              data: (albums) {
                if (albums.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: PicoraEmptyState(
                      icon: Icons.collections_bookmark_outlined,
                      title: AppStrings.emptyAlbumsTitle,
                      message: AppStrings.emptyAlbumsMessage,
                      actionLabel: AppStrings.newAlbum,
                      actionIcon: Icons.add_rounded,
                      onAction: () => showAlbumFormDialog(context, ref),
                    ),
                  );
                }

                return SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: PicoraSectionHeader(
                        title: 'My albums',
                        trailing: Text(
                          '${albums.length}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        96,
                      ),
                      sliver: SliverGrid.builder(
                        itemCount: albums.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          childAspectRatio: 0.84,
                        ),
                        itemBuilder: (context, index) {
                          final album = albums[index];
                          final albumPhotos = photos
                              .where((p) => p.albumIds.contains(album.id))
                              .toList();
                          return AlbumCard(
                            album: album,
                            photos: albumPhotos,
                            onTap: () =>
                                context.push(RoutePaths.albumDetailFor(album.id)),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SmartAlbumTile extends StatelessWidget {
  const _SmartAlbumTile({
    required this.title,
    required this.countLabel,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  final String title;
  final String countLabel;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: backgroundColor,
      borderRadius: AppSpacing.borderRadiusLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusLg,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: iconColor, size: 22),
                  Text(countLabel, style: theme.textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(title, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
