import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/data/wikidot_class.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/creator.dart';
import 'package:hoja_dnd/logic/level_up.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/level_up_page.dart';
import 'package:hoja_dnd/ui/sheet_tab.dart';

// Clase inventada con la estructura del lector de wikidot.
WikiClass _hexer({String name = 'Hexer', String slug = 'hexer'}) => WikiClass(
      slug: slug,
      name: name,
      hitDie: 8,
      columns: ['Proficiency Bonus', 'Features', 'Cantrips Known', 'Spells Known'],
      table: {
        1: {'Features': 'Strange Gift', 'Cantrips Known': '2', 'Spells Known': '2'},
        2: {'Features': 'Odd Gifts', 'Cantrips Known': '2', 'Spells Known': '3'},
        3: {'Features': 'Pact Boon, Patron', 'Cantrips Known': '2', 'Spells Known': '4'},
        4: {'Features': 'Ability Score Improvement', 'Cantrips Known': '3', 'Spells Known': '5'},
        5: {'Features': '-', 'Cantrips Known': '3', 'Spells Known': '6'},
      },
      features: [
        WikiFeature(name: 'Strange Gift', level: 1, text: 'A gift.'),
        WikiFeature(name: 'Odd Gifts', level: 2, text: 'Odd gifts.'),
        WikiFeature(name: 'Pact Boon', level: 3, text: 'You gain one of the following features of your choice.'),
        WikiFeature(name: 'Patron', level: 3, text: 'Choose a patron.'),
        WikiFeature(name: 'Ability Score Improvement', level: 4, text: 'Increase a score.'),
      ],
      subclasses: [WikiSubclassRef(name: 'Gloom', path: 'hexer:gloom')],
      subclassLevel: 3,
      subclassTitle: 'Patron',
    );

WikiSubclass _gloom() => WikiSubclass(path: 'hexer:gloom', name: 'Gloom', features: [
      WikiFeature(name: 'Gloom Sight', level: 3, text: 'You see in the gloom.'),
      WikiFeature(name: 'Deep Gloom', level: 6, text: 'More gloom.'),
    ]);

