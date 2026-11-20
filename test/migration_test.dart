import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';

void main() {
  test('migración v1: armas con CAR + COMP pasan a FUE + COMP y daño + FUE', () {
    final st = AppState();
    final sword = Item(id: 'a', name: 'Shortsword', kind: 'weapon', damage: '1d6', attackFormula: 'CHA + PROF');
    final custom = Item(id: 'b', name: 'Daga', kind: 'weapon', damage: '1d4', attackFormula: 'DEX + PROF');
    st.character.items
      ..clear()
      ..addAll([sword, custom]);

    st.migrate(1);

    final s = st.character.items.firstWhere((i) => i.id == 'a');
    expect(s.attackFormula, 'STR + PROF');
    expect(s.damage, '1d6+STR');
    expect(attackBonus(st.character, s), 9);
    // Un arma con otra fórmula no se toca.
    expect(st.character.items.firstWhere((i) => i.id == 'b').attackFormula, 'DEX + PROF');
    // El cambio queda en el historial con su razón.
    expect(st.history.length, 1);
    expect(st.history.first.reason, isNotEmpty);
  });
}
