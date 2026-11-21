import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/sheet_tab.dart';

// HTML inventado con la misma forma que las páginas de wikidot.
const _front = '''
<div id="page-content">
<a href="/spells">All Spells</a> <a href="/spells:warlock">Warlock Spells</a>
<a href="/lineage">All Lineages</a> <a href="/lineage:elf">Elf</a>
<a href="/background:acolyte">Acolyte</a>
<a href="/background:haunted-one">Haunted One</a>
<a href="/background:entertainer#toc1">Gladiator</a>
<a href="/fighter">Fighter</a>
<a href="/fighter:champion">Champion</a>
<a href="/fighter:battle-master">Battle Master</a>
<a href="/fighter:battle-master:maneuvers">Battle Maneuvers</a>
<a href="/warlock">Warlock</a>
<a href="/warlock:hexblade">Hexblade</a>
<a href="http://dnd5e.wikidot.com/#toc106">(a)</a>
<a href="/warlock:eldritch-invocations">Eldritch Invocations</a>
<a href="/weapons">Weapons</a>
<a href="/feat:alert">Alert</a>
</div>''';

const _lineage = '''
<div id="page-content"><a href="#toc0">Standard</a>
<table><tr><td><a href="/lineage:dragonborn">Dragonborn</a></td><td><a href="/lineage:elf">Elf</a></td></tr>
<tr><td><a href="/lineage:plasmoid">Plasmoid</a></td><td><a href="/lineage:plasmoid-ua">Plasmoid</a></td></tr></table>
</div>''';

void main() {
  setUp(() => L.lang = AppLang.en);

  test('portada: clases con subclases (sin páginas de opciones) y trasfondos', () {
    final r = parseFrontPage(_front);
    expect(r.classes, ['Fighter', 'Warlock']);
    expect(r.subclasses['Fighter'], ['Champion', 'Battle Master']);
    expect(r.subclasses['Warlock'], ['Hexblade']);
    expect(r.backgrounds, ['Acolyte', 'Haunted One', 'Gladiator']);
  });

  test('razas: sin repetidos', () {
    expect(parseLineages(_lineage), ['Dragonborn', 'Elf', 'Plasmoid']);
  });

  test('subclases de la clase escrita en la hoja, sin distinguir mayúsculas', () {
    final o = WikiOptions(subclasses: {'Warlock': ['Hexblade']});
    expect(o.subclassesOf(' warlock '), ['Hexblade']);
    expect(o.subclassesOf('Brujo'), isEmpty);
    final again = WikiOptions.fromJson(o.toJson());
    expect(again.subclassesOf('Warlock'), ['Hexblade']);
  });

  testWidgets('identidad: elegir la subclase de wikidot según la clase escrita', (tester) async {
    final wd = Wikidot.instance;
    wd.options = WikiOptions();
    wd.fetcher = (uri) async => uri.path.contains('lineage') ? _lineage : _front;
    final st = AppState()..addCharacter(Character(name: 'Kh', className: 'Warlock', creating: true));
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: SheetTab())),
    ));
    await tester.tap(find.text('Kh'));
    await tester.pumpAndSettle();

    // Primera vez: hay que descargar la lista.
    await tester.tap(find.byKey(const Key('pick_subclass')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hexblade'));
    await tester.pumpAndSettle();

    // Raza con buscador.
    await tester.tap(find.byKey(const Key('pick_race')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'drag');
    await tester.pumpAndSettle();
    expect(find.text('Elf'), findsNothing);
    await tester.tap(find.text('Dragonborn'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(st.character.subclass, 'Hexblade');
    expect(st.character.race, 'Dragonborn');
    expect(st.character.className, 'Warlock'); // lo demás igual
    expect(tester.takeException(), isNull);
  });
}
