import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/spell_board.dart';
import 'package:hoja_dnd/ui/widgets.dart';

void main() {
  testWidgets('tirada múltiple: un botón tira los dos rayos y muestra el total', (tester) async {
    final st = AppState()
      ..character = Character.khorath()
      ..settings.haptics = false;
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRolls(
                context,
                'Eldritch Blast (Damage)',
                [st.doRoll('1d10', label: 'EB'), st.doRoll('1d10', label: 'EB')],
                itemLabel: 'Beam',
                showSum: true,
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Beam 1'), findsOneWidget);
    expect(find.text('Beam 2'), findsOneWidget);
    expect(find.textContaining('Total: '), findsOneWidget);
    expect(st.rolls.length, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('al arrastrar una carta hacia el borde superior la página sube sola', (tester) async {
    final st = AppState()
      ..character = Character.khorath()
      ..settings.haptics = false;
    st.addSpell(SpellEntry(
      id: 'c1',
      custom: Spell(id: 'c1', name: 'Test Cantrip', level: 0),
    ));
    final ctl = ScrollController();
    await tester.binding.setSurfaceSize(const Size(400, 500));
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: ctl,
            children: const [SizedBox(height: 600), SpellBoard()],
          ),
        ),
      ),
    ));
    // Bajamos hasta el grimorio.
    ctl.jumpTo(ctl.position.maxScrollExtent);
    await tester.pumpAndSettle();
    final start = ctl.offset;
    expect(start, greaterThan(0));

    final g = await tester.startGesture(tester.getCenter(find.text('TEST CANTRIP')));
    await tester.pump(const Duration(milliseconds: 600)); // pulsación larga
    await g.moveTo(const Offset(200, 5)); // borde superior
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveBy(const Offset(0, -1));
    }
    expect(ctl.offset, lessThan(start));
    await g.up();
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(null);
  });
}
