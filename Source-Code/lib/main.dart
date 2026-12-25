import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/widgets/empty_state.dart';
import 'data/repositories/picora_storage.dart';
import 'state/picora_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Route unexpected framework errors away from raw red-screen dumps.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('Picora FlutterError: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Picora UncaughtError: $error');
    return true;
  };
  ErrorWidget.builder = (details) => const PicoraErrorFallback();

  try {
    final storage = await PicoraStorage.create();
    final controller = PicoraController(storage: storage);
    runApp(PicoraApp(controller: controller));
  } catch (error) {
    debugPrint('Picora startup failed: $error');
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: SafeArea(
            child: PicoraErrorFallback(
              title: 'Unable to open Picora',
              message:
                  'We could not load your local library. Please close and reopen the app.',
              onRetry: main,
            ),
          ),
        ),
      ),
    );
  }
}
