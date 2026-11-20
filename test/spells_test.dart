import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/spell_card.dart';

void main() {
  setUpAll(() => SpellCatalog.setFromJson(File('assets/spells_srd.json').readAsStringSync()));

  test('el catálogo SRD carga con los datos esperados', () {
    expect(SpellCatalog.all.length, 319);
    final fb = SpellCatalog.byId['fireball']!;
    expect(fb.level, 3);
    expect(fb.school, 'evocation');
    expect(fb.damage, '8d6');
    expect(fb.classes, containsAll(['sorcerer', 'wizard']));
    expect(SpellCatalog.byId['eldritch-blast']!.classes, contains('warlock'));
    expect(SpellCatalog.byId['eldritch-blast']!.level, 0);
  });

  test('ataque y CD de hechizo de Khorath: +4 y 12', () {
    final k = Character.khorath();
    expect(spellAttackBonus(k), 4);
    expect(spellSaveDc(k), 12);
    expect(k.slots, {3: 2});
    k.castAbility = 'int';
    expect(spellAttackBonus(k), 7);
  });

  test('los trucos escalan con el nivel: rayos de Eldritch Blast y dados de Fire Bolt', () {
    final k = Character.khorath(); // nivel 5
    final eb = SpellCatalog.byId['eldritch-blast']!;
    final fb = SpellCatalog.byId['fire-bolt']!;
    expect(isBeamSpell(eb), isTrue);
    expect(isAttackSpell(eb), isTrue);
    expect(beamCount(k, eb), 2);
    expect(scaledDamage(k, eb), '1d10'); // cada rayo tira 1d10
    expect(beamCount(k, fb), 1);
    expect(scaledDamage(k, fb), '2d10');
    k.level = 11;
    expect(beamCount(k, eb), 3);
    expect(scaledDamage(k, fb), '3d10');
    k.level = 4;
    expect(beamCount(k, eb), 1);
    expect(scaledDamage(k, fb), '1d10');
    // Un hechizo de nivel 1 no escala con el nivel del personaje.
    expect(scaledDamage(k..level = 17, SpellCatalog.byId['burning-hands']!), '3d6');
    // Se conservan los modificadores escritos a mano.
    final custom = Spell(id: 'x', level: 0, damage: '1d8+CHA');
    expect(scaledDamage(k, custom), '4d8+CHA');
  });

  test('nota de lo que cambia el truco al nivel actual', () {
    final k = Character.khorath(); // nivel 5
    expect(cantripLevelNote(k, SpellCatalog.byId['eldritch-blast']!), 'Two beams at 5th level');
    expect(cantripLevelNote(k..level = 11, SpellCatalog.byId['eldritch-blast']!), 'Three beams at 11th level');
    final booming = Spell(
      id: 'wd:booming-blade',
      level: 0,
      higher: 'At 5th level, the melee attack deals an extra 1d8 thunder damage to the target on a hit, '
          'and the damage the target takes for moving increases to 2d8. Both damage rolls increase by 1d8 '
          'at 11th level (2d8 and 3d8) and again at 17th level (3d8 and 4d8).',
    );
    expect(
      cantripLevelNote(k..level = 5, booming),
      'At 5th level, the melee attack deals an extra 1d8 thunder damage to the target on a hit, '
      'and the damage the target takes for moving increases to 2d8',
    );
    expect(cantripLevelNote(k..level = 4, booming), '');
    expect(cantripLevelNote(k..level = 5, SpellCatalog.byId['burning-hands']!), '');
  });

  test('salvaciones y daño alternativo (Toll the Dead)', () {
    final k = Character.khorath(); // nivel 5
    final toll = Spell(
      id: 'wd:toll-the-dead',
      level: 0,
      school: 'necromancy',
      damage: '1d8',
      desc: 'The target must succeed on a Wisdom saving throw or take 1d8 necrotic damage. '
          'If the target is missing any of its hit points, it instead takes 1d12 necrotic damage.',
    );
    expect(isAttackSpell(toll), isFalse);
    expect(spellSaveAbility(toll), 'wis');
    expect(scaledDamage(k, toll), '2d8');
    expect(altDamage(k, toll), '2d12');
    expect(spellSaveAbility(SpellCatalog.byId['burning-hands']!), 'dex');
    expect(spellSaveAbility(SpellCatalog.byId['eldritch-blast']!), '');
    expect(altDamage(k, SpellCatalog.byId['fire-bolt']!), '');
  });

  test('espacios de pacto del Brujo', () {
    expect(warlockPactSlots(5), (2, 3));
    expect(warlockPactSlots(1), (1, 1));
    expect(warlockPactSlots(11), (3, 5));
  });

  test('hechizos, espacios y hechizos propios se guardan y cargan', () {
    final k = Character.khorath()
      ..spells.add(SpellEntry(id: 'eldritch-blast', prepared: true))
      ..spells.add(SpellEntry(
        id: 'custom-1',
        custom: Spell(id: 'custom-1', name: 'Palito mágico', level: 2, damage: '1d4'),
      ))
      ..slotsUsed[3] = 1;
    final back = Character.fromJson(k.toJson());
    expect(back.spells.length, 2);
    expect(back.spells[0].spell!.name, 'Eldritch Blast');
    expect(back.spells[1].spell!.name, 'Palito mágico');
    expect(back.slots, {3: 2});
    expect(back.slotsUsed, {3: 1});
    // Datos antiguos sin magia: se cargan vacíos.
    final old = k.toJson()
      ..remove('spells')
      ..remove('slots')
      ..remove('castAbility');
    final c = Character.fromJson(old);
    expect(c.spells, isEmpty);
    expect(c.castAbility, 'cha');
  });

  test('gastar y recuperar espacios, y migración v3 de un Brujo', () {
    final st = AppState()..character = Character.khorath();
    st.toggleSlot(3, 0);
    expect(st.character.slotsUsed[3], 1);
    st.toggleSlot(3, 0); // queda un espacio libre en la posición 0
    expect(st.character.slotsUsed[3], 2);
    st.toggleSlot(3, 0); // espacio gastado: se devuelve
    expect(st.character.slotsUsed[3], 1);
    st.restoreSlots();
    expect(st.character.slotsUsed, isEmpty);

    final w = AppState()
      ..character = Character.khorath()
      ..character.slots.clear();
    w.migrate(2);
    expect(w.character.slots, {3: 2});
  });

  testWidgets('la carta de hechizo muestra nombre, subtítulo y recuadro de niveles superiores',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: SpellCard(SpellCatalog.byId['fireball']!)),
        ),
      ),
    );
    expect(find.text('FIREBALL'), findsOneWidget);
    expect(find.textContaining('EVOCATION'), findsOneWidget);
    expect(find.textContaining('At higher levels.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
