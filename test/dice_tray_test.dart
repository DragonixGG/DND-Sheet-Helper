import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/logic/dice.dart';
import 'package:hoja_dnd/ui/die_widget.dart';
import 'package:hoja_dnd/ui/widgets.dart';

void main() {
  test('la tirada guarda todos los dados (6d4 = seis d4)', () {
    final r = rollDice('6d4+1d6+2', rng: Random(1))!;
    expect(r.diceSides, [4, 4, 4, 4, 4, 4, 6]);
    expect(r.diceValues.length, 7);
    expect(r.total, r.diceValues.fold<int>(0, (a, b) => a + b) + 2);
    // Ventaja: solo se dibuja el d20 que cuenta.
    final adv = rollDice('1d20+4', mode: RollMode.advantage, rng: Random(2))!;
    expect(adv.diceSides, [20]);
    expect(adv.total, adv.diceValues.first + 4);
    // Tiradas antiguas guardadas sin la lista: se usa el primer dado.
    final old = RollResult.fromJson({'formula': '1d8', 'total': 5, 'dieSides': 8, 'dieValue': 5});
    expect(old.diceSides, [8]);
  });

  testWidgets('se dibujan todos los dados y avisa al terminar', (tester) async {
    var done = false;
    final r = rollDice('6d4', rng: Random(3))!;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DiceTray(
          rolls: [r],
          animate: false,
          maxSize: 110,
          colorOf: (_) => Colors.blue,
          onDone: () => done = true,
        ),
      ),
    ));
    await tester.pump();
    expect(find.byType(RollingDie), findsNWidgets(6));
    expect(done, isTrue);
  });
}
