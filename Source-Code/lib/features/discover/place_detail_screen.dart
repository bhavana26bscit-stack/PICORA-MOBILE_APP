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

/// Rich curated educational heritage metadata derived per cultural photograph.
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
    this.traditions = '',
  });

  /// Archival significance score (educational curation index).
  final double rating;
  /// Study archive reference count.
  final String reviews;
  /// Origin region / state.
  final String bestTime;
  /// Historical period / era.
  final String idealStay;
  /// Cultural tradition / school.
  final String lightWindow;
  /// Heritage classification.
  final String vibe;
  /// Key cultural & architectural highlights.
  final List<String> highlights;
  /// Cultural significance & enduring legacy.
  final String photoTip;
  /// Archive / source note.
  final String coordinates;
  /// Living traditions & practices.
  final String traditions;

  static PlaceMetadata forPhoto(PhotoItem photo) {
    switch (photo.id) {
      case 'ch-bharatanatyam':
        return const PlaceMetadata(
          rating: 5.0,
          reviews: 'Classical',
          bestTime: 'Tamil Nadu',
          idealStay: '1st–2nd c. BCE',
          lightWindow: 'Natya Shastra',
          vibe: 'Temple Dance',
          highlights: [
            'Codified in the ancient Natya Shastra',
            'Combines Nritta, Nritya, and Abhinaya',
            'Intricate mudras (hand gesture vocabulary)',
            'Performed to Carnatic music and mridangam',
          ],
          traditions:
              'Students train for years under the guru-shishya tradition before presenting their solo debut (Arangetram), wearing handwoven silk costumes, ankle bells (salangai), and temple jewelry.',
          photoTip:
              'Bharatanatyam preserved centuries of Tamil poetry, mythology, and sacred geometry through movement. Recognized worldwide, it remains one of the oldest living classical dance traditions.',
          coordinates: 'Wikimedia Commons · Archival Plate',
        );
      case 'ch-brihadeeswarar':
        return const PlaceMetadata(
          rating: 5.0,
          reviews: 'UNESCO',
          bestTime: 'Thanjavur',
          idealStay: '1010 CE',
          lightWindow: 'Dravidian',
          vibe: 'Chola Temple',
          highlights: [
            '66-meter Vimana carved from interlocking granite',
            '80-ton monolithic cupola raised without mortar',
            'UNESCO Great Living Chola Temples site',
            'Walls inscribed with Chola administrative records',
          ],
          traditions:
              'Daily Agamic temple rituals, classical music recitals, and Maha Shivaratri lamp illuminations continue unbroken more than a millennium after the temple’s consecration.',
          photoTip:
              'Built under Rajaraja Chola I, the temple served as the cultural, artistic, and civic heart of the Chola empire — uniting architecture, bronze sculpture, painting, and dance under one granite roof.',
          coordinates: 'UNESCO World Heritage · Thanjavur, TN',
        );
      case 'ch-nataraja':
        return const PlaceMetadata(
          rating: 5.0,
          reviews: 'Museum',
          bestTime: 'Tamil Nadu',
          idealStay: '10th–11th c. CE',
          lightWindow: 'Lost-Wax Bronze',
          vibe: 'Chola Icon',
          highlights: [
            'Cast via cire-perdue (lost-wax) solid bronze',
            'Ring of flames (prabhamandala) symbolizes the cosmos',
            'Damaru drum signifies creation; fire signifies renewal',
            'Preserved in major global art museum collections',
          ],
          traditions:
              'Master bronze artisans (Sthapatis) in Swamimalai still cast sacred Chola-style icons using beeswax, alluvial Cauvery clay, and hereditary mathematical proportions (Shilpa Shastras).',
          photoTip:
              'Widely admired as one of humanity’s finest sculptural syntheses of movement and philosophy, Nataraja fuses spiritual symbolism with extraordinary metallurgical precision.',
          coordinates: 'LACMA Archive · Chola Dynasty Bronze',
        );
      case 'ch-taj-mahal':
        return const PlaceMetadata(
          rating: 5.0,
          reviews: 'UNESCO',
          bestTime: 'Agra, UP',
          idealStay: '1631–1648 CE',
          lightWindow: 'Mughal Classic',
          vibe: 'Marble Monument',
          highlights: [
            'Makrana white marble with semi-precious pietra dura',
            'Perfect four-part Charbagh symmetrical garden plan',
            'Optical calligraphy scaled to appear uniform from below',
            'UNESCO World Heritage Site & global wonder',
          ],
          traditions:
              'Master stone-inlay artisans in Agra still pass down the Parchin Kari craft — carving floral motifs from jasper, jade, and lapis lazuli into marble panels by hand.',
          photoTip:
              'Uniting Persian, Central Asian, and Indian building traditions, the Taj Mahal stands as a timeless monument to craftsmanship, geometric harmony, and enduring devotion.',
          coordinates: 'UNESCO World Heritage · Agra, India',
        );
      case 'ch-kathakali':
        return const PlaceMetadata(
          rating: 4.9,
          reviews: 'Classical',
          bestTime: 'Kerala',
          idealStay: '17th c. CE',
          lightWindow: 'Dance-Drama',
          vibe: 'Living Theatre',
          highlights: [
            'Natural mineral-pigment facial makeup (Chutti)',
            'Storytelling through 24 root hand mudras & eye control',
            'Accompanied by chenda, maddalam, and bronze cymbals',
            'Color-coded makeup reflects noble or fierce archetypes',
          ],
          traditions:
              'Performances traditionally begin at dusk beside a single brass oil lamp (Nilavilakku), with makeup preparation taking up to four hours inside the green room (Aniyara).',
          photoTip:
              'Kathakali weaves literature, sculpture-like costuming, percussion, and classical acting into one total art form — safeguarding Kerala’s centuries-old poetic epics.',
          coordinates: 'Wikimedia Commons · Kerala Heritage',
        );
      case 'ch-sitar':
        return const PlaceMetadata(
          rating: 4.9,
          reviews: 'Museum',
          bestTime: 'North India',
          idealStay: 'Late 19th c.',
          lightWindow: 'Hindustani',
          vibe: 'String Heritage',
          highlights: [
            'Seasoned calabash gourd acoustic resonator',
            'Movable brass frets shaped for microtonal meend bends',
            '11–13 sympathetic strings create shimmering overtones',
            'Central solo voice in Hindustani raga recitals',
          ],
          traditions:
              'Crafted over months by traditional luthiers in Miraj and Kolkata, the sitar is taught through oral Gharana lineages linking musical ragas to seasons and times of day.',
          photoTip:
              'The sitar carried the mathematical beauty of Indian classical ragas around the world, bridging ancient court traditions with modern global music scholarship.',
          coordinates: 'Museum Collection · Late 19th Century',
        );
      case 'ch-diwali':
        return const PlaceMetadata(
          rating: 4.9,
          reviews: 'Festival',
          bestTime: 'Pan-India',
          idealStay: 'Ancient Era',
          lightWindow: 'Autumn',
          vibe: 'Festival of Lights',
          highlights: [
            'Rows of hand-molded earthen clay diyas',
            'Intricate doorway Kolam & Rangoli floor art',
            'Honors renewal, wisdom, and community warmth',
            'Celebrated across diverse faiths and regions',
          ],
          traditions:
              'Homes are thoroughly cleaned, painted, and lit with oil lamps; families exchange handmade sweets, wear traditional handloom attire, and share stories of compassion and resilience.',
          photoTip:
              'Diwali reinforces shared cultural memory across generations — symbolizing inner clarity, hope over darkness, and unity across diverse regional customs.',
          coordinates: 'Wikimedia Commons · Festival Archive',
        );
      case 'ch-pongal':
        return const PlaceMetadata(
          rating: 4.9,
          reviews: 'Festival',
          bestTime: 'Tamil Nadu',
          idealStay: 'Sangam Era',
          lightWindow: 'Harvest',
          vibe: 'Thanksgiving',
          highlights: [
            'Four-day harvest celebration in mid-January',
            'Decorated earthen pots boiling sweet rice & jaggery',
            'Rice-flour Kolam patterns greeting the morning sun',
            'Honors farmers, cattle, and ecological abundance',
          ],
          traditions:
              'As the pot overflows, families joyfully chant "Pongalo Pongal!" before sharing sugarcane, turmeric bundles, and newly harvested grains with neighbors.',
          photoTip:
              'Rooted in Sangam-era agrarian life, Pongal expresses deep ecological gratitude — reminding communities that culture thrives in harmony with land, water, and sunlight.',
          coordinates: 'Wikimedia Commons · Tamil Heritage',
        );
      case 'ch-silk-saree':
        return const PlaceMetadata(
          rating: 4.9,
          reviews: 'GI Craft',
          bestTime: 'Kanchipuram',
          idealStay: '400+ yrs old',
          lightWindow: 'Korvai Weave',
          vibe: 'Handloom Silk',
          highlights: [
            'Protected Geographical Indication (GI) heritage textile',
            'Three-shuttle handloom technique locks borders firmly',
            'Pure mulberry silk woven with silver-gold zari',
            'Motifs drawn from temple architecture & nature',
          ],
          traditions:
              'Two weavers often coordinate simultaneously on a single wooden pit loom for 10 to 20 days to finish one heirloom Kanchipuram saree, frequently passed down across generations.',
          photoTip:
              'Kanchipuram weaving sustains thousands of artisan families and preserves an unbroken vocabulary of Tamil temple iconography in living wearable art.',
          coordinates: 'Wikimedia Commons · GI Handloom Archive',
        );
      case 'ch-painting':
        return const PlaceMetadata(
          rating: 4.9,
          reviews: 'GI Craft',
          bestTime: 'Thanjavur',
          idealStay: '16th–17th c. CE',
          lightWindow: 'Gold Foil',
          vibe: 'Sacred Art',
          highlights: [
            'Three-dimensional gesso relief on jackfruit wood',
            'Adorned with genuine 22-karat gold foil sheets',
            'Inlaid semi-precious stones & natural pigments',
            'Protected Geographical Indication (GI) art form',
          ],
          traditions:
              'Artisans begin by mounting unbleached cotton cloth over wooden planks, layering chalk-and-tamarind gum paste to sculpt crowns and jewelry before burnishing gold leaf by hand.',
          photoTip:
              'Thanjavur paintings merge sculptural relief with devotional iconography, capturing centuries of South Indian royal patronage, temple aesthetics, and material mastery.',
          coordinates: 'Wikimedia Commons · Thanjavur Art',
        );
      case 'ch-ajanta':
        return const PlaceMetadata(
          rating: 5.0,
          reviews: 'UNESCO',
          bestTime: 'Maharashtra',
          idealStay: '2nd c. BCE–6th c.',
          lightWindow: 'Fresco-Secco',
          vibe: 'Cave Murals',
          highlights: [
            '30 rock-cut Buddhist sanctuaries carved into basalt',
            'Earliest surviving narrative mural paintings in Asia',
            'Mineral pigments (lapis, ochre, terre verte) endure today',
            'UNESCO World Heritage Site hidden in Waghora gorge',
          ],
          traditions:
              'Monk-artists painted Jataka stories by reflecting sunlight into dark prayer halls with polished metal mirrors while carving monumental pillars from a single living cliff face.',
          photoTip:
              'Ajanta’s expressive shading and fluid linework transformed painting across Asia — linking India, Sri Lanka, Central Asia, and East Asia in a shared visual lineage.',
          coordinates: 'UNESCO World Heritage · Ajanta, MH',
        );
      case 'ch-handicrafts':
        return const PlaceMetadata(
          rating: 4.8,
          reviews: 'Living Craft',
          bestTime: 'South Asia',
          idealStay: 'Indus Era+',
          lightWindow: 'Wheel-Thrown',
          vibe: 'Terracotta',
          highlights: [
            'Unbroken craft lineage tracing to Indus Valley',
            'Shaped on balanced stone & wooden kick-wheels',
            'Porous fired clay naturally cools drinking water',
            'Zero-plastic sustainable rural livelihood',
          ],
          traditions:
              'Potters (Kumbhars / Kuyavars) blend local river clay with fine sand, hand-burnish vessels with smooth pebbles, and fire batches in earthen kilns ahead of harvest festivals.',
          photoTip:
              'Terracotta pottery embodies sustainable indigenous engineering — connecting everyday household life, ritual vessels, and rural folk sculpture across thousands of years.',
          coordinates: 'Wikimedia Commons · Craft Archive',
        );
      default:
        return PlaceMetadata(
          rating: 4.8,
          reviews: 'Archive',
          bestTime: photo.location.isEmpty ? 'Heritage' : photo.location,
          idealStay: 'Living Era',
          lightWindow: photo.category,
          vibe: 'Cultural Entry',
          highlights: [
            'Added to your personal study collection',
            'Authentic visual heritage record',
            'Editable archival metadata & notes',
            'Available offline inside Picora',
          ],
          traditions:
              'Preserved locally inside your PICORA – Culture & Heritage archive for ongoing learning, reference, and appreciation.',
          photoTip:
              photo.caption.isEmpty
                  ? 'Document the origin, craft technique, and cultural story behind each heritage piece to build a lasting educational archive.'
                  : photo.caption,
          coordinates: 'Personal Archive · Offline Study Plate',
        );
    }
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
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
                        Flexible(
                          child: Container(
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
                                Flexible(
                                  child: Text(
                                    '${meta.rating} (${meta.reviews})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.lightInk,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                        icon: Icons.public_rounded,
                        label: context.tr.bestTime,
                        value: meta.bestTime,
                      ),
                      _InfoTile(
                        icon: Icons.history_rounded,
                        label: context.tr.idealStay,
                        value: meta.idealStay,
                      ),
                      _InfoTile(
                        icon: Icons.menu_book_outlined,
                        label: context.tr.lightWindow,
                        value: meta.lightWindow,
                      ),
                      _InfoTile(
                        icon: Icons.account_balance_outlined,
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
                  if (meta.traditions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      context.tr.traditionsPractice,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      meta.traditions,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: context.inkPrimary.withValues(alpha: 0.88),
                            height: 1.5,
                          ),
                    ),
                  ],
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
                                Icons.history_edu_rounded,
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
                                    context.tr.culturalSignificance,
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
                                _GearChip('ORIGIN', photo.exif.focalLength),
                                _GearChip('ERA', photo.exif.aperture),
                                _GearChip('STYLE', photo.exif.shutter),
                                _GearChip('FORM', photo.exif.iso),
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
