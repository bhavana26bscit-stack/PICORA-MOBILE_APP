import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/picora_controls.dart';
import '../../domain/entities/photo_item.dart';

/// Reusable non-scrollable photo grid embedded inside slivers or scroll views.
class PhotoGridSection extends StatelessWidget {
  const PhotoGridSection({
    required this.photos,
    required this.columns,
    required this.heroPrefix,
    required this.onTapPhoto,
    this.onToggleFavorite,
    this.showTitles = false,
    this.selectedIds,
    this.showSelectionOverlay = false,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    super.key,
  });

  final List<PhotoItem> photos;
  final int columns;
  final String heroPrefix;
  final ValueChanged<PhotoItem> onTapPhoto;
  final ValueChanged<PhotoItem>? onToggleFavorite;
  final bool showTitles;
  final Set<String>? selectedIds;
  final bool showSelectionOverlay;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final childAspectRatio = columns >= 4 ? 0.92 : (columns == 3 ? 0.84 : 0.78);

    return Padding(
      padding: padding,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: photos.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.xs + 2,
          crossAxisSpacing: AppSpacing.xs + 2,
          childAspectRatio: childAspectRatio,
        ),
        itemBuilder: (context, index) {
          final photo = photos[index];
          return PicoraPhotoTile(
            heroTag: '${heroPrefix}_${photo.id}',
            imagePath: photo.imagePath,
            isAsset: photo.isAsset,
            title: photo.title,
            isFavorite: photo.isFavorite,
            showTitle: showTitles && columns <= 3,
            selected: selectedIds?.contains(photo.id) ?? false,
            showSelectionOverlay: showSelectionOverlay,
            onTap: () => onTapPhoto(photo),
            onToggleFavorite: onToggleFavorite == null
                ? null
                : () => onToggleFavorite!(photo),
          );
        },
      ),
    );
  }
}
