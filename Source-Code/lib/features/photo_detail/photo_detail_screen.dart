import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/photo_image.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';

/// Full-screen swipeable Hero photo viewer with pinch-to-zoom, EXIF inspector,
/// album assignment, story editor, delete/undo, and one-tap Studio launch.
class PhotoDetailScreen extends StatefulWidget {
  const PhotoDetailScreen({
    super.key,
    required this.photoIds,
    required this.initialIndex,
  });

  final List<String> photoIds;
  final int initialIndex;

  @override
  State<PhotoDetailScreen> createState() => _PhotoDetailScreenState();
}

class _PhotoDetailScreenState extends State<PhotoDetailScreen> {
  late final PageController _pageController;
  late int _currentIndex;
  bool _chromeVisible = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.photoIds.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  PhotoItem? _currentPhoto(PicoraController ctrl) {
    if (widget.photoIds.isEmpty) return null;
    final safeIdx = _currentIndex.clamp(0, widget.photoIds.length - 1);
    return ctrl.photoById(widget.photoIds[safeIdx]);
  }

  Future<void> _showInfoSheet(BuildContext context, PhotoItem photo) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 6, 24, 34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    photo.title,
                    style: AppTypography.editorialHeadline(ctx.inkPrimary),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _showEditDetailsSheet(context, photo);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 15, color: ctx.accentColor),
                const SizedBox(width: 4),
                Text(
                  photo.location,
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const Spacer(),
                Text(
                  Formatters.shortDate(photo.capturedAt),
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
            if (photo.caption.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                photo.caption,
                style: Theme.of(ctx).textTheme.bodyLarge,
              ),
            ],
            if (photo.tags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: photo.tags
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: ctx.surfaceMutedColor,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: ctx.hairlineColor),
                        ),
                        child: Text(
                          '#$tag',
                          style: Theme.of(ctx).textTheme.labelSmall,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ctx.surfaceMutedColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ctx.hairlineColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.camera_outlined,
                          size: 16, color: ctx.inkSecondary),
                      const SizedBox(width: 8),
                      Text(
                        photo.exif.camera,
                        style: Theme.of(ctx).textTheme.titleSmall,
                      ),
                      const Spacer(),
                      if (photo.exif.filmStock != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: ctx.accentSoftColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            photo.exif.filmStock!,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: ctx.accentColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    photo.exif.lens,
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ExifStat(label: 'FOCAL', value: photo.exif.focalLength),
                      _ExifStat(label: 'APERTURE', value: photo.exif.aperture),
                      _ExifStat(label: 'SHUTTER', value: photo.exif.shutter),
                      _ExifStat(label: 'ISO', value: photo.exif.iso),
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

  Future<void> _showEditDetailsSheet(
      BuildContext context, PhotoItem photo) async {
    final titleCtrl = TextEditingController(text: photo.title);
    final captionCtrl = TextEditingController(text: photo.caption);
    final locCtrl = TextEditingController(text: photo.location);
    String category = photo.category;
    final selectedTags = Set<String>.from(photo.tags);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final inset = MediaQuery.viewInsetsOf(ctx).bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 4, 24, inset + 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Story & Notes',
                  style: AppTypography.editorialHeadline(ctx.inkPrimary),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locCtrl,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: captionCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Journal note'),
                ),
                const SizedBox(height: 14),
                Text('Category', style: Theme.of(ctx).textTheme.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: AppConstants.photoCategories
                      .where((c) => c != 'All')
                      .map(
                        (cat) => ChoiceChip(
                          label: Text(cat),
                          selected: category == cat,
                          showCheckmark: false,
                          onSelected: (_) => setSheetState(() => category = cat),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 14),
                Text('Mood tags', style: Theme.of(ctx).textTheme.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: AppConstants.moodTags.map((tag) {
                    final active = selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: active,
                      showCheckmark: false,
                      onSelected: (_) => setSheetState(() {
                        if (active) {
                          selectedTags.remove(tag);
                        } else {
                          selectedTags.add(tag);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      context.read<PicoraController>().updatePhotoDetails(
                            photoId: photo.id,
                            title: titleCtrl.text,
                            caption: captionCtrl.text,
                            location: locCtrl.text,
                            category: category,
                            tags: selectedTags.toList(),
                          );
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAlbumsSheet(BuildContext context, PhotoItem photo) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Consumer<PicoraController>(
        builder: (ctx, ctrl, child) {
          final live = ctrl.photoById(photo.id) ?? photo;
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add to Collection',
                  style: AppTypography.editorialHeadline(ctx.inkPrimary),
                ),
                const SizedBox(height: 14),
                ...ctrl.albums.map((album) {
                  final inAlbum = live.albumIds.contains(album.id);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Color(album.accentHex),
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(album.title),
                    subtitle: Text(
                      '${ctrl.photosInAlbum(album.id).length} frames',
                    ),
                    trailing: Checkbox(
                      value: inAlbum,
                      onChanged: (_) => ctrl.togglePhotoInAlbum(live.id, album.id),
                    ),
                    onTap: () => ctrl.togglePhotoInAlbum(live.id, album.id),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  void _deleteWithUndo(BuildContext context, PicoraController ctrl, PhotoItem photo) {
    ctrl.moveToTrash(photo.id);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Moved "${photo.title}" to Recently Deleted'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppColors.royalBlueLight,
          onPressed: () => ctrl.restoreFromTrash(photo.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final active = _currentPhoto(ctrl);
    if (active == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text('Frame unavailable', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => setState(() => _chromeVisible = !_chromeVisible),
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.photoIds.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (context, index) {
                final item = ctrl.photoById(widget.photoIds[index]);
                if (item == null) return const SizedBox.shrink();
                return InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 3.5,
                  child: Center(
                    child: Hero(
                      tag: 'photo-${item.id}',
                      child: AspectRatio(
                        aspectRatio: item.aspectRatio.clamp(0.65, 1.55),
                        child: PhotoImage(photo: item, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Top chrome
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            top: _chromeVisible ? 0 : -110,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_chromeVisible,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.72),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                active.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${_currentIndex + 1} of ${widget.photoIds.length} · ${active.location}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit story',
                          icon: const Icon(Icons.info_outline_rounded,
                              color: Colors.white),
                          onPressed: () => _showInfoSheet(context, active),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_horiz_rounded,
                              color: Colors.white),
                          onSelected: (v) {
                            if (v == 'edit_info') {
                              _showEditDetailsSheet(context, active);
                            } else if (v == 'albums') {
                              _showAlbumsSheet(context, active);
                            } else if (v == 'delete') {
                              _deleteWithUndo(context, ctrl, active);
                            }
                          },
                          itemBuilder: (ctx) => const [
                            PopupMenuItem(
                              value: 'edit_info',
                              child: Text('Edit title & notes'),
                            ),
                            PopupMenuItem(
                              value: 'albums',
                              child: Text('Add to collection'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Move to trash'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Bottom action bar
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            bottom: _chromeVisible ? 0 : -140,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_chromeVisible,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.85),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          active.exif.shortSummary,
                          style: AppTypography.exifMono(
                            Colors.white.withValues(alpha: 0.72),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ViewerAction(
                              icon: active.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              label: 'Favorite',
                              color: active.isFavorite
                                  ? AppColors.royalBlueLight
                                  : Colors.white,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                ctrl.toggleFavorite(active.id);
                              },
                            ),
                            _ViewerAction(
                              icon: Icons.tune_rounded,
                              label: 'Studio',
                              onTap: () => AppRouter.openStudio(context, active.id),
                            ),
                            _ViewerAction(
                              icon: Icons.collections_bookmark_outlined,
                              label: 'Album',
                              onTap: () => _showAlbumsSheet(context, active),
                            ),
                            _ViewerAction(
                              icon: Icons.description_outlined,
                              label: 'Details',
                              onTap: () => _showInfoSheet(context, active),
                            ),
                            _ViewerAction(
                              icon: Icons.share_outlined,
                              label: 'Export',
                              onTap: () {
                                HapticFeedback.lightImpact();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Prepared high-res export for "${active.title}"',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerAction extends StatelessWidget {
  const _ViewerAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExifStat extends StatelessWidget {
  const _ExifStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
            color: context.inkMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.exifMono(context.inkPrimary, fontSize: 12),
        ),
      ],
    );
  }
}
