/// Centralized UI strings for consistency and future localization readiness.
abstract final class AppStrings {
  // Navigation
  static const String navGallery = 'Gallery';
  static const String navAlbums = 'Albums';
  static const String navSearch = 'Search';
  static const String navSettings = 'Settings';

  // Gallery
  static const String galleryTitle = 'Picora';
  static const String gallerySubtitle = 'Curated moments';
  static const String filterAll = 'All';
  static const String filterFavorites = 'Favorites';
  static const String filterRecent = 'Recent';
  static const String filterDevice = 'Imported';
  static const String importPhoto = 'Import';
  static const String emptyGalleryTitle = 'No photos yet';
  static const String emptyGalleryMessage =
      'Import photos from your device or adjust your active filter.';
  static const String emptyFavoritesTitle = 'No favorites yet';
  static const String emptyFavoritesMessage =
      'Tap the heart icon on any photo to collect your favorite moments here.';

  // Photo viewer
  static const String actionAlbums = 'Albums';
  static const String actionTags = 'Tags';
  static const String actionDetails = 'Details';
  static const String actionDelete = 'Delete';
  static const String deletePhotoTitle = 'Remove photo?';
  static const String deletePhotoMessage =
      'This removes the photo from your Picora library. Original files on your device are not deleted.';
  static const String photoRemoved = 'Photo removed from library';
  static const String photoImported = 'Photo imported into Picora';
  static const String photoImportFailed = 'Could not import photo';

  // Albums
  static const String albumsTitle = 'Albums';
  static const String newAlbum = 'New album';
  static const String renameAlbum = 'Rename album';
  static const String deleteAlbum = 'Delete album';
  static const String deleteAlbumMessage =
      'The album will be deleted, but your photos will stay safe in the gallery.';
  static const String addPhotosToAlbum = 'Add photos';
  static const String emptyAlbumsTitle = 'Organize into albums';
  static const String emptyAlbumsMessage =
      'Create custom albums to group trips, shoots, and everyday favorites.';
  static const String emptyAlbumDetailTitle = 'This album is empty';
  static const String emptyAlbumDetailMessage =
      'Tap Add photos to curate shots for this collection.';
  static const String smartFavorites = 'Favorites';
  static const String smartAllPhotos = 'All Photos';

  // Search
  static const String searchTitle = 'Search';
  static const String searchHint = 'Search titles, places, tags, or albums…';
  static const String clearFilters = 'Clear';
  static const String browseByTag = 'Browse by tag';
  static const String noSearchResultsTitle = 'No matching photos';
  static const String noSearchResultsMessage =
      'Try another keyword, remove a tag filter, or clear your search.';

  // Settings
  static const String settingsTitle = 'Settings';
  static const String appearanceSection = 'Appearance';
  static const String themeSystem = 'System';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String layoutSection = 'Gallery layout';
  static const String gridDensity = 'Grid columns';
  static const String showPhotoTitles = 'Show photo titles';
  static const String librarySection = 'Library';
  static const String resetSampleData = 'Restore sample library';
  static const String resetSampleDataMessage =
      'This replaces current library metadata with Picora’s starter gallery and albums.';
  static const String aboutSection = 'About';

  // Common
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String create = 'Create';
  static const String delete = 'Delete';
  static const String done = 'Done';
  static const String retry = 'Retry';
  static const String undo = 'Undo';
}
