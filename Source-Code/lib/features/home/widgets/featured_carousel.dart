import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../core/widgets/picora_motion.dart';
import '../../../data/models/photo_item.dart';

/// Featured Destinations swipeable showcase with real photography,
/// rating pill, sapphire category badge, and smooth focused scaling.
class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({
    super.key,
    required this.photos,
    required this.onPhotoTap,
    this.onFavoriteTap,
  });

  final List<PhotoItem> photos;
  final void Function(int index) onPhotoTap;
  final void Function(PhotoItem photo)? onFavoriteTap;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final _pageController = PageController(viewportFraction: 0.87);
  int _activeIndex = 0;

  static const _ratings = ['4.9', '4.8', '4.9', '4.7', '4.8'];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.photos.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 244,
          child: PageView.builder(
            controller: _pageController,
            padEnds: false,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _activeIndex = i),
            itemBuilder: (context, index) {
              final photo = widget.photos[index];
              final isFocused = index == _activeIndex;
              final rating = _ratings[index % _ratings.length];
              return AnimatedPadding(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.only(
                  left: index == 0 ? AppSpacing.pageGutter : 6,
                  right: index == widget.photos.length - 1
                      ? AppSpacing.pageGutter
                      : 6,
                  top: isFocused ? 0 : 8,
                  bottom: isFocused ? 0 : 8,
                ),
                child: PressableScale(
                  scaleFactor: 0.98,
                  onTap: () => widget.onPhotoTap(index),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.featureRadius),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.featureRadius),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: 'featured-${photo.id}',
                            child: PhotoImage(photo: photo),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.navyShadow.withValues(alpha: 0.16),
                                  Colors.transparent,
                                  AppColors.navyShadow.withValues(alpha: 0.82),
                                ],
                                stops: const [0.0, 0.38, 1.0],
                              ),
                            ),
                          ),
                          // Top badges: category + rating
                          Positioned(
                            top: 14,
                            left: 14,
                            right: 14,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.royalBlue
                                          .withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.pillRadius,
                                      ),
                                    ),
                                    child: Text(
                                      photo.category.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.9,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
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
                                        size: 13.5,
                                        color: AppColors.amber,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        rating,
                                        style: const TextStyle(
                                          color: AppColors.lightInk,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (widget.onFavoriteTap != null) ...[
                                  const SizedBox(width: 8),
                                  Material(
                                    color: Colors.white.withValues(alpha: 0.94),
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        widget.onFavoriteTap!(photo);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.5),
                                        child: PicoraAnimatedIconToggle(
                                          active: photo.isFavorite,
                                          activeIcon: Icons.bookmark_rounded,
                                          inactiveIcon:
                                              Icons.bookmark_border_rounded,
                                          size: 16,
                                          activeColor: AppColors.royalBlue,
                                          inactiveColor:
                                              AppColors.lightInkSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Bottom destination info
                          Positioned(
                            left: 18,
                            right: 18,
                            bottom: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  photo.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.editorialHeadline(
                                    Colors.white,
                                  ).copyWith(fontSize: 22),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_rounded,
                                      size: 14,
                                      color: Colors.white.withValues(alpha: 0.9),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        photo.location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.90),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.20),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 16,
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
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageGutter),
          child: Row(
            children: List.generate(widget.photos.length, (i) {
              final active = i == _activeIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.only(right: 6),
                width: active ? 22 : 6,
                height: 5,
                decoration: BoxDecoration(
                  color: active ? context.accentColor : context.hairlineColor,
                  borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
