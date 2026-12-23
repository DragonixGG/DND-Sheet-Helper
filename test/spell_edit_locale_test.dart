import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/main.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/history_tab.dart';
import 'package:hoja_dnd/ui/home_page.dart';
import 'package:hoja_dnd/ui/spell_form_page.dart';

void main() {
  tearDown(() => L.lang = AppLang.mixed);

  testWidgets('editar un hechizo conserva su libro de origen', (tester) async {
    L.lang = AppLang.en;
    final entry = SpellEntry(
      id: 'wd:x',
      custom: Spell(id: 'wd:x', name: 'Test', level: 1, source: "Xanathar's Guide to Everything"),
    );
    final st = AppState()..character = Character(spells: [entry]);
    await tester.pumpWidget(AppScope(state: st, child: MaterialApp(home: SpellFormPage(entry: entry))));
    await tester.enterText(find.widgetWithText(TextField, 'Test'), 'Test 2');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pump();
    expect(entry.custom!.name, 'Test 2');
    expect(entry.custom!.source, "Xanathar's Guide to Everything");
  });

  testWidgets('el calendario sigue el idioma de la app (mixto = español)', (tester) async {
    final st = AppState()
      ..settings.guideSeen = true
      ..character = Character.khorath();
    MaterialLocalizations loc() =>
        MaterialLocalizations.of(tester.element(find.byType(HomePage, skipOffstage: false)));
    final day = DateTime(2026, 1, 5);

    L.lang = AppLang.mixed;
    await tester.pumpWidget(DndApp(state: st));
    await tester.pump();
    expect(loc().formatMonthYear(day), 'enero de 2026');
    st.updateSettings(lang: AppLang.en);
    await tester.pumpAndSettle();
    expect(loc().formatMonthYear(day), 'January 2026');
    st.updateSettings(lang: AppLang.es);
    await tester.pumpAndSettle();
    expect(loc().formatMonthYear(day), 'enero de 2026');
    expect(loc().cancelButtonLabel, 'Cancelar');
    expect(tester.takeException(), isNull);
  });

  testWidgets('filtro del historial: elegir fecha y hora en español', (tester) async {
    final st = AppState()
      ..settings.guideSeen = true
      ..character = Character.khorath();
    st.change('level', 6, reason: 'x');
    L.lang = AppLang.es;
    await tester.pumpWidget(DndApp(state: st));
    await tester.pump();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: HistoryTab())));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hist_from')));
    await tester.pumpAndSettle();
    expect(find.text('Cancelar'), findsOneWidget);
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aceptar')); // la hora
    await tester.pumpAndSettle();
    expect(find.textContaining('Desde '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
