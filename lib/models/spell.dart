import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

String _s(dynamic v) => v is String ? v : '';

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
  });

  final String id;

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
      };
}

/// Hechizo en la lista del personaje: referencia al catálogo o hechizo propio completo.
class SpellEntry {
  SpellEntry({required this.id, this.prepared = false, this.custom});

  final String id;
  bool prepared;
  Spell? custom;

  Spell? get spell => custom ?? SpellCatalog.byId[id];

  Map<String, dynamic> toJson() => {
        'id': id,
        'prepared': prepared,
        if (custom != null) 'custom': custom!.toJson(),
      };

  factory SpellEntry.fromJson(Map<String, dynamic> j) => SpellEntry(
        id: _s(j['id']),
        prepared: j['prepared'] == true,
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
