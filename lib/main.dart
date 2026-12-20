import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/settings/settings_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupInjection();
  final SettingsCubit settings = await SettingsCubit.load();
  runApp(IsnadApp(settingsCubit: settings));
}
