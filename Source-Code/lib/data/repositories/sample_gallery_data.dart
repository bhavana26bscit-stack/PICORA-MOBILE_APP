import '../models/album_collection.dart';
import '../models/photo_edit_params.dart';
import '../models/photo_item.dart';

/// Curated catalog of 10 unique, high-resolution, real destination photographs
/// bundled locally with exact natural aspect ratios (zero duplicates or placeholders).
abstract final class SampleGalleryData {
  static List<AlbumCollection> initialAlbums() {
    final now = DateTime.now();
    return [
      AlbumCollection(
        id: 'alb-mediterranean',
        title: 'Blue Horizons',
        subtitle: 'Santorini domes, Amalfi sunrise, and Atlantic cliffs',
        createdAt: now.subtract(const Duration(days: 24)),
        accentHex: 0xFF1A56DB,
        isPinned: true,
      ),
      AlbumCollection(
        id: 'alb-alpine-light',
        title: 'High Places',
        subtitle: 'Dolomites ridges, limestone spires, and crisp mountain air',
        createdAt: now.subtract(const Duration(days: 18)),
        accentHex: 0xFF0EA5E9,
        isPinned: true,
      ),
      AlbumCollection(
        id: 'alb-after-hours',
        title: 'City & Streets',
        subtitle: 'Kyoto rain lanterns, Paris bridges, and golden Lisbon lanes',
        createdAt: now.subtract(const Duration(days: 9)),
        accentHex: 0xFF0B7285,
        isPinned: false,
      ),
      AlbumCollection(
        id: 'alb-quiet-craft',
        title: 'Light & Craft',
        subtitle: 'Courtyard arches, botanical glass, and analog studio tools',
        createdAt: now.subtract(const Duration(days: 4)),
        accentHex: 0xFF4A6678,
        isPinned: false,
      ),
    ];
  }

