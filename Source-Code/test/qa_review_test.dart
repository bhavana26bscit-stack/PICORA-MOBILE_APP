import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:picora/app.dart';
import 'package:picora/core/localization/app_localizations.dart';
import 'package:picora/core/theme/app_theme.dart';
import 'package:picora/core/widgets/picora_bottom_nav.dart';
import 'package:picora/data/repositories/picora_storage.dart';
import 'package:picora/data/services/local_auth_service.dart';
import 'package:picora/features/discover/place_detail_screen.dart';
import 'package:picora/features/notifications/notifications_screen.dart';
import 'package:picora/features/search/global_search_screen.dart';
import 'package:picora/features/settings/settings_screen.dart';
import 'package:picora/state/picora_controller.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PicoraController> _makeController({String lang = 'en'}) async {
  SharedPreferences.setMockInitialValues({
    'picora_onboarding_done_v1': true,
    'picora_language_code_v1': lang,
  });
  final storage = await PicoraStorage.create();
  final ctrl = PicoraController(storage: storage);
  await ctrl.signIn(
    email: LocalAuthService.demoEmail,
    password: LocalAuthService.demoPassword,
  );
  ctrl.completeSplash();
  ctrl.completeOnboarding();
  ctrl.setLanguageCode(lang);
  return ctrl;
}

Widget _wrapScreen(PicoraController ctrl, Widget child) {
  return ChangeNotifierProvider<PicoraController>.value(
    value: ctrl,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(ctrl.languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.light(),
      home: child,
    ),
  );
}

void main() {
  for (final lang in ['en', 'ta', 'hi']) {
    final tr = AppLocalizations(lang);

    group('PICORA Culture & Heritage QA ($lang)', () {
      testWidgets('All 5 pages navigate and translate cleanly with zero overflow',
          (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final ctrl = await _makeController(lang: lang);
        await tester.pumpWidget(PicoraApp(controller: ctrl));
        await tester.pumpAndSettle();

        final labels = [
          tr.navHome,
          tr.navExplore,
          tr.navGallery,
          tr.navSaved,
          tr.navProfile,
        ];

        for (final label in labels) {
          final navItem = find.descendant(
            of: find.byType(PicoraBottomNav),
            matching: find.text(label),
          );
          expect(navItem, findsOneWidget);
          await tester.tap(navItem);
          await tester.pumpAndSettle();
        }
      });

      testWidgets('Secondary pages render cleanly in $lang with zero overflow',
          (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final ctrl = await _makeController(lang: lang);
        final firstId = ctrl.activePhotos.first.id;

        for (final screen in [
          PlaceDetailScreen(photoId: firstId),
          const GlobalSearchScreen(),
          const NotificationsScreen(),
          const SettingsScreen(),
        ]) {
          await tester.pumpWidget(_wrapScreen(ctrl, screen));
          await tester.pumpAndSettle();
        }
      });
    });
  }

  testWidgets('Culture Gallery filters categories, switches view, and saves',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ctrl = await _makeController(lang: 'en');
    await tester.pumpWidget(PicoraApp(controller: ctrl));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(PicoraBottomNav),
      matching: find.text('Gallery'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('CURATED PLATES'), findsOneWidget);
    expect(find.text('Culture Gallery'), findsOneWidget);
    expect(find.text('12 plates'), findsOneWidget);

    // Filter to Dance category
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dance'));
    await tester.pumpAndSettle();
    expect(find.text('2 plates'), findsOneWidget);
    expect(find.text('Bharatanatyam Classical Dance'), findsOneWidget);

    // Toggle compact plate grid view
    await tester.tap(find.byTooltip('Plates'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cards'), findsOneWidget);
  });
}
