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

Future<PicoraController> _makeController({
  bool skipSplash = true,
  bool signedIn = true,
  bool skipOnboarding = true,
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
  if (skipOnboarding) ctrl.completeOnboarding();
  return ctrl;
}

class _DevicePreset {
  const _DevicePreset(this.name, this.size, {this.textScale = 1.0});
  final String name;
  final Size size;
  final double textScale;
}

const _presets = [
  _DevicePreset('compact_320x568', Size(320, 568)),
  _DevicePreset('narrow_360x800', Size(360, 800)),
  _DevicePreset('large_412x915', Size(412, 915)),
  _DevicePreset('tablet_768x1024', Size(768, 1024)),
  _DevicePreset('narrow_125pct_font', Size(360, 800), textScale: 1.25),
];

Widget _wrapScreen(
  PicoraController ctrl,
  Widget child, {
  double textScale = 1.0,
}) {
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
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: widget!,
      ),
      home: child,
    ),
  );
}

void main() {
  for (final preset in _presets) {
    group('Responsive layout @ ${preset.name}', () {
      testWidgets('Auth flow (Login & SignUp) renders without overflow',
          (tester) async {
        tester.view.physicalSize = preset.size;
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = preset.textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final ctrl = await _makeController(
          skipSplash: true,
          signedIn: false,
          skipOnboarding: false,
        );
        await tester.pumpWidget(PicoraApp(controller: ctrl));
        await tester.pumpAndSettle();
        expect(find.text('Welcome back'), findsOneWidget);

        // Open SignUp
        final signUpLink = find.widgetWithText(TextButton, 'Sign Up').last;
        await tester.ensureVisible(signUpLink);
        await tester.pumpAndSettle();
        await tester.tap(signUpLink);
        await tester.pumpAndSettle();
        expect(find.text('Create your account'), findsOneWidget);
      });

      testWidgets('All 5 main tabs render cleanly without overflow',
          (tester) async {
        tester.view.physicalSize = preset.size;
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = preset.textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final ctrl = await _makeController();
        await tester.pumpWidget(PicoraApp(controller: ctrl));
        await tester.pumpAndSettle();

        // Check all 5 tabs
        for (final label in ['Home', 'Explore', 'Gallery', 'Saved', 'Profile']) {
          await tester.tap(find.descendant(
            of: find.byType(PicoraBottomNav),
            matching: find.text(label),
          ));
          await tester.pumpAndSettle();
        }
      });

      testWidgets(
          'Secondary screens (PlaceDetail, Search, Notifications, Settings) render cleanly',
          (tester) async {
        tester.view.physicalSize = preset.size;
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = preset.textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final ctrl = await _makeController();
        final firstId = ctrl.activePhotos.first.id;

        for (final screen in [
          PlaceDetailScreen(photoId: firstId),
          const GlobalSearchScreen(),
          const NotificationsScreen(),
          const SettingsScreen(),
        ]) {
          await tester.pumpWidget(
            _wrapScreen(ctrl, screen, textScale: preset.textScale),
          );
          await tester.pumpAndSettle();
        }
      });
    });
  }
}
