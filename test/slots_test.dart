import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/spells_tab.dart';

void main() {
  Map<int, int> slots(String cls, int level, [String sub = '']) =>
      slotsForClass(Character(className: cls, subclass: sub, level: level));

  test('tabla de espacios del SRD por clase y nivel', () {
    expect(slots('Wizard', 1), {1: 2});
    expect(slots('Mago', 5), {1: 4, 2: 3, 3: 2});
    expect(slots('Cleric', 20), {1: 4, 2: 3, 3: 3, 4: 3, 5: 3, 6: 2, 7: 2, 8: 1, 9: 1});
    expect(slots('Paladin', 1), isEmpty);
    expect(slots('Paladín', 2), {1: 2});
    expect(slots('Ranger', 5), {1: 4, 2: 2});
    expect(slots('Paladin', 20), {1: 4, 2: 3, 3: 3, 4: 3, 5: 2});
    expect(slots('Fighter', 3, 'Eldritch Knight'), {1: 2});
    expect(slots('Rogue', 13, 'Arcane Trickster'), {1: 4, 2: 3, 3: 2});
    expect(slots('Fighter', 5), isEmpty);
    expect(slots('Warlock', 5), {3: 2}); // Khorath: 2 de nivel 3
    expect(slots('Brujo', 11), {5: 3});
  });

  test('automático: se recalcula al subir de nivel; a mano no se toca', () {
    final st = AppState()..addCharacter(Character(className: 'Wizard', level: 1, slotsAuto: true));
    st.setSlots({}, auto: true);
    expect(st.character.slots, {1: 2});
    st.character.slotsUsed[1] = 2;
    st.change('level', 3);
    expect(st.character.slots, {1: 4, 2: 2});
    expect(st.character.slotsUsed[1], 2); // los gastados se conservan

    // Escritos a mano: subir de nivel no los cambia.
    st.setSlots({1: 9}, auto: false);
    st.change('level', 4);
    expect(st.character.slots, {1: 9});
    expect(st.character.slotsUsed[1], 2);
  });

  testWidgets('diálogo de espacios: +/− apaga el automático', (tester) async {
    (Map<int, int>, bool, (int, int))? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await showDialog<(Map<int, int>, bool, (int, int))>(
              context: context,
              builder: (_) => const SlotsDialog(initial: {}, auto: true, computed: {3: 2}),
            );
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // Nivel 3 sale con 2 (automático). Se suma uno al nivel 3.
    await tester.tap(find.byIcon(Icons.add_circle_outline).at(2));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.$1, {3: 3});
    expect(result!.$2, isFalse);
  });
}
