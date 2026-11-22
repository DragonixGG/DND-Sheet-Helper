import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/data/wikidot_class.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/creator.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/creator_page.dart';

// Datos inventados con la estructura de los lectores de wikidot.
WikiRace _elf() => WikiRace(slug: 'elf', name: 'Elf', versions: [
      WikiRaceVersion(
        book: 'Test Book',
        abilityText: 'Your Dexterity score increases by 2.',
        abilities: {'dex': 2},
        size: 'Medium',
        speed: 30,
        traits: [
          WikiFeature(name: 'Ability Score Increase', text: 'Your Dexterity score increases by 2.'),
          WikiFeature(name: 'Speed', text: 'Your base walking speed is 30 feet.'),
          WikiFeature(name: 'Darkvision', text: 'You can see in dim light.'),
        ],
      ),
      WikiRaceVersion(
        book: 'Test Book',
        subrace: 'Wood Elf',
        abilityText: 'Your Wisdom score increases by 1.',
        abilities: {'wis': 1},
        speed: 35,
        traits: [WikiFeature(name: 'Mask of the Wild', text: 'You can hide in foliage.')],
      ),
    ]);

WikiClass _hexer() => WikiClass(
      slug: 'hexer',
      name: 'Hexer',
      hitDie: 8,
      saves: ['wis', 'cha'],
      armor: 'Light armor',
      weapons: 'Simple weapons',
      skillCount: 2,
      skillOptions: ['arcana', 'deception', 'history'],
      equipment: ['(a) a light crossbow and 20 bolts or (b) any simple weapon', 'A scholar\'s pack and two daggers'],
      columns: ['Proficiency Bonus', 'Features', 'Cantrips Known', 'Spells Known'],
      table: {
        1: {'Features': 'Strange Patron', 'Cantrips Known': '2', 'Spells Known': '2'},
        2: {'Features': 'Odd Gifts', 'Cantrips Known': '2', 'Spells Known': '3'},
        3: {'Features': 'Ability Score Improvement', 'Cantrips Known': '2', 'Spells Known': '4'},
      },
      features: [
        WikiFeature(name: 'Strange Patron', level: 1, text: 'You pick a patron.'),
        WikiFeature(name: 'Odd Gifts', level: 2, text: 'You gain odd gifts.'),
        WikiFeature(name: 'Ability Score Improvement', level: 3, text: 'Increase a score.'),
      ],
      subclasses: [WikiSubclassRef(name: 'Gloom', path: 'hexer:gloom', source: 'Test Book')],
      subclassLevel: 1,
      subclassTitle: 'Strange Patron',
    );

WikiBackground _acolyte() => WikiBackground(
      slug: 'acolyte',
      name: 'Acolyte',
      skillsText: 'Insight, Religion',
      skills: ['insight', 'religion'],
      skillCount: 2,
      languages: 'Two of your choice',
      equipment: 'A holy symbol, a prayer book, and a pouch containing 15 gp',
      features: [WikiFeature(name: 'Shelter of the Faithful', text: 'You command respect.')],
    );

