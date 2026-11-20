import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/logic/dice.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';

SkillDef skill(String key) => skillDefs.firstWhere((s) => s.key == key);

void main() {
  group('Khorath', () {
    final c = Character.khorath();

    test('bonificador de competencia y modificadores manuales', () {
      expect(profBonus(c), 3);
      expect(abilityMod(c, 'str'), 6);
      expect(abilityMod(c, 'dex'), 0);
      expect(abilityMod(c, 'wis'), 0);
      expect(abilityMod(c, 'con'), 3);
      expect(abilityMod(c, 'int'), 4);
      expect(abilityMod(c, 'cha'), 1);
    });

    test('CA 22 (16 + Fuerza) e iniciativa +0', () {
      expect(armorClass(c), 22);
      expect(initiative(c), 0);
    });

    test('salvaciones', () {
      expect(saveBonus(c, 'wis'), 3);
      expect(saveBonus(c, 'cha'), 4);
      expect(saveBonus(c, 'str'), 6);
    });

    test('habilidades', () {
      expect(skillBonus(c, skill('arcana')), 7);
      expect(skillBonus(c, skill('deception')), 4);
      expect(skillBonus(c, skill('stealth')), 3);
      expect(skillBonus(c, skill('survival')), 3);
      expect(passivePerception(c), 10);
    });

    test('ataque con espada corta y JSON ida y vuelta', () {
      final sword = c.items.firstWhere((i) => i.name == 'Shortsword');
      expect(attackBonus(c, sword), 9);
      expect(expandTokens(c, sword.damage), '1d6+6');
      final copy = Character.fromJson(c.toJson());
      expect(armorClass(copy), 22);
      expect(copy.items.length, c.items.length);
      expect(copy.items.last.nat20Damage, 20);
    });
  });

  group('fórmulas', () {
    final c = Character.khorath();
    test('evalFormula', () {
      expect(evalFormula(c, '16 + STR'), 22);
      expect(evalFormula(c, 'CAR + COMP'), 4);
      expect(evalFormula(c, '10 + DEX - 1'), 9);
      expect(evalFormula(c, 'foo'), isNull);
      expect(evalFormula(c, ''), isNull);
    });
    test('expandTokens', () {
      expect(expandTokens(c, '1d8+STR'), '1d8+6');
      expect(expandTokens(c, '2d6'), '2d6');
    });
  });

  group('dados', () {
    test('1d20+4 está entre 5 y 24', () {
      for (var i = 0; i < 200; i++) {
        final r = rollDice('1d20+4', rng: Random(i))!;
        expect(r.total, inInclusiveRange(5, 24));
      }
    });
    test('2d6+3 y 1d8-1', () {
      final a = rollDice('2d6+3', rng: Random(1))!;
      expect(a.total, inInclusiveRange(5, 15));
      final b = rollDice('1d8-1', rng: Random(2))!;
      expect(b.total, inInclusiveRange(0, 7));
    });
    test('ventaja nunca es menor que desventaja con la misma semilla', () {
      for (var i = 0; i < 100; i++) {
        final adv = rollDice('1d20', mode: RollMode.advantage, rng: Random(i))!;
        final dis = rollDice('1d20', mode: RollMode.disadvantage, rng: Random(i))!;
        expect(adv.total >= dis.total, isTrue);
      }
    });
    test('la tirada guarda la cara y el valor del primer dado', () {
      final a = rollDice('1d20+4', rng: Random(3))!;
      expect(a.dieSides, 20);
      expect(a.dieValue, inInclusiveRange(1, 20));
      expect(a.total, a.dieValue + 4);
      final b = rollDice('2d6+3', rng: Random(5))!;
      expect(b.dieSides, 6);
      expect(rollDice('5')!.dieSides, 0);
    });
    test('fórmulas inválidas', () {
      expect(rollDice('abc'), isNull);
      expect(rollDice(''), isNull);
      expect(rollDice('1d1'), isNull);
      expect(rollDice('1d6+'), isNull);
    });
    test('20 natural detectado', () {
      var seen = false;
      for (var i = 0; i < 2000 && !seen; i++) {
        seen = rollDice('1d20', rng: Random(i))!.nat20;
      }
      expect(seen, isTrue);
    });
  });
}
