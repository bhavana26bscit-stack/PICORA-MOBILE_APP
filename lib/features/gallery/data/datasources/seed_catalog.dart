import '../../../albums/domain/entities/album.dart';
import '../../domain/entities/photo_item.dart';

/// Curated offline starter catalog bundled inside Picora assets.
abstract final class SeedCatalog {
  static List<Album> initialAlbums({DateTime? reference}) {
    final now = reference ?? DateTime.now();
    return [
      Album(
        id: 'album_coastal',
        name: 'Coastal Escape',
        description: 'Golden cliffs, quiet piers, and warm sea light.',
        createdAt: now.subtract(const Duration(days: 14)),
      ),
      Album(
        id: 'album_mountains',
        name: 'Mountain Silence',
        description: 'High ridges, valley mist, and first light.',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      Album(
        id: 'album_urban',
        name: 'Quiet Architecture',
        description: 'Clean concrete lines, sunlight, and calm shadows.',
        createdAt: now.subtract(const Duration(days: 6)),
      ),
      Album(
        id: 'album_still',
        name: 'Botanical & Still',
        description: 'Morning rituals, greenery, and slow textures.',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  static List<PhotoItem> initialPhotos({DateTime? reference}) {
    final now = reference ?? DateTime.now();
    return [
      PhotoItem(
        id: 'photo_amalfi',
        title: 'Amalfi Golden Cliffs',
        imagePath: 'assets/photos/coastal_golden_cliffs.jpg',
        isAsset: true,
        capturedAt: now.subtract(const Duration(hours: 4)),
        location: 'Amalfi Coast, Italy',
        notes: 'Terraced limestone cliffs catching the last warm light above calm water.',
        tags: const ['coastal', 'sunset', 'golden-hour', 'travel'],
        albumIds: const ['album_coastal'],
        isFavorite: true,
        aspectRatio: 0.75,
      ),
      PhotoItem(
        id: 'photo_coffee',
        title: 'Morning Coffee Ritual',
        imagePath: 'assets/photos/still_morning_coffee.jpg',
        isAsset: true,
        capturedAt: now.subtract(const Duration(days: 1, hours: 2)),
        location: 'Home Studio',
        notes: 'Soft window light across speckled ceramic and linen pages.',
        tags: const ['minimal', 'morning', 'still-life', 'warm'],
        albumIds: const ['album_still'],
        isFavorite: true,
        aspectRatio: 0.75,
      ),
      PhotoItem(
        id: 'photo_courtyard',
        title: 'Sunlit Concrete Courtyard',
        imagePath: 'assets/photos/urban_sunlit_courtyard.jpg',
        isAsset: true,
        capturedAt: now.subtract(const Duration(days: 3)),
        location: 'Kyoto, Japan',
        notes: 'Diagonal afternoon sun carving shadows from a single maple branch.',
        tags: const ['architecture', 'minimal', 'shadows', 'travel'],
        albumIds: const ['album_urban'],
        isFavorite: false,
        aspectRatio: 0.75,
      ),
      PhotoItem(
        id: 'photo_leaves',
        title: 'Dew on Monstera',
        imagePath: 'assets/photos/botanical_morning_leaves.jpg',
        isAsset: true,
        capturedAt: now.subtract(const Duration(days: 5)),
        location: 'Glasshouse Garden',
        notes: 'Fresh morning droplets across deep emerald fronds.',
        tags: const ['nature', 'botanical', 'macro', 'morning'],
        albumIds: const ['album_still'],
        isFavorite: false,
        aspectRatio: 0.75,
      ),
      PhotoItem(
        id: 'photo_dolomites',
        title: 'Alpine Dawn Ridges',
        imagePath: 'assets/photos/alpine_dawn_peaks.jpg',
        isAsset: true,
        capturedAt: now.subtract(const Duration(days: 12)),
        location: 'Dolomites, Italy',
        notes: 'Layered limestone silhouettes emerging out of cool valley fog.',
        tags: const ['mountains', 'dawn', 'nature', 'travel'],
        albumIds: const ['album_mountains'],
        isFavorite: true,
        aspectRatio: 0.75,
      ),
      PhotoItem(
        id: 'photo_pier',
        title: 'Twilight Boardwalk',
        imagePath: 'assets/photos/coastal_twilight_pier.jpg',
        isAsset: true,
        capturedAt: now.subtract(const Duration(days: 21)),
        location: 'Calm Bay',
        notes: 'Mirror-still water doubling the lavender and amber horizon.',
        tags: const ['coastal', 'twilight', 'minimal', 'reflection'],
        albumIds: const ['album_coastal'],
        isFavorite: false,
        aspectRatio: 0.75,
      ),
    ];
  }
}
