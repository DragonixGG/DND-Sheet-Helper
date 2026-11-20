import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/ui/die_widget.dart';

void main() {
  testWidgets('todos los dados se dibujan con la etiqueta en una sola línea', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              for (final s in [4, 6, 8, 10, 12, 20, 100]) DieButton(sides: s, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    for (final s in [4, 6, 8, 10, 12, 20, 100]) {
      expect(find.text('d$s'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('el dado rueda y termina mostrando el valor final', (tester) async {
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: RollingDie(
              sides: 20,
              value: 17,
              animate: true,
              size: 110,
              onDone: () => done = true,
            ),
          ),
        ),
      ),
    );
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 600));
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(done, isTrue);
    expect(find.text('17'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin animación muestra el valor al instante', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: RollingDie(sides: 6, value: 4, animate: false, size: 80)),
        ),
      ),
    );
    expect(find.text('4'), findsOneWidget);
  });
}
