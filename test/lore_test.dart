import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/models/character.dart';

void main() {
  test('la libreta (lore) se guarda y se carga, y falta en datos antiguos', () {
    final c = Character.khorath()..set('lore', 'Nació en una isla.');
    final back = Character.fromJson(c.toJson());
    expect(back.lore, 'Nació en una isla.');
    expect(back.get('lore'), 'Nació en una isla.');

    final old = c.toJson()..remove('lore');
    expect(Character.fromJson(old).lore, '');
  });
}
