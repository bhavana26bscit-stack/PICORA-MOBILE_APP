import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repositories/picora_storage.dart';
import 'state/picora_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await PicoraStorage.create();
  final controller = PicoraController(storage: storage);
  runApp(PicoraApp(controller: controller));
}
