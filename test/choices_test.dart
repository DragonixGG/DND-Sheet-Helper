import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/data/wikidot_class.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/choices.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/choice_board.dart';

// Clase inventada con la misma estructura que wikidot: columna de invocaciones, Pact Boon,
// Metamagic y mejoras de característica.
const hexerHtml = '''
<div class="page-title page-header"><span>Hexer</span></div>
<div id="page-content">
<table class="wiki-content-table">
<tr><th colspan="4">The Hexer</th></tr>
<tr><th>Level</th><th>Proficiency Bonus</th><th>Features</th><th>Invocations Known</th></tr>
<tr><td>1st</td><td>+2</td><td>Strange Patron</td><td>-</td></tr>
<tr><td>2nd</td><td>+2</td><td>Odd Gifts</td><td>2</td></tr>
<tr><td>3rd</td><td>+2</td><td>Pact Boon, Twisting</td><td>2</td></tr>
<tr><td>4th</td><td>+2</td><td>Ability Score Improvement</td><td>2</td></tr>
<tr><td>5th</td><td>+3</td><td></td><td>3</td></tr>
</table>
<h1><span>Class Features</span></h1>
<h3><span>Strange Patron</span></h3>
<p>At 1st level, you pick a patron.</p>
<table class="wiki-content-table">
<tr><th>Patron</th><th>Source</th></tr>
<tr><td><a href="/hexer:gloom">Gloom</a></td><td>Test Book</td></tr>
</table>
<h3><span>Odd Gifts</span></h3>
<p>At 2nd level, you gain odd gifts.</p>
<h3><span>Pact Boon</span></h3>
<p>At 3rd level, you gain one of the following features of your choice.</p>
<ul><li><strong>Pact of the Blade</strong>
<ul><li>You can use your action to create a pact weapon in your empty hand, and it is magical.</li></ul>
</li></ul>
<ul><li><strong>Pact of the Lamp</strong>
<ul><li>You get a lamp that never goes out, even underwater or in strong wind.</li></ul>
</li></ul>
<h3><span>Twisting</span></h3>
<p>At 3rd level, you can twist your spells. You gain two of the following options of your choice. You gain another one at 10th and 17th level.</p>
<ul><li><strong>Far Twist.</strong> You double the range.</li></ul>
<ul><li><strong>Quiet Twist.</strong> No sound.</li></ul>
<h3><span>Ability Score Improvement</span></h3>
<p>When you reach 4th level, you can increase one ability score by 2.</p>
</div>
''';

const gloomHtml = '''
<div class="page-title page-header"><span>Hexer: Gloom</span></div>
<div id="page-content">
<p>Source: Test Book</p>
<h3><span>Gloom Tricks</span></h3>
<p>When you choose this patron at 1st level, you learn tricks.</p>
<p>Tricks. You learn three maneuvers of your choice. You learn two additional maneuvers of your choice at 3rd and 5th level.</p>
<p>Gloom Dice. You have four gloom dice. You gain another gloom die at 3rd level and one more at 5th level.</p>
</div>
''';

