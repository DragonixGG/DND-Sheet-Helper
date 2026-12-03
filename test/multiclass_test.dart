import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/data/wikidot_class.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/creator.dart';
import 'package:hoja_dnd/logic/level_up.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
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
        3: {'Features': 'Patron', 'Cantrips Known': '2', 'Spells Known': '4'},
      },
      features: [
        WikiFeature(name: 'Strange Gift', level: 1, text: 'A gift.'),
        WikiFeature(name: 'Odd Gifts', level: 2, text: 'Odd gifts.'),
        WikiFeature(name: 'Patron', level: 3, text: 'Choose a patron.'),
      ],
      subclasses: [WikiSubclassRef(name: 'Gloom', path: 'hexer:gloom')],
      subclassLevel: 3,
      subclassTitle: 'Patron',
    );

Character _mc(List<ClassLevel> classes, {Map<String, int>? scores}) =>
    Character(classes: classes, scores: scores, slotsAuto: true);

void main() {
  setUp(() => L.lang = AppLang.en);
  tearDown(() => L.lang = AppLang.mixed);

  test('v12: la clase de antes pasa a ser la primera de la lista; los espacios no cambian', () {
    final v11 = {
      'dataVersion': 11,
      'current': 0,
      'profiles': [
        {
          'character': {
            'name': 'Khorath',
            'className': 'Warlock',
            'subclass': 'Hexblade',
            'level': 5,
            'castAbility': 'cha',
            'slots': {'3': 2},
            'spells': [
              {'id': 'eldritch-blast', 'prepared': true},
            ],
          },
          'history': [],
        },
      ],
    };
    final st = AppState()..loadSaved(v11);
    st.migrate(11);
    final c = st.character;
    expect(c.classes, hasLength(1));
    expect(c.classes.first.name, 'Warlock');
    expect(c.classes.first.subclass, 'Hexblade');
    expect(c.classes.first.level, 5);
    expect(c.classes.first.castAbility, 'cha');
    expect(c.level, 5);
    expect(c.slots, {3: 2});
    expect(c.pactSlots, 0);
    expect(c.spells.first.cls, isEmpty);
    final saved = st.toSaveJson();
    expect(saved['dataVersion'], 12);
    // Ida y vuelta con la lista de clases.
    final again = Character.fromJson(c.toJson());
    expect(again.classes.single.id, c.classes.single.id);
    expect(again.className, 'Warlock');
  });

  test('nivel total, campos por clase y nivel escrito en la principal', () {
    final c = _mc([
      ClassLevel(id: 'a', name: 'Fighter', level: 3),
      ClassLevel(id: 'b', name: 'Wizard', level: 2, castAbility: 'int'),
    ]);
    expect(c.isMulticlass, isTrue);
    expect(c.level, 5);
    expect(c.get('cls:b:level'), 2);
    c.set('cls:b:level', 4);
    expect(c.level, 7);
    c.level = 8; // cambia la principal: 4 + 4
    expect(c.classes.first.level, 4);
    c.set('cls:b:cast', 'wis');
    expect(c.classById('b')!.castAbility, 'wis');
    expect(profBonus(c), 3);
  });

  test('espacios de multiclase y pacto aparte', () {
    // Mago 3 + Clérigo 2 = lanzador 5.
    expect(slotsForClass(_mc([ClassLevel(name: 'Wizard', level: 3), ClassLevel(name: 'Cleric', level: 2)])),
        {1: 4, 2: 3, 3: 2});
    // Paladín 5 (mitad hacia abajo: 2) + Hechicero 3 = 5.
    expect(slotsForClass(_mc([ClassLevel(name: 'Paladin', level: 5), ClassLevel(name: 'Sorcerer', level: 3)])),
        {1: 4, 2: 3, 3: 2});
    // Caballero arcano 6 (un tercio: 2) + Mago 1 = 3.
    expect(
        slotsForClass(_mc([
          ClassLevel(name: 'Fighter', subclass: 'Eldritch Knight', level: 6),
          ClassLevel(name: 'Wizard', level: 1),
        ])),
        {1: 4, 2: 2});
    // Una sola clase lanzadora: su propia tabla (Paladín 5 = lanzador 3).
    expect(slotsForClass(_mc([ClassLevel(name: 'Paladin', level: 5), ClassLevel(name: 'Fighter', level: 2)])),
        {1: 4, 2: 2});
    // Brujo 5 + Mago 2: los del Mago normales y el pacto aparte.
    final wm = _mc([ClassLevel(name: 'Warlock', level: 5), ClassLevel(name: 'Wizard', level: 2)]);
    expect(slotsForClass(wm), {1: 3});
    expect(pactSlotsFor(wm), (2, 3));
    // Brujo con un Guerrero: el pacto sigue en los espacios normales (como Khorath).
    final wf = _mc([ClassLevel(name: 'Warlock', level: 5), ClassLevel(name: 'Fighter', level: 2)]);
    expect(slotsForClass(wf), {3: 2});
    expect(pactSlotsFor(wf), (0, 0));
    final k = Character.khorath();
    expect(slotsForClass(k), {3: 2});
    expect(pactSlotsFor(k), (0, 0));
  });

  test('característica de cada clase: ataque y CD según la clase del hechizo', () {
    final c = _mc([
      ClassLevel(id: 'w', name: 'Warlock', level: 5, castAbility: 'cha'),
      ClassLevel(id: 'z', name: 'Wizard', level: 2, castAbility: 'int'),
    ], scores: {'str': 10, 'dex': 10, 'con': 10, 'int': 18, 'wis': 10, 'cha': 14});
    // Competencia +3 (nivel 7).
    expect(spellAttackBonus(c), 5); // la primera lanzadora: CAR +2
    expect(spellAttackBonus(c, 'z'), 7); // INT +4
    expect(spellSaveDc(c, 'z'), 15);
    expect(spellSaveDc(c, 'nada'), 13); // id desconocido = la primera lanzadora
    c.overrides['spellAtk:z'] = 10;
    expect(spellAttackBonus(c, 'z'), 10);
    expect(spellAttackBonus(c), 5);
    // Un Guerrero principal no lanza: el hechizo sin clase usa el Mago.
    final f = _mc([ClassLevel(name: 'Fighter', level: 3), ClassLevel(id: 'z', name: 'Wizard', level: 1, castAbility: 'int')],
        scores: {'str': 10, 'dex': 10, 'con': 10, 'int': 16, 'wis': 10, 'cha': 10});
    expect(spellClassOf(f).name, 'Wizard');
    expect(spellAttackBonus(f), 5);
    // El hechizo guarda su clase.
    final e = SpellEntry.fromJson(SpellEntry(id: 'x', cls: 'z').toJson());
    expect(e.cls, 'z');
  });

  test('Aprendiz de todo por el nivel de Bardo, no el del personaje', () {
    expect(jackOfAllTrades(_mc([ClassLevel(name: 'Fighter', level: 5), ClassLevel(name: 'Bard', level: 1)])), isFalse);
    expect(jackOfAllTrades(_mc([ClassLevel(name: 'Fighter', level: 1), ClassLevel(name: 'Bard', level: 2)])), isTrue);
  });

  test('AppState: añadir y quitar clase recalcula espacios y pacto; gastar y descansar', () {
    final st = AppState()
      ..character = Character(className: 'Warlock', level: 5, slots: {3: 2})
      ..settings.haptics = false;
    st.setSlots({}, auto: true);
    expect(st.character.slots, {3: 2});
    final wiz = ClassLevel(name: 'Wizard', level: 2, castAbility: 'int');
    st.changeEntity('class', wiz.id, wiz.toJson(), reason: 'Multiclase');
    final c = st.character;
    expect(c.level, 7);
    expect(c.slots, {1: 3});
    expect((c.pactSlots, c.pactLevel), (2, 3));
    st.togglePact(0);
    expect(c.pactUsed, 1);
    st.restoreSlots();
    expect(c.pactUsed, 0);
    // Subir el Mago con su campo recalcula los espacios.
    st.change('cls:${wiz.id}:level', 3, reason: 'x');
    expect(c.slots, {1: 4, 2: 2});
    // Deshacer el alta de la clase la quita.
    st.undo(st.history.firstWhere((e) => e.kind == 'class'));
    expect(c.classes, hasLength(1));
    expect(c.slots, {3: 2});
    expect(c.pactSlots, 0);
    // La última clase no se puede quitar.
    st.changeEntity('class', c.classes.first.id, null);
    expect(c.classes, hasLength(1));
  });

  test('dados de golpe mezclados', () {
    expect(bumpHitDice('5d8', 8), '6d8');
    expect(bumpHitDice('5d8', 10), '5d8 + 1d10');
    expect(bumpHitDice('5d8 + 2d10', 10), '5d8 + 3d10');
    expect(bumpHitDice('', 6), '1d6');
    expect(bumpHitDice('5d8 + 1', 10), isNull); // escrito a mano: no se toca
    expect(bumpHitDice('5d8', 0), isNull);
  });

  test('subir una clase secundaria y entrar en una clase nueva', () {
    final hex = ClassLevel(id: 'h', name: 'Hexer', level: 2);
    final c = Character(
      classes: [ClassLevel(id: 'f', name: 'Fighter', level: 3), hex],
      hitDice: '3d10 + 2d8',
      preparedSlots: 3,
    );
    final props = levelUpProposals(c, 3, cls: _hexer(), subRef: _hexer().subclasses.first, target: hex);
    Proposal f(String t) => props.firstWhere((p) => p.target == t);
    expect(f('cls:h:level').value, 3);
    expect(f('hitDice').value, '3d10 + 3d8');
    expect(f('hitDice').checked, isTrue);
    expect(f('cls:h:subclass').value, 'Gloom');
    expect(f('preparedSlots').value, 4); // 3 + 1 que gana el Hexer
    expect(props.any((p) => p.target == 'level'), isFalse);
    expect(props.where((p) => p.trait != null).map((p) => p.label), ['Patron']);

    // Clase nueva: entra a nivel 1 con las competencias de multiclase y un dado más.
    final w = ClassLevel(name: 'Warlock', level: 1);
    final fighter = Character(className: 'Fighter', level: 3, hitDice: '3d10');
    final np = levelUpProposals(fighter, 1, cls: _hexer(name: 'Warlock', slug: 'warlock'), target: w, isNew: true);
    expect(np.any((p) => p.target.endsWith(':level')), isFalse);
    expect(np.firstWhere((p) => p.target == 'hitDice').value, '3d10 + 1d8');
    expect(np.firstWhere((p) => p.trait != null && p.label.startsWith('Multiclass')).detail,
        'Light armor, simple weapons');
    expect(np.where((p) => p.trait != null).map((p) => p.label), contains('Strange Gift'));
  });

  testWidgets('Subir de nivel: entrar en una clase nueva desde la Hoja', (tester) async {
    final wd = Wikidot.instance;
    wd.classPages = {'hexer': _hexer()};
    wd.subclassPages = {};
    wd.optionPages = {};
    wd.featList = [];
    final st = AppState()
      ..character = Character(
        name: 'Test',
        className: 'Fighter',
        level: 3,
        hitDice: '3d10',
        maxHp: 28,
        hp: 28,
        scores: {'str': 10, 'dex': 10, 'con': 14, 'int': 10, 'wis': 10, 'cha': 10},
      )
      ..settings.haptics = false;
    await tester.binding.setSurfaceSize(const Size(420, 1600));
    await tester.pumpWidget(AppScope(state: st, child: const MaterialApp(home: Scaffold(body: SheetTab()))));
    await tester.tap(find.byKey(const Key('open_level_up')));
    await tester.pumpAndSettle();
    expect(find.byType(LevelUpPage), findsOneWidget);
    await tester.tap(find.byKey(const Key('lu_new_class')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('lu_new_class_name')), 'Hexer');
    await tester.pumpAndSettle();
    // Media d8 = 5 + CON 2.
    expect(find.widgetWithText(TextField, '7'), findsOneWidget);
    expect(find.text('Hexer: level 0 → 1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lu_apply')));
    await tester.pumpAndSettle();
    final c = st.character;
    expect(c.classes.map((k) => '${k.name} ${k.level}'), ['Fighter 3', 'Hexer 1']);
    expect(c.level, 4);
    expect(c.hitDice, '3d10 + 1d8');
    expect(c.maxHp, 35);
    expect(c.traits.map((t) => t.name), contains('Strange Gift'));
    expect(st.history.every((e) => e.reason == 'Hexer level 1'), isTrue);

    await tester.tap(find.byKey(const Key('lu_done')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Fighter 3 / Hexer 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('Hoja → Clases: añadir una clase a mano', (tester) async {
    Wikidot.instance.classPages = {};
    final st = AppState()
      ..character = (Character(name: 'Test', className: 'Fighter', level: 3)..creating = true)
      ..settings.haptics = false;
    await tester.binding.setSurfaceSize(const Size(420, 1600));
    await tester.pumpWidget(AppScope(state: st, child: const MaterialApp(home: Scaffold(body: SheetTab()))));
    await tester.tap(find.byKey(const Key('open_classes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add_class')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('new_class_name')), 'Wizard');
    await tester.enterText(find.byKey(const Key('new_class_level')), '2');
    await tester.tap(find.byKey(const Key('new_class_ok')));
    await tester.pumpAndSettle();
    final c = st.character;
    expect(c.classes.map((k) => '${k.name} ${k.level}'), ['Fighter 3', 'Wizard 2']);
    expect(c.classes.last.castAbility, 'int');
    expect(c.level, 5);
    expect(find.text('Wizard 2'), findsOneWidget); // en la lista del diálogo
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