void main() {
  setUp(() => L.lang = AppLang.en);
  tearDown(() => L.lang = AppLang.mixed);

  test('PV y dados de golpe del nivel nuevo', () {
    expect(hpGain(8, 2), 7); // media d8 = 5, más CON
    expect(hpGain(10, 1, roll: 7), 8);
    expect(hpGain(8, -3, roll: 1), 1); // mínimo 1
    expect(hpGain(0, 2), 0);
    expect(nextHitDice(Character(hitDice: '2d8'), _hexer(), 3), '3d8');
    expect(nextHitDice(Character(hitDice: '2d10'), null, 3), '3d10');
    expect(nextHitDice(Character(), null, 3), isNull);
    expect(hitDieOf(Character(hitDice: '4d12'), null), 12);
  });

  test('2 → 3: nivel, dados, huecos de la tabla, rasgos del nivel y subclase elegida ahora', () {
    final c = Character(className: 'Hexer', level: 2, hitDice: '2d8', cantripSlots: 2, preparedSlots: 3);
    final props = levelUpProposals(c, 3, cls: _hexer(), subRef: _hexer().subclasses.first, sub: _gloom());
    Proposal f(String t) => props.firstWhere((p) => p.target == t);
    expect(f('level').value, 3);
    expect(f('hitDice').value, '3d8');
    expect(f('hitDice').checked, isTrue);
    expect(f('subclass').value, 'Gloom');
    expect(f('preparedSlots').value, 4);
    expect(f('preparedSlots').checked, isTrue);
    expect(props.any((p) => p.target == 'cantripSlots'), isFalse); // no cambia
    expect(props.where((p) => p.trait != null).map((p) => p.label), ['Pact Boon', 'Patron', 'Gloom Sight']);
  });

  test('lo escrito a mano sale sin marcar; los espacios a mano se proponen sin marcar', () {
    final c = Character(className: 'Warlock', level: 4, hitDice: '4d8 + 1', preparedSlots: 9, slots: {2: 2});
    final props = levelUpProposals(c, 5, cls: _hexer(name: 'Warlock', slug: 'warlock'));
    Proposal f(String t) => props.firstWhere((p) => p.target == t);
    expect(f('hitDice').checked, isFalse);
    expect(f('hitDice').before, '4d8 + 1');
    expect(f('preparedSlots').checked, isFalse); // la hoja tenía 9, no los 5 de la tabla
    // Brujo 4 → 5: el pacto pasa de nivel 2 a nivel 3.
    expect(f('slots:2').value, 0);
    expect(f('slots:2').checked, isFalse);
    expect(f('slots:3').value, 2);
    // En automático no se proponen (se recalculan solos).
    final auto = levelUpProposals(Character(className: 'Warlock', level: 4, slotsAuto: true, slots: {2: 2}), 5,
        cls: _hexer(name: 'Warlock', slug: 'warlock'));
    expect(auto.any((p) => p.target.startsWith('slots:')), isFalse);
  });

  test('elecciones nuevas y competencia', () {
    expect(newChoices(_hexer(), null, 2, 3), {'pact': 1});
    expect(newChoices(_hexer(), null, 3, 4), {'asi': 1});
    expect(newChoices(_hexer(), null, 4, 5), isEmpty);
    expect(profChange(Character(level: 4), 5), (2, 3));
    expect(profChange(Character(level: 4, overrides: {'pb': 4}), 5), (4, null));
  });

  testWidgets('Hoja → Subir de nivel: aplica lo marcado con la razón y muestra las elecciones', (tester) async {
    final wd = Wikidot.instance;
    wd.classPages = {'hexer': _hexer()};
    wd.subclassPages = {};
    wd.optionPages = {};
    wd.featList = [];
    final st = AppState()
      ..character = Character(
        name: 'Test',
        className: 'Hexer',
        level: 2,
        hitDice: '2d8',
        maxHp: 17,
        hp: 12,
        scores: {'str': 10, 'dex': 10, 'con': 14, 'int': 10, 'wis': 10, 'cha': 10},
      )
      ..settings.haptics = false;
    await tester.binding.setSurfaceSize(const Size(420, 1600));
    await tester.pumpWidget(AppScope(state: st, child: const MaterialApp(home: Scaffold(body: SheetTab()))));
    await tester.tap(find.byKey(const Key('open_level_up')));
    await tester.pumpAndSettle();
    expect(find.byType(LevelUpPage), findsOneWidget);
    expect(find.text('Level 2 → 3'), findsOneWidget);
    // Media: 5 + CON 2.
    expect(find.widgetWithText(TextField, '7'), findsOneWidget);
    // Toca elegir la subclase (nivel 3) pero se deja para después.
    expect(find.byKey(const Key('lu_subclass')), findsOneWidget);
    expect(find.textContaining('Pact Boon'), findsWidgets);

    await tester.tap(find.byKey(const Key('lu_apply')));
    await tester.pumpAndSettle();
    final c = st.character;
    expect(c.level, 3);
    expect(c.hitDice, '3d8');
    expect(c.maxHp, 24);
    expect(c.hp, 19);
    expect(c.traits.map((t) => t.name), ['Pact Boon', 'Patron']);
    expect(c.subclass, isEmpty);
    expect(st.history.first.reason, 'Level up to 3');
    expect(st.history.every((e) => e.reason == 'Level up to 3'), isTrue);
    expect(find.textContaining('+1 Pact Boon'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lu_done')));
    await tester.pumpAndSettle();
    expect(find.byType(LevelUpPage), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('sin datos de wikidot: solo nivel, dados y PV escritos', (tester) async {
    Wikidot.instance.classPages = {};
    final st = AppState()..character = Character(className: 'Homebrew', level: 1, hitDice: '1d6', maxHp: 6, hp: 6);
    await tester.binding.setSurfaceSize(const Size(380, 1200));
    await tester.pumpWidget(AppScope(state: st, child: const MaterialApp(home: LevelUpPage())));
    expect(find.byKey(const Key('lu_download')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('lu_hp')), '5');
    await tester.tap(find.byKey(const Key('lu_apply')));
    await tester.pumpAndSettle();
    expect(st.character.level, 2);
    expect(st.character.hitDice, '2d6');
    expect(st.character.maxHp, 11);
    await tester.binding.setSurfaceSize(null);
  });
}