  static List<PhotoItem> initialPhotos() {
    final now = DateTime.now();
    return [
      PhotoItem(
        id: 'ph-santorini-oia',
        title: 'Aegean Blue Domes',
        caption:
            'Whitewashed chapels and cobalt domes overlooking the calm caldera in early morning light before the island wakes.',
        location: 'Oia, Santorini, Greece',
        category: 'Coast',
        capturedAt: now.subtract(const Duration(hours: 3)),
        aspectRatio: 1.5, // 1200x800 exact
        assetPath: 'assets/images/photo_santorini_oia.jpg',
        toneHex: 0xFF1A56DB,
        tags: ['Minimalist', 'Morning Light', 'Solitude'],
        albumIds: ['alb-mediterranean'],
        isFavorite: true,
        isFeatured: true,
        exif: const PhotoExif(
          camera: 'Leica Q3',
          lens: '28mm Summilux',
          aperture: 'f/8',
          shutter: '1/1000s',
          iso: '100',
          focalLength: '28mm',
        ),
      ),
      PhotoItem(
        id: 'ph-dolomites-seceda',
        title: 'Seceda Wildflower Ridge',
        caption:
            'Alpine meadows dotted with blue gentians dropping sharply beneath jagged limestone spires in South Tyrol.',
        location: 'Seceda, Dolomites, Italy',
        category: 'Landscape',
        capturedAt: now.subtract(const Duration(hours: 14)),
        aspectRatio: 0.6667, // 1200x1800 exact
        assetPath: 'assets/images/photo_dolomites_seceda.jpg',
        toneHex: 0xFF0EA5E9,
        tags: ['Morning Light', 'Solitude', 'Minimalist'],
        albumIds: ['alb-alpine-light'],
        isFavorite: true,
        isFeatured: true,
        exif: const PhotoExif(
          camera: 'Hasselblad X2D',
          lens: '55mm f/2.5V',
          aperture: 'f/5.6',
          shutter: '1/500s',
          iso: '64',
          focalLength: '43mm eq',
        ),
      ),
      PhotoItem(
        id: 'ph-amalfi-positano',
        title: 'First Light over Positano',
        caption:
            'Warm sunburst breaking over the steep cliffside roofs and pastel terraces tumbling down to the Tyrrhenian Sea.',
        location: 'Positano, Amalfi Coast, Italy',
        category: 'Coast',
        capturedAt: now.subtract(const Duration(days: 1, hours: 6)),
        aspectRatio: 1.5, // 1200x800 exact
        assetPath: 'assets/images/photo_amalfi_positano.jpg',
        toneHex: 0xFF4A6678,
        tags: ['Golden Hour', 'Morning Light', 'Solitude'],
        albumIds: ['alb-mediterranean'],
        isFavorite: true,
        isFeatured: true,
        exif: const PhotoExif(
          camera: 'Sony A7R V',
          lens: '24–70mm f/2.8 GM',
          aperture: 'f/11',
          shutter: '1/250s',
          iso: '100',
          focalLength: '24mm',
        ),
      ),
      PhotoItem(
        id: 'ph-kyoto-rain',
        title: 'Lanterns After Rain',
        caption:
            'The lane emptied ten minutes after the downpour. Paper glow pooled across dark cedar and wet basalt stones.',
        location: 'Gion, Kyoto, Japan',
        category: 'Street',
        capturedAt: now.subtract(const Duration(days: 2, hours: 7)),
        aspectRatio: 0.75, // 864x1152 exact
        assetPath: 'assets/images/photo_kyoto_rain.jpg',
        toneHex: 0xFF0C1B33,
        tags: ['Quiet Rain', 'Film Grain', 'Solitude'],
        albumIds: ['alb-after-hours'],
        isFavorite: true,
        isFeatured: true,
        edits: const PhotoEditParams(
          presetId: 'cine',
          brightness: -0.02,
          contrast: 0.16,
          saturation: 0.05,
          warmth: -0.22,
          fade: 0.10,
          vignette: 0.18,
        ),
        exif: const PhotoExif(
          camera: 'Contax G2',
          lens: '45mm Planar',
          aperture: 'f/2.8',
          shutter: '1/60s',
          iso: '800',
          focalLength: '45mm',
          filmStock: 'CineStill 800T',
        ),
      ),
      PhotoItem(
        id: 'ph-paris-seine',
        title: 'Autumn along the Seine',
        caption:
            'Classic stone bridges, plane trees shifting gold along the embankment, and the Eiffel Tower rising calmly in the distance.',
        location: 'River Seine, Paris, France',
        category: 'Architecture',
        capturedAt: now.subtract(const Duration(days: 3, hours: 5)),
        aspectRatio: 1.5, // 1200x800 exact
        assetPath: 'assets/images/photo_paris_seine.jpg',
        toneHex: 0xFF0B7285,
        tags: ['Minimalist', 'Morning Light', 'Analog'],
        albumIds: ['alb-after-hours'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Canon EOS R5',
          lens: '35mm f/1.8 RF',
          aperture: 'f/5.6',
          shutter: '1/320s',
          iso: '160',
          focalLength: '35mm',
        ),
      ),
      PhotoItem(
        id: 'ph-coastal-dusk',
        title: 'Last Tide at Nazaré',
        caption:
            'The Atlantic settled into silver bands just before dusk. Ten quiet minutes on the cliff edge before the wind turned cold.',
        location: 'Nazaré, Portugal',
        category: 'Coast',
        capturedAt: now.subtract(const Duration(days: 4, hours: 10)),
        aspectRatio: 0.75, // 864x1152 exact
        assetPath: 'assets/images/photo_coastal_dusk.jpg',
        toneHex: 0xFF4A6678,
        tags: ['Golden Hour', 'Solitude', 'Film Grain'],
        albumIds: ['alb-mediterranean'],
        isFavorite: true,
        exif: const PhotoExif(
          camera: 'Leica M6',
          lens: '35mm Summicron',
          aperture: 'f/5.6',
          shutter: '1/250s',
          iso: '400',
          focalLength: '35mm',
          filmStock: 'Kodak Portra 400',
        ),
      ),
      PhotoItem(
        id: 'ph-minimal-arch',
        title: 'Courtyard Geometry',
        caption:
            'Midday light slicing diagonally through raw limewash plaster. Every angle felt deliberately drawn with a ruler.',
        location: 'Marrakech, Morocco',
        category: 'Architecture',
        capturedAt: now.subtract(const Duration(days: 6)),
        aspectRatio: 0.75, // 864x1152 exact
        assetPath: 'assets/images/photo_minimal_arch.jpg',
        toneHex: 0xFF1A56DB,
        tags: ['Warm Plaster', 'Minimalist', 'Golden Hour'],
        albumIds: ['alb-quiet-craft'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Fujifilm X100VI',
          lens: '23mm f/2 Fujinon',
          aperture: 'f/8',
          shutter: '1/1000s',
          iso: '125',
          focalLength: '35mm eq',
          filmStock: 'Classic Chrome',
        ),
      ),
      PhotoItem(
        id: 'ph-street-golden',
        title: 'Six O’Clock Commute',
        caption:
            'A lone cyclist crossing ochre flagstones while the entire lane stretched into long amber silhouettes.',
        location: 'Alfama, Lisbon, Portugal',
        category: 'Street',
        capturedAt: now.subtract(const Duration(days: 8)),
        aspectRatio: 0.75, // 864x1152 exact
        assetPath: 'assets/images/photo_street_golden.jpg',
        toneHex: 0xFF0EA5E9,
        tags: ['Golden Hour', 'Film Grain', 'Analog'],
        albumIds: ['alb-after-hours'],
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
          camera: 'Leica M6',
          lens: '50mm Summilux',
          aperture: 'f/4',
          shutter: '1/500s',
          iso: '400',
          focalLength: '50mm',
          filmStock: 'Kodak Portra 400',
        ),
      ),
      PhotoItem(
        id: 'ph-botanical-glass',
        title: 'Olive Study No. 4',
        caption:
            'Cut branches resting in fluted glass along the windowsill. Soft cloud cover turned the plaster wall into a quiet backdrop.',
        location: 'Copenhagen, Denmark',
        category: 'Still Life',
        capturedAt: now.subtract(const Duration(days: 11)),
        aspectRatio: 0.75, // 864x1152 exact
        assetPath: 'assets/images/photo_botanical_glass.jpg',
        toneHex: 0xFF0B7285,
        tags: ['Minimalist', 'Morning Light', 'Solitude'],
        albumIds: ['alb-quiet-craft'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Hasselblad X2D',
          lens: '55mm f/2.5V',
          aperture: 'f/2.8',
          shutter: '1/200s',
          iso: '100',
          focalLength: '43mm eq',
        ),
      ),
      PhotoItem(
        id: 'ph-vintage-camera',
        title: 'Analog Desk Roll',
        caption:
            'Loaded two fresh rolls of 400-speed emulsion and mapped out a week of coastal stops in the linen field notebook.',
        location: 'Studio, Lisbon, Portugal',
        category: 'Interiors',
        capturedAt: now.subtract(const Duration(days: 15)),
        aspectRatio: 1.3333, // 1152x864 exact
        assetPath: 'assets/images/photo_vintage_camera.jpg',
        toneHex: 0xFF0C1B33,
        tags: ['Analog', 'Film Grain', 'Warm Plaster'],
        albumIds: ['alb-quiet-craft'],
        isFavorite: false,
        exif: const PhotoExif(
          camera: 'Fujifilm X100VI',
          lens: '23mm f/2 Fujinon',
          aperture: 'f/3.2',
          shutter: '1/125s',
          iso: '320',
          focalLength: '35mm eq',
        ),
      ),
    ];
  }
}
