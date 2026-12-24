/// Centralized GoRouter route paths and names.
abstract final class RoutePaths {
  static const String gallery = '/';
  static const String albums = '/albums';
  static const String albumDetail = '/albums/:albumId';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String photoViewer = '/photo/:photoId';

  static String albumDetailFor(String albumId) => '/albums/$albumId';
  static String photoViewerFor(String photoId) => '/photo/$photoId';
}
