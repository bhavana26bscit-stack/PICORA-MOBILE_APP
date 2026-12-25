import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/picora_bottom_nav.dart';
import 'features/albums/albums_screen.dart';
import 'features/create/import_photo_sheet.dart';
import 'features/discover/discover_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/profile_screen.dart';
import 'state/picora_controller.dart';

class PicoraApp extends StatelessWidget {
  const PicoraApp({super.key, required this.controller});

  final PicoraController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PicoraController>.value(
      value: controller,
      child: Consumer<PicoraController>(
        builder: (context, ctrl, child) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ctrl.themeMode,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: ctrl.onboardingDone
                  ? const _PicoraShell(key: ValueKey('shell'))
                  : OnboardingScreen(
                      key: const ValueKey('onboarding'),
                      onFinished: ctrl.completeOnboarding,
                    ),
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
          HomeScreen(onOpenSearch: () => setState(() => _tabIndex = 1)),
          const DiscoverScreen(),
          const AlbumsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: PicoraBottomNav(
        currentIndex: _tabIndex,
        onSelect: (index) => setState(() => _tabIndex = index),
        onCreateTap: () => showImportPhotoSheet(context),
      ),
    );
  }
}
