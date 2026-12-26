import '../models/album_collection.dart';
import '../models/photo_edit_params.dart';
import '../models/photo_item.dart';

/// Curated educational archive of 12 genuine, high-resolution cultural and
/// heritage photographs sourced from Wikimedia Commons & museum archives,
/// bundled locally with exact natural aspect ratios (zero AI images or repeats).
abstract final class SampleGalleryData {
  static List<AlbumCollection> initialAlbums() {
    final now = DateTime.now();
    return [
      AlbumCollection(
        id: 'alb-performing-arts',
        title: 'Performing Arts & Music',
        subtitle: 'Classical dance forms and timeless string traditions',
        createdAt: now.subtract(const Duration(days: 28)),
        accentHex: 0xFF1A56DB,
        isPinned: true,
      ),
      AlbumCollection(
        id: 'alb-monuments',
        title: 'Sacred Architecture',
        subtitle: 'UNESCO stone temples, domes, and rock-cut sanctuaries',
        createdAt: now.subtract(const Duration(days: 21)),
        accentHex: 0xFF0E3AA8,
        isPinned: true,
      ),
      AlbumCollection(
        id: 'alb-visual-craft',
        title: 'Paintings, Sculptures & Craft',
        subtitle: 'Chola bronze casting, Thanjavur gold leaf, and pottery',
        createdAt: now.subtract(const Duration(days: 14)),
        accentHex: 0xFF0EA5E9,
        isPinned: false,
      ),
      AlbumCollection(
        id: 'alb-festivals-attire',
        title: 'Festivals & Heritage Textiles',
        subtitle: 'Seasonal celebrations and handwoven Kanchipuram silk',
        createdAt: now.subtract(const Duration(days: 7)),
        accentHex: 0xFF0B7285,
        isPinned: false,
      ),
    ];
  }

