import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/picora_motion.dart';
import '../../data/models/photo_item.dart';
import '../../state/picora_controller.dart';

/// Rich curated travel & photography metadata derived per destination.
class PlaceMetadata {
  const PlaceMetadata({
    required this.rating,
    required this.reviews,
    required this.bestTime,
    required this.idealStay,
    required this.lightWindow,
    required this.vibe,
    required this.highlights,
    required this.photoTip,
    required this.coordinates,
  });

  final double rating;
  final String reviews;
  final String bestTime;
  final String idealStay;
  final String lightWindow;
  final String vibe;
  final List<String> highlights;
  final String photoTip;
  final String coordinates;

  static PlaceMetadata forPhoto(PhotoItem photo) {
    final loc = photo.location.toLowerCase();
    if (loc.contains('santorini') || loc.contains('oia')) {
      return const PlaceMetadata(
        rating: 4.9,
        reviews: '4.6k',
        bestTime: 'May – Oct',
        idealStay: '3 days',
        lightWindow: '07:15 AM',
        vibe: 'Aegean Icon',
        highlights: [
          'Cobalt domes & whitewashed walls',
          'Panoramic caldera cliff paths',
          'Calm dawn light before crowds',
          'Historic bell towers overlooking sea',
        ],
        photoTip:
            'Visit before 7:30 AM with a 28mm lens for serene blue-and-white contrast and clean highlights across the domed rooftops.',
        coordinates: '36.4618° N, 25.3753° E',
      );
    }
    if (loc.contains('dolomites') || loc.contains('seceda')) {
      return const PlaceMetadata(
        rating: 4.9,
        reviews: '2.8k',
        bestTime: 'Jun – Sep',
        idealStay: '4 days',
        lightWindow: '06:45 AM',
        vibe: 'Alpine Ridge',
        highlights: [
          'Dramatic Seceda limestone spires',
          'High-altitude wildflower meadows',
          'Sweeping Val Gardena cableway views',
          'Crisp summer mountain visibility',
        ],
        photoTip:
            'Frame wildflowers in the immediate foreground at f/5.6 to lead the eye cleanly up the green ridgeline to the peaks.',
        coordinates: '46.6004° N, 11.7241° E',
      );
    }
    if (loc.contains('positano') || loc.contains('amalfi')) {
      return const PlaceMetadata(
        rating: 4.9,
        reviews: '3.9k',
        bestTime: 'Apr – Oct',
        idealStay: '3 days',
        lightWindow: '06:20 Sunrise',
        vibe: 'Coastal Gold',
        highlights: [
          'Vertical cliffside village terraces',
          'Tyrrhenian sea sunrise rays',
          'Lemon groves & stone stairways',
          'Panoramic coastal overlook decks',
        ],
        photoTip:
            'Shoot straight into the rising sun at f/11 from an upper terrace to render crisp starburst rays over the Amalfi cove.',
        coordinates: '40.6281° N, 14.4850° E',
      );
    }
    if (loc.contains('paris') || loc.contains('seine')) {
      return const PlaceMetadata(
        rating: 4.8,
        reviews: '5.1k',
        bestTime: 'Sep – Nov',
        idealStay: '4 days',
        lightWindow: '16:30 Soft',
        vibe: 'Classic City',
        highlights: [
          'Historic stone Seine bridges',
          'Haussmann riverside facades',
          'Golden autumn plane trees',
          'Distant Eiffel Tower skyline',
        ],
        photoTip:
            'Position yourself along the lower quay wall to balance reflective river water in the foreground against the bridge and tower.',
        coordinates: '48.8566° N, 2.3522° E',
      );
    }
    if (loc.contains('nazar')) {
      return const PlaceMetadata(
        rating: 4.9,
        reviews: '1.4k',
        bestTime: 'May – Oct',
        idealStay: '2 days',
        lightWindow: '19:15 Dusk',
        vibe: 'Coastal Calm',
        highlights: [
          'Dramatic Atlantic sea cliffs',
          'North Beach golden overlook',
          'Historic lighthouse promenade',
          'Fresh harbor seafood',
        ],
        photoTip:
            'Arrive 40 minutes before sunset with a 35mm lens and shoot slightly north to catch warm amber reflection on the limestone cliff face.',
        coordinates: '39.6012° N, 9.0706° W',
      );
    }
    if (loc.contains('marrakech')) {
      return const PlaceMetadata(
        rating: 4.8,
        reviews: '2.1k',
        bestTime: 'Mar – May',
        idealStay: '3 days',
        lightWindow: '10:30 AM',
        vibe: 'Architectural',
        highlights: [
          'Warm terracotta courtyard arches',
          'Crisp geometric midday shadows',
          'Quiet riad rooftops',
          'Handmade limewash plasterwork',
        ],
        photoTip:
            'Stop down to f/8 when strong sunlight slices across plaster arches to keep crisp shadow edges and subtle surface grain.',
        coordinates: '31.6295° N, 7.9811° W',
      );
    }
    if (loc.contains('kyoto') || loc.contains('gion')) {
      return const PlaceMetadata(
        rating: 4.9,
        reviews: '3.2k',
        bestTime: 'Oct – Nov',
        idealStay: '4 days',
        lightWindow: 'Blue Hour',
        vibe: 'Poetic Night',
        highlights: [
          'Wet basalt cobblestone alleys',
          'Warm glowing paper lanterns',
          'Historic cedar machiya facades',
          'Serene post-rain reflections',
        ],
        photoTip:
            'Step out immediately after evening rain stops — dark cobblestones act as mirrors for warm lantern glow against cool blue-hour sky.',
        coordinates: '35.0037° N, 135.7785° E',
      );
    }
    if (loc.contains('alfama')) {
      return const PlaceMetadata(
        rating: 4.8,
        reviews: '1.9k',
        bestTime: 'Apr – Sep',
        idealStay: '3 days',
        lightWindow: '18:00 Gold',
        vibe: 'Golden Street',
        highlights: [
          'Ochre & terracotta facades',
          'Long afternoon cyclist shadows',
          'Tile-clad hill stairways',
          'Scenic Tagus River miradouros',
        ],
        photoTip:
            'Use a 50mm lens positioned low along the lane to compress sunlit ochre buildings and emphasize long diagonal shadows.',
        coordinates: '38.7117° N, 9.1303° W',
      );
    }
    if (loc.contains('copenhagen')) {
      return const PlaceMetadata(
        rating: 4.7,
        reviews: '980',
        bestTime: 'May – Aug',
        idealStay: '2 days',
        lightWindow: '08:30 Soft',
        vibe: 'Nordic Minimal',
        highlights: [
          'Soft diffused overcast light',
          'Handcrafted glass & ceramics',
          'Quiet courtyard cafés',
          'Pale oak & plaster interiors',
        ],
        photoTip:
            'Place botanical stems beside a north-facing window on cloudy mornings for delicate tonal falloff with zero harsh glare.',
        coordinates: '55.6761° N, 12.5683° E',
      );
    }
    return PlaceMetadata(
      rating: 4.7,
      reviews: '840',
      bestTime: 'Year-round',
      idealStay: '2 days',
      lightWindow: 'Golden Hour',
      vibe: photo.category,
      highlights: [
        'Curated editorial backdrop',
        'Balanced natural light',
        'Quiet creative atmosphere',
        'Ideal for 35mm framing',
      ],
      photoTip:
          'Observe how directional light shifts across the scene during the first and last hour of daylight for rich natural contrast.',
      coordinates: '38.7223° N, 9.1393° W',
    );
  }
}

