import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

String _s(dynamic v) => v is String ? v : '';

/// Origen de una traducción, de más a menos prioridad.
enum TrOrigin { manual, srd, auto }

/// Traducción al español de los textos de un hechizo. El texto en inglés del hechizo
/// no se toca: la lógica (espacio superior, escalado, salvaciones...) siempre lo usa.
class SpellEs {
  SpellEs({
    this.name = '',
    this.desc = '',
    this.higher = '',
    this.material = '',
    this.castTime = '',
    this.range = '',
    this.duration = '',
    this.origin = TrOrigin.auto,
  });

  String name, desc, higher, material, castTime, range, duration;
  TrOrigin origin;

  bool get isEmpty => name.isEmpty && desc.isEmpty && higher.isEmpty;

  factory SpellEs.fromJson(Map<String, dynamic> j, {TrOrigin? origin}) => SpellEs(
        name: _s(j['n']),
        desc: _s(j['x']),
        higher: _s(j['h']),
        material: _s(j['m']),
        castTime: _s(j['t']),
        range: _s(j['r']),
        duration: _s(j['d']),
        origin: origin ??
            TrOrigin.values.firstWhere((e) => e.name == j['o'], orElse: () => TrOrigin.auto),
      );

  Map<String, dynamic> toJson() => {
        if (name.isNotEmpty) 'n': name,
        if (desc.isNotEmpty) 'x': desc,
        if (higher.isNotEmpty) 'h': higher,
        if (material.isNotEmpty) 'm': material,
        if (castTime.isNotEmpty) 't': castTime,
        if (range.isNotEmpty) 'r': range,
        if (duration.isNotEmpty) 'd': duration,
        'o': origin.name,
      };
}

/// Hechizo (del catálogo SRD o escrito a mano). Texto del SRD 5.1, CC-BY-4.0.
class Spell {
  Spell({
    required this.id,
    this.name = '',
    this.level = 0,
    this.school = 'evocation',
    this.castTime = '',
    this.range = '',
    this.components = '',
    this.material = '',
    this.duration = '',
    this.concentration = false,
    this.ritual = false,
    this.desc = '',
    this.higher = '',
    this.classes = const [],
    this.damage = '',
    this.source = '',
    this.es,
  });

  final String id;

  /// Traducción corregida a mano (se guarda con el hechizo, en la hoja).
  SpellEs? es;

  /// Libro de origen (pie de la carta). Vacío = SRD 5.1.
  String source;
  String name;
  int level; // 0 = truco
  String school; // clave en inglés: evocation, abjuration...
  String castTime, range, components, material, duration;
  bool concentration, ritual;
  String desc, higher;
  List<String> classes;

  /// Dados de daño base (ej. `4d4`), para tirarlos desde la pestaña Dados.
  String damage;

  factory Spell.fromJson(Map<String, dynamic> j) => Spell(
        id: _s(j['id']),
        name: _s(j['n']),
        level: j['l'] is num ? (j['l'] as num).toInt() : 0,
        school: _s(j['s']).isEmpty ? 'evocation' : _s(j['s']),
        castTime: _s(j['t']),
        range: _s(j['r']),
        components: _s(j['c']),
        material: _s(j['m']),
        duration: _s(j['d']),
        concentration: j['k'] == true,
        ritual: j['rt'] == true,
        desc: _s(j['x']),
        higher: _s(j['h']),
        classes: [
          if (j['cl'] is List) for (final e in j['cl'] as List) e.toString(),
        ],
        damage: _s(j['dm']),
        source: _s(j['src']),
        es: j['es'] is Map ? SpellEs.fromJson(Map<String, dynamic>.from(j['es'] as Map)) : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': name,
        'l': level,
        's': school,
        't': castTime,
        'r': range,
        'c': components,
        'm': material,
        'd': duration,
        'k': concentration,
        'rt': ritual,
        'x': desc,
        'h': higher,
        'cl': classes,
        'dm': damage,
        if (source.isNotEmpty) 'src': source,
        if (es != null) 'es': es!.toJson(),
      };
}

/// Hechizo en la lista del personaje: referencia al catálogo o hechizo propio completo.
class SpellEntry {
  SpellEntry({required this.id, this.prepared = false, this.custom, this.cls = ''});

  final String id;
  bool prepared;
  Spell? custom;

  /// Clase con la que se lanza (id de `ClassLevel`, multiclase): su característica da el
  /// ataque y la CD. Vacío = la primera clase lanzadora.
  String cls;

  Spell? get spell => custom ?? SpellCatalog.byId[id];

  Map<String, dynamic> toJson() => {
        'id': id,
        'prepared': prepared,
        if (custom != null) 'custom': custom!.toJson(),
        if (cls.isNotEmpty) 'cls': cls,
      };

  factory SpellEntry.fromJson(Map<String, dynamic> j) => SpellEntry(
        id: _s(j['id']),
        prepared: j['prepared'] == true,
        cls: _s(j['cls']),
        custom: j['custom'] is Map ? Spell.fromJson(Map<String, dynamic>.from(j['custom'] as Map)) : null,
      );
}

/// Catálogo SRD empaquetado en `assets/spells_srd.json`.
class SpellCatalog {
  static List<Spell> all = [];
  static Map<String, Spell> byId = {};

  static Future<void> load() async {
    try {
      setFromJson(await rootBundle.loadString('assets/spells_srd.json'));
    } catch (e) {
      debugPrint('No se pudo cargar el catálogo de hechizos: $e');
    }
  }

  static void setFromJson(String text) {
    final list = jsonDecode(text) as List;
    all = [for (final e in list) Spell.fromJson(Map<String, dynamic>.from(e as Map))];
    all.sort((a, b) => a.level != b.level ? a.level.compareTo(b.level) : a.name.compareTo(b.name));
    byId = {for (final s in all) s.id: s};
  }
}

/// Traducciones de fábrica del SRD en `assets/spells_srd_es.json` ({id: {n, x, h, m}}).
/// Un hechizo de wikidot que también esté en el SRD usa esta traducción (se busca por nombre).
class SpellCatalogEs {
  static Map<String, SpellEs> byId = {};
  static Map<String, SpellEs> _byName = {};

  static Future<void> load() async {
    try {
      setFromJson(await rootBundle.loadString('assets/spells_srd_es.json'));
    } catch (e) {
      debugPrint('No se pudieron cargar las traducciones del SRD: $e');
    }
  }

  static void setFromJson(String text) {
    final j = Map<String, dynamic>.from(jsonDecode(text) as Map);
    byId = {
      for (final e in j.entries)
        e.key: SpellEs.fromJson(Map<String, dynamic>.from(e.value as Map), origin: TrOrigin.srd),
    };
    _byName = {
      for (final e in byId.entries)
        if (SpellCatalog.byId[e.key] != null) normName(SpellCatalog.byId[e.key]!.name): e.value,
    };
  }

  /// Traducción de fábrica de un hechizo: por id del SRD o, si viene de otra fuente, por nombre.
  static SpellEs? of(Spell s) => byId[s.id] ?? _byName[normName(s.name)];

  static String normName(String n) => n.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}

/// Clases con hechizos en el SRD (clave en inglés).
const spellClasses = ['bard', 'cleric', 'druid', 'paladin', 'ranger', 'sorcerer', 'warlock', 'wizard'];

const spellSchools = [
  'abjuration',
  'conjuration',
  'divination',
  'enchantment',
  'evocation',
  'illusion',
  'necromancy',
  'transmutation',
];