  static List<PhotoItem> initialPhotos() {
    final now = DateTime.now();
    return [
      PhotoItem(
        id: 'ch-bharatanatyam',
        title: 'Bharatanatyam Classical Dance',
        caption:
            'Originating in the temples of Tamil Nadu over 2,000 years ago, Bharatanatyam unites rhythmic footwork (Nritta), expressive hand gestures (Mudras), and dramatic storytelling (Abhinaya).',
        location: 'Tamil Nadu, India',
        category: 'Dance',
        capturedAt: now.subtract(const Duration(hours: 3)),
        aspectRatio: 0.6365, // 1280x2011 exact
        assetPath: 'assets/images/culture_bharatanatyam.jpg',
        toneHex: 0xFF1A56DB,
        tags: ['Classical Art', 'Living Tradition', 'Chola Era'],
        albumIds: ['alb-performing-arts'],
        isFavorite: true,
        isFeatured: true,
        exif: const PhotoExif(
          camera: 'Archival Collection',
          lens: 'Wikimedia Commons',
          aperture: '1st–2nd c. BCE',
          shutter: 'Natya Shastra',
          iso: 'Dance',
          focalLength: 'Tamil Nadu',
        ),
      ),
      PhotoItem(
        id: 'ch-brihadeeswarar',
        title: 'Brihadeeswarar Temple',
        caption:
            'Commissioned by Emperor Rajaraja Chola I in 1010 CE, this UNESCO World Heritage monument stands as a triumph of Dravidian granite engineering topped by an 80-ton monolithic cupola.',
        location: 'Thanjavur, Tamil Nadu',
        category: 'Architecture',
        capturedAt: now.subtract(const Duration(hours: 10)),
        aspectRatio: 1.6, // 1280x800 exact
        assetPath: 'assets/images/culture_brihadeeswarar.jpg',
        toneHex: 0xFF0E3AA8,
        tags: ['UNESCO Heritage', 'Chola Era', 'Ancient Craft'],
        albumIds: ['alb-monuments'],
        isFavorite: true,
        isFeatured: true,
        exif: const PhotoExif(
          camera: 'UNESCO Heritage',
          lens: 'Wikimedia Commons',
          aperture: '1010 CE',
          shutter: 'Dravidian',
          iso: 'Stone',
          focalLength: 'Thanjavur',
        ),
      ),
      PhotoItem(
        id: 'ch-nataraja',
        title: 'Chola Bronze Nataraja',
        caption:
            'Cast using the ancient lost-wax (cire perdue) technique during the Chola dynasty, the dancing Shiva symbolizes the cosmic cycle of creation, preservation, and renewal within a ring of fire.',
        location: 'Tamil Nadu (LACMA Archive)',
        category: 'Sculptures',
        capturedAt: now.subtract(const Duration(days: 1)),
        aspectRatio: 0.7786, // 1280x1644 exact
        assetPath: 'assets/images/culture_nataraja.jpg',
        toneHex: 0xFF0C1B33,
        tags: ['Chola Era', 'Ancient Craft', 'Classical Art'],
        albumIds: ['alb-visual-craft'],
        isFavorite: true,
        isFeatured: true,
        exif: const PhotoExif(
          camera: 'Museum Archive',
          lens: 'LACMA Collection',
          aperture: '10th–11th c. CE',
          shutter: 'Lost-Wax',
          iso: 'Bronze',
          focalLength: 'Chola Era',
        ),
      ),
      PhotoItem(
        id: 'ch-taj-mahal',
        title: 'Taj Mahal Monument',
        caption:
            'Built in Agra between 1631 and 1648 by Emperor Shah Jahan, the white Makrana marble mausoleum harmonizes Persian, Islamic, and Indian architectural symmetry alongside reflecting gardens.',
        location: 'Agra, Uttar Pradesh',
        category: 'Architecture',
        capturedAt: now.subtract(const Duration(days: 2)),
        aspectRatio: 0.6667, // 1280x1920 exact
        assetPath: 'assets/images/culture_taj_mahal.jpg',
        toneHex: 0xFF1A56DB,
        tags: ['UNESCO Heritage', 'Mughal Era', 'Ancient Craft'],
        albumIds: ['alb-monuments'],
        isFavorite: true,
        isFeatured: true,
        exif: const PhotoExif(
          camera: 'UNESCO Heritage',
          lens: 'Wikimedia Commons',
          aperture: '1631–1648 CE',
          shutter: 'Mughal',
          iso: 'Marble',
          focalLength: 'Agra',
        ),
      ),
      PhotoItem(
        id: 'ch-kathakali',
        title: 'Kathakali Dance Drama',
        caption:
            'Hailing from Kerala, Kathakali combines vivid mineral-pigment facial makeup (Chutti), towering headgear, rhythmic chenda drums, and subtle eye movements to stage epic tales.',
        location: 'Kerala, India',
        category: 'Dance',
        capturedAt: now.subtract(const Duration(days: 3)),
        aspectRatio: 0.9282, // 1280x1379 exact
        assetPath: 'assets/images/culture_kathakali.jpg',
        toneHex: 0xFF0E3AA8,
        tags: ['Classical Art', 'Living Tradition', 'Sacred Ritual'],
        albumIds: ['alb-performing-arts'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Archival Collection',
          lens: 'Wikimedia Commons',
          aperture: '17th c. CE',
          shutter: 'Dance-Drama',
          iso: 'Dance',
          focalLength: 'Kerala',
        ),
      ),
      PhotoItem(
        id: 'ch-sitar',
        title: 'Classical Sitar (19th c.)',
        caption:
            'A long-necked plucked string instrument central to Hindustani classical music. Its gourd resonator and sympathetic strings (Taraf) produce cascading harmonic resonance across morning and evening ragas.',
        location: 'Northern India (Museum Archive)',
        category: 'Music',
        capturedAt: now.subtract(const Duration(days: 4)),
        aspectRatio: 0.6503, // 1194x1836 exact
        assetPath: 'assets/images/culture_sitar.jpg',
        toneHex: 0xFF4A6678,
        tags: ['Classical Art', 'Ancient Craft', 'Living Tradition'],
        albumIds: ['alb-performing-arts'],
        isFavorite: true,
        exif: const PhotoExif(
          camera: 'Museum Archive',
          lens: 'Wikimedia Commons',
          aperture: 'Late 19th c.',
          shutter: 'Hindustani',
          iso: 'Strings',
          focalLength: 'North India',
        ),
      ),
      PhotoItem(
        id: 'ch-diwali',
        title: 'Diwali – Festival of Lights',
        caption:
            'Celebrated across India and worldwide during autumn, families light rows of clay oil lamps (Diyas) and decorate doorways with Rangoli to honor the triumph of light, knowledge, and hope.',
        location: 'Pan-India Heritage',
        category: 'Festivals',
        capturedAt: now.subtract(const Duration(days: 5)),
        aspectRatio: 0.8, // 1280x1600 exact
        assetPath: 'assets/images/culture_diwali.jpg',
        toneHex: 0xFF1A56DB,
        tags: ['Sacred Ritual', 'Living Tradition'],
        albumIds: ['alb-festivals-attire'],
        isFavorite: true,
        exif: const PhotoExif(
          camera: 'Archival Collection',
          lens: 'Wikimedia Commons',
          aperture: 'Ancient Tradition',
          shutter: 'Autumn',
          iso: 'Festival',
          focalLength: 'India',
        ),
      ),
      PhotoItem(
        id: 'ch-pongal',
        title: 'Thai Pongal Harvest Festival',
        caption:
            'Tamil Nadu’s four-day harvest thanksgiving celebrates the Sun, farmers, and nature. Sweet rice, jaggery, and milk are boiled in decorated earthen pots until they overflow — symbolizing abundance.',
        location: 'Tamil Nadu, India',
        category: 'Festivals',
        capturedAt: now.subtract(const Duration(days: 6)),
        aspectRatio: 0.75, // 960x1280 exact
        assetPath: 'assets/images/culture_pongal.jpg',
        toneHex: 0xFF0EA5E9,
        tags: ['Sacred Ritual', 'Living Tradition'],
        albumIds: ['alb-festivals-attire'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Archival Collection',
          lens: 'Wikimedia Commons',
          aperture: 'Sangam Era',
          shutter: 'January',
          iso: 'Harvest',
          focalLength: 'Tamil Nadu',
        ),
      ),
      PhotoItem(
        id: 'ch-silk-saree',
        title: 'Kanchipuram Handloom Silk',
        caption:
            'Woven from pure mulberry silk and dipped silver-gold zari threads, each Kanchipuram saree joins three shuttles by hand (Korvai technique), depicting temple borders, peacocks, and lotus motifs.',
        location: 'Kanchipuram, Tamil Nadu',
        category: 'Clothing',
        capturedAt: now.subtract(const Duration(days: 7)),
        aspectRatio: 1.4993, // 1024x683 exact
        assetPath: 'assets/images/culture_silk_saree.jpg',
        toneHex: 0xFF0B7285,
        tags: ['Handloom', 'Ancient Craft', 'Living Tradition'],
        albumIds: ['alb-festivals-attire'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Archival Collection',
          lens: 'Wikimedia Commons',
          aperture: '400+ yrs old',
          shutter: 'Korvai Weave',
          iso: 'GI Tagged',
          focalLength: 'Kanchipuram',
        ),
      ),
      PhotoItem(
        id: 'ch-painting',
        title: 'Thanjavur Gold-Foil Painting',
        caption:
            'Evolved in 17th-century Maratha-ruled Thanjavur, these luminous devotional panels combine rich mineral pigments, embossed gesso relief work, semi-precious stones, and genuine 22-karat gold foil.',
        location: 'Thanjavur, Tamil Nadu',
        category: 'Paintings',
        capturedAt: now.subtract(const Duration(days: 9)),
        aspectRatio: 0.7715, // 1280x1659 exact
        assetPath: 'assets/images/culture_painting.jpg',
        toneHex: 0xFF1A56DB,
        tags: ['Classical Art', 'Ancient Craft', 'Living Tradition'],
        albumIds: ['alb-visual-craft'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Archival Collection',
          lens: 'Wikimedia Commons',
          aperture: '16th–17th c. CE',
          shutter: 'Gold Leaf',
          iso: 'GI Tagged',
          focalLength: 'Thanjavur',
        ),
      ),
      PhotoItem(
        id: 'ch-ajanta',
        title: 'Ajanta Caves Heritage Murals',
        caption:
            'Carved into a basalt cliff horseshoe between the 2nd century BCE and 6th century CE, the 30 Buddhist cave sanctuaries of Ajanta preserve humanity’s earliest masterpieces of narrative mural painting.',
        location: 'Aurangabad, Maharashtra',
        category: 'Paintings',
        capturedAt: now.subtract(const Duration(days: 11)),
        aspectRatio: 1.3333, // 1280x960 exact
        assetPath: 'assets/images/culture_ajanta.jpg',
        toneHex: 0xFF0C1B33,
        tags: ['UNESCO Heritage', 'Ancient Craft', 'Sacred Ritual'],
        albumIds: ['alb-monuments'],
        isFavorite: false,
        edits: const PhotoEditParams(
          presetId: 'portra',
          brightness: 0.04,
          contrast: 0.06,
          saturation: 0.12,
          warmth: 0.18,
          fade: 0.08,
          vignette: 0.08,
        ),
        exif: const PhotoExif(
          camera: 'UNESCO Heritage',
          lens: 'Wikimedia Commons',
          aperture: '2nd c. BCE–6th c.',
          shutter: 'Fresco-Secco',
          iso: 'Basalt',
          focalLength: 'Maharashtra',
        ),
      ),
      PhotoItem(
        id: 'ch-handicrafts',
        title: 'Traditional Terracotta Pottery',
        caption:
            'Hand-thrown on heavy kick-wheels and fired in open wood kilns, earthen terracotta craft remains one of South Asia’s oldest unbroken traditions — prized for natural water cooling and rural artistry.',
        location: 'South Asia Craft Heritage',
        category: 'Handicrafts',
        capturedAt: now.subtract(const Duration(days: 14)),
        aspectRatio: 1.0, // 1080x1080 exact
        assetPath: 'assets/images/culture_handicrafts.jpg',
        toneHex: 0xFF4A6678,
        tags: ['Ancient Craft', 'Living Tradition'],
        albumIds: ['alb-visual-craft'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Archival Collection',
          lens: 'Wikimedia Commons',
          aperture: 'Indus Era+',
          shutter: 'Wheel-Thrown',
          iso: 'Clay',
          focalLength: 'South Asia',
        ),
      ),
    ];
  }
}
