import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/translator.dart';
import 'package:hoja_dnd/i18n/l10n.dart';
import 'package:hoja_dnd/i18n/spell_es.dart';
import 'package:hoja_dnd/i18n/spell_view.dart';
import 'package:hoja_dnd/logic/rules.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
import 'package:hoja_dnd/state/app_state.dart';

void main() {
  setUpAll(() {
    SpellCatalog.setFromJson(File('assets/spells_srd.json').readAsStringSync());
    // Traducción de fábrica de prueba (el archivo real se rellena por lotes).
    SpellCatalogEs.setFromJson('''{
      "fireball": {"n": "Bola de fuego", "m": "Una bolita de guano de murciélago y azufre.", "x": "Una veta brillante... 8d6 de daño de fuego.",
                   "h": "Cuando lanzas este conjuro con un espacio de nivel 4 o superior, el daño aumenta 1d6 por cada nivel por encima de 3."},
      "fire-bolt": {"n": "Descarga de fuego", "x": "Lanzas una mota de fuego...",
                    "h": "El daño de este conjuro aumenta 1d10 cuando alcanzas el nivel 5 (2d10), el nivel 11 (3d10) y el nivel 17 (4d10)."}
    }''');
  });
  setUp(() {
    AutoTranslator.instance.clearForTest();
    AutoTranslator.instance.engine = null;
    L.lang = AppLang.es;
  });
  tearDown(() => L.lang = AppLang.mixed);

  test('campos cortos con reglas y distancias en metros', () {
    expect(castTimeEs('1 action'), '1 acción');
    expect(castTimeEs('1 bonus action'), '1 acción adicional');
    expect(castTimeEs('10 minutes'), '10 minutos');
    expect(castTimeEs('1 reaction, which you take when you are hit'), isNull);
    expect(rangeEs('60 feet'), '18 metros');
    expect(rangeEs('5 feet'), '1,5 metros');
    expect(rangeEs('Self'), 'Personal');
    expect(rangeEs('Touch'), 'Toque');
    expect(rangeEs('1 mile'), '1,5 km');
    expect(rangeEs('Self (15-foot cone)'), 'Personal (cono de 4,5 m)');
    expect(rangeEs('Self (30-foot radius)'), 'Personal (9 m de radio)');
    expect(durationEs('Instantaneous'), 'Instantánea');
    expect(durationEs('Up to 1 minute'), 'Hasta 1 minuto');
    expect(durationEs('Concentration, up to 10 minutes'), 'Concentración, hasta 10 minutos');
    expect(durationEs('1 round'), '1 asalto');
    expect(componentsEs('V,S,M'), 'V, S, M');
    expect(metersInEnglish('a 20-foot-radius sphere 150 feet away'),
        'a 6-meter-radius sphere 45 meters away');
  });

  test('prioridad: manual > fábrica (SRD) > automática; en inglés, el original', () {
    final fb = SpellCatalog.byId['fireball']!;
    expect(spellView(fb).name, 'Bola de fuego');
    expect(spellView(fb).nameEn, 'Fireball');
    expect(spellView(fb).origin, TrOrigin.srd);
    expect(spellView(fb).range, '45 metros');

    // Un hechizo de wikidot que también está en el SRD usa la traducción de fábrica.
    final wd = Spell(id: 'wd:fireball', name: 'Fireball', desc: 'texto de wikidot',
        es: SpellEs(name: 'Bola ígnea', origin: TrOrigin.auto));
    expect(spellView(wd).name, 'Bola de fuego');

    // La manual gana a la de fábrica.
    final manual = Spell(id: 'fireball', name: 'Fireball', desc: 'x',
        es: SpellEs(name: 'Bola de fuego del grupo', desc: 'mío', origin: TrOrigin.manual));
    expect(spellView(manual).name, 'Bola de fuego del grupo');
    expect(spellView(manual).origin, TrOrigin.manual);

    // Mixto: nombre en inglés, lo demás en español.
    L.lang = AppLang.mixed;
    expect(spellView(fb).name, 'Fireball');
    expect(spellView(fb).desc, startsWith('Una veta'));
    L.lang = AppLang.en;
    expect(spellView(fb).desc, fb.desc);
  });

  test('traducción automática: solo lo que falta, con caché, sin tocar el inglés', () async {
    final calls = <String>[];
    AutoTranslator.instance.engine = (en) async {
      calls.add(en);
      return 'ES($en)';
    };
    final hex = Spell(id: 'wd:hex', name: 'Hex', desc: 'You place a curse 90 feet away.', damage: '1d6');
    var v = spellView(hex);
    expect(v.translating, isTrue);
    await AutoTranslator.instance.request(v.missing);
    v = spellView(hex);
    expect(v.translating, isFalse);
    expect(v.origin, TrOrigin.auto);
    // Se traduce ya con metros.
    expect(v.desc, 'ES(You place a curse 27 meters away.)');
    expect(v.name, 'ES(Hex)');
    // El hechizo sigue en inglés y la lógica lo usa.
    expect(hex.desc, 'You place a curse 90 feet away.');
    // Ya en caché: no se vuelve a pedir.
    final n = calls.length;
    await AutoTranslator.instance.request([hex.desc]);
    expect(calls.length, n);
    // Un hechizo con traducción de fábrica no usa el traductor.
    expect(spellView(SpellCatalog.byId['fireball']!).missing, isEmpty);
  });

  test('sin traductor (o sin internet) se muestra el inglés y se avisa', () async {
    final hex = Spell(id: 'wd:hex', name: 'Hex', desc: 'You place a curse.');
    final v = spellView(hex);
    await AutoTranslator.instance.request(v.missing);
    expect(spellView(hex).desc, 'You place a curse.');
    expect(AutoTranslator.instance.lastError, isNotEmpty);
  });

  test('notas de nivel: se calculan en inglés y se muestran traducidas', () {
    final k = Character.khorath(); // nivel 5
    final bolt = SpellCatalog.byId['fire-bolt']!;
    expect(cantripLevelNote(k, bolt), isNotEmpty); // lógica en inglés
    final es = cantripNoteIn(SpellCatalogEs.byId['fire-bolt']!.higher, k.level, es: true);
    expect(es, contains('nivel 5'));
    expect(es, isNot(contains('nivel 11')));
    // Casos conocidos: objetivos y proyectiles, calculados del inglés.
    final bless = upcastSpell(SpellCatalog.byId['bless']!, 3);
    expect(bless.extraTargets, 2);
    final missile = upcastSpell(SpellCatalog.byId['magic-missile']!, 3);
    expect(missile.projectiles, 5);
    expect(missile.extraCount, 2);
  });

  test('v6: los hechizos guardados antes cargan igual; la traducción manual se guarda', () {
    final k = Character.khorath()
      ..spells.add(SpellEntry(
          id: 'wd:hex',
          custom: Spell(id: 'wd:hex', name: 'Hex', desc: 'You place a curse.',
              es: SpellEs(name: 'Maleficio', desc: 'Lanzas una maldición.', origin: TrOrigin.manual))));
    final oldSave = {
      'dataVersion': 5,
      'profiles': [
        {
          'character': (Character.khorath()
                ..spells.add(SpellEntry(id: 'wd:hex', custom: Spell(id: 'wd:hex', name: 'Hex'))))
              .toJson(),
        },
      ],
    };
    final st = AppState()..loadSaved(oldSave);
    st.migrate(5);
    expect(st.character.spells.single.spell!.es, isNull);
    expect(st.character.spells.single.spell!.name, 'Hex');

    final back = Character.fromJson(k.toJson());
    final es = back.spells.single.spell!.es!;
    expect(es.name, 'Maleficio');
    expect(es.origin, TrOrigin.manual);
    expect(back.spells.single.spell!.desc, 'You place a curse.');
  });
}
