import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/guide.dart';
import 'package:hoja_dnd/ui/home_page.dart';

void main() {
  setUp(() => L.lang = AppLang.en);
  tearDown(() => L.lang = AppLang.mixed);

  test('v10: quien ya tenía un guardado no ve la guía; una instalación nueva sí', () {
    expect(AppState().settings.guideSeen, isFalse);
    final st = AppState()
      ..character = Character.khorath()
      ..migrate(9);
    expect(st.settings.guideSeen, isTrue);
    // También sin personajes (guardado con la lista vacía).
    final empty = AppState()..migrate(9);
    expect(empty.hasCharacter, isFalse);
    expect(empty.settings.guideSeen, isTrue);
    // El ajuste se guarda y se lee.
    expect(Settings.fromJson(st.settings.toJson()).guideSeen, isTrue);
    expect(Settings.fromJson({}).guideSeen, isFalse);
    expect(st.toSaveJson()['dataVersion'], AppState.dataVersion);
  });

  testWidgets('instalación nueva: la guía sale primero; al saltarla, la bienvenida', (tester) async {
    final st = AppState();
    await tester.pumpWidget(AppScope(state: st, child: const MaterialApp(home: HomePage())));
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Welcome'), findsWidgets); // primera sección de la guía
    await tester.tap(find.byKey(const Key('guide_next')));
    await tester.pumpAndSettle();
    expect(find.text('Characters'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide_skip')));
    await tester.pumpAndSettle();
    expect(st.settings.guideSeen, isTrue);
    expect(find.text('Blank sheet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la última sección termina la guía con "Start"', (tester) async {
    var done = false;
    await tester.pumpWidget(MaterialApp(
      home: GuidePage(initial: guideSections.length - 1, onDone: () => done = true),
    ));
    expect(find.byKey(const Key('guide_skip')), findsNothing);
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide_next')));
    expect(done, isTrue);
  });

  testWidgets('Ajustes > Guía: cada sección abre la guía en esa sección', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: GuideListPage()));
    for (final s in guideSections) {
      expect(find.byKey(Key('guide_section_${s.id}')), findsOneWidget);
      // Todos los textos existen en los dos idiomas.
      expect(L.t('guide_${s.id}'), isNot('guide_${s.id}'));
      expect(L.d('guide_${s.id}_d'), isNot('guide_${s.id}_d'));
    }
    await tester.tap(find.byKey(const Key('guide_section_combat')));
    await tester.pumpAndSettle();
    expect(find.text('Combat'), findsOneWidget);
    expect(find.text('Close'), findsNothing); // no es la última
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(GuideListPage), findsOneWidget);
  });
}
