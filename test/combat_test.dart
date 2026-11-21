import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/combat_tab.dart';

void main() {
  setUp(() => L.lang = AppLang.en);

  testWidgets('Combate: armas con ataque y daño, y espacios disponibles / totales', (tester) async {
    final st = AppState()..character = Character.khorath();
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: CombatTab())),
    ));
    await tester.scrollUntilVisible(find.text('2/2'), 200);
    // Tres armas de Khorath, cada una con su botón de ataque (+9) y de daño.
    expect(find.text('Attack +9'), findsNWidgets(3));
    // Espacios de pacto: 2 de nivel 3, ninguno gastado.
    expect(find.text('2/2'), findsOneWidget);

    await tester.tap(find.text('Attack +9').first);
    await tester.pumpAndSettle();
    expect(st.rolls.length, 1);
    expect(st.rolls.first.label, contains('Attack'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('con la animación apagada la ventana de la tirada no da error', (tester) async {
    final st = AppState()..character = Character.khorath();
    st.settings.animations = false;
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: CombatTab())),
    ));
    await tester.scrollUntilVisible(find.text('2/2'), 200);
    await tester.tap(find.text('Attack +9').first);
    await tester.pump();
    expect(tester.takeException(), isNull); // antes: "setState() called during build"
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(st.rolls.length, 1);
    // Se ve el total (la ventana llegó al final sin animación).
    expect(find.text('${st.rolls.first.total}'), findsWidgets);
  });
}
