import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/bulk_spells.dart';
import 'package:hoja_dnd/data/translator.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/i18n/spell_view.dart';
import 'package:hoja_dnd/ui/settings_page.dart';

import 'wikidot_test.dart' show listHtml, pageHtml;

class _FakeKeepAlive implements BulkKeepAlive {
  final calls = <String>[];
  @override
  Future<void> start(String title, String text) async => calls.add('start');
  @override
  Future<void> update(String title, String text) async => calls.add('update');
  @override
  Future<void> stop() async => calls.add('stop');
}

void main() {
  final wd = Wikidot.instance;
  final tr = AutoTranslator.instance;
  final bulk = BulkSpells.instance;
  var pages = 0;

  setUp(() {
    wd
      ..rows = []
      ..spells = {}
      ..fetcher = (uri) async {
        if (uri.path.contains('spell:')) {
          pages++;
          return pageHtml;
        }
        return listHtml;
      };
    pages = 0;
    tr.clearForTest();
    tr.engine = (en) async => 'ES: $en';
    bulk
      ..resetForTest()
      ..pause = Duration.zero;
    L.lang = AppLang.mixed;
  });

  test('baja la lista, todas las páginas y las traduce; la segunda vez no repite nada', () async {
    await bulk.start();
    expect(bulk.phase, BulkPhase.done);
    expect(wd.rows.length, 3);
    expect(pages, 3);
    expect(bulk.downloadedCount, 3);
    expect(bulk.translatedCount, 3);
    final v = spellView(wd.spells['gloom-mark']!, lang: AppLang.es);
    expect(v.desc, startsWith('ES: '));
    expect(v.name, 'ES: Gloom Mark');

    await bulk.start();
    expect(pages, 3);
    expect(bulk.phase, BulkPhase.done);
  });

  test('el servicio en primer plano empieza con la descarga y se para al terminar o cancelar', () async {
    final keep = _FakeKeepAlive();
    bulk.keepAlive = keep;
    addTearDown(() => bulk.keepAlive = null);
    await bulk.start();
    expect(keep.calls.first, 'start');
    expect(keep.calls, contains('update'));
    expect(keep.calls.last, 'stop');

    keep.calls.clear();
    wd
      ..rows = []
      ..spells = {}
      ..fetcher = (uri) async {
        if (!uri.path.contains('spell:')) return listHtml;
        bulk.cancel();
        return pageHtml;
      };
    await bulk.start();
    expect(bulk.phase, BulkPhase.cancelled);
    expect(keep.calls.last, 'stop');
  });

  test('cancelar y retomar: sigue donde se quedó', () async {
    wd.fetcher = (uri) async {
      if (!uri.path.contains('spell:')) return listHtml;
      pages++;
      if (pages == 2) bulk.cancel();
      return pageHtml;
    };
    await bulk.start();
    expect(bulk.phase, BulkPhase.cancelled);
    expect(bulk.downloadedCount, 2);
    expect(bulk.translatedCount, 0);

    await bulk.start();
    expect(bulk.phase, BulkPhase.done);
    expect(pages, 3); // solo la que faltaba
    expect(bulk.translatedCount, 3);
  });

  test('páginas que no se leen se cuentan y se reintentan; sin traductor se detiene', () async {
    wd.fetcher = (uri) async {
      if (!uri.path.contains('spell:')) return listHtml;
      return uri.path.contains('quiet-sense') ? '<p>otra cosa</p>' : pageHtml;
    };
    tr.engine = null;
    await bulk.start();
    expect(bulk.failed, 1);
    expect(bulk.downloadedCount, 2);
    expect(bulk.phase, BulkPhase.error);
    expect(bulk.translatedCount, 0);
  });

  test('sin conexión: se detiene tras varios fallos seguidos', () async {
    wd.fetcher = (uri) async => throw Exception('sin red');
    await bulk.start();
    expect(bulk.phase, BulkPhase.error);
    expect(bulk.error, contains('sin red'));
  });

  testWidgets('Ajustes: el diálogo empieza la descarga y muestra el resultado', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => Scaffold(
          body: TextButton(
            onPressed: () => showDialog<void>(context: c, builder: (_) => const BulkSpellsDialog()),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(L.d('bulk_none')), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text(L.t('bulk_start')));
      while (bulk.running || bulk.phase == BulkPhase.idle) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(bulk.phase, BulkPhase.done);
    expect(find.text(L.d('bulk_done')), findsOneWidget);
    expect(find.textContaining('3'), findsWidgets);
    expect(find.text(L.t('bulk_resume')), findsOneWidget);
  });
}
