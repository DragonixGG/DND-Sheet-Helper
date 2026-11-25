import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/logic/dice.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/widgets.dart';

Future<AppState> _pump(WidgetTester tester, void Function(BuildContext, AppState) onGo) async {
  L.lang = AppLang.es;
  final st = AppState()
    ..character = Character.khorath()
    ..settings.haptics = false
    ..settings.animations = false;
  await tester.pumpWidget(AppScope(
    state: st,
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(onPressed: () => onGo(context, st), child: const Text('go')),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
  return st;
}

void main() {
  testWidgets('Repetir tirada: vuelve a tirar sin cerrar la ventana', (tester) async {
    final st = await _pump(tester, (context, st) {
      RollResult? roll() => st.doRoll('1d20+9', label: 'Espada (Ataque)');
      showRoll(context, roll(), reroll: roll);
    });
    expect(st.rolls.length, 1);
    await tester.tap(find.text(L.t('reroll')));
    await tester.pumpAndSettle();
    expect(st.rolls.length, 2);
    expect(find.text('Espada (Ataque)'), findsOneWidget); // la ventana sigue abierta
    expect(tester.takeException(), isNull);
  });

  testWidgets('rayos en dos pasos: se marcan los impactos y el daño se tira solo para esos', (tester) async {
    int? hits;
    final st = await _pump(tester, (context, st) {
      List<RollResult?> roll() => [
            for (var i = 0; i < 2; i++) st.doRoll('1d20+4', label: 'EB (Ataque)'),
          ];
      showRolls(context, 'EB (Ataque)', roll(), itemLabel: 'Rayo', reroll: roll, onHits: (n) => hits = n);
    });
    expect(st.rolls.length, 2);
    // Repetir tira los dos ataques otra vez.
    await tester.tap(find.text(L.t('reroll')));
    await tester.pumpAndSettle();
    expect(st.rolls.length, 4);
    // Se desmarcan todos y se marca solo el primero.
    final boxes = find.byType(Checkbox);
    expect(boxes, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      if (tester.widget<Checkbox>(boxes.at(i)).value == true) await tester.tap(boxes.at(i));
    }
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull); // 0 impactos
    await tester.tap(boxes.at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L.t('roll_hits').replaceAll('%s', '1')));
    await tester.pumpAndSettle();
    expect(hits, 1);
    expect(find.text('EB (Ataque)'), findsNothing); // se cierra para tirar el daño
  });
}
