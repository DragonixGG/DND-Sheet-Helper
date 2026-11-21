import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/spell.dart';
import 'wikidot_class.dart';

/// Lector de dnd5e.wikidot.com (contenido 2014). Nada se empaqueta en la app:
/// el móvil descarga las páginas cuando el usuario lo pide y las guarda en una caché local.
const wikidotBase = 'https://dnd5e.wikidot.com';

/// Clases con lista de hechizos en wikidot.
const wikidotClasses = [
  'artificer',
  'bard',
  'cleric',
  'druid',
  'paladin',
  'ranger',
  'sorcerer',
  'warlock',
  'wizard',
];

/// Fila de la lista de hechizos (sin descripción: esa se baja al abrir la carta).
class WikiSpellRow {
  WikiSpellRow({
    required this.slug,
    required this.name,
    required this.level,
    required this.school,
    this.castTime = '',
    this.range = '',
    this.duration = '',
    this.components = '',
  });

  final String slug, name, school, castTime, range, duration, components;
  final int level;

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'n': name,
        'l': level,
        's': school,
        't': castTime,
        'r': range,
        'd': duration,
        'c': components,
      };

  factory WikiSpellRow.fromJson(Map<String, dynamic> j) => WikiSpellRow(
        slug: j['slug'] as String,
        name: j['n'] as String,
        level: (j['l'] as num).toInt(),
        school: j['s'] as String,
        castTime: (j['t'] ?? '') as String,
        range: (j['r'] ?? '') as String,
        duration: (j['d'] ?? '') as String,
        components: (j['c'] ?? '') as String,
      );
}

