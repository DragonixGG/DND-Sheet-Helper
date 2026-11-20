import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/i18n/spell_view.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';

/// El archivo real de traducciones de fábrica (assets/spells_srd_es.json).
void main() {
  setUpAll(() {
    SpellCatalog.setFromJson(File('assets/spells_srd.json').readAsStringSync());
    SpellCatalogEs.setFromJson(File('assets/spells_srd_es.json').readAsStringSync());
  });
  setUp(() => L.lang = AppLang.es);
  tearDown(() => L.lang = AppLang.mixed);

  test('los 319 hechizos del SRD vienen traducidos de fábrica, con sus dados', () {
    final dice = RegExp(r'\d+d\d+');
    for (final s in SpellCatalog.all) {
      final tr = SpellCatalogEs.byId[s.id];
      expect(tr, isNotNull, reason: s.id);
      expect(tr!.name, isNotEmpty, reason: s.id);
      expect(tr.desc, isNotEmpty, reason: s.id);
      if (s.higher.isNotEmpty) expect(tr.higher, isNotEmpty, reason: s.id);
      // Ninguna fórmula de dados del inglés se pierde en la descripción del escalado.
      for (final m in dice.allMatches(s.higher.replaceAll('dl0', 'd10'))) {
        expect(tr.higher, contains(m.group(0)), reason: '${s.id}: ${m.group(0)}');
      }
      expect(spellView(s).missing, isEmpty, reason: s.id);
      expect(spellView(s).origin, TrOrigin.srd);
    }
  });

  test('notas de truco en español sacadas de la traducción de fábrica', () {
    final k = Character.khorath(); // nivel 5
    final eb = SpellCatalogEs.byId['eldritch-blast']!;
    final note = cantripNoteIn(eb.desc, k.level, es: true);
    expect(note.toLowerCase(), contains('dos rayos'));
    expect(note, isNot(contains('nivel 11')));
    final bolt = SpellCatalogEs.byId['fire-bolt']!;
    expect(cantripNoteIn(bolt.desc, k.level, es: true), contains('nivel 5'));
  });
}
