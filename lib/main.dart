import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/bulk_spells.dart';
import 'data/foreground_keeper.dart';
import 'data/mlkit_engine.dart';
import 'data/translator.dart';
import 'i18n/l10n.dart';
import 'state/app_state.dart';
import 'ui/home_page.dart';
import 'ui/palettes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Traducción automática de hechizos sin traducción de fábrica (wikidot, propios).
  AutoTranslator.instance.engine = mlKitEngine();
  // La descarga en lote sigue al salir de la app (servicio con notificación).
  BulkSpells.instance.keepAlive = ForegroundKeeper();
  final state = AppState();
  await state.load();
  runApp(DndApp(state: state));
}

class DndApp extends StatelessWidget {
  const DndApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      // Se vuelve a construir al cambiar la paleta en Ajustes.
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'DND Sheet Helper',
          debugShowCheckedModeBanner: false,
          // Textos propios de Flutter (calendario, reloj, menú de copiar y pegar): en español
          // también en el modo mixto.
          locale: Locale(L.lang == AppLang.en ? 'en' : 'es'),
          supportedLocales: const [Locale('en'), Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: lightTheme(state.settings.palette),
          darkTheme: darkTheme(),
          home: const HomePage(),
        ),
      ),
    );
  }
}
