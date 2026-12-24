import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../../../core/widgets/picora_image.dart';
import '../../domain/entities/photo_item.dart';
import '../controllers/gallery_controller.dart';
import '../widgets/album_assign_sheet.dart';
import '../widgets/photo_metadata_sheet.dart';
import '../widgets/tag_editor_sheet.dart';

/// Full-screen interactive photo viewer with swipe paging, zoom, and metadata sheets.
class PhotoViewerScreen extends ConsumerStatefulWidget {
  const PhotoViewerScreen({
    required this.initialPhotoId,
    this.photoIds,
    this.heroPrefix = 'gallery',
    super.key,
  });

  final String initialPhotoId;
  final List<String>? photoIds;
  final String heroPrefix;

  @override
  ConsumerState<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends ConsumerState<PhotoViewerScreen> {
  PageController? _pageController;
  int _currentIndex = 0;
  bool _showChrome = true;
  bool _initialized = false;

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  List<PhotoItem> _resolvePhotos(List<PhotoItem> all) {
    final ids = widget.photoIds;
    if (ids == null || ids.isEmpty) return all;
    final byId = {for (final p in all) p.id: p};
    return ids.map((id) => byId[id]).whereType<PhotoItem>().toList();
  }

  void _ensurePageController(List<PhotoItem> photos) {
    if (_initialized || photos.isEmpty) return;
    final startIndex =
        photos.indexWhere((p) => p.id == widget.initialPhotoId).clamp(0, photos.length - 1);
    _currentIndex = startIndex;
    _pageController = PageController(initialPage: startIndex);
    _initialized = true;
  }

  Future<void> _confirmDelete(PhotoItem photo, int remainingCount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deletePhotoTitle),
        content: const Text(AppStrings.deletePhotoMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final result =
        await ref.read(galleryControllerProvider.notifier).deletePhoto(photo.id);
    if (!mounted) return;

    result.fold(
      onSuccess: (_) {
        showPicoraSnackBar(
          context,
          AppStrings.photoRemoved,
          actionLabel: AppStrings.undo,
          onAction: () =>
              ref.read(galleryControllerProvider.notifier).restorePhoto(photo),
        );
        if (remainingCount <= 1) {
          context.pop();
        } else if (_currentIndex >= remainingCount - 1) {
          _currentIndex = remainingCount - 2;
        }
      },
      onFailure: (failure) => showPicoraSnackBar(context, failure.message),
    );
  }

  void _openSheet(Widget child) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final allPhotos = ref.watch(galleryControllerProvider).asData?.value ?? const [];
    final photos = _resolvePhotos(allPhotos);

    if (photos.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.viewerBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text(
            'Photo unavailable',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    _ensurePageController(photos);
    final safeIndex = _currentIndex.clamp(0, photos.length - 1);
    final activePhoto = photos[safeIndex];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.viewerBackground,
        body: Stack(
          children: [
            GestureDetector(
              onTap: () => setState(() => _showChrome = !_showChrome),
              child: PageView.builder(
                controller: _pageController,
                itemCount: photos.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  final photo = photos[index];
                  return InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: Center(
                      child: Hero(
                        tag: '${widget.heroPrefix}_${photo.id}',
                        child: PicoraImage(
                          path: photo.imagePath,
                          isAsset: photo.isAsset,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Top bar overlay
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              top: _showChrome ? 0 : -110,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xC8000000), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => context.pop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                activePhoto.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                activePhoto.location.isEmpty
                                    ? DateFormatter.fullDate(
                                        activePhoto.capturedAt,
                                      )
                                    : '${activePhoto.location} • ${DateFormatter.shortDate(activePhoto.capturedAt)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: activePhoto.isFavorite
                              ? 'Remove favorite'
                              : 'Add to favorites',
                          onPressed: () => ref
                              .read(galleryControllerProvider.notifier)
                              .toggleFavorite(activePhoto.id),
                          icon: Icon(
                            activePhoto.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: activePhoto.isFavorite
                                ? AppColors.favorite
                                : Colors.white,
                          ),
                        ),
                        IconButton(
                          tooltip: AppStrings.actionDelete,
                          onPressed: () =>
                              _confirmDelete(activePhoto, photos.length),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom action overlay
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              bottom: _showChrome ? 0 : -140,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xD8000000), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (activePhoto.tags.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: SizedBox(
                              height: 28,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: activePhoto.tags.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 6),
                                itemBuilder: (context, index) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(AppSpacing.radiusPill),
                                    ),
                                  ),
                                  child: Text(
                                    '#${activePhoto.tags[index]}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ViewerAction(
                              icon: Icons.collections_bookmark_outlined,
                              label: AppStrings.actionAlbums,
                              onTap: () => _openSheet(
                                AlbumAssignSheet(photo: activePhoto),
                              ),
                            ),
                            _ViewerAction(
                              icon: Icons.local_offer_outlined,
                              label: AppStrings.actionTags,
                              onTap: () => _openSheet(
                                TagEditorSheet(photo: activePhoto),
                              ),
                            ),
                            _ViewerAction(
                              icon: Icons.info_outline_rounded,
                              label: AppStrings.actionDetails,
                              onTap: () => _openSheet(
                                PhotoMetadataSheet(photo: activePhoto),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${safeIndex + 1} of ${photos.length}',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewerAction extends StatelessWidget {
  const _ViewerAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