void main() {
  late WikiClass hexer;
  late WikiSubclass gloom;
  setUp(() {
    hexer = parseClassPage(hexerHtml, 'hexer')!;
    gloom = parseSubclassPage(gloomHtml, 'hexer:gloom')!;
    L.lang = AppLang.en;
  });
  tearDown(() => L.lang = AppLang.mixed);

  test('migración v8 → v9: sin elecciones, rasgos intactos; las elecciones se guardan', () {
    final c = Character.khorath()..traits.add(Trait(id: 't1', name: 'Pact of the Blade'));
    final old = c.toJson()
      ..remove('choices')
      ..remove('choiceSlots')
      ..remove('halfProf');
    final st = AppState()
      ..loadSaved({
        'profiles': [
          {'character': old, 'history': [], 'rolls': []},
        ],
        'current': 0,
      })
      ..migrate(8);
    expect(st.character.choices, isEmpty);
    expect(st.character.choiceSlots, isEmpty);
    expect(st.character.halfProf, isEmpty);
    expect(st.character.traits.single.name, 'Pact of the Blade');
    expect(st.character.overrides['mod:str'], 6); // no se tocan los valores manuales
    expect(AppState.dataVersion, greaterThanOrEqualTo(9));

    st.character
      ..choices.add(ClassChoice(id: 'c1', kind: 'invocation', name: 'Agonizing Blast', level: 2, text: 'Boom.'))
      ..choiceSlots['invocation'] = 4
      ..halfProf['jack'] = false;
    final back = Character.fromJson(st.character.toJson());
    expect(back.choices.single.toJson(), st.character.choices.single.toJson());
    expect(back.choiceSlots, {'invocation': 4});
    expect(back.halfProf, {'jack': false});
  });

  test('cuántas tocan por nivel: columna, pacto, frases del rasgo y mejoras', () {
    expect(choiceCounts(hexer, null, 1), isEmpty);
    expect(choiceCounts(hexer, null, 2), {'invocation': 2});
    expect(choiceCounts(hexer, null, 3), {'invocation': 2, 'pact': 1});
    expect(choiceCounts(hexer, null, 5), {'invocation': 3, 'pact': 1, 'asi': 1});
    // "Twisting" no se llama Metamagic: no cuenta como metamagia (se añade a mano).
    expect(countFromText(hexer.features.firstWhere((f) => f.name == 'Twisting').text, 3, 10), 3);
    // Maniobras de la subclase; la frase de los dados no cuenta.
    expect(choiceCounts(hexer, gloom, 1)['maneuver'], 3);
    expect(choiceCounts(hexer, gloom, 5)['maneuver'], 7);
    expect(countFromText('At 1st level, choose two of your skill proficiencies. At 6th level, you can choose two more.', 1, 6), 4);
    expect(countFromText('At 3rd level, choose two of your skill proficiencies. At 10th level, you can choose another two skill proficiencies.', 3, 10), 4);
  });

  test('opciones de un rasgo con nombre sin punto (Pact Boon) y subclase por nombre', () {
    final pact = optionsFromFeature(hexer.features.firstWhere((f) => f.name == 'Pact Boon'));
    expect([for (final o in pact) o.name], ['Pact of the Blade', 'Pact of the Lamp']);
    expect(pact.first.text, contains('pact weapon'));
    expect(subclassRefOf(hexer, 'gloom')?.path, 'hexer:gloom');
    expect(subclassRefOf(hexer, 'The Gloom')?.path, 'hexer:gloom');
    expect(classSlug('Brujo'), 'warlock');
    expect(classSlug('Warlock'), 'warlock');
  });

  test('huecos: manual > clase > usados + 1', () {
    final c = Character();
    expect(choiceSlotCount(c, 'invocation', {'invocation': 3}, 1), 3);
    expect(choiceSlotCount(c, 'invocation', {'invocation': 3}, 5), 5); // nunca menos de los puestos
    expect(choiceSlotCount(c, 'other', {}, 2), 3);
    c.choiceSlots['invocation'] = 6;
    expect(choiceSlotCount(c, 'invocation', {'invocation': 3}, 1), 6);
  });

  test('requisitos: solo avisos (nivel, pacto, hechizo y atributo)', () {
    final c = Character.khorath();
    final o = WikiOption(
      name: 'Test',
      minLevel: 9,
      prereqPact: 'Blade',
      prereqSpell: 'eldritch blast',
      prereqAbility: {'cha': 15},
    );
    expect(unmetPrereqs(c, o), ['level:9', 'pact:Blade', 'spell:eldritch blast', 'ability:cha:15']);
    c
      ..level = 9
      ..scores['cha'] = 16
      ..choices.add(ClassChoice(id: 'p', kind: 'pact', name: 'Pact of the Blade'));
    expect(unmetPrereqs(c, o), ['spell:eldritch blast']);
    // El pacto escrito como rasgo también cuenta.
    final k = Character.khorath()
      ..level = 9
      ..traits.add(Trait(id: 't', name: 'Pact of the Blade'));
    expect(unmetPrereqs(k, WikiOption(name: 'x', prereqPact: 'Blade')), isEmpty);
  });

  test('Aprendiz de todo y Atleta notable; el valor manual manda', () {
    final perception = skillDefs.firstWhere((s) => s.key == 'perception');
    final athletics = skillDefs.firstWhere((s) => s.key == 'athletics');
    final bard = Character(className: 'Bard', level: 2, scores: {for (final k in abilityKeys) k: 10});
    expect(jackOfAllTrades(bard), isTrue);
    expect(skillBonus(bard, perception), 1); // media competencia de +2
    expect(initiative(bard), 1);
    expect(checkBonus(bard, 'int'), 1);
    bard.skillProf['perception'] = 1;
    expect(skillBonus(bard, perception), 2); // con competencia no se suma la media
    bard.halfProf['jack'] = false;
    expect(initiative(bard), 0);
    expect(jackOfAllTrades(Character(className: 'Bard', level: 1)), isFalse);

    final champ = Character(className: 'Fighter', subclass: 'Champion', level: 7);
    expect(remarkableAthlete(champ), isTrue);
    expect(skillBonus(champ, athletics), 2); // +3 redondeado hacia arriba
    expect(skillBonus(champ, perception), 0); // SAB no cuenta
    champ.overrides['skill:athletics'] = 9;
    expect(skillBonus(champ, athletics), 9);

    // Khorath (Brujo) no tiene ninguno de los dos: todo sigue igual.
    final k = Character.khorath();
    expect(initiative(k), 0);
    expect(skillBonus(k, skillDefs.firstWhere((s) => s.key == 'arcana')), 7);
  });

  testWidgets('Hoja: huecos de invocaciones como cartas; arrastrar del mazo elige', (tester) async {
    final wd = Wikidot.instance;
    wd.classPages = {'hexer': hexer};
    wd.subclassPages = {'hexer:gloom': gloom};
    wd.optionPages = {
      wikiOptionPages['invocations']!: [
        WikiOption(name: 'Sharp Blast', source: 'Test Book'),
        WikiOption(name: 'High Step', minLevel: 9, prerequisite: '9th level'),
      ],
    };
    wd.featList = [];
    final st = AppState()
      ..character = Character(className: 'Hexer', subclass: 'Gloom', level: 3, creating: true)
      ..settings.haptics = false;
    await tester.binding.setSurfaceSize(const Size(420, 2400));
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: ChoiceBoard()))),
    ));
    expect(find.text('Invocations  0/2'), findsOneWidget);
    expect(find.text('Pact Boon  0/1'), findsOneWidget);
    expect(find.text('Maneuvers  0/5'), findsOneWidget);
    expect(find.text('2 left to choose'), findsOneWidget);

    // Arrastrar "Sharp Blast" del mazo al primer hueco.
    final card = find.text('SHARP BLAST');
    // Iconos +: cabecera, hueco del pacto y luego los de invocaciones.
    final slot = find.byIcon(Icons.add).at(2);
    final g = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(milliseconds: 600));
    await g.moveTo(tester.getCenter(slot));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    expect(st.character.choices.single.name, 'Sharp Blast');
    expect(st.character.choices.single.kind, 'invocation');
    expect(st.character.choices.single.level, 3);
    expect(st.history.first.kind, 'choice');
    expect(find.text('Invocations  1/2'), findsOneWidget);

    // Una invocación no entra en el hueco del pacto.
    final g2 = await tester.startGesture(tester.getCenter(find.text('HIGH STEP')));
    await tester.pump(const Duration(milliseconds: 600));
    await g2.moveTo(tester.getCenter(find.byIcon(Icons.add).at(1)));
    await tester.pump();
    await g2.up();
    await tester.pumpAndSettle();
    expect(st.character.choices.length, 1);

    // Tocar un hueco vacío de invocaciones: la lista avisa del requisito y se elige igual.
    await tester.tap(find.byIcon(Icons.add).at(2));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.warning_amber), findsWidgets);
    await tester.tap(find.text('High Step'));
    await tester.pumpAndSettle();
    expect(st.character.choices.map((c) => c.name), ['Sharp Blast', 'High Step']);
    expect(find.text('Invocations  2/2'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('Hoja: arrastrar una carta de elección al borde superior desplaza la página', (tester) async {
    final wd = Wikidot.instance;
    wd.classPages = {'hexer': hexer};
    wd.subclassPages = {'hexer:gloom': gloom};
    wd.optionPages = {
      wikiOptionPages['invocations']!: [WikiOption(name: 'Sharp Blast', source: 'Test Book')],
    };
    wd.featList = [];
    final st = AppState()
      ..character = Character(className: 'Hexer', subclass: 'Gloom', level: 3, creating: true)
      ..settings.haptics = false;
    final ctl = ScrollController();
    await tester.binding.setSurfaceSize(const Size(420, 500));
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(
        home: Scaffold(
          body: ListView(controller: ctl, children: const [SizedBox(height: 600), ChoiceBoard()]),
        ),
      ),
    ));
    // Bajamos hasta la carta del mazo.
    await tester.scrollUntilVisible(find.text('SHARP BLAST'), 100, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final start = ctl.offset;
    expect(start, greaterThan(0));

    final g = await tester.startGesture(tester.getCenter(find.text('SHARP BLAST')));
    await tester.pump(const Duration(milliseconds: 600)); // pulsación larga
    await g.moveTo(const Offset(200, 5)); // borde superior
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveBy(const Offset(0, -1));
    }
    expect(ctl.offset, lessThan(start));
    await g.up();
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(null);
  });
}
