import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/ability_roll.dart';

void main() {
  setUp(() => L.lang = AppLang.en);

  testWidgets('tirar atributos: 1d20, repetir uno y asignar a Fuerza', (tester) async {
    final st = AppState()
      ..addCharacter(Character(creating: true, overrides: {'mod:str': 6}));
    await tester.pumpWidget(AppScope(
      state: st,
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => rollAbilities(context, rng: Random(1)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('1d20'), findsOneWidget);

    await tester.tap(find.text('Roll'));
    await tester.pumpAndSettle();
    // Repetir el primer valor.
    await tester.tap(find.byType(InputChip).first);
    await tester.pumpAndSettle();

    // Asignar el primer valor a Fuerza.
    final chip = tester.widget<InputChip>(find.byType(InputChip).first);
    final value = int.parse((chip.label as Text).data!);
    expect(value, inInclusiveRange(1, 20));
    await tester.tap(find.byKey(const Key('assign_str')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('$value').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(st.character.scores['str'], value);
    expect(st.character.scores['dex'], 10); // sin asignar: igual
    expect(st.character.overrides['mod:str'], 6); // el manual no se toca
    expect(tester.takeException(), isNull);
  });
}
