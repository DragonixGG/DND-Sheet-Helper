import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/breakdown.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/combat_tab.dart';

void main() {
  setUp(() => L.lang = AppLang.en);
  tearDown(() => L.lang = AppLang.mixed);

  test('desglose de fórmulas de armas', () {
    final k = Character.khorath();
    expect(formulaBreakdown(k, 'STR + PROF'), 'STR +6 (Manual) · PROF +3');
    expect(formulaBreakdown(k, '1d6+STR'), '1d6 · STR +6 (Manual)');
    expect(formulaBreakdown(k, 'CON + 2'), 'CON +3 · 2');
    expect(formulaBreakdown(k, '1d6'), ''); // solo dados: nada que explicar
    expect(formulaBreakdown(k, '1d6 + algo raro'), ''); // escrita a mano
    final c = Character(scores: {'str': 10, 'dex': 18, 'con': 10, 'int': 10, 'wis': 10, 'cha': 10});
    expect(formulaBreakdown(c, '14 + DEX MAX 2'), '14 · DEX +2 (MAX 2)');
    c.overrides['pb'] = 5;
    expect(formulaBreakdown(c, 'PROF - 1'), 'PROF +5 (Manual) · −1');
    L.lang = AppLang.es;
    expect(formulaBreakdown(k, 'STR + PROF'), 'FUE +6 (Manual) · COMP +3');
  });

  test('desglose de hechizos: ataque, truco escalado y espacio superior', () {
    final k = Character.khorath();
    expect(spellAttackBreakdown(k, 'cha'), 'PROF +3 · CHA +1');
    expect(spellAttackBreakdown(k, 'cha', manual: true), 'Manual');
    expect(spellAttackBreakdown(k, 'int', className: 'Wizard'), 'PROF +3 · INT +4 (Wizard)');
    expect(spellDamageBreakdown(k, '1d10', '2d10', why: 'Level 5'), '1d10 base → 2d10 (Level 5)');
    expect(spellDamageBreakdown(k, '4d4', '6d4', extraDice: '2d4', why: 'Level 3 slot'),
        '4d4 base + 2d4 (Level 3 slot)');
    expect(spellDamageBreakdown(k, '1d10', '1d10'), '');
    expect(spellDamageBreakdown(k, '', '1d8 + CHA'), '1d8 · CHA +1');
  });

  testWidgets('Combate: la ventana del ataque muestra el desglose', (tester) async {
    final st = AppState()..character = Character.khorath();
    st.settings.animations = false;
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: CombatTab())),
    ));
    await tester.scrollUntilVisible(find.text('2/2'), 200);
    await tester.tap(find.text('Attack +9').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roll_breakdown')), findsOneWidget);
    expect(find.text('STR +6 (Manual) · PROF +3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('multiclase: el ataque del hechizo dice de qué clase sale la característica', (tester) async {
    final st = AppState()
      ..character = Character(
        classes: [
          ClassLevel(id: 'w', name: 'Warlock', level: 5, castAbility: 'cha'),
          ClassLevel(id: 'z', name: 'Wizard', level: 2, castAbility: 'int'),
        ],
        scores: {'str': 10, 'dex': 10, 'con': 10, 'int': 18, 'wis': 10, 'cha': 14},
        spells: [
          SpellEntry(
            id: 'c1',
            prepared: true,
            cls: 'z',
            custom: Spell(id: 'c1', name: 'Test Bolt', level: 0, desc: 'Make a ranged spell attack.', damage: '1d10'),
          ),
        ],
      );
    st.settings.animations = false;
    await tester.binding.setSurfaceSize(const Size(420, 1600));
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: CombatTab())),
    ));
    // Nivel 7: competencia +3; Mago con INT +4.
    await tester.tap(find.text('Attack +7'));
    await tester.pumpAndSettle();
    expect(find.text('PROF +3 · INT +4 (Wizard)'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
