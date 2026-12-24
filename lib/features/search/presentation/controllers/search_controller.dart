import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../albums/presentation/controllers/albums_controller.dart';
import '../../../gallery/domain/entities/photo_item.dart';
import '../../../gallery/presentation/controllers/gallery_controller.dart';

/// Filter criteria used on the dedicated Search screen.
class SearchState {
  const SearchState({
    this.query = '',
    this.selectedTag,
    this.favoritesOnly = false,
  });

  final String query;
  final String? selectedTag;
  final bool favoritesOnly;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty || selectedTag != null || favoritesOnly;

  SearchState copyWith({
    String? query,
    String? Function()? selectedTag,
    bool? favoritesOnly,
  }) {
    return SearchState(
      query: query ?? this.query,
      selectedTag: selectedTag != null ? selectedTag() : this.selectedTag,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    );
  }
}

class SearchController extends Notifier<SearchState> {
  @override
  SearchState build() => const SearchState();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void toggleTag(String tag) {
    state = state.copyWith(
      selectedTag: () => state.selectedTag == tag ? null : tag,
    );
  }

  void toggleFavoritesOnly() {
    state = state.copyWith(favoritesOnly: !state.favoritesOnly);
  }

  void clear() {
    state = const SearchState();
  }
}

final searchControllerProvider = NotifierProvider<SearchController, SearchState>(
  SearchController.new,
);

/// Computes live matching photos across title, location, notes, tags, and album names.
final searchResultsProvider = Provider<List<PhotoItem>>((ref) {
  final state = ref.watch(searchControllerProvider);
  final photos = ref.watch(galleryControllerProvider).asData?.value ?? const [];
  final albums = ref.watch(albumsControllerProvider).asData?.value ?? const [];
  final albumNames = {for (final album in albums) album.id: album.name.toLowerCase()};

  final query = state.query.trim().toLowerCase();

  return photos.where((photo) {
    if (state.favoritesOnly && !photo.isFavorite) return false;
    if (state.selectedTag != null && !photo.tags.contains(state.selectedTag)) {
      return false;
    }
    if (query.isEmpty) return true;

    final matchesAlbum = photo.albumIds.any(
      (id) => (albumNames[id] ?? '').contains(query),
    );
    final matchesTag = photo.tags.any((tag) => tag.contains(query));

    return photo.title.toLowerCase().contains(query) ||
        photo.location.toLowerCase().contains(query) ||
        photo.notes.toLowerCase().contains(query) ||
        matchesTag ||
        matchesAlbum;
  }).toList();
});
