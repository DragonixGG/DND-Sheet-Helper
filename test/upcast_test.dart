import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';

/// Lanzar con espacio superior: todo sale del texto "At Higher Levels", sin casos especiales.
void main() {
  setUpAll(() => SpellCatalog.setFromJson(File('assets/spells_srd.json').readAsStringSync()));

  // Cloud of Daggers viene de wikidot (no está en el SRD): texto como el de la página.
  final daggers = Spell(
    id: 'wd:cloud-of-daggers',
    name: 'Cloud of Daggers',
    level: 2,
    desc: 'You fill the air with spinning daggers in a cube 5 feet on each side. '
        'A creature takes 4d4 slashing damage when it enters the spell\'s area for the first time '
        'on a turn or starts its turn there.',
    higher: 'When you cast this spell using a spell slot of 3rd level or higher, '
        'the damage increases by 2d4 for each slot level above 2nd.',
    damage: '4d4',
  );

  test('Khorath lanza con su espacio de pacto (nivel 3): Cloud of Daggers 6d4', () {
    final k = Character.khorath(); // espacios {3: 2}
    expect(castSlotOptions(k, daggers), [3]);
    final up = upcastSpell(daggers, defaultCastSlot(k, daggers));
    expect(up.damage, '6d4');
    expect(up.extraDice, '2d4');
    expect(up.improved, isTrue);
    // Con su propio nivel no cambia.
    expect(upcastSpell(daggers, 2).damage, '4d4');
    expect(upcastSpell(daggers, 5).damage, '10d4');
  });

  test('el espacio sigue a la hoja: si cambian los espacios, cambia el daño', () {
    final k = Character.khorath()..slots = {2: 3, 4: 1};
    expect(castSlotOptions(k, daggers), [2, 4]);
    expect(upcastSpell(daggers, defaultCastSlot(k, daggers)).damage, '4d4');
    expect(upcastSpell(daggers, 4).damage, '8d4');
    // Sin espacios apuntados se usa el nivel del hechizo.
    expect(castSlotOptions(Character.khorath()..slots = {}, daggers), [2]);
  });

  test('hechizos del SRD de distintos tipos', () {
    final cat = SpellCatalog.byId;
    expect(upcastSpell(cat['fireball']!, 5).damage, '10d6');
    expect(upcastSpell(cat['hellish-rebuke']!, 3).damage, '4d10');
    // Cada dos niveles: Spiritual Weapon a nivel 4 gana 1d8, a nivel 3 nada.
    expect(upcastSpell(cat['spiritual-weapon']!, 3).improved, isFalse);
    expect(upcastSpell(cat['spiritual-weapon']!, 4).damage, startsWith('2d8'));
    // Más rayos: Scorching Ray (3 rayos de 2d6, cada uno su ataque).
    final ray = upcastSpell(cat['scorching-ray']!, 3);
    expect(ray.count, 4);
    expect(ray.damage, '2d6');
    // Magic Missile: el daño apuntado es el total de los dardos.
    expect(upcastSpell(cat['magic-missile']!, 3).damage, '5d4 + 5');
    // Errata "1dl0" de Moonbeam.
    expect(upcastSpell(cat['moonbeam']!, 3).extraDice, '1d10');
    // Efecto sin daño: solo la nota.
    final bless = upcastSpell(cat['bless']!, 2);
    expect(bless.extraDice, '');
    expect(bless.note, contains('additional creature'));
  });

  test('los trucos no usan espacios', () {
    final k = Character.khorath();
    final fb = SpellCatalog.byId['fire-bolt']!;
    expect(castSlotOptions(k, fb), [0]);
    expect(upcastSpell(fb, 0).improved, isFalse);
  });
}
