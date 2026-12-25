import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../core/widgets/picora_motion.dart';
import '../../../data/models/photo_item.dart';

/// Elevated editorial showcase carousel with smooth active scale & sapphire indicators.
class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({
    super.key,
    required this.photos,
    required this.onPhotoTap,
  });

  final List<PhotoItem> photos;
  final void Function(int index) onPhotoTap;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final _pageController = PageController(viewportFraction: 0.88);
  int _activeIndex = 0;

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
          height: 230,
          child: PageView.builder(
            controller: _pageController,
            padEnds: false,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _activeIndex = i),
            itemBuilder: (context, index) {
              final photo = widget.photos[index];
              final isFocused = index == _activeIndex;
              return AnimatedPadding(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.only(
                  left: index == 0 ? AppSpacing.pageGutter : 6,
                  right: index == widget.photos.length - 1 ? AppSpacing.pageGutter : 6,
                  top: isFocused ? 0 : 8,
                  bottom: isFocused ? 0 : 8,
                ),
                child: PressableScale(
                  scaleFactor: 0.98,
                  onTap: () => widget.onPhotoTap(index),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.featureRadius),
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
                                  AppColors.navyShadow.withValues(alpha: 0.14),
                                  Colors.transparent,
                                  AppColors.navyShadow.withValues(alpha: 0.78),
                                ],
                                stops: const [0.0, 0.42, 1.0],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.royalBlue.withValues(alpha: 0.90),
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.pillRadius),
                              ),
                              child: Text(
                                'FEATURED · ${photo.category.toUpperCase()}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ),
                          ),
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
                                  style: AppTypography.editorialHeadline(Colors.white)
                                      .copyWith(fontSize: 21),
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 13.5,
                                      color: Colors.white.withValues(alpha: 0.88),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        photo.location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.88),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    if (photo.exif.filmStock != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.pillRadius,
                                          ),
                                        ),
                                        child: Text(
                                          photo.exif.filmStock!,
                                          style: AppTypography.exifMono(
                                            Colors.white,
                                            fontSize: 9.5,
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
