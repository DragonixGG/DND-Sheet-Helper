import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/sheet_tab.dart';

void main() {
  test('la libreta (lore) se guarda y se carga, y falta en datos antiguos', () {
    final c = Character.khorath()..set('lore', 'Nació en una isla.');
    final back = Character.fromJson(c.toJson());
    expect(back.lore, 'Nació en una isla.');
    expect(back.get('lore'), 'Nació en una isla.');

    final old = c.toJson()
      ..remove('lore')
      ..remove('lorePages');
    expect(Character.fromJson(old).lore, '');
    expect(Character.fromJson(old).lorePages, isEmpty);
  });

  test('v11: el texto de la libreta de antes pasa a ser la primera página', () {
    // Guardado de la v10: solo 'lore', sin páginas.
    final v10 = Character.khorath().toJson()
      ..remove('lorePages')
      ..['lore'] = 'Mi historia';
    final c = Character.fromJson(v10);
    expect(c.lorePages.length, 1);
    expect(c.lorePages.first.text, 'Mi historia');
    expect(c.lorePages.first.title, '');

    // Varias páginas: ida y vuelta, cada una con su título y texto.
    final st = AppState()..character = c;
    final id = st.addLorePage();
    st.change('loreTitle:$id', 'Aliados');
    st.change('loreText:$id', 'Mira, la posadera.');
    final back = Character.fromJson(st.character.toJson());
    expect(back.lorePages.map((p) => p.title), ['', 'Aliados']);
    expect(back.lorePages[1].text, 'Mira, la posadera.');
    expect(back.lore, 'Mi historia'); // la primera sigue igual
    // La libreta no va al historial.
    expect(st.history, isEmpty);

    st.deleteLorePage(id);
    expect(st.character.lorePages.length, 1);

    // Migración desde la v10: los datos no cambian.
    final m = AppState()..character = Character.fromJson(v10);
    m.migrate(10);
    expect(m.character.lore, 'Mi historia');
    expect(m.toSaveJson()['dataVersion'], AppState.dataVersion);
  });

  testWidgets('libreta: pestañas, texto plegado con "Ver más" y página nueva', (tester) async {
    L.lang = AppLang.es;
    final long = List.generate(20, (i) => 'Línea $i de la historia.').join('\n');
    final st = AppState()..character = (Character.khorath()..lore = long);
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: SheetTab())),
    ));
    await tester.scrollUntilVisible(find.text(L.t('show_more')), 300,
        scrollable: find.byType(Scrollable).first);
    // Plegada: solo el principio y el botón "Ver más".
    expect(find.text(L.t('lore_first')), findsOneWidget);
    await tester.ensureVisible(find.text(L.t('show_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L.t('show_more')));
    await tester.pumpAndSettle();
    expect(find.text(L.t('show_less')), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);

    // Página nueva: aparece su pestaña.
    await tester.ensureVisible(find.byTooltip(L.t('lore_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(L.t('lore_add')));
    await tester.pumpAndSettle();
    expect(st.character.lorePages.length, 2);
    expect(find.text(L.t('lore_page').replaceAll('%s', '2')), findsOneWidget);
  });
}