/// Full destination & place detail screen with parallax photo hero, quick info
/// tiles, highlights, photography tip, camera EXIF card, and related places.
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.photoId});

  final String photoId;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<PicoraController>();
    final photo = ctrl.photoById(photoId);
    if (photo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Destination')),
        body: const Center(child: Text('Place not found')),
      );
    }

    final meta = PlaceMetadata.forPhoto(photo);
    final related = ctrl.activePhotos
        .where((p) => p.id != photo.id)
        .take(4)
        .toList();

    return Scaffold(
      backgroundColor: context.canvasColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Parallax hero photo app bar
          SliverAppBar(
            expandedHeight: 330,
            pinned: true,
            backgroundColor: context.surfaceColor,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _CircleAction(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _CircleAction(
                  icon: Icons.share_outlined,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Prepared destination card for "${photo.title}"'),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _CircleAction(
                  icon: photo.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: photo.isFavorite ? AppColors.royalBlue : AppColors.lightInk,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ctrl.toggleFavorite(photo.id);
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'place-${photo.id}',
                    child: PhotoImage(photo: photo),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.navyShadow.withValues(alpha: 0.25),
                          Colors.transparent,
                          AppColors.navyShadow.withValues(alpha: 0.65),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 18,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.royalBlue.withValues(alpha: 0.92),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.pillRadius),
                          ),
                          child: Text(
                            photo.category.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.pillRadius),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: AppColors.amber,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${meta.rating} (${meta.reviews})',
                                style: const TextStyle(
                                  color: AppColors.lightInk,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Details body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.lg,
                AppSpacing.pageGutter,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeSlideIn(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photo.title,
                          style: AppTypography.editorialDisplay(context.inkPrimary)
                              .copyWith(fontSize: 28),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: context.accentColor,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                photo.location,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: context.inkPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          meta.coordinates,
                          style: AppTypography.exifMono(
                            context.inkMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Quick info tiles grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 2.35,
                    children: [
                      _InfoTile(
                        icon: Icons.calendar_today_outlined,
                        label: context.tr.bestTime,
                        value: meta.bestTime,
                      ),
                      _InfoTile(
                        icon: Icons.schedule_rounded,
                        label: context.tr.idealStay,
                        value: meta.idealStay,
                      ),
                      _InfoTile(
                        icon: Icons.wb_twilight_rounded,
                        label: context.tr.lightWindow,
                        value: meta.lightWindow,
                      ),
                      _InfoTile(
                        icon: Icons.auto_awesome_outlined,
                        label: context.tr.atmosphere,
                        value: meta.vibe,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // About section
                  Text(
                    context.tr.aboutThisPlace,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    photo.caption,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Highlights
                  Text(
                    context.tr.highlights,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: meta.highlights
                        .map(
                          (item) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: context.surfaceColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: context.hairlineColor),
                              boxShadow: AppSpacing.cardShadow(context),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 15,
                                  color: context.accentColor,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    item,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: context.inkPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Photography Tip & Camera EXIF card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: context.hairlineColor),
                      boxShadow: AppSpacing.cardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: context.accentSoftColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.camera_outlined,
                                size: 18,
                                color: context.accentColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr.photoTipAndGear,
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${photo.exif.camera} · ${photo.exif.lens}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          meta.photoTip,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: context.surfaceMutedColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                _GearChip('FOCAL', photo.exif.focalLength),
                                _GearChip('APERTURE', photo.exif.aperture),
                                _GearChip('SHUTTER', photo.exif.shutter),
                                _GearChip('ISO', photo.exif.iso),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => AppRouter.openPhotoDetail(
                            context,
                            photoIds: [photo.id],
                            initialIndex: 0,
                          ),
                          icon: const Icon(Icons.fullscreen_rounded, size: 19),
                          label: Text(context.tr.fullPhoto),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.pillRadius),
                            boxShadow: AppSpacing.accentGlow(alpha: 0.25),
                          ),
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                            ),
                            onPressed: () => AppRouter.openStudio(context, photo.id),
                            icon: const Icon(Icons.tune_rounded, size: 18),
                            label: Text(context.tr.editStudio),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (related.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      context.tr.morePlacesToExplore,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 148,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: related.length,
                        separatorBuilder: (ctx, i) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (context, idx) {
                          final item = related[idx];
                          return SizedBox(
                            width: 146,
                            child: PressableScale(
                              onTap: () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      PlaceDetailScreen(photoId: item.id),
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: context.surfaceColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: context.hairlineColor),
                                  boxShadow: AppSpacing.cardShadow(context),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(16),
                                        ),
                                        child: PhotoImage(photo: item),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(9),
                                      child: Text(
                                        item.location.split(',').first.trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(fontSize: 12.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.lightInk,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 19, color: iconColor),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.hairlineColor),
        boxShadow: AppSpacing.cardShadow(context),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: context.accentSoftColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: context.accentColor),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: context.inkMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GearChip extends StatelessWidget {
  const _GearChip(this.label, this.value);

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
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: context.inkMuted,
          ),
        ),
        Text(
          value,
          style: AppTypography.exifMono(context.inkPrimary, fontSize: 11),
        ),
      ],
    );
  }
}
