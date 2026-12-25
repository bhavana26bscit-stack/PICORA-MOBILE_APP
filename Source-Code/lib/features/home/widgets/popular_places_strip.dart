import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../core/widgets/picora_motion.dart';
import '../../../data/models/photo_item.dart';

/// Horizontal strip of elevated white Popular Places cards with real photography,
/// location pins, rating badges, and animated favorite toggles.
class PopularPlacesStrip extends StatelessWidget {
  const PopularPlacesStrip({
    super.key,
    required this.photos,
    required this.onPhotoTap,
    required this.onFavoriteTap,
  });

  final List<PhotoItem> photos;
  final void Function(int index) onPhotoTap;
  final void Function(PhotoItem photo) onFavoriteTap;

  static const _ratings = ['4.9', '4.8', '4.9', '4.7', '4.8', '4.6'];
  static const _savedCounts = ['2.4k', '1.8k', '3.1k', '1.2k', '2.0k', '980'];

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 222,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageGutter),
        itemCount: photos.length,
        separatorBuilder: (ctx, i) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final photo = photos[index];
          final rating = _ratings[index % _ratings.length];
          final saves = _savedCounts[index % _savedCounts.length];
          final city = photo.location.split(',').first.trim();

          return SizedBox(
            width: 192,
            child: PressableScale(
              onTap: () => onPhotoTap(index),
              child: Container(
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: context.hairlineColor),
                  boxShadow: AppSpacing.cardShadow(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Real photo thumbnail
                    SizedBox(
                      height: 132,
                      width: double.infinity,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppSpacing.cardRadius),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            PhotoImage(photo: photo),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.pillRadius,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 12,
                                      color: AppColors.amber,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      rating,
                                      style: const TextStyle(
                                        color: AppColors.lightInk,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Material(
                                color: Colors.white.withValues(alpha: 0.92),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    onFavoriteTap(photo);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Icon(
                                      photo.isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      size: 14.5,
                                      color: photo.isFavorite
                                          ? AppColors.royalBlue
                                          : AppColors.lightInkSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Details
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              city.isEmpty ? photo.title : city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: context.accentColor,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    photo.location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: context.inkMuted),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.accentSoftColor,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.pillRadius,
                                      ),
                                    ),
                                    child: Text(
                                      photo.category,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: context.accentColor,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  saves,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: context.inkMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
