import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../core/widgets/picora_motion.dart';
import '../../../data/models/photo_item.dart';

/// Pure white framed gallery card with soft sapphire shadow, Hero transition,
/// animated heart pop, and spring press feedback.
class PhotoMasonryCard extends StatelessWidget {
  const PhotoMasonryCard({
    super.key,
    required this.photo,
    required this.onTap,
    required this.onFavoriteTap,
    this.compact = false,
    this.heroTagPrefix = 'photo',
  });

  final PhotoItem photo;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool compact;
  final String? heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 14.0 : AppSpacing.cardRadius;

    final imageBlock = AspectRatio(
      aspectRatio: photo.aspectRatio.clamp(0.65, 1.55),
      child: ClipRRect(
        borderRadius: compact
            ? BorderRadius.circular(radius)
            : BorderRadius.vertical(top: Radius.circular(radius)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            heroTagPrefix != null
                ? Hero(
                    tag: '$heroTagPrefix-${photo.id}',
                    child: PhotoImage(photo: photo),
                  )
                : PhotoImage(photo: photo),
            if (photo.edits.isEdited)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.navyShadow.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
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
              top: 7,
              right: 7,
              child: Material(
                color: Colors.white.withValues(alpha: 0.90),
                shape: const CircleBorder(),
                elevation: 0,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onFavoriteTap();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(6.5),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        photo.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        key: ValueKey(photo.isFavorite),
                        size: compact ? 13.5 : 15.5,
                        color: photo.isFavorite
                            ? AppColors.royalBlue
                            : AppColors.lightInkSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return PressableScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: context.hairlineColor, width: 1),
          boxShadow: AppSpacing.cardShadow(context),
        ),
        child: compact
            ? imageBlock
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  imageBlock,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photo.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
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
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.accentSoftColor,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.pillRadius),
                              ),
                              child: Text(
                                photo.category,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.accentColor,
                                ),
                              ),
                            ),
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
}
