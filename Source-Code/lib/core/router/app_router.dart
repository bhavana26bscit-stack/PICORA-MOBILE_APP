import 'package:material_ui/material_ui.dart';

import '../../data/models/album_collection.dart';
import '../../features/albums/album_detail_screen.dart';
import '../../features/discover/place_detail_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/photo_detail/photo_detail_screen.dart';
import '../../features/search/global_search_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/studio/photo_studio_screen.dart';

/// Centralized navigation helpers with smooth editorial transitions.
abstract final class AppRouter {
  static Route<T> _fadeSlideRoute<T>(Widget page, {Duration? duration}) {
    return PageRouteBuilder<T>(
      transitionDuration: duration ?? const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static Future<void> openPhotoDetail(
    BuildContext context, {
    required List<String> photoIds,
    required int initialIndex,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) =>
            PhotoDetailScreen(photoIds: photoIds, initialIndex: initialIndex),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  static Future<void> openStudio(BuildContext context, String photoId) {
    return Navigator.of(context).push(
      _fadeSlideRoute(PhotoStudioScreen(photoId: photoId)),
    );
  }

  static Future<void> openPlaceDetail(BuildContext context, String photoId) {
    return Navigator.of(context).push(
      _fadeSlideRoute(PlaceDetailScreen(photoId: photoId)),
    );
  }

  static Future<void> openGlobalSearch(
    BuildContext context, {
    String initialQuery = '',
  }) {
    return Navigator.of(context).push(
      _fadeSlideRoute(
        GlobalSearchScreen(initialQuery: initialQuery),
        duration: const Duration(milliseconds: 260),
      ),
    );
  }

  static Future<void> openNotifications(BuildContext context) {
    return Navigator.of(context).push(
      _fadeSlideRoute(
        const NotificationsScreen(),
        duration: const Duration(milliseconds: 280),
      ),
    );
  }

  static Future<void> openSettings(BuildContext context) {
    return Navigator.of(context).push(
      _fadeSlideRoute(
        const SettingsScreen(),
        duration: const Duration(milliseconds: 280),
      ),
    );
  }

  static Future<void> openAlbumDetail(
    BuildContext context, {
    required String title,
    String? albumId,
    AlbumCollection? album,
    SmartAlbumKind? smartKind,
  }) {
    return Navigator.of(context).push(
      _fadeSlideRoute(
        AlbumDetailScreen(
          title: title,
          albumId: albumId,
          smartKind: smartKind,
        ),
      ),
    );
  }
}

enum SmartAlbumKind { favorites, edited, thisMonth, trash }
