import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/formula.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/logic/wiki_item.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/formula_builder.dart';
import 'package:hoja_dnd/ui/item_edit_page.dart';

// HTML inventado con la forma de las tablas de wikidot.
const _weapons = '''<div id="page-content"><table>
<tr><th colspan="5">Simple Melee Weapons</th></tr>
<tr><th>Name</th><th>Cost</th><th>Damage</th><th>Weight</th><th>Properties</th></tr>
<tr><td>Dagger</td><td>2 gp</td><td>1d4 piercing</td><td>1&nbsp;lb.</td><td>Finesse, light, thrown (20/60)</td></tr>
<tr><td>Club</td><td>1 sp</td><td>1d4 bludgeoning</td><td>2 lb.</td><td>Light</td></tr>
<tr><th colspan="5">Simple Ranged Weapons</th></tr>
<tr><td>Shortbow</td><td>25 gp</td><td>1d6 piercing</td><td>2 lb.</td><td>Ammunition, range (80/320)</td></tr>
<tr><td>Net</td><td>1 gp</td><td>-</td><td>3 lb.</td><td>Special</td></tr>
</table></div>''';

const _armor = '''<div id="page-content"><table>
<tr><th>Name</th><th>Armor Class (AC)</th><th>Strength</th><th>Stealth</th><th>Weight</th><th>Cost</th></tr>
<tr><td>Leather</td><td>11 + Dex modifier</td><td>-</td><td>-</td><td>10 lb.</td><td>10 gp</td></tr>
<tr><td>Breastplate</td><td>14 + Dex modifier (max 2)</td><td>-</td><td>-</td><td>20 lb.</td><td>400 gp</td></tr>
<tr><td>Plate</td><td>18</td><td>Str 15</td><td>Disadvantage</td><td>65 lb.</td><td>1,500 gp</td></tr>
<tr><td>Shield</td><td>+2</td><td>-</td><td>-</td><td>6 lb.</td><td>10 gp</td></tr>
</table></div>''';

const _magic = '''<div id="page-content"><table>
<tr><th>Item Name</th><th>Type</th><th>Attuned</th><th>Source</th></tr>
<tr><td><a href="/wondrous-items:bag">Bag of Holding</a></td><td>Wondrous Item</td><td>-</td><td>DMG</td></tr>
<tr><td><a href="/wondrous-items:flame">Flame Tongue</a></td><td>Weapon</td><td>Attuned</td><td>DMG</td></tr>
</table></div>''';

