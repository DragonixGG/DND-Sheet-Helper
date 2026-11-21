import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/palettes.dart';
import 'package:hoja_dnd/ui/settings_page.dart';

void main() {
  test('la paleta se guarda; los ajustes viejos (sin paleta) quedan en la clásica', () {
    expect(Settings.fromJson({'lang': 'es'}).palette, 'classic');
    final s = Settings(palette: 'forest');
    expect(Settings.fromJson(s.toJson()).palette, 'forest');
    expect(paletteOf('no-existe').id, 'classic');
  });

  test('cada paleta da un tema claro con su fondo y todas tienen nombre', () {
    for (final p in palettes) {
      final t = lightTheme(p.id);
      expect(t.brightness, Brightness.light);
      if (p.surface != null) expect(t.colorScheme.surface, p.surface);
      expect(L.t('pal_${p.id}'), isNot('pal_${p.id}'));
    }
  });

  testWidgets('Ajustes: tocar una muestra cambia la paleta', (tester) async {
    final st = AppState();
    await tester.pumpWidget(AppScope(state: st, child: const MaterialApp(home: SettingsPage())));
    expect(find.byType(PaletteSwatch), findsNWidgets(palettes.length));
    await tester.tap(find.text(L.t('pal_sea')));
    await tester.pump();
    expect(st.settings.palette, 'sea');
  });
}
