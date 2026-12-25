import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/picora_bottom_nav.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/signup_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/discover/discover_screen.dart';
import 'features/home/home_screen.dart';
import 'features/map/map_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/saved/saved_screen.dart';
import 'state/picora_controller.dart';

class PicoraApp extends StatefulWidget {
  const PicoraApp({super.key, required this.controller});

  final PicoraController controller;

  @override
  State<PicoraApp> createState() => _PicoraAppState();
}

class _PicoraAppState extends State<PicoraApp> {
  bool _showSignUp = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PicoraController>.value(
      value: widget.controller,
      child: Consumer<PicoraController>(
        builder: (context, ctrl, child) {
          final Widget screen;
          if (ctrl.showSplash) {
            screen = SplashScreen(
              key: const ValueKey('splash'),
              onComplete: ctrl.completeSplash,
            );
          } else if (!ctrl.isSignedIn) {
            screen = _showSignUp
                ? SignUpScreen(
                    key: const ValueKey('signup'),
                    onBackToLogin: () => setState(() => _showSignUp = false),
                    onCreateAccount: ({
                      required name,
                      required email,
                      required password,
                    }) =>
                        ctrl.registerAccount(
                      name: name,
                      email: email,
                      password: password,
                    ),
                    onEnterAccount: (account) async {
                      setState(() => _showSignUp = false);
                      await ctrl.enterSessionForAccount(account);
                    },
                  )
                : LoginScreen(
                    key: const ValueKey('login'),
                    onOpenSignUp: () => setState(() => _showSignUp = true),
                    onCheckEmailExists: ctrl.accountEmailExists,
                    onSignIn: ({
                      required email,
                      required password,
                      required rememberMe,
                    }) async {
                      final res = await ctrl.signIn(
                        email: email,
                        password: password,
                        rememberMe: rememberMe,
                      );
                      return res.errorMessage;
                    },
                    onProviderSignIn: ({
                      required provider,
                      required name,
                      required email,
                    }) async {
                      final res = await ctrl.signInWithProvider(
                        provider: provider,
                        name: name,
                        email: email,
                      );
                      return res.errorMessage;
                    },
                  );
          } else if (!ctrl.onboardingDone) {
            screen = OnboardingScreen(
              key: const ValueKey('onboarding'),
              onFinished: ctrl.completeOnboarding,
            );
          } else {
            screen = const _PicoraShell(key: ValueKey('shell'));
          }

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            locale: Locale(ctrl.languageCode),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ctrl.themeMode,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 520),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final scale = Tween<double>(begin: 0.985, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: scale, child: child),
                );
              },
              child: screen,
            ),
          );
        },
      ),
    );
  }
}

class _PicoraShell extends StatefulWidget {
  const _PicoraShell({super.key});

  @override
  State<_PicoraShell> createState() => _PicoraShellState();
}

class _PicoraShellState extends State<_PicoraShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(
            onOpenSearch: () => setState(() => _tabIndex = 1),
            onOpenMap: () => setState(() => _tabIndex = 2),
          ),
          const DiscoverScreen(),
          const MapScreen(),
          SavedScreen(onExplore: () => setState(() => _tabIndex = 1)),
          ProfileScreen(onOpenSaved: () => setState(() => _tabIndex = 3)),
        ],
      ),
      bottomNavigationBar: PicoraBottomNav(
        currentIndex: _tabIndex,
        onSelect: (index) => setState(() => _tabIndex = index),
      ),
    );
  }
}
