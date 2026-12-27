import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/strength_spotter_app.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  final AppController controller = AppController();
  await controller.init();
  runApp(StrengthSpotterApp(controller: controller));
}
