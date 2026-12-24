import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/picora_image.dart';
import '../../../gallery/domain/entities/photo_item.dart';
import '../../domain/entities/album.dart';

/// Editorial album card showing cover artwork (or empty placeholder), name, and count.
class AlbumCard extends StatelessWidget {
  const AlbumCard({
    required this.album,
    required this.photos,
    required this.onTap,
    super.key,
  });

  final Album album;
  final List<PhotoItem> photos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: photos.isEmpty
                  ? Container(
                      width: double.infinity,
                      color: colors.surfaceContainer,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.photo_album_outlined,
                        size: 34,
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  : _AlbumCoverPreview(photos: photos),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    photos.length == 1
                        ? '1 photo'
                        : '${photos.length} photos',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumCoverPreview extends StatelessWidget {
  const _AlbumCoverPreview({required this.photos});

  final List<PhotoItem> photos;

  @override
  Widget build(BuildContext context) {
    if (photos.length == 1) {
      return SizedBox.expand(
        child: PicoraImage(
          path: photos.first.imagePath,
          isAsset: photos.first.isAsset,
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: PicoraImage(
            path: photos[0].imagePath,
            isAsset: photos[0].isAsset,
            height: double.infinity,
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          child: photos.length == 2
              ? PicoraImage(
                  path: photos[1].imagePath,
                  isAsset: photos[1].isAsset,
                  height: double.infinity,
                )
              : Column(
                  children: [
                    Expanded(
                      child: PicoraImage(
                        path: photos[1].imagePath,
                        isAsset: photos[1].isAsset,
                        width: double.infinity,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Expanded(
                      child: PicoraImage(
                        path: photos[2].imagePath,
                        isAsset: photos[2].isAsset,
                        width: double.infinity,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
