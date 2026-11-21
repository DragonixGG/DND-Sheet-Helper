import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';

void main() {
  test('migración v1: armas con CAR + COMP pasan a FUE + COMP y daño + FUE', () {
    final st = AppState()..character = Character.khorath();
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

  test('instalación nueva: sin personajes (no aparece Khorath)', () {
    final st = AppState();
    expect(st.hasCharacter, isFalse);
    st.loadSaved({'dataVersion': 5, 'profiles': []});
    expect(st.hasCharacter, isFalse);
  });

  test('migración v5: el personaje único de v4 pasa a ser el primero de la lista', () {
    final k = Character.khorath()..lore = 'Mi historia';
    final old = {
      'dataVersion': 4,
      'character': k.toJson(),
      'history': [
        ChangeEntry(ts: 1, kind: 'field', target: 'level', before: 4, after: 5, reason: 'Subida').toJson(),
      ],
      'rolls': [
        {'formula': '1d20', 'total': 12, 'detail': '[12]', 'ts': 2},
      ],
    };
    final st = AppState()..loadSaved(old);
    st.migrate(4);
    expect(st.profiles.length, 1);
    expect(st.character.name, 'Khorath');
    expect(st.character.lore, 'Mi historia');
    expect(st.character.overrides['mod:dex'], 0); // valores manuales intactos
    expect(st.history.single.reason, 'Subida');
    expect(st.rolls.single.total, 12);

    // Se guarda en el formato nuevo y se vuelve a leer igual.
    final saved = st.toSaveJson();
    expect(saved['dataVersion'], AppState.dataVersion);
    final again = AppState()..loadSaved(saved);
    expect(again.character.name, 'Khorath');
    expect(again.history.length, 1);
  });

  test('migración v7: los personajes guardados no quedan en creación; los nuevos sí', () {
    final st = AppState()
      ..loadSaved({
        'dataVersion': 6,
        'profiles': [
          {'character': Character.khorath().toJson()},
        ],
      });
    st.migrate(6);
    expect(st.character.creating, isFalse);
    expect(st.character.overrides['mod:wis'], 0); // nada más cambia

    st.addCharacter(Character(name: 'Nuevo', creating: true));
    final again = AppState()..loadSaved(st.toSaveJson());
    again.switchTo(1);
    expect(again.character.creating, isTrue);
    // Los cambios en creación siguen en el historial (se pueden deshacer).
    again.change('level', 2);
    expect(again.history.length, 1);
    again.finishCreation();
    expect(again.character.creating, isFalse);
  });

  test('migración v8: los objetos guardados sin CA de armadura no cambian la CA', () {
    final k = Character.khorath().toJson();
    for (final i in k['items'] as List) {
      (i as Map).remove('acFormula'); // guardado v7: el campo no existía
    }
    final st = AppState()
      ..loadSaved({
        'dataVersion': 7,
        'profiles': [
          {'character': k},
        ],
      });
    st.migrate(7);
    expect(st.character.items.every((i) => i.acFormula.isEmpty), isTrue);
    expect(armorClass(st.character), 22);
    expect(st.history, isEmpty);
  });

  test('varios personajes: cada uno con su historial y tiradas', () {
    final st = AppState()..character = Character.khorath();
    st.change('level', 6, reason: 'x');
    st.addCharacter(Character(name: 'Amigo'));
    expect(st.currentIndex, 1);
    expect(st.character.name, 'Amigo');
    expect(st.history, isEmpty);
    st.switchTo(0);
    expect(st.character.name, 'Khorath');
    expect(st.history.length, 1);
    // Importar añade un personaje nuevo, no sustituye.
    expect(st.importJson('esto no es JSON'), isFalse);
    final ok = st.importJson('{"character": {"name": "Importado"}}');
    expect(ok, isTrue);
    expect(st.profiles.map((p) => p.character.name), ['Khorath', 'Amigo', 'Importado']);
    // Borrar el activo deja otro activo; borrar todos vuelve a la pantalla de inicio.
    st.deleteCharacter(2);
    expect(st.character.name, 'Amigo');
    st.deleteCharacter(0);
    expect(st.character.name, 'Amigo');
    st.deleteCharacter(0);
    expect(st.hasCharacter, isFalse);
  });
}
