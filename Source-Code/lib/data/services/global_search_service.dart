import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../features/discover/place_detail_screen.dart';
import '../models/album_collection.dart';
import '../models/photo_item.dart';

/// Matching category returned by global search.
class SearchCategoryMatch {
  const SearchCategoryMatch({
    required this.key,
    required this.localizedLabel,
    required this.count,
    this.coverPhoto,
  });

  final String key;
  final String localizedLabel;
  final int count;
  final PhotoItem? coverPhoto;
}

/// Matching destination/place scored by relevance.
class SearchDestinationMatch {
  const SearchDestinationMatch({
    required this.photo,
    required this.meta,
    required this.score,
    required this.matchedField,
  });

  final PhotoItem photo;
  final PlaceMetadata meta;
  final int score;
  final String matchedField;
}

/// Matching album/collection returned by global search.
class SearchAlbumMatch {
  const SearchAlbumMatch({
    required this.album,
    required this.count,
    this.coverPhoto,
  });

  final AlbumCollection album;
  final int count;
  final PhotoItem? coverPhoto;
}

/// Aggregated results across destinations, categories, and collections.
class GlobalSearchResults {
  const GlobalSearchResults({
    required this.query,
    required this.destinations,
    required this.categories,
    required this.albums,
  });

  final String query;
  final List<SearchDestinationMatch> destinations;
  final List<SearchCategoryMatch> categories;
  final List<SearchAlbumMatch> albums;

  int get totalCount => destinations.length + categories.length + albums.length;
  bool get isEmpty => totalCount == 0;
}

/// Fast offline relevance-ranked search across destinations, categories, and albums.
abstract final class GlobalSearchService {
  static List<SearchCategoryMatch> browseCategories(
    List<PhotoItem> photos,
    AppLocalizations tr,
  ) {
    final result = <SearchCategoryMatch>[];
    for (final key in AppConstants.photoCategories) {
      if (key == 'All') continue;
      final matches = photos
          .where((p) => p.category.toLowerCase() == key.toLowerCase())
          .toList();
      if (matches.isEmpty) continue;
      result.add(
        SearchCategoryMatch(
          key: key,
          localizedLabel: tr.categoryLabel(key),
          count: matches.length,
          coverPhoto: matches.first,
        ),
      );
    }
    return result;
  }

  static GlobalSearchResults search({
    required String query,
    required List<PhotoItem> photos,
    required List<AlbumCollection> albums,
    required AppLocalizations tr,
  }) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) {
      return const GlobalSearchResults(
        query: '',
        destinations: [],
        categories: [],
        albums: [],
      );
    }

    // 1. Score matching categories (matches English key AND EN/TA/HI localized names)
    final categoryMatches = <SearchCategoryMatch>[];
    const allLocs = [
      AppLocalizations('en'),
      AppLocalizations('ta'),
      AppLocalizations('hi'),
    ];
    for (final key in AppConstants.photoCategories) {
      if (key == 'All') continue;
      final names = {
        key.toLowerCase(),
        for (final loc in allLocs) loc.categoryLabel(key).toLowerCase(),
      };
      if (names.any((n) => n.contains(clean))) {
        final inCat = photos
            .where((p) => p.category.toLowerCase() == key.toLowerCase())
            .toList();
        categoryMatches.add(
          SearchCategoryMatch(
            key: key,
            localizedLabel: tr.categoryLabel(key),
            count: inCat.length,
            coverPhoto: inCat.isNotEmpty ? inCat.first : null,
          ),
        );
      }
    }

    // 2. Score matching destinations & places
    final destMatches = <SearchDestinationMatch>[];
    for (final p in photos) {
      final meta = PlaceMetadata.forPhoto(p);
      int score = 0;
      String matched = '';

      final title = p.title.toLowerCase();
      final loc = p.location.toLowerCase();
      final cat = p.category.toLowerCase();
      final catLoc = tr.categoryLabel(p.category).toLowerCase();
      final caption = p.caption.toLowerCase();
      final vibe = meta.vibe.toLowerCase();
      final camera = p.exif.camera.toLowerCase();
      final film = (p.exif.filmStock ?? '').toLowerCase();
      final tags = p.tags.map((t) => t.toLowerCase()).toList();
      final highlights = meta.highlights.map((h) => h.toLowerCase()).toList();

      if (title.startsWith(clean)) {
        score += 100;
        matched = 'title';
      } else if (title.contains(clean)) {
        score += 75;
        matched = 'title';
      }

      if (loc.startsWith(clean)) {
        score += 90;
        if (matched.isEmpty) matched = 'location';
      } else if (loc.contains(clean)) {
        score += 65;
        if (matched.isEmpty) matched = 'location';
      }

      if (cat == clean || catLoc == clean) {
        score += 70;
        if (matched.isEmpty) matched = 'category';
      } else if (cat.contains(clean) || catLoc.contains(clean)) {
        score += 50;
        if (matched.isEmpty) matched = 'category';
      }

      if (tags.any((t) => t.contains(clean)) || vibe.contains(clean)) {
        score += 40;
        if (matched.isEmpty) matched = 'mood';
      }

      if (highlights.any((h) => h.contains(clean))) {
        score += 32;
        if (matched.isEmpty) matched = 'highlight';
      }

      if (caption.contains(clean)) {
        score += 24;
        if (matched.isEmpty) matched = 'story';
      }

      if (camera.contains(clean) || film.contains(clean)) {
        score += 20;
        if (matched.isEmpty) matched = 'gear';
      }

      // Cross-language category match fallback
      if (score == 0 &&
          allLocs.any(
            (l) => l.categoryLabel(p.category).toLowerCase().contains(clean),
          )) {
        score += 45;
        matched = 'category';
      }

      if (score > 0) {
        destMatches.add(
          SearchDestinationMatch(
            photo: p,
            meta: meta,
            score: score,
            matchedField: matched,
          ),
        );
      }
    }

    destMatches.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.meta.rating.compareTo(a.meta.rating);
    });

    // 3. Match curated albums/collections
    final albumMatches = <SearchAlbumMatch>[];
    for (final album in albums) {
      final matchesAlbum = album.title.toLowerCase().contains(clean) ||
          album.subtitle.toLowerCase().contains(clean);
      if (matchesAlbum) {
        final inAlbum =
            photos.where((p) => p.albumIds.contains(album.id)).toList();
        albumMatches.add(
          SearchAlbumMatch(
            album: album,
            count: inAlbum.length,
            coverPhoto: inAlbum.isNotEmpty ? inAlbum.first : null,
          ),
        );
      }
    }

    return GlobalSearchResults(
      query: query.trim(),
      destinations: destMatches,
      categories: categoryMatches,
      albums: albumMatches,
    );
  }
}
