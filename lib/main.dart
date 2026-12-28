import 'package:material_ui/material_ui.dart';

import 'data/settings.dart';
import 'features/home/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  runApp(SettingsScope(settings: settings, child: const PhotoToolsApp()));
}

class PhotoToolsApp extends StatelessWidget {
  const PhotoToolsApp({super.key});

  ThemeData _theme(Brightness b) => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF3F51B5),
    brightness: b,
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PhotoTools',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: const HomePage(),
  );
}