void main() {
  setUp(() => L.lang = AppLang.en);
  tearDown(() => L.lang = AppLang.mixed);

  test('propuestas de campo: lo vacío o por defecto va marcado; lo que sobrescribe, no', () {
    final c = Character(race: 'Human', level: 1);
    final race = fieldProposal(c, 'race', 'Elf', 'race');
    expect(race.checked, isFalse);
    expect(race.before, 'Human');
    // Nivel 1 y velocidad 30 son los de una hoja en blanco: no cuentan como escritos.
    expect(fieldProposal(c, 'level', 3, 'level').checked, isTrue);
    expect(fieldProposal(c, 'speed', 35, 'speed').checked, isTrue);
    expect(fieldProposal(c, 'className', 'Hexer', 'className').checked, isTrue);
  });

  test('raza: la subraza junta los rasgos y aumentos de la base, sin los informativos', () {
    final elf = _elf();
    final wood = elf.versions[1];
    expect(raceIncreases(elf, wood), {'dex': 2, 'wis': 1});
    expect(raceSpeed(elf, wood), 35);
    final props = raceProposals(Character(), elf, wood);
    expect(props.first.target, 'race');
    expect(props.first.value, 'Wood Elf');
    expect(props.where((p) => p.trait != null).map((p) => p.label), ['Darkvision', 'Mask of the Wild']);
  });

  test('clase: campos, competencias y rasgos hasta el nivel (sin mejoras de característica)', () {
    final c = Character(traits: [Trait(id: 't', name: 'Odd Gifts')]);
    final props = classProposals(c, _hexer(), 3, subRef: _hexer().subclasses.first);
    Proposal f(String t) => props.firstWhere((p) => p.target == t);
    expect(f('className').value, 'Hexer');
    expect(f('subclass').value, 'Gloom');
    expect(f('hitDice').value, '3d8');
    expect(f('saveProf:wis').value, true);
    // La clase inventada no está en la tabla de lanzadores: no propone característica.
    expect(props.any((p) => p.target == 'castAbility'), isFalse);
    expect(castAbilityOf('warlock', ''), 'cha');
    expect(castAbilityOf('fighter', 'Eldritch Knight'), 'int');
    expect(f('cantripSlots').value, 2);
    expect(f('preparedSlots').value, 4);
    final traits = props.where((p) => p.trait != null).toList();
    expect(traits.map((p) => p.label), ['Proficiencies (Hexer)', 'Strange Patron', 'Odd Gifts']);
    // El que ya está en la hoja sale desmarcado.
    expect(traits.firstWhere((p) => p.label == 'Odd Gifts').checked, isFalse);
  });

  test('aplicar solo lo marcado, con historial y sin razón en una hoja en creación', () {
    final st = AppState()..character = Character(creating: true);
    final props = backgroundProposals(st.character, _acolyte());
    props.firstWhere((p) => p.target == 'skillProf:religion').checked = false;
    applyProposals(st, props);
    final c = st.character;
    expect(c.background, 'Acolyte');
    expect(c.skillProf['insight'], 1);
    expect(c.skillProf.containsKey('religion'), isFalse);
    expect(c.traits.map((t) => t.name), ['Proficiencies (Acolyte)', 'Shelter of the Faithful']);
    expect(st.history.length, 4);
  });

  test('equipo: opciones (a)/(b), partes y objetos con datos de wikidot', () {
    expect(equipmentOptions('(a) a rapier, (b) a longsword, or (c) any simple weapon'),
        ['a rapier', 'a longsword', 'any simple weapon']);
    expect(equipmentOptions('A scholar\'s pack'), ['A scholar\'s pack']);
    expect(equipmentParts('A holy symbol, a prayer book, and a pouch containing 15 gp'),
        ['A holy symbol', 'a prayer book', 'a pouch containing 15 gp']);

    Wikidot.instance.items = [
      WikiItem(name: 'Dagger', kind: 'weapon', damage: '1d4 piercing', props: 'Finesse, light, thrown'),
      WikiItem(name: 'Crossbow, light', kind: 'weapon', damage: '1d8 piercing', ranged: true),
      WikiItem(name: 'Leather', kind: 'armor', ac: '11 + Dex modifier'),
    ];
    final c = Character(scores: {'str': 10, 'dex': 16, 'con': 10, 'int': 10, 'wis': 10, 'cha': 10});
    final daggers = itemFromText(c, 'two daggers');
    expect(daggers.name, 'Dagger');
    expect(daggers.kind, 'weapon');
    expect(daggers.quantity, 2);
    expect(daggers.damage, '1d4+DEX');
    expect(itemFromText(c, 'Leather armor').kind, 'armor');
    final pack = itemFromText(c, 'an explorer\'s pack');
    expect(pack.kind, 'gear');
    expect(pack.name, 'an explorer\'s pack');
    Wikidot.instance.items = [];
  });

  test('PV: media y tiradas con el modificador de Constitución', () {
    expect(averageHp(8, 1, 2), 10);
    expect(averageHp(8, 5, 3), 8 + 3 + 4 * (5 + 3)); // 43
    expect(averageHp(6, 3, -5), 3); // nunca menos de 1 por nivel
    expect(rolledHp(10, [3, 7], 1), 10 + 1 + 4 + 8);
    expect(rolledHp(8, [1], -3), 5 + 1);
  });

  testWidgets('creador: de la raza al resumen, aplicando lo marcado', (tester) async {
    final wd = Wikidot.instance;
    wd.options = WikiOptions(classes: ['Hexer'], races: ['Elf'], backgrounds: ['Acolyte']);
    wd.racePages = {'elf': _elf()};
    wd.classPages = {'hexer': _hexer()};
    wd.subclassPages = {};
    wd.backgroundPages = {'acolyte': _acolyte()};
    wd.items = [WikiItem(name: 'Dagger', kind: 'weapon', damage: '1d4 piercing', props: 'Finesse')];
    final st = AppState()
      ..character = Character(creating: true, slotsAuto: true)
      ..settings.haptics = false;
    await tester.binding.setSurfaceSize(const Size(360, 1400));
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(home: CreatorPage(rng: Random(1))),
    ));

    Future<void> next() async {
      await tester.tap(find.byKey(const Key('cr_next')));
      await tester.pumpAndSettle();
    }

    Future<void> pick(String key, String name) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    // 1. Raza
    await pick('cr_pick_race', 'Elf');
    expect(find.textContaining('Darkvision'), findsOneWidget);
    await next();
    expect(st.character.race, 'Elf');
    expect(st.character.traits.map((t) => t.name), ['Darkvision']);

    // 2. Clase y nivel 2
    await pick('cr_pick_class', 'Hexer');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsWidgets);
    await next();
    final c = st.character;
    expect(c.className, 'Hexer');
    expect(c.level, 2);
    expect(c.hitDice, '2d8');
    expect(c.saveProf, {'wis', 'cha'});
    expect(c.cantripSlots, 2);
    expect(c.preparedSlots, 3);

    // 3. Atributos: base 14 en Destreza + 2 de la raza.
    await tester.enterText(find.byKey(const Key('cr_base_dex_0')), '14');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('cr_total_dex'))).data, '16');
    await tester.enterText(find.byKey(const Key('cr_base_con_0')), '14');
    await tester.pumpAndSettle();
    await next();
    expect(c.scores['dex'], 16);
    expect(c.scores['con'], 14);

    // 4. Trasfondo
    await pick('cr_pick_bg', 'Acolyte');
    await next();
    expect(c.background, 'Acolyte');
    expect(c.skillProf['insight'], 1);

    // 5. Habilidades de la clase
    await tester.tap(find.byKey(const Key('cr_skill_arcana')));
    await tester.pumpAndSettle();
    await next();
    expect(c.skillProf['arcana'], 1);

    // 6 y 7. Elecciones y hechizos: se saltan.
    await tester.tap(find.byKey(const Key('cr_skip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cr_skip')));
    await tester.pumpAndSettle();

    // 8. Equipo: opción (a) de la primera línea; la segunda (una sola) va marcada.
    await tester.tap(find.byKey(const Key('cr_eq_0_0')));
    await tester.pumpAndSettle();
    await next();
    expect(c.items.map((i) => i.name), contains('Dagger'));
    expect(c.items.map((i) => i.name), contains('a light crossbow and 20 bolts'));
    expect(c.items.map((i) => i.name), contains('A holy symbol'));

    // 9. PV con la media: d8 + CON(+2) y 5 + 2.
    expect(find.widgetWithText(TextField, '17'), findsOneWidget);
    await next();
    expect(c.maxHp, 17);
    expect(c.hp, 17);

    // 10. Resumen: nombre y terminar.
    await tester.enterText(find.byKey(const Key('cr_name')), 'Lirael');
    await next();
    expect(c.name, 'Lirael');
    expect(c.creating, isFalse);
    expect(st.history, isNotEmpty);

    wd.items = [];
    wd.options = WikiOptions();
    await tester.binding.setSurfaceSize(null);
  });
}
