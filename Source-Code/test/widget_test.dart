import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:picora/app.dart';
import 'package:picora/core/widgets/film_filter_matrix.dart';
import 'package:picora/core/widgets/picora_bottom_nav.dart';
import 'package:picora/data/models/photo_edit_params.dart';
import 'package:picora/data/repositories/picora_storage.dart';
import 'package:picora/state/picora_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PicoraController> _createController({bool skipOnboarding = true}) async {
  SharedPreferences.setMockInitialValues(
    skipOnboarding ? {'picora_onboarding_done_v1': true} : {},
  );
  final storage = await PicoraStorage.create();
  return PicoraController(storage: storage);
}

void main() {
  group('FilmFilterMatrix & PhotoEditParams', () {
    test('identity params report unedited and round-trip JSON cleanly', () {
      const params = PhotoEditParams();
      expect(params.isEdited, isFalse);
      expect(FilmFilterMatrix.colorFilter(params), isNull);

      final edited = params.copyWith(
        presetId: 'noir',
        contrast: 0.25,
        saturation: -1.0,
        vignette: 0.2,
      );
      expect(edited.isEdited, isTrue);
      expect(FilmFilterMatrix.colorFilter(edited), isNotNull);

      final decoded = PhotoEditParams.fromJson(edited.toJson());
      expect(decoded.presetId, 'noir');
      expect(decoded.contrast, 0.25);
      expect(decoded.saturation, -1.0);
    });
  });

  group('PicoraController state & persistence', () {
    test('supports favorite toggling, trash/restore, and album CRUD', () async {
      final ctrl = await _createController();
      final first = ctrl.activePhotos.first;
      final beforeFav = first.isFavorite;

      ctrl.toggleFavorite(first.id);
      expect(ctrl.photoById(first.id)!.isFavorite, !beforeFav);

      final album = ctrl.createAlbum(
        title: 'Winter Light',
        subtitle: 'Crisp December shadows',
        accentHex: 0xFF1A56DB,
      );
      ctrl.togglePhotoInAlbum(first.id, album.id);
      expect(ctrl.photosInAlbum(album.id).any((p) => p.id == first.id), isTrue);

      ctrl.moveToTrash(first.id);
      expect(ctrl.trashedPhotos.any((p) => p.id == first.id), isTrue);
      expect(ctrl.activePhotos.any((p) => p.id == first.id), isFalse);

      ctrl.restoreFromTrash(first.id);
      expect(ctrl.activePhotos.any((p) => p.id == first.id), isTrue);

      ctrl.deleteAlbum(album.id);
      expect(ctrl.albumById(album.id), isNull);
    });

    test('filters library by search query and persists theme mode', () async {
      final ctrl = await _createController();
      ctrl.setSearchQuery('Kyoto');
      expect(ctrl.discoverFilteredPhotos, isNotEmpty);
      expect(
        ctrl.discoverFilteredPhotos.every((p) => p.location.contains('Kyoto')),
        isTrue,
      );

      ctrl.setThemeMode(ThemeMode.dark);
      expect(ctrl.themeMode, ThemeMode.dark);
    });
  });

  group('Picora UI smoke tests', () {
    testWidgets('onboarding transitions smoothly into Picora shell',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(skipOnboarding: false);
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      expect(find.text('picora'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Your visual journal'), findsOneWidget);
      expect(find.text('Recent Captures'), findsOneWidget);
    });

    testWidgets('navigates across Home, Explore, Map, Saved, and Profile tabs',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(skipOnboarding: true);
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      expect(find.text('Your visual journal'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Explore'), findsWidgets);
      expect(find.text('Map'), findsWidgets);
      expect(find.text('Saved'), findsWidgets);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.byIcon(Icons.explore_outlined),
      ));
      await tester.pumpAndSettle();
      expect(find.text('EXPLORE ARCHIVE'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.byIcon(Icons.map_outlined),
      ));
      await tester.pumpAndSettle();
      expect(find.text('PHOTO ATLAS'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.byIcon(Icons.bookmark_border_rounded),
      ));
      await tester.pumpAndSettle();
      expect(find.text('YOUR LIBRARY'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.byIcon(Icons.person_outline_rounded),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Elena Vance'), findsOneWidget);
    });
  });
}