/// Quita etiquetas HTML y decodifica entidades básicas.
String htmlToText(String html) {
  // Los saltos de línea del HTML no cuentan: solo las etiquetas marcan párrafos.
  var s = html
      .replaceAll(RegExp(r'\s*\n\s*'), ' ')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n• ')
      .replaceAll(RegExp(r'</tr>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</(p|ul|ol|table|h\d)>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'</t[dh]>', caseSensitive: false), ' | ')
      .replaceAll(RegExp(r'<[^>]+>'), '');
  const entities = {
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&#39;': "'",
    '&#039;': "'",
    '&nbsp;': ' ',
    '&rsquo;': '’',
    '&lsquo;': '‘',
    '&ldquo;': '“',
    '&rdquo;': '”',
    '&mdash;': '—',
    '&ndash;': '–',
    '&times;': '×',
  };
  entities.forEach((k, v) => s = s.replaceAll(k, v));
  s = s.replaceAllMapped(RegExp(r'&#(\d+);'), (m) => String.fromCharCode(int.parse(m.group(1)!)));
  s = s
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(RegExp(r' *\n *'), '\n')
      .replaceAll(RegExp(r' \|\s*$', multiLine: true), '');
  return s.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

String _clean(String html) => htmlToText(html).replaceAll('\n', ' ').trim();

String _normSchool(String s) {
  final w = s.toLowerCase().trim().split(RegExp(r'[\s(]')).first;
  return spellSchools.contains(w) ? w : 'evocation';
}

/// Lee las tablas por nivel de `/spells` o `/spells:<clase>`.
List<WikiSpellRow> parseSpellList(String html) {
  final out = <WikiSpellRow>[];
  final tabRe = RegExp(r'id="wiki-tab-0-(\d+)"');
  final tabs = tabRe.allMatches(html).toList();
  final rowRe = RegExp(
    r'<tr>\s*<td>\s*<a href="/spell:([^"]+)">(.*?)</a>.*?</td>\s*'
    r'<td>(.*?)</td>\s*<td>(.*?)</td>\s*<td>(.*?)</td>\s*<td>(.*?)</td>\s*<td>(.*?)</td>',
    dotAll: true,
  );
  for (var t = 0; t < tabs.length; t++) {
    final level = int.parse(tabs[t].group(1)!);
    final end = t + 1 < tabs.length ? tabs[t + 1].start : html.length;
    final chunk = html.substring(tabs[t].end, end);
    for (final m in rowRe.allMatches(chunk)) {
      final school = _clean(m.group(3)!);
      out.add(WikiSpellRow(
        slug: m.group(1)!,
        name: _clean(m.group(2)!),
        level: level,
        school: _normSchool(school),
        castTime: _clean(m.group(4)!),
        range: _clean(m.group(5)!),
        duration: _clean(m.group(6)!),
        components: _clean(m.group(7)!),
      ));
    }
  }
  return out;
}

/// Lee una página `/spell:<slug>` y la convierte en un hechizo.
Spell? parseSpellPage(String html, String slug) {
  final start = html.indexOf('id="page-content"');
  if (start < 0) return null;
  var body = html.substring(start);
  final first = body.indexOf('content-separator');
  final last = first < 0 ? -1 : body.indexOf('content-separator', first + 10);
  if (first >= 0 && last > first) {
    body = body.substring(body.indexOf('>', first) + 1, body.lastIndexOf('<', last));
  } else {
    final cut = body.indexOf('page-tags');
    if (cut > 0) body = body.substring(0, cut);
  }
  // Nombre: título de la página.
  final titleM = RegExp(r'<div class="page-title[^"]*">\s*<span>(.*?)</span>', dotAll: true)
      .firstMatch(html);
  var name = titleM == null ? '' : _clean(titleM.group(1)!);
  if (name.isEmpty) {
    name = slug.split('-').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  final paras = htmlToText(body)
      .split(RegExp(r'\n\n+'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();

  var source = '', school = 'evocation', castTime = '', range = '', components = '';
  var material = '', duration = '', higher = '';
  var level = 0;
  var ritual = false, gotType = false;
  final classes = <String>[];
  final desc = <String>[];
  final levelRe = RegExp(r'^(\d)(st|nd|rd|th)-level (\w+)', caseSensitive: false);
  final cantripRe = RegExp(r'^(\w+) cantrip', caseSensitive: false);

  for (final p in paras) {
    final lower = p.toLowerCase();
    if (lower.startsWith('source:')) {
      source = p.substring(7).trim();
    } else if (!gotType && (levelRe.hasMatch(p) || cantripRe.hasMatch(p))) {
      gotType = true;
      final lm = levelRe.firstMatch(p);
      if (lm != null) {
        level = int.parse(lm.group(1)!);
        school = _normSchool(lm.group(3)!);
      } else {
        school = _normSchool(cantripRe.firstMatch(p)!.group(1)!);
      }
      ritual = lower.contains('ritual');
    } else if (lower.contains('casting time:')) {
      for (final line in p.split('\n')) {
        final i = line.indexOf(':');
        if (i < 0) continue;
        final k = line.substring(0, i).trim().toLowerCase();
        final v = line.substring(i + 1).trim();
        if (k == 'casting time') castTime = v;
        if (k == 'range') range = v;
        if (k == 'duration') duration = v;
        if (k == 'components') {
          final mi = v.indexOf('(');
          if (mi >= 0 && v.endsWith(')')) {
            components = v.substring(0, mi).trim();
            material = v.substring(mi + 1, v.length - 1).trim();
          } else {
            components = v;
          }
        }
      }
    } else if (lower.startsWith('at higher levels.')) {
      higher = p.substring('at higher levels.'.length).trim();
    } else if (lower.startsWith('spell lists.')) {
      for (final c in p.substring('spell lists.'.length).split(',')) {
        final k = c.replaceAll(RegExp(r'\(.*?\)'), '').trim().toLowerCase();
        if (k.isNotEmpty) classes.add(k);
      }
    } else {
      desc.add(p);
    }
  }
  if (!gotType && castTime.isEmpty) return null;
  final text = desc.join('\n\n');
  final dmg = RegExp(r'\b\d+d\d+\b').firstMatch(text)?.group(0) ?? '';
  return Spell(
    id: 'wd:$slug',
    name: name,
    level: level,
    school: school,
    castTime: castTime,
    range: range,
    components: components,
    material: material,
    duration: duration,
    concentration: duration.toLowerCase().startsWith('concentration'),
    ritual: ritual,
    desc: text,
    higher: higher,
    classes: classes,
    damage: dmg,
    source: source,
  );
}

/// Listas de nombres para la identidad del personaje (solo nombres, en inglés).
class WikiOptions {
  WikiOptions({
    this.classes = const [],
    this.subclasses = const {},
    this.races = const [],
    this.backgrounds = const [],
    this.fetchedAt = 0,
  });

  final List<String> classes;
  final Map<String, List<String>> subclasses; // nombre de clase -> subclases
  final List<String> races;
  final List<String> backgrounds;
  final int fetchedAt;

  bool get isEmpty => classes.isEmpty && races.isEmpty && backgrounds.isEmpty;

  /// Subclases de una clase escrita en la hoja (sin distinguir mayúsculas).
  List<String> subclassesOf(String cls) {
    final k = cls.trim().toLowerCase();
    for (final e in subclasses.entries) {
      if (e.key.toLowerCase() == k) return e.value;
    }
    return const [];
  }

  Map<String, dynamic> toJson() => {
        'classes': classes,
        'subclasses': subclasses,
        'races': races,
        'backgrounds': backgrounds,
        'fetchedAt': fetchedAt,
      };

  factory WikiOptions.fromJson(Map<String, dynamic> j) {
    List<String> list(dynamic v) => [if (v is List) for (final e in v) e.toString()];
    return WikiOptions(
      classes: list(j['classes']),
      subclasses: {
        if (j['subclasses'] is Map)
          for (final e in (j['subclasses'] as Map).entries) e.key.toString(): list(e.value),
      },
      races: list(j['races']),
      backgrounds: list(j['backgrounds']),
      fetchedAt: (j['fetchedAt'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Páginas de opciones de una clase que no son subclases.
const _notSubclasses = {'infusions', 'eldritch-invocations', 'blood-curse', 'mutagens'};

List<(String, String)> _links(String html) {
  final start = html.indexOf('id="page-content"');
  final body = start < 0 ? html : html.substring(start);
  return [
    for (final m in RegExp(r'<a href="(?:https?://dnd5e\.wikidot\.com)?(/[^"#]*)(?:#[^"]*)?"[^>]*>(.*?)</a>',
            dotAll: true)
        .allMatches(body))
      (m.group(1)!, _clean(m.group(2)!)),
  ];
}

void _addUnique(List<String> list, String name) {
  if (name.isNotEmpty && !list.contains(name)) list.add(name);
}

/// Lee la portada de wikidot: clases (con sus subclases) y trasfondos.
/// Una clase es un enlace `/x` seguido de enlaces `/x:subclase`.
({List<String> classes, Map<String, List<String>> subclasses, List<String> backgrounds})
    parseFrontPage(String html) {
  final links = _links(html);
  final slugs = {for (final (href, _) in links) href};
  final classNames = <String, String>{}; // slug -> nombre
  for (final (href, name) in links) {
    final slug = href.substring(1);
    if (slug.isEmpty || slug.contains(':') || slug.contains('/')) continue;
    if (slugs.any((s) => s.startsWith('/$slug:')) && slug != 'background' && slug != 'lineage' &&
        slug != 'spells' && slug != 'feat') {
      classNames.putIfAbsent(slug, () => name);
    }
  }
  final subclasses = <String, List<String>>{for (final n in classNames.values) n: []};
  final backgrounds = <String>[];
  for (final (href, name) in links) {
    final parts = href.substring(1).split(':');
    if (parts.length == 2 && parts[0] == 'background') {
      _addUnique(backgrounds, name);
    } else if (parts.length == 2 && classNames.containsKey(parts[0]) && !_notSubclasses.contains(parts[1])) {
      _addUnique(subclasses[classNames[parts[0]]!]!, name);
    }
  }
  return (classes: classNames.values.toList(), subclasses: subclasses, backgrounds: backgrounds);
}

/// Lee la página `/lineage`: todas las razas (linajes). Los nombres repetidos se quedan una vez.
List<String> parseLineages(String html) {
  final out = <String>[];
  for (final (href, name) in _links(html)) {
    if (href.startsWith('/lineage:')) _addUnique(out, name);
  }
  return out;
}

/// Objeto de wikidot para sugerir al escribir un objeto (armas, armaduras, objetos mágicos).
class WikiItem {
  WikiItem({required this.name, required this.kind, this.damage = '', this.props = '',
      this.ranged = false, this.ac = '', this.extra = ''});

  final String name;
  final String kind; // weapon | armor | magic
  final String damage; // "1d8 slashing"
  final String props; // "Finesse, light, thrown (20/60)"
  final bool ranged;
  final String ac; // "14 + Dex modifier (max 2)", "+2"
  final String extra; // armaduras: sigilo y fuerza; mágicos: tipo y sintonía

  Map<String, dynamic> toJson() => {
        'n': name, 'k': kind, //
        if (damage.isNotEmpty) 'd': damage,
        if (props.isNotEmpty) 'p': props,
        if (ranged) 'r': true,
        if (ac.isNotEmpty) 'a': ac,
        if (extra.isNotEmpty) 'x': extra,
      };

  factory WikiItem.fromJson(Map<String, dynamic> j) => WikiItem(
        name: (j['n'] ?? '') as String,
        kind: (j['k'] ?? 'magic') as String,
        damage: (j['d'] ?? '') as String,
        props: (j['p'] ?? '') as String,
        ranged: j['r'] == true,
        ac: (j['a'] ?? '') as String,
        extra: (j['x'] ?? '') as String,
      );
}

/// Filas de las tablas de una página: lista de celdas (texto) por fila.
List<List<String>> _tableRows(String html) {
  final start = html.indexOf('id="page-content"');
  final body = start < 0 ? html : html.substring(start);
  final cellRe = RegExp(r'<t[dh][^>]*>(.*?)</t[dh]>', dotAll: true);
  return [
    for (final r in RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true).allMatches(body))
      [for (final c in cellRe.allMatches(r.group(1)!)) _clean(c.group(1)!)],
  ];
}

/// Tabla de `/weapons`: nombre, coste, daño, peso, propiedades. Las filas de sección
/// ("Simple Ranged Weapons") dicen si las siguientes son a distancia.
List<WikiItem> parseWeapons(String html) {
  final out = <WikiItem>[];
  var ranged = false;
  final dmgRe = RegExp(r'^(\d+d\d+|\d+)\b');
  for (final cells in _tableRows(html)) {
    if (cells.length == 1) {
      final h = cells.first.toLowerCase();
      if (h.contains('weapons')) ranged = h.contains('ranged');
      continue;
    }
    if (cells.length != 5 || !dmgRe.hasMatch(cells[2])) continue;
    if (out.any((w) => w.name.toLowerCase() == cells[0].toLowerCase())) continue;
    final props = cells[4] == '-' ? '' : cells[4];
    out.add(WikiItem(
      name: cells[0],
      kind: 'weapon',
      damage: cells[2],
      props: props,
      ranged: ranged || props.toLowerCase().contains('ammunition'),
    ));
  }
  return out;
}

/// Tabla de `/armor`: nombre, CA, fuerza, sigilo, peso, coste.
List<WikiItem> parseArmor(String html) {
  final out = <WikiItem>[];
  for (final cells in _tableRows(html)) {
    if (cells.length != 6 || !RegExp(r'^\+?\d+').hasMatch(cells[1])) continue;
    if (out.any((a) => a.name.toLowerCase() == cells[0].toLowerCase())) continue;
    final extra = [
      if (cells[3] != '-' && cells[3].isNotEmpty) 'Stealth: ${cells[3]}',
      if (cells[2] != '-' && cells[2].isNotEmpty) 'Strength: ${cells[2]}',
    ].join(' · ');
    out.add(WikiItem(name: cells[0], kind: 'armor', ac: cells[1], extra: extra));
  }
  return out;
}

/// Tablas de `/wondrous-items` (todas las rarezas): nombre, tipo, sintonía, libro.
List<WikiItem> parseMagicItems(String html) {
  final out = <WikiItem>[];
  for (final cells in _tableRows(html)) {
    if (cells.length != 4 || cells[0] == 'Item Name' || cells[1] == 'Type') continue;
    if (out.any((m) => m.name == cells[0])) continue;
    final type = cells[1];
    final t = type.toLowerCase();
    out.add(WikiItem(
      name: cells[0],
      kind: t == 'weapon' ? 'weapon' : (t == 'armor' ? 'armor' : 'magic'),
      extra: [type, if (cells[2].toLowerCase().startsWith('attun')) cells[2]].join(' · '),
    ));
  }
  return out;
}

/// CA de wikidot como fórmula de la app: "14 + Dex modifier (max 2)" → "14 + DEX MAX 2",
/// "+2" (escudo) → "2". null si no se reconoce.
String? armorFormulaFrom(String ac) {
  final m = RegExp(r'^\s*\+?\s*(\d+)\s*(\+\s*dex(?:terity)? modifier)?\s*(?:\(max\.?\s*(\d+)\))?',
          caseSensitive: false)
      .firstMatch(ac);
  if (m == null) return null;
  if (m.group(2) == null) return m.group(1)!;
  return '${m.group(1)} + DEX${m.group(3) == null ? '' : ' MAX ${m.group(3)}'}';
}

/// Descarga y caché local de wikidot.
class Wikidot {
  Wikidot._();
  static final Wikidot instance = Wikidot._();

  /// Se puede sustituir en los tests.
  Future<String> Function(Uri) fetcher = _httpGet;

  List<WikiSpellRow> rows = [];
  Map<String, List<String>> classLists = {}; // clase -> slugs
  Map<String, Spell> spells = {}; // slug -> hechizo completo
  WikiOptions options = WikiOptions(); // clases, subclases, razas y trasfondos
  List<WikiItem> items = []; // armas, armaduras y objetos mágicos (sugerencias)
  Map<String, WikiClass> classPages = {}; // slug -> página de clase leída
  Map<String, WikiSubclass> subclassPages = {}; // `clase:subclase` -> página leída
  Map<String, WikiRace> racePages = {}; // slug (`elf`) -> página de raza leída
  Map<String, WikiBackground> backgroundPages = {}; // slug (`acolyte`) -> página de trasfondo
  Map<String, List<WikiOption>> optionPages = {}; // `warlock:eldritch-invocations` -> opciones
  List<WikiOption> featList = []; // dotes de la portada (sin texto)
  Map<String, WikiOption> featPages = {}; // `feat:alert` -> dote completa
  int fetchedAt = 0;
  File? _file;
  bool _loaded = false;

  static Future<String> _httpGet(Uri uri) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}', uri: uri);
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close();
    }
  }

  Future<void> loadCache() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final dir = await getApplicationDocumentsDirectory();
      _file = File('${dir.path}/wikidot_cache.json');
      if (!await _file!.exists()) return;
      final j = jsonDecode(await _file!.readAsString()) as Map<String, dynamic>;
      rows = [for (final e in j['rows'] as List) WikiSpellRow.fromJson(Map<String, dynamic>.from(e as Map))];
      classLists = {
        for (final e in (j['classes'] as Map).entries)
          e.key as String: [for (final s in e.value as List) s as String],
      };
      spells = {
        for (final e in (j['spells'] as Map).entries)
          e.key as String: Spell.fromJson(Map<String, dynamic>.from(e.value as Map)),
      };
      fetchedAt = (j['fetchedAt'] ?? 0) as int;
      if (j['options'] is Map) {
        options = WikiOptions.fromJson(Map<String, dynamic>.from(j['options'] as Map));
      }
      if (j['items'] is List) {
        items = [
          for (final e in j['items'] as List) WikiItem.fromJson(Map<String, dynamic>.from(e as Map)),
        ];
      }
      if (j['classPages'] is Map) {
        classPages = {
          for (final e in (j['classPages'] as Map).entries)
            e.key as String: WikiClass.fromJson(Map<String, dynamic>.from(e.value as Map)),
        };
      }
      if (j['subclassPages'] is Map) {
        subclassPages = {
          for (final e in (j['subclassPages'] as Map).entries)
            e.key as String: WikiSubclass.fromJson(Map<String, dynamic>.from(e.value as Map)),
        };
      }
      if (j['racePages'] is Map) {
        racePages = {
          for (final e in (j['racePages'] as Map).entries)
            e.key as String: WikiRace.fromJson(Map<String, dynamic>.from(e.value as Map)),
        };
      }
      if (j['backgroundPages'] is Map) {
        backgroundPages = {
          for (final e in (j['backgroundPages'] as Map).entries)
            e.key as String: WikiBackground.fromJson(Map<String, dynamic>.from(e.value as Map)),
        };
      }
      if (j['optionPages'] is Map) {
        optionPages = {
          for (final e in (j['optionPages'] as Map).entries)
            e.key as String: [
              for (final o in e.value as List) WikiOption.fromJson(Map<String, dynamic>.from(o as Map)),
            ],
        };
      }
      if (j['featList'] is List) {
        featList = [
          for (final o in j['featList'] as List) WikiOption.fromJson(Map<String, dynamic>.from(o as Map)),
        ];
      }
      if (j['featPages'] is Map) {
        featPages = {
          for (final e in (j['featPages'] as Map).entries)
            e.key as String: WikiOption.fromJson(Map<String, dynamic>.from(e.value as Map)),
        };
      }
    } catch (e) {
      debugPrint('Caché de wikidot no válida: $e');
    }
  }

  Future<void> _saveCache() async {
    try {
      await _file?.writeAsString(jsonEncode({
        'fetchedAt': fetchedAt,
        'rows': rows.map((e) => e.toJson()).toList(),
        'classes': classLists,
        'spells': {for (final e in spells.entries) e.key: e.value.toJson()},
        'options': options.toJson(),
        'items': items.map((e) => e.toJson()).toList(),
        'classPages': {for (final e in classPages.entries) e.key: e.value.toJson()},
        'subclassPages': {for (final e in subclassPages.entries) e.key: e.value.toJson()},
        'racePages': {for (final e in racePages.entries) e.key: e.value.toJson()},
        'backgroundPages': {for (final e in backgroundPages.entries) e.key: e.value.toJson()},
        'optionPages': {
          for (final e in optionPages.entries) e.key: [for (final o in e.value) o.toJson()],
        },
        'featList': [for (final o in featList) o.toJson()],
        'featPages': {for (final e in featPages.entries) e.key: e.value.toJson()},
      }));
    } catch (e) {
      debugPrint('No se pudo guardar la caché de wikidot: $e');
    }
  }

  /// Baja la lista completa de hechizos. Lanza una excepción si no hay conexión.
  Future<void> refreshList() async {
    final list = parseSpellList(await fetcher(Uri.parse('$wikidotBase/spells')));
    if (list.isEmpty) throw const FormatException('Lista vacía');
    rows = list;
    fetchedAt = DateTime.now().millisecondsSinceEpoch;
    await _saveCache();
  }

  /// Baja los nombres de clases, subclases, razas y trasfondos (portada y `/lineage`).
  /// Lanza una excepción si no hay conexión o la página cambió.
  Future<WikiOptions> refreshOptions() async {
    final front = parseFrontPage(await fetcher(Uri.parse('$wikidotBase/')));
    final races = parseLineages(await fetcher(Uri.parse('$wikidotBase/lineage')));
    if (front.classes.isEmpty && races.isEmpty) throw const FormatException('Lista vacía');
    options = WikiOptions(
      classes: front.classes,
      subclasses: front.subclasses,
      races: races,
      backgrounds: front.backgrounds,
      fetchedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCache();
    return options;
  }

  /// Baja armas, armaduras y objetos mágicos para las sugerencias de objetos.
  Future<List<WikiItem>> refreshItems() async {
    final weapons = parseWeapons(await fetcher(Uri.parse('$wikidotBase/weapons')));
    final armor = parseArmor(await fetcher(Uri.parse('$wikidotBase/armor')));
    final magic = parseMagicItems(await fetcher(Uri.parse('$wikidotBase/wondrous-items')));
    if (weapons.isEmpty && armor.isEmpty && magic.isEmpty) throw const FormatException('Lista vacía');
    items = [...weapons, ...armor, ...magic];
    await _saveCache();
    return items;
  }

  /// Slugs de la lista de una clase (se descarga la primera vez).
  Future<List<String>> classList(String cls) async {
    final cached = classLists[cls];
    if (cached != null) return cached;
    final list = parseSpellList(await fetcher(Uri.parse('$wikidotBase/spells:$cls')));
    final slugs = [for (final r in list) r.slug];
    classLists[cls] = slugs;
    await _saveCache();
    return slugs;
  }

  /// Hechizo completo (se descarga la primera vez). Con [save] en false no escribe
  /// la caché en disco (la descarga en lote la guarda cada cierto tiempo con [save]).
  Future<Spell> spell(String slug, {bool save = true}) async {
    final cached = spells[slug];
    if (cached != null) return cached;
    final s = parseSpellPage(await fetcher(Uri.parse('$wikidotBase/spell:$slug')), slug);
    if (s == null) throw const FormatException('Página no reconocida');
    spells[slug] = s;
    if (save) await _saveCache();
    return s;
  }

  /// Guarda la caché en disco.
  Future<void> saveCache() => _saveCache();

  /// Página de una clase (`warlock`), leída y guardada la primera vez.
  /// Lanza una excepción si no hay conexión o la página no es de una clase.
  Future<WikiClass> classPage(String slug) async {
    final key = slug.trim().toLowerCase();
    final cached = classPages[key];
    if (cached != null) return cached;
    final c = parseClassPage(await fetcher(Uri.parse('$wikidotBase/$key')), key);
    if (c == null) throw const FormatException('Página no reconocida');
    classPages[key] = c;
    await _saveCache();
    return c;
  }

  /// Página de una subclase (`warlock:hexblade`, el `path` de [WikiSubclassRef]).
  Future<WikiSubclass> subclassPage(String path) async {
    final key = path.trim().toLowerCase();
    final cached = subclassPages[key];
    if (cached != null) return cached;
    final s = parseSubclassPage(await fetcher(Uri.parse('$wikidotBase/$key')), key);
    if (s == null) throw const FormatException('Página no reconocida');
    subclassPages[key] = s;
    await _saveCache();
    return s;
  }

  /// Página de una raza (`elf` o el nombre de la página, "Elf"), en `/lineage:<slug>`.
  Future<WikiRace> racePage(String slugOrName) async {
    final key = slugFrom(slugOrName);
    final cached = racePages[key];
    if (cached != null) return cached;
    final r = parseRacePage(await fetcher(Uri.parse('$wikidotBase/lineage:$key')), key);
    if (r == null) throw const FormatException('Página no reconocida');
    racePages[key] = r;
    await _saveCache();
    return r;
  }

  /// Página de un trasfondo (`acolyte` o "Haunted One"), en `/background:<slug>`.
  Future<WikiBackground> backgroundPage(String slugOrName) async {
    final key = slugFrom(slugOrName);
    final cached = backgroundPages[key];
    if (cached != null) return cached;
    final b = parseBackgroundPage(await fetcher(Uri.parse('$wikidotBase/background:$key')), key);
    if (b == null) throw const FormatException('Página no reconocida');
    backgroundPages[key] = b;
    await _saveCache();
    return b;
  }

  /// Página de opciones con una sección por opción (ver `wikiOptionPages`), la primera vez desde wikidot.
  Future<List<WikiOption>> optionPage(String path) async {
    final key = path.trim().toLowerCase();
    final cached = optionPages[key];
    if (cached != null) return cached;
    final list = parseOptionPage(await fetcher(Uri.parse('$wikidotBase/$key')));
    if (list.isEmpty) throw const FormatException('Página no reconocida');
    optionPages[key] = list;
    await _saveCache();
    return list;
  }

  /// Baja la lista de dotes de la portada.
  Future<List<WikiOption>> refreshFeatList() async {
    final list = parseFeatList(await fetcher(Uri.parse('$wikidotBase/')));
    if (list.isEmpty) throw const FormatException('Lista vacía');
    featList = list;
    await _saveCache();
    return list;
  }

  /// Dote completa (`feat:alert` o "Alert"), la primera vez desde wikidot.
  Future<WikiOption> featPage(String pathOrName) async {
    final t = pathOrName.trim();
    final key = t.toLowerCase().startsWith('feat:') ? t.toLowerCase() : 'feat:${slugFrom(t)}';
    final cached = featPages[key];
    if (cached != null) return cached;
    final f = parseFeatPage(await fetcher(Uri.parse('$wikidotBase/$key')), key);
    if (f == null) throw const FormatException('Página no reconocida');
    featPages[key] = f;
    await _saveCache();
    return f;
  }

  /// Acepta un enlace de wikidot o un nombre ("Hex", "hellish rebuke") y devuelve el slug.
  static String slugFrom(String input) {
    final t = input.trim();
    final m = RegExp(r'spell:([a-z0-9-]+)', caseSensitive: false).firstMatch(t);
    if (m != null) return m.group(1)!.toLowerCase();
    return t
        .toLowerCase()
        .replaceAll(RegExp(r"['’]"), '')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }
}
