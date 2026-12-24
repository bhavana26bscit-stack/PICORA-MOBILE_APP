import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/albums/presentation/screens/album_detail_screen.dart';
import '../../features/albums/presentation/screens/albums_screen.dart';
import '../../features/gallery/presentation/screens/gallery_screen.dart';
import '../../features/gallery/presentation/screens/photo_viewer_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../app_shell.dart';
import 'route_paths.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Top-level GoRouter configuration with a stateful bottom navigation shell.
final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: RoutePaths.gallery,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RoutePaths.gallery,
              builder: (context, state) => const GalleryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RoutePaths.albums,
              builder: (context, state) => const AlbumsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RoutePaths.search,
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RoutePaths.settings,
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: RoutePaths.albumDetail,
      builder: (context, state) {
        final albumId = state.pathParameters['albumId'] ?? '';
        return AlbumDetailScreen(albumId: albumId);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: RoutePaths.photoViewer,
      pageBuilder: (context, state) {
        final photoId = state.pathParameters['photoId'] ?? '';
        final scope = state.extra as PhotoViewerArgs?;
        return CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 180),
          child: PhotoViewerScreen(
            initialPhotoId: photoId,
            photoIds: scope?.photoIds,
            heroPrefix: scope?.heroPrefix ?? 'gallery',
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );
      },
    ),
  ],
);

/// Optional route extras controlling the viewer swipe list and hero prefix.
class PhotoViewerArgs {
  const PhotoViewerArgs({
    this.photoIds,
    this.heroPrefix = 'gallery',
  });

  final List<String>? photoIds;
  final String heroPrefix;
}
