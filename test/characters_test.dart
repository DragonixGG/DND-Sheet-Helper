import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/home_page.dart';

void main() {
  setUp(() => L.lang = AppLang.en);

  Widget app(AppState st) => AppScope(state: st, child: const MaterialApp(home: HomePage()));

  testWidgets('sin personajes sale la bienvenida; "Hoja en blanco" abre la hoja', (tester) async {
    final st = AppState()..settings.guideSeen = true; // la guía tiene su propio test
    await tester.pumpWidget(app(st));
    expect(find.text('Welcome'), findsOneWidget);
    expect(st.hasCharacter, isFalse);
    await tester.tap(find.text('Blank sheet'));
    await tester.pumpAndSettle();
    expect(st.hasCharacter, isTrue);
    expect(find.text('Welcome'), findsNothing);
    expect(find.text('Unnamed'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el selector cambia de personaje', (tester) async {
    final st = AppState()
      ..settings.guideSeen = true
      ..character = Character.khorath();
    st.addCharacter(Character(name: 'Amigo'));
    await tester.pumpWidget(app(st));
    expect(find.text('Amigo'), findsWidgets);
    await tester.tap(find.byTooltip('Characters'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Khorath ·'));
    await tester.pumpAndSettle();
    expect(st.character.name, 'Khorath');
    expect(tester.takeException(), isNull);
  });
}
