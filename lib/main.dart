import 'package:flutter/material.dart';

import 'data/mlkit_engine.dart';
import 'data/translator.dart';
import 'state/app_state.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Traducción automática de hechizos sin traducción de fábrica (wikidot, propios).
  AutoTranslator.instance.engine = mlKitEngine();
  final state = AppState();
  await state.load();
  runApp(DndApp(state: state));
}

class DndApp extends StatelessWidget {
  const DndApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF8B1E1E);
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'DND Sheet Helper',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: seed,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
