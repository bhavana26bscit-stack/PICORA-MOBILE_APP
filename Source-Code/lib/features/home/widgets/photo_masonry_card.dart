import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../data/models/photo_item.dart';

/// Gallery masonry card with Hero transition, favorite heart toggle, and subtle metadata.
class PhotoMasonryCard extends StatelessWidget {
  const PhotoMasonryCard({
    super.key,
    required this.photo,
    required this.onTap,
    required this.onFavoriteTap,
    this.compact = false,
  });

  final PhotoItem photo;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 14.0 : 18.0;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: photo.aspectRatio.clamp(0.68, 1.45),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'photo-${photo.id}',
                    child: PhotoImage(photo: photo),
                  ),
                  if (photo.edits.isEdited)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.48),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          photo.edits.presetId == 'original'
                              ? 'EDITED'
                              : photo.edits.presetId.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.36),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          onFavoriteTap();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(6.5),
                          child: Icon(
                            photo.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: compact ? 14 : 16,
                            color: photo.isFavorite
                                ? const Color(0xFFFF6B57)
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                photo.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      photo.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.inkMuted,
                          ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    photo.category,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: context.accentColor,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
