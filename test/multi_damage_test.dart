import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/dice.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/combat_rolls.dart';

/// Hechizos con varios daños: cada uno con sus dados y su aumento por espacio superior.
void main() {
  setUpAll(() => SpellCatalog.setFromJson(File('assets/spells_srd.json').readAsStringSync()));
  setUp(() => L.lang = AppLang.en);
  tearDown(() => L.lang = AppLang.mixed);

  // Como Ice Knife (wikidot): ataque perforante y explosión de frío.
  Spell knife({String damage = '1d10'}) => Spell(
        id: 'wd:ice-knife',
        name: 'Ice Knife',
        level: 1,
        desc: 'Make a ranged spell attack. On a hit, it takes 1d10 piercing damage. Then the shard '
            'explodes: each creature nearby makes a Dexterity saving throw or takes 2d6 cold damage.',
        higher: 'The cold damage increases by 1d6 for each slot level above 1st.',
        damage: damage,
      );

  String show(Upcast u) => [u.damage, for (final o in u.others) '${o.dice} ${o.types.join('/')}'].join(' | ');

  test('Ice Knife: el espacio superior solo sube el frío', () {
    expect(show(upcastSpell(knife(), 1)), '1d10 | 2d6 cold');
    final up = upcastSpell(knife(), 3);
    expect(show(up), '1d10 | 4d6 cold');
    expect(up.extraDice, '');
    expect(up.others.single.extraDice, '2d6');
  });

  test('el daño escrito a mano se respeta', () {
    expect(show(upcastSpell(knife(damage: '3d8'), 3)), '3d8 | 4d6 cold');
    // Si se elige el frío como principal, el otro es el perforante.
    expect(show(upcastSpell(knife(damage: '2d6'), 2)), '3d6 | 1d10 piercing');
    // Sin daño apuntado no se inventa nada.
    expect(show(upcastSpell(knife(damage: ''), 3)), '');
  });

  test('hechizos del SRD con varios daños', () {
    String at(String id, int slot) => show(upcastSpell(SpellCatalog.byId[id]!, slot));
    expect(at('acid-arrow', 2), '4d4 | 2d4 acid');
    expect(at('acid-arrow', 3), '5d4 | 3d4 acid');
    expect(at('flame-strike', 5), '4d6 | 4d6 radiant');
    expect(at('flame-strike', 6), '5d6 | 4d6 radiant');
    expect(at('ice-storm', 4), '2d8 | 4d6 cold');
    expect(at('ice-storm', 6), '4d8 | 4d6 cold');
    expect(at('meteor-swarm', 9), '20d6 | 20d6 bludgeoning');
    expect(at('wall-of-ice', 6), '10d6 | 5d6 cold');
    expect(at('wall-of-ice', 7), '12d6 | 6d6 cold');
    // Mismos dados en momentos distintos o a elegir: basta un botón.
    expect(at('wall-of-thorns', 7), '8d8');
    expect(at('prismatic-spray', 7), '10d6');
  });

  test('dos daños a la vez con los mismos dados', () {
    // Como Destructive Wave.
    final s = Spell(
      id: 'w',
      level: 5,
      desc: 'It takes 5d6 thunder damage, as well as 5d6 radiant or necrotic damage (your choice).',
      damage: '5d6',
    );
    expect(show(upcastSpell(s, 5)), '5d6 | 5d6 radiant');
  });

  test('los de un solo daño no cambian', () {
    for (final s in SpellCatalog.all) {
      if (damageParts(s).isNotEmpty) continue;
      expect(upcastSpell(s, 9).others, isEmpty, reason: s.id);
    }
    expect(upcastSpell(SpellCatalog.byId['fireball']!, 5).damage, '10d6');
  });

  test('ningún hechizo del SRD trae un número suelto como dado de daño', () {
    final odd = [
      for (final s in SpellCatalog.all)
        if (s.damage.isNotEmpty && !s.damage.contains('d')) s.id,
    ];
    expect(odd, ['guardian-of-faith']); // 20 fijo, sin dados
  });

  testWidgets('Combate: un botón por daño, con su tipo', (tester) async {
    final st = AppState()..character = Character.khorath(); // espacio de nivel 3
    st.settings.animations = false;
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(child: SpellRollCard(spell: knife(), mode: RollMode.normal))),
      ),
    ));
    expect(find.text('Damage 1d10 (piercing)'), findsOneWidget);
    await tester.tap(find.text('Damage 4d6 (cold)'));
    await tester.pumpAndSettle();
    expect(st.rolls.length, 1);
    expect(st.rolls.first.label, 'Ice Knife (Damage, cold)');
    expect(find.textContaining('2d6 base + 2d6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