void main() {
  setUp(() => L.lang = AppLang.en);

  test('fórmulas: tope de atributo (DEX MAX 2) en valores fijos y en dados', () {
    final c = Character(scores: {'str': 18, 'dex': 18, 'con': 10, 'int': 10, 'wis': 10, 'cha': 10});
    expect(evalFormula(c, '14 + DEX MAX 2'), 16);
    expect(evalFormula(c, '14 + DES MAX 5'), 18);
    expect(evalFormula(c, '16 + STR'), 20);
    expect(evalFormula(c, 'nada'), isNull);
    expect(expandTokens(c, '1d6 + DEX MAX 2').replaceAll(' ', ''), '1d6+2');
  });

  test('bloques: leer y escribir la fórmula como texto', () {
    final t = parseFormula('1d6+STR+PROF-1')!;
    expect(t.map((e) => e.kind), [TermKind.dice, TermKind.ability, TermKind.prof, TermKind.number]);
    expect(formulaText(t), '1d6 + STR + PROF - 1');
    expect(formulaText(parseFormula('14 + DES MAX 2')!), '14 + DEX MAX 2');
    expect(formulaText(parseFormula('CAR + COMP')!), 'CHA + PROF');
    expect(parseFormula(''), isEmpty);
    expect(parseFormula('16 + mod de fuerza'), isNull); // texto libre: no se puede en bloques
  });

  test('CA: fórmula del personaje > armaduras del equipo > 10 + DES', () {
    final c = Character(scores: {'str': 10, 'dex': 16, 'con': 10, 'int': 10, 'wis': 10, 'cha': 10});
    expect(armorClass(c), 13);
    c.items.add(Item(id: 's', name: 'Shield', kind: 'armor', acFormula: '2'));
    expect(armorClass(c), 15); // sin armadura: 10 + DES + escudo
    c.items.add(Item(id: 'b', name: 'Breastplate', kind: 'armor', acFormula: '14 + DEX MAX 2'));
    c.items.add(Item(id: 'l', name: 'Leather', kind: 'armor', acFormula: '11 + DEX'));
    expect(armorClass(c), 18); // cuenta la mejor (14 + 2 = 16 frente a 14) + escudo
    c.acFormula = '16 + STR';
    expect(armorClass(c), 16); // la del personaje manda (Khorath no cambia)
    c.overrides['ac'] = 30;
    expect(armorClass(c), 30);
    expect(armorClass(Character.khorath()), 22);
  });

  test('wikidot: armas, armaduras y objetos mágicos', () {
    final w = parseWeapons(_weapons);
    expect(w.map((e) => e.name), ['Dagger', 'Club', 'Shortbow']);
    expect(w.last.ranged, isTrue);
    final a = parseArmor(_armor);
    expect(a.map((e) => armorFormulaFrom(e.ac)), ['11 + DEX', '14 + DEX MAX 2', '18', '2']);
    expect(a[2].extra, contains('Disadvantage'));
    final m = parseMagicItems(_magic);
    expect(m.map((e) => e.kind), ['magic', 'weapon']);
  });

  test('sugerencia: sutil usa el mejor de FUE y DES; a distancia, DES', () {
    final strong = Character(scores: {'str': 18, 'dex': 12, 'con': 10, 'int': 10, 'wis': 10, 'cha': 10});
    final agile = Character(scores: {'str': 8, 'dex': 16, 'con': 10, 'int': 10, 'wis': 10, 'cha': 10});
    final w = parseWeapons(_weapons);
    expect(suggestFrom(strong, w[0]).damage, '1d4+STR');
    expect(suggestFrom(agile, w[0]).damage, '1d4+DEX');
    expect(suggestFrom(agile, w[0]).attack, 'DEX + PROF');
    expect(suggestFrom(strong, w[2]).damage, '1d6+DEX');
  });

  testWidgets('objeto nuevo: sugerencia de wikidot rellena solo los campos vacíos', (tester) async {
    final wd = Wikidot.instance;
    wd.items = [];
    wd.fetcher = (uri) async => uri.path.contains('weapons')
        ? _weapons
        : (uri.path.contains('armor') ? _armor : _magic);
    final st = AppState()..character = Character.khorath();
    final item = Item(id: 'n', name: '', attackFormula: 'CHA + PROF');
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(home: ItemEditPage(item: item, isNew: true)),
    ));
    await tester.tap(find.text('Download wikidot suggestions'));
    await tester.pumpAndSettle();
    expect(wd.items.length, 9);

    await tester.enterText(find.byType(TextField).first, 'dag');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dagger'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();
    expect(item.name, 'Dagger');
    expect(item.kind, 'weapon');
    expect(item.damage, '1d4+STR'); // Khorath: FUE +6 manual, mejor que DES +0
    expect(item.attackFormula, 'CHA + PROF'); // ya estaba escrito: no se toca
    expect(tester.takeException(), isNull);
  });

  testWidgets('constructor: dados + atributo + competencia con vista previa', (tester) async {
    final st = AppState()..character = Character.khorath();
    String? result;
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await buildFormula(context, title: 'Damage', initial: '1d6', dice: true),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ability modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Strength'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1d6 + STR → 1d6+6'), findsOneWidget);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result, '1d6 + STR');
    expect(tester.takeException(), isNull);
  });
}
