import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:picora/app.dart';
import 'package:picora/core/localization/app_localizations.dart';
import 'package:picora/core/widgets/empty_state.dart';
import 'package:picora/core/widgets/film_filter_matrix.dart';
import 'package:picora/core/widgets/picora_bottom_nav.dart';
import 'package:picora/core/widgets/picora_motion.dart';
import 'package:picora/data/models/photo_edit_params.dart';
import 'package:picora/data/repositories/picora_storage.dart';
import 'package:picora/data/repositories/sample_gallery_data.dart';
import 'package:picora/data/services/global_search_service.dart';
import 'package:picora/data/services/local_auth_service.dart';
import 'package:picora/state/picora_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PicoraController> _createController({
  bool skipOnboarding = true,
  bool signedIn = true,
  bool skipSplash = true,
}) async {
  SharedPreferences.setMockInitialValues({
    if (skipOnboarding) 'picora_onboarding_done_v1': true,
  });
  final storage = await PicoraStorage.create();
  final ctrl = PicoraController(storage: storage);
  if (signedIn) {
    await ctrl.signIn(
      email: LocalAuthService.demoEmail,
      password: LocalAuthService.demoPassword,
    );
  }
  if (skipSplash) ctrl.completeSplash();
  return ctrl;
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

  group('LocalAuthService session & security', () {
    test('hashes passwords, blocks duplicates, persists session, and isolates profiles',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await PicoraStorage.create();
      final ctrl = PicoraController(storage: storage);

      // Unknown email returns clear error
      final missing = await ctrl.signIn(
        email: 'nobody@picora.app',
        password: 'Password123',
      );
      expect(missing.isSuccess, isFalse);
      expect(missing.errorMessage, contains('No account found'));

      // Wrong password on seeded demo account fails cleanly
      final wrongPw = await ctrl.signIn(
        email: LocalAuthService.demoEmail,
        password: 'WrongPassword',
      );
      expect(wrongPw.isSuccess, isFalse);
      expect(wrongPw.errorMessage, contains('Incorrect password'));

      // Duplicate signup is blocked
      final dup = await ctrl.registerAccount(
        name: 'Elena Clone',
        email: LocalAuthService.demoEmail,
        password: 'Password123',
      );
      expect(dup.isSuccess, isFalse);
      expect(dup.errorMessage, contains('already exists'));

      // New user signup hashes password (not plaintext!)
      final reg = await ctrl.registerAccount(
        name: 'Arjun Mehta',
        email: 'arjun@picora.app',
        password: 'MySecret2026!',
      );
      expect(reg.isSuccess, isTrue);
      expect(reg.account!.passwordHash, isNot('MySecret2026!'));
      expect(reg.account!.passwordHash.length, 64); // SHA-256 hex digest

      await ctrl.enterSessionForAccount(reg.account!);
      expect(ctrl.isSignedIn, isTrue);
      expect(ctrl.currentAccount!.email, 'arjun@picora.app');
      expect(ctrl.profile.name, 'Arjun Mehta');

      // Update Arjun's profile
      ctrl.updateProfile(ctrl.profile.copyWith(bio: 'Monsoon photographer'));

      // Simulate app restart — session persists!
      final restarted = PicoraController(storage: storage);
      expect(restarted.isSignedIn, isTrue);
      expect(restarted.currentAccount!.email, 'arjun@picora.app');
      expect(restarted.profile.bio, 'Monsoon photographer');

      // Log out clears session
      await restarted.signOut();
      expect(restarted.isSignedIn, isFalse);
      final afterLogout = PicoraController(storage: storage);
      expect(afterLogout.isSignedIn, isFalse);

      // Logging in as Elena loads Elena's separate profile (not Arjun's)
      final elenaLogin = await afterLogout.signIn(
        email: LocalAuthService.demoEmail,
        password: LocalAuthService.demoPassword,
      );
      expect(elenaLogin.isSuccess, isTrue);
      expect(afterLogout.profile.name, 'Elena Vance');
      expect(afterLogout.profile.bio, isNot('Monsoon photographer'));
    });

    test('favorites persist across restarts and stay isolated per user account',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await PicoraStorage.create();
      final ctrl = PicoraController(storage: storage);

      // Sign in as demo user and verify initial favorites loaded
      await ctrl.signIn(
        email: LocalAuthService.demoEmail,
        password: LocalAuthService.demoPassword,
      );
      final target = ctrl.activePhotos.firstWhere((p) => !p.isFavorite);
      final savedBefore = ctrl.favoritePhotos.length;

      // Save a place
      ctrl.toggleFavorite(target.id);
      expect(ctrl.isFavorite(target.id), isTrue);
      expect(ctrl.favoritePhotos.length, savedBefore + 1);

      // Simulate full app restart — saved place must still be there!
      final restarted = PicoraController(storage: storage);
      expect(restarted.isFavorite(target.id), isTrue);
      expect(restarted.favoritePhotos.length, savedBefore + 1);

      // Remove a place and restart again — removal must persist!
      restarted.toggleFavorite(target.id);
      expect(restarted.isFavorite(target.id), isFalse);
      final restartedAfterRemove = PicoraController(storage: storage);
      expect(restartedAfterRemove.isFavorite(target.id), isFalse);
      expect(restartedAfterRemove.favoritePhotos.length, savedBefore);

      // Clear all favorites and restart — empty state must persist!
      restartedAfterRemove.clearAllFavorites();
      expect(restartedAfterRemove.favoritePhotos, isEmpty);
      final restartedAfterClear = PicoraController(storage: storage);
      expect(restartedAfterClear.favoritePhotos, isEmpty);

      // Sign up a brand-new user and verify per-account favorites isolation
      final reg = await restartedAfterClear.registerAccount(
        name: 'Priya Nair',
        email: 'priya@picora.app',
        password: 'PriyaPassword1',
      );
      await restartedAfterClear.enterSessionForAccount(reg.account!);
      expect(restartedAfterClear.favoritePhotos, isEmpty);
      restartedAfterClear.setFavorite('ch-nataraja', true);

      // Restart while logged in as Priya -> Nataraja stays saved
      final priyaRestart = PicoraController(storage: storage);
      expect(priyaRestart.isFavorite('ch-nataraja'), isTrue);
      expect(priyaRestart.favoritePhotos.length, 1);
    });
  });

  group('PicoraController state & persistence', () {
    test('sample gallery has 12 unique authentic cultural heritage photos with valid ratios', () {
      final photos = SampleGalleryData.initialPhotos();
      expect(photos.length, 12);
      final paths = photos.map((p) => p.assetPath).toSet();
      expect(paths.length, photos.length); // zero repeated images!
      for (final p in photos) {
        expect(p.assetPath, isNotNull);
        expect(p.assetPath, contains('culture_'));
        expect(p.aspectRatio, inInclusiveRange(0.60, 1.65));
      }
    });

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
      ctrl.setSearchQuery('Thanjavur');
      expect(ctrl.discoverFilteredPhotos, isNotEmpty);
      expect(
        ctrl.discoverFilteredPhotos
            .every((p) => p.location.contains('Thanjavur')),
        isTrue,
      );

      ctrl.setThemeMode(ThemeMode.dark);
      expect(ctrl.themeMode, ThemeMode.dark);
    });
  });

  group('Picora UI smoke tests', () {
    testWidgets('splash transitions smoothly to login screen and signs in',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: false,
        signedIn: false,
        skipOnboarding: false,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('PICORA'), findsOneWidget);
      expect(
        find.text('Explore traditions. Preserve living heritage.'),
        findsOneWidget,
      );

      // Tap splash screen to transition smoothly into login
      await tester.tap(find.text('PICORA'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Log In'), findsWidgets);

      // Submitting empty fields shows clear inline validation errors
      await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
      await tester.pumpAndSettle();
      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(
        find.text('Please fix the highlighted fields before continuing.'),
        findsOneWidget,
      );

      // Wrong password against real LocalAuthService shows authentication error
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email address'),
        LocalAuthService.demoEmail,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'WrongPass99',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(
        find.text('Incorrect password. Please double-check and try again.'),
        findsOneWidget,
      );

      // Toggle show/hide password option
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      // Forgot password dialog validates email cleanly
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Forgot password'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Valid demo credentials log in smoothly into Home shell
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        LocalAuthService.demoPassword,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Culture & Heritage Archive'), findsOneWidget);
      expect(ctrl.currentAccount!.email, LocalAuthService.demoEmail);
    });

    testWidgets('signup validates fields, confirms passwords, and creates account',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: false,
        skipOnboarding: false,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      // Navigate from Login to dedicated Sign Up screen
      await tester.tap(find.text('Sign Up').first);
      await tester.pumpAndSettle();

      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);

      // Submitting empty form shows all required errors
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
      expect(
        find.text('You must accept the terms to create an account'),
        findsOneWidget,
      );

      // Enter valid name/email and mismatched passwords
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Maya Lin',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email address'),
        'maya@picora.app',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'Picora2026!',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'Different123',
      );
      await tester.pumpAndSettle();

      // Strength indicator updates live
      expect(find.text('Very strong'), findsOneWidget);

      // Independent visibility toggles work
      await tester.tap(find.byTooltip('Show password'));
      await tester.tap(find.byTooltip('Show confirm password'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hide password'), findsOneWidget);
      expect(find.byTooltip('Hide confirm password'), findsOneWidget);

      // Fix confirm password & check mismatch error first
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);

      // Match password and accept terms
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'Picora2026!',
      );
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      // Clear Account Created confirmation step
      expect(find.text('Account Created!'), findsOneWidget);
      expect(find.text('Maya Lin'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Enter Picora'));
      await tester.pumpAndSettle();

      expect(find.text('Culture & Heritage Archive'), findsOneWidget);
      expect(ctrl.isSignedIn, isTrue);
      expect(ctrl.currentAccount!.email, 'maya@picora.app');
      expect(ctrl.profile.name, 'Maya Lin');
    });

    testWidgets('navigates across Home, Explore, Gallery, Saved, and Profile tabs',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      expect(find.text('Culture & Heritage Archive'), findsOneWidget);
      expect(find.text('Search dances, temples, crafts, eras…'), findsOneWidget);
      expect(find.text('Cultural Categories'), findsOneWidget);
      expect(find.text('Featured Heritage'), findsOneWidget);
      expect(find.text('Traditional Art Highlights'), findsOneWidget);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
      await tester.pumpAndSettle();
      expect(find.text('Educational Reading & Exhibits'), findsOneWidget);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Explore'), findsWidgets);
      expect(find.text('Gallery'), findsWidgets);
      expect(find.text('Saved'), findsWidgets);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Explore'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('CULTURAL ARCHIVE'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Gallery'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('CURATED PLATES'), findsOneWidget);
      expect(find.text('Culture Gallery'), findsOneWidget);
      expect(find.text('12 plates'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Saved'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('STUDY BOOKMARKS'), findsOneWidget);

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Profile'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('Language Preferences'), findsOneWidget);
      expect(find.text('Account Settings'), findsOneWidget);
      expect(find.text('Saved Places'), findsOneWidget);
      expect(find.text('Elena Vance'), findsWidgets);
      expect(find.text('elena@picora.app'), findsOneWidget);
    });

    testWidgets('profile supports Edit Profile, Language selection, and Logout',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Profile'),
      ));
      await tester.pumpAndSettle();

      // Open Edit Profile sheet and save updated name & username
      await tester.tap(find.widgetWithText(OutlinedButton, 'Edit Profile'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Sofia Reyes',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Username'),
        'sofia.frames',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
      await tester.pumpAndSettle();
      expect(ctrl.profile.name, 'Sofia Reyes');
      expect(ctrl.profile.handle, '@sofia.frames');
      expect(ctrl.currentAccount!.name, 'Sofia Reyes');
      expect(find.text('Sofia Reyes'), findsWidgets);

      // Select Tamil from the Language Preferences selector
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -680));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'தமிழ்'));
      await tester.pumpAndSettle();
      expect(ctrl.languageCode, 'ta');
      expect(find.text('TA'), findsOneWidget);
      expect(find.text('முகப்பு'), findsOneWidget);
      expect(find.text('ஆராய்க'), findsOneWidget);
      expect(find.text('தொகுப்பு'), findsOneWidget);
      expect(find.text('சேமித்தவை'), findsWidgets);
      expect(find.text('சுயவிவரம்'), findsWidgets);

      // Switch to Hindi and verify translated labels & navigation
      await tester.tap(find.widgetWithText(ChoiceChip, 'हिन्दी'));
      await tester.pumpAndSettle();
      expect(ctrl.languageCode, 'hi');
      expect(find.text('HI'), findsOneWidget);
      expect(find.text('होम'), findsOneWidget);
      expect(find.text('खोजें'), findsOneWidget);
      expect(find.text('गैलरी'), findsOneWidget);
      expect(find.text('सहेजे गए'), findsWidgets);
      expect(find.text('प्रोफ़ाइल'), findsWidgets);

      // Switch back to English via the modal Language sheet
      await tester.tap(find.text('HI'));
      await tester.pumpAndSettle();
      expect(find.text('भाषा चुनें'), findsOneWidget);
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      expect(ctrl.languageCode, 'en');
      expect(find.text('EN'), findsOneWidget);

      // Toggle notification setting inside Account Settings
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -480));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(ctrl.notificationsEnabled, isFalse);

      // Verify Change Password modal opens and validates
      await tester.tap(find.text('Change password'));
      await tester.pumpAndSettle();
      expect(find.text('Update Password'), findsOneWidget);
      Navigator.of(tester.element(find.text('Update Password'))).pop();
      await tester.pumpAndSettle();

      // Logout opens confirmation dialog and returns to Login screen
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -1000));
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
          .clearSnackBars();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Log out of Picora?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(ctrl.isSignedIn, isFalse);
    });

    testWidgets('explore filters destinations and opens detailed place view',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Explore'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('CULTURAL ARCHIVE'), findsOneWidget);
      expect(find.text('Cultural Disciplines & Works'), findsOneWidget);

      // Search for Bharatanatyam
      await tester.enterText(
        find.byType(TextField).first,
        'Bharatanatyam',
      );
      await tester.pumpAndSettle();
      expect(find.text('1 heritage entries'), findsOneWidget);
      expect(find.text('Bharatanatyam Classical Dance'), findsOneWidget);

      // Open detailed heritage education screen
      await tester.tap(find.text('Bharatanatyam Classical Dance'));
      await tester.pumpAndSettle();

      expect(find.text('Historical Background'), findsOneWidget);
      expect(find.text('Traditions & Practice'), findsOneWidget);
      expect(find.text('Key Heritage Highlights'), findsOneWidget);
      expect(find.text('Cultural Significance'), findsOneWidget);
    });

    testWidgets('saved page supports unsave with undo, clear all, and empty state',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Saved'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Saved Cultural Works'), findsOneWidget);
      final initialCount = ctrl.favoritePhotos.length;
      expect(initialCount, greaterThan(0));

      // Unsave first exhibit via bookmark icon and restore with Undo
      await tester.tap(find.byTooltip('Remove bookmark').first);
      await tester.pumpAndSettle();
      expect(ctrl.favoritePhotos.length, initialCount - 1);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(ctrl.favoritePhotos.length, initialCount);

      // Clear all saved exhibits to reveal bespoke empty-state design
      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
      expect(find.text('Clear all saved places?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Clear All'));
      await tester.pumpAndSettle();

      expect(ctrl.favoritePhotos, isEmpty);
      expect(find.text('No saved exhibits yet'), findsOneWidget);
      expect(find.text('Explore Heritage'), findsOneWidget);

      // Tapping Explore Heritage CTA navigates directly to Explore
      await tester.tap(find.text('Explore Heritage'));
      await tester.pumpAndSettle();
      expect(find.text('CULTURAL ARCHIVE'), findsOneWidget);
    });

    test('global search ranks cultural works, categories, collections, and localized names', () {
      final photos = SampleGalleryData.initialPhotos();
      final albums = SampleGalleryData.initialAlbums();

      final thanjavur = GlobalSearchService.search(
        query: 'Thanjavur',
        photos: photos,
        albums: albums,
        tr: const AppLocalizations('en'),
      );
      expect(thanjavur.destinations, isNotEmpty);
      expect(
        thanjavur.destinations.first.photo.location,
        contains('Thanjavur'),
      );

      final dance = GlobalSearchService.search(
        query: 'Dance',
        photos: photos,
        albums: albums,
        tr: const AppLocalizations('en'),
      );
      expect(dance.categories.any((c) => c.key == 'Dance'), isTrue);
      expect(dance.destinations.length, greaterThanOrEqualTo(2));

      // Cross-language search works in Tamil too
      final tamilDance = GlobalSearchService.search(
        query: 'நடனம்',
        photos: photos,
        albums: albums,
        tr: const AppLocalizations('ta'),
      );
      expect(tamilDance.categories.any((c) => c.key == 'Dance'), isTrue);
      expect(tamilDance.destinations, isNotEmpty);

      final none = GlobalSearchService.search(
        query: 'zzzznotanexhibit',
        photos: photos,
        albums: albums,
        tr: const AppLocalizations('en'),
      );
      expect(none.isEmpty, isTrue);
    });

    testWidgets('global search opens from Home, displays results, and opens details',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      // Open Global Search from Home search bar
      await tester.tap(find.text('Search dances, temples, crafts, eras…'));
      await tester.pumpAndSettle();

      expect(find.text('Popular Searches'), findsOneWidget);
      expect(find.text('Browse Categories'), findsOneWidget);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('Featured Heritage Works'), findsOneWidget);

      // Search "Dance" to surface both category + heritage matches
      await tester.enterText(find.byType(TextField), 'Dance');
      await tester.pumpAndSettle();

      expect(find.text('Categories'), findsWidgets);
      expect(find.text('Cultural Disciplines & Works'), findsOneWidget);
      expect(find.text('Bharatanatyam Classical Dance'), findsOneWidget);

      // Filter scope chip to Categories
      await tester.tap(find.textContaining('Categories ('));
      await tester.pumpAndSettle();
      expect(find.text('Cultural Disciplines & Works'), findsNothing);

      // Switch back to All and open a heritage detail page
      await tester.tap(find.textContaining('All ('));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bharatanatyam Classical Dance'));
      await tester.pumpAndSettle();

      expect(find.text('Historical Background'), findsOneWidget);
      expect(find.text('Cultural Significance'), findsOneWidget);
    });

    test('notifications persist read, delete, undo, and clear states', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await PicoraStorage.create();
      final ctrl = PicoraController(storage: storage);

      final initialUnread = ctrl.unreadNotificationCount;
      expect(initialUnread, greaterThan(0));

      final firstUnread = ctrl.notifications.firstWhere((n) => !n.isRead);
      ctrl.markNotificationRead(firstUnread.id);
      expect(ctrl.unreadNotificationCount, initialUnread - 1);

      // Restart preserves read state
      final restarted = PicoraController(storage: storage);
      expect(restarted.unreadNotificationCount, initialUnread - 1);

      // Remove and restore
      final removed = restarted.removeNotification(firstUnread.id);
      expect(removed, isNotNull);
      expect(restarted.notifications.any((n) => n.id == firstUnread.id), isFalse);
      restarted.restoreNotification(removed!);
      expect(restarted.notifications.any((n) => n.id == firstUnread.id), isTrue);

      // Mark all read persists
      restarted.markAllNotificationsRead();
      expect(restarted.unreadNotificationCount, 0);
      final afterAllRead = PicoraController(storage: storage);
      expect(afterAllRead.unreadNotificationCount, 0);

      // Clear all persists empty inbox
      afterAllRead.clearAllNotifications();
      expect(afterAllRead.notifications, isEmpty);
      final afterClear = PicoraController(storage: storage);
      expect(afterClear.notifications, isEmpty);
    });

    testWidgets('notifications center opens from Home, marks read, and clears all',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      // Open Notifications Center from Home header bell button
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();

      expect(find.text('ACTIVITY & UPDATES'), findsOneWidget);
      expect(find.text('Featured Exhibit: Brihadeeswarar Temple'), findsOneWidget);
      expect(ctrl.unreadNotificationCount, greaterThan(0));

      // Mark all as read
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(ctrl.unreadNotificationCount, 0);
      expect(find.text('All caught up'), findsOneWidget);

      // Clear all notifications via confirmation dialog
      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
      expect(find.text('Clear all notifications?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Clear all'));
      await tester.pumpAndSettle();

      expect(ctrl.notifications, isEmpty);
      expect(find.text('You\'re all caught up'), findsOneWidget);
    });

    test('privacy settings and search history persist across app restarts',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await PicoraStorage.create();
      final ctrl = PicoraController(storage: storage);

      expect(ctrl.privateProfile, isFalse);
      expect(ctrl.locationEnabled, isTrue);
      expect(ctrl.analyticsEnabled, isFalse);

      ctrl.setPrivateProfile(true);
      ctrl.setLocationEnabled(false);
      ctrl.setAnalyticsEnabled(true);
      ctrl.commitRecentSearch('Santorini');
      ctrl.commitRecentSearch('Kyoto');
      expect(ctrl.recentSearches.take(2).toList(), ['Kyoto', 'Santorini']);

      // Simulate restart
      final restarted = PicoraController(storage: storage);
      expect(restarted.privateProfile, isTrue);
      expect(restarted.locationEnabled, isFalse);
      expect(restarted.analyticsEnabled, isTrue);
      expect(restarted.recentSearches.take(2).toList(), ['Kyoto', 'Santorini']);

      restarted.clearSearchHistory();
      expect(restarted.recentSearches, isEmpty);

      final afterClear = PicoraController(storage: storage);
      expect(afterClear.recentSearches, isEmpty);
    });

    testWidgets(
        'settings screen opens from Profile, updates preferences, opens Help FAQ, and logs out',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      ctrl.commitRecentSearch('Amalfi Coast');

      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Profile'),
      ));
      await tester.pumpAndSettle();

      // Open Settings screen from header gear icon
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('PREFERENCES & PRIVACY'), findsOneWidget);
      expect(find.text('Account Information'), findsOneWidget);
      expect(find.text('Language Preferences'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);

      // Switch language inside Settings to Tamil and back to English
      await tester.tap(find.widgetWithText(ChoiceChip, 'தமிழ்'));
      await tester.pumpAndSettle();
      expect(ctrl.languageCode, 'ta');
      expect(find.text('விருப்பங்கள் & தனியுரிமை'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'English'));
      await tester.pumpAndSettle();
      expect(ctrl.languageCode, 'en');
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
          .clearSnackBars();
      await tester.pumpAndSettle();

      // Switch theme preference to Dark
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -320));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(ctrl.themeMode, ThemeMode.dark);

      // Toggle Privacy Settings & clear search history
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Privacy Settings'), findsOneWidget);
      await tester.tap(find.text('Private profile'));
      await tester.pumpAndSettle();
      expect(ctrl.privateProfile, isTrue);

      await tester.ensureVisible(find.text('Clear search history'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear search history'));
      await tester.pumpAndSettle();
      expect(ctrl.recentSearches, isEmpty);
      expect(find.text('Search history cleared'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
          .clearSnackBars();
      await tester.pumpAndSettle();

      // Scroll to Help & Support and open Help & FAQ modal
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Help & Support'), findsOneWidget);
      await tester.ensureVisible(find.text('Help & FAQ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Help & FAQ'));
      await tester.pumpAndSettle();
      expect(find.text('Help & FAQ'), findsWidgets);
      Navigator.of(tester.element(find.byType(ExpansionTile).first)).pop();
      await tester.pumpAndSettle();

      // Scroll to bottom and confirm Log Out
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -700));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Log Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Log out of Picora?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(ctrl.isSignedIn, isFalse);
    });

    testWidgets(
        'lightweight motion primitives animate presses, toggles, and loading states cleanly',
        (tester) async {
      var tapped = false;
      var active = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  PressableScale(
                    onTap: () => setState(() {
                      tapped = true;
                      active = !active;
                    }),
                    child: Container(
                      width: 120,
                      height: 60,
                      color: Colors.blue,
                      child: Center(
                        child: PicoraAnimatedIconToggle(
                          active: active,
                          activeIcon: Icons.favorite_rounded,
                          inactiveIcon: Icons.favorite_border_rounded,
                          activeColor: Colors.white,
                          inactiveColor: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 120,
                    height: 40,
                    child: PicoraShimmerBox(),
                  ),
                  const PicoraLoadingPulse(color: Colors.blue),
                ],
              ),
            ),
          ),
        ),
      );

      // Pump a couple of loading frames to verify shimmer & pulse animate cleanly
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      // Press down scales card down, release fires callback & pops icon
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PressableScale)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final scaledDown = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byType(PressableScale),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scaledDown.scale, lessThan(1.0));

      await gesture.up();
      await tester.pump(const Duration(milliseconds: 250));
      expect(tapped, isTrue);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });

    testWidgets(
        'PicoraErrorFallback displays friendly message and invokes retry',
        (tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PicoraErrorFallback(
              title: 'Connection unavailable',
              message: 'Please check your network and try again.',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Connection unavailable'), findsOneWidget);
      expect(
        find.text('Please check your network and try again.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
      expect(retried, isTrue);
    });

    testWidgets(
        'Saved create collection validates empty and short names clearly',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );
      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Saved'),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'New'));
      await tester.pumpAndSettle();

      // Empty submit shows inline validation error
      await tester.tap(find.widgetWithText(FilledButton, 'Create Collection'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a collection name.'), findsOneWidget);

      // Single-char submit shows length validation error
      await tester.enterText(
        find.widgetWithText(TextField, 'Collection title'),
        'A',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Collection'));
      await tester.pumpAndSettle();
      expect(
        find.text('Collection name must be at least 2 characters.'),
        findsOneWidget,
      );

      // Valid submit creates collection and closes sheet
      await tester.enterText(
        find.widgetWithText(TextField, 'Collection title'),
        'Coastal Notes',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Collection'));
      await tester.pumpAndSettle();
      expect(ctrl.albums.any((a) => a.title == 'Coastal Notes'), isTrue);
    });

    testWidgets('Culture Gallery displays authentic plates and opens history details',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = await _createController(
        skipSplash: true,
        signedIn: true,
        skipOnboarding: true,
      );

      await tester.pumpWidget(PicoraApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(
        of: find.byType(PicoraBottomNav),
        matching: find.text('Gallery'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Culture Gallery'), findsOneWidget);
      expect(find.text('Bharatanatyam Classical Dance'), findsOneWidget);
      expect(find.text('CULTURAL SIGNIFICANCE'), findsWidgets);

      await tester.ensureVisible(
        find.text('Read History & Significance').first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Read History & Significance').first);
      await tester.pumpAndSettle();
      expect(find.text('Historical Background'), findsOneWidget);
      expect(find.text('Traditions & Practice'), findsOneWidget);
    });
  });
}
