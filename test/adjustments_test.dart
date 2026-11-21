import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/history_tab.dart';
import 'package:hoja_dnd/ui/sheet_tab.dart';

void main() {
  setUp(() => L.lang = AppLang.en);

  test('historial: filtro por fecha y hora (límites incluidos)', () {
    int ts(int d, int h) => DateTime(2026, 11, d, h).millisecondsSinceEpoch;
    final h = [
      ChangeEntry(ts: ts(21, 18), kind: 'field', target: 'level'),
      ChangeEntry(ts: ts(20, 12), kind: 'field', target: 'level'),
      ChangeEntry(ts: ts(19, 9), kind: 'field', target: 'level'),
    ];
    expect(filterHistory(h, null, null).length, 3);
    expect(filterHistory(h, DateTime(2026, 11, 20, 12), null).length, 2);
    expect(filterHistory(h, null, DateTime(2026, 11, 20, 11, 59)).single.ts, ts(19, 9));
    expect(filterHistory(h, DateTime(2026, 11, 20), DateTime(2026, 11, 20, 23, 59)).single.ts,
        ts(20, 12));
  });

  testWidgets('habilidades: tocar el círculo cambia ninguna → competente → pericia → ninguna',
      (tester) async {
    final st = AppState()..addCharacter(Character(name: 'Nuevo', creating: true));
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: SheetTab())),
    ));
    final circle = find.byKey(const Key('prof_arcana'));
    await tester.scrollUntilVisible(circle, 200, scrollable: find.byType(Scrollable).first);
    for (final expected in [1, 2, 0]) {
      await tester.tap(circle);
      await tester.pumpAndSettle();
      expect(st.character.skillProf['arcana'] ?? 0, expected);
    }
    // El bonificador manual sigue disponible al tocar la fila.
    await tester.tap(find.textContaining('Arcana'));
    await tester.pumpAndSettle();
    expect(find.text('Manual bonus'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
