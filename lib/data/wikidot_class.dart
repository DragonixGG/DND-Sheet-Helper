import '../models/character.dart';
import 'wikidot.dart';

part 'wikidot_options.dart';
part 'wikidot_origin.dart';

/// Lector de las páginas de clase (`/warlock`) y subclase (`/warlock:hexblade`) de wikidot.
/// Solo lee: lo usarán el creador paso a paso y "Subir de nivel". Todo queda en inglés,
/// como en la página; nada se aplica a la hoja sin que el usuario lo marque.

/// Rasgo de clase o subclase. [level] = 0 si no se pudo saber.
class WikiFeature {
  WikiFeature({required this.name, this.level = 0, this.text = ''});
  final String name;
  final int level;
  final String text;

  Map<String, dynamic> toJson() => {'n': name, 'l': level, 'x': text};
  factory WikiFeature.fromJson(Map<String, dynamic> j) => WikiFeature(
        name: (j['n'] ?? '') as String,
        level: (j['l'] as num?)?.toInt() ?? 0,
        text: (j['x'] ?? '') as String,
      );
}

/// Subclase en la lista de la página de clase. [path] es el enlace sin la barra
/// (`warlock:hexblade`, o `multisubclass:...` en algunas de Unearthed Arcana).
class WikiSubclassRef {
  WikiSubclassRef({required this.name, required this.path, this.source = '', this.ua = false});
  final String name, path, source;

  /// Unearthed Arcana (contenido de prueba): se lee igual y se marca.
  final bool ua;

  Map<String, dynamic> toJson() => {'n': name, 'p': path, 's': source, 'ua': ua};
  factory WikiSubclassRef.fromJson(Map<String, dynamic> j) => WikiSubclassRef(
        name: (j['n'] ?? '') as String,
        path: (j['p'] ?? '') as String,
        source: (j['s'] ?? '') as String,
        ua: j['ua'] == true,
      );
}

class WikiClass {
  WikiClass({
    required this.slug,
    required this.name,
    this.hitDie = 0,
    this.saves = const [],
    this.armor = '',
    this.weapons = '',
    this.tools = '',
    this.skillCount = 0,
    this.skillOptions = const [],
    this.equipment = const [],
    this.multiclass = '',
    this.columns = const [],
    this.table = const {},
    this.features = const [],
    this.subclasses = const [],
    this.subclassLevel = 0,
    this.subclassTitle = '',
  });

  final String slug, name;

  /// Caras del dado de golpe (8 = d8). 0 si no se leyó.
  final int hitDie;

  /// Salvaciones con competencia (`wis`, `cha`...).
  final List<String> saves;
  final String armor, weapons, tools;

  /// Habilidades a elegir: cuántas y de cuáles (claves de `skillDefs`).
  /// Lista vacía con un número = cualquier habilidad ("Choose any three").
  final int skillCount;
  final List<String> skillOptions;

  /// Equipo inicial, una línea por elección ("(a) ... or (b) ...").
  final List<String> equipment;

  /// Aviso de multiclase tal como sale en la página (requisito 13 en un atributo).
  final String multiclass;

  /// Columnas de la tabla de la clase sin la de nivel ("Proficiency Bonus", "Features",
  /// "Invocations Known"...). Las que van bajo un grupo llevan el grupo delante:
  /// "Spell Slots per Spell Level: 1st".
  final List<String> columns;

  /// Tabla por nivel: nivel (1-20) -> columna -> texto de la celda ("-" incluido).
  final Map<int, Map<String, String>> table;

  final List<WikiFeature> features;
  final List<WikiSubclassRef> subclasses;

  /// Nivel en que se elige la subclase y nombre del rasgo ("Otherworldly Patron").
  final int subclassLevel;
  final String subclassTitle;

  /// Celda de la tabla. Vacío si no existe.
  String cell(int level, String column) => table[level]?[column] ?? '';

  /// Número de una celda ("+3" → 3, "2" → 2). null si es "-" o no tiene número.
  int? number(int level, String column) {
    final m = RegExp(r'-?\d+').firstMatch(cell(level, column).replaceAll('+', ''));
    return m == null ? null : int.parse(m.group(0)!);
  }

  /// Rasgos de la columna "Features" en ese nivel.
  List<String> featuresAt(int level) => _splitFeatures(cell(level, 'Features'));

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'n': name,
        'hd': hitDie,
        'sv': saves,
        'ar': armor,
        'wp': weapons,
        'tl': tools,
        'sc': skillCount,
        'so': skillOptions,
        'eq': equipment,
        'mc': multiclass,
        'cols': columns,
        'tb': {for (final e in table.entries) '${e.key}': e.value},
        'ft': [for (final f in features) f.toJson()],
        'sub': [for (final s in subclasses) s.toJson()],
        'sl': subclassLevel,
        'st': subclassTitle,
      };

  factory WikiClass.fromJson(Map<String, dynamic> j) {
    List<String> list(dynamic v) => [if (v is List) for (final e in v) e.toString()];
    return WikiClass(
      slug: (j['slug'] ?? '') as String,
      name: (j['n'] ?? '') as String,
      hitDie: (j['hd'] as num?)?.toInt() ?? 0,
      saves: list(j['sv']),
      armor: (j['ar'] ?? '') as String,
      weapons: (j['wp'] ?? '') as String,
      tools: (j['tl'] ?? '') as String,
      skillCount: (j['sc'] as num?)?.toInt() ?? 0,
      skillOptions: list(j['so']),
      equipment: list(j['eq']),
      multiclass: (j['mc'] ?? '') as String,
      columns: list(j['cols']),
      table: {
        if (j['tb'] is Map)
          for (final e in (j['tb'] as Map).entries)
            int.parse(e.key.toString()): {
              for (final c in (e.value as Map).entries) c.key.toString(): c.value.toString(),
            },
      },
      features: [
        if (j['ft'] is List)
          for (final f in j['ft'] as List) WikiFeature.fromJson(Map<String, dynamic>.from(f as Map)),
      ],
      subclasses: [
        if (j['sub'] is List)
          for (final s in j['sub'] as List) WikiSubclassRef.fromJson(Map<String, dynamic>.from(s as Map)),
      ],
      subclassLevel: (j['sl'] as num?)?.toInt() ?? 0,
      subclassTitle: (j['st'] ?? '') as String,
    );
  }
}

class WikiSubclass {
  WikiSubclass({
    required this.path,
    required this.name,
    this.source = '',
    this.expandedSpells = const {},
    this.features = const [],
  });

  final String path, name, source;

  /// Lista ampliada de hechizos: nivel del hechizo -> nombres ("Shield", "Wrathful Smite").
  final Map<int, List<String>> expandedSpells;
  final List<WikiFeature> features;

  Map<String, dynamic> toJson() => {
        'p': path,
        'n': name,
        's': source,
        'es': {for (final e in expandedSpells.entries) '${e.key}': e.value},
        'ft': [for (final f in features) f.toJson()],
      };

  factory WikiSubclass.fromJson(Map<String, dynamic> j) => WikiSubclass(
        path: (j['p'] ?? '') as String,
        name: (j['n'] ?? '') as String,
        source: (j['s'] ?? '') as String,
        expandedSpells: {
          if (j['es'] is Map)
            for (final e in (j['es'] as Map).entries)
              int.parse(e.key.toString()): [for (final s in e.value as List) s.toString()],
        },
        features: [
          if (j['ft'] is List)
            for (final f in j['ft'] as List) WikiFeature.fromJson(Map<String, dynamic>.from(f as Map)),
        ],
      );
}

// ---------- Ayudas ----------

const _abilityNames = {
  'strength': 'str',
  'dexterity': 'dex',
  'constitution': 'con',
  'intelligence': 'int',
  'wisdom': 'wis',
  'charisma': 'cha',
};

const _numberWords = {
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
};

/// "1st" / "10th" → 1 / 10. null si no es un ordinal.
int? _ordinal(String s) {
  final m = RegExp(r'^\s*(\d+)\s*(st|nd|rd|th)\b', caseSensitive: false).firstMatch(s);
  return m == null ? null : int.parse(m.group(1)!);
}

String _text(String html) => htmlToText(html).replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

/// Cuerpo de la página (desde `page-content` hasta las etiquetas del pie).
String _body(String html) {
  final start = html.indexOf('id="page-content"');
  if (start < 0) return '';
  var body = html.substring(html.indexOf('>', start) + 1);
  // El contenido acaba antes de los anuncios (vídeo flotante, scripts) y de las etiquetas del pie.
  for (final end in ['wad-dnd5e-floating-video', '<script', 'page-tags']) {
    final cut = body.indexOf(end);
    if (cut > 0) body = body.substring(0, cut);
  }
  // Quita el resto de la etiqueta cortada ("<div id=").
  final lt = body.lastIndexOf('<');
  if (lt > body.lastIndexOf('>')) body = body.substring(0, lt);
  return body;
}

String _pageTitle(String html) {
  final m = RegExp(r'<div class="page-title[^"]*">\s*<span>(.*?)</span>', dotAll: true).firstMatch(html);
  return m == null ? '' : _text(m.group(1)!);
}

/// Nombre a partir del slug ("great-old-one" → "Great Old One").
String _titleCase(String slug) => slug
    .split(RegExp(r'[-_]'))
    .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
    .join(' ');

List<String> _splitFeatures(String cell) => [
      for (final p in cell.split(','))
        if (p.trim().isNotEmpty && p.trim() != '-') p.trim(),
    ];

/// Nombre de rasgo sin "(Optional)" y en minúsculas, para comparar.
String _featKey(String s) => s.replaceAll(RegExp(r'\(.*?\)'), '').trim().toLowerCase();

/// Primer "Nth level" del texto ("Starting at 6th level", "At 1st level"). 0 si no hay.
int _levelFromText(String text) {
  final m = RegExp(r'(\d+)(?:st|nd|rd|th)[ -]level', caseSensitive: false).firstMatch(text);
  return m == null ? 0 : int.parse(m.group(1)!);
}

/// Secciones de un nivel de encabezado: (título, html hasta el siguiente encabezado de ese nivel o mayor).
List<(String, String)> _sections(String body, int level) {
  final re = RegExp(r'<h([1-6])[^>]*>(.*?)</h\1>', dotAll: true);
  final heads = re.allMatches(body).toList();
  final out = <(String, String)>[];
  for (var i = 0; i < heads.length; i++) {
    final h = int.parse(heads[i].group(1)!);
    if (h != level) continue;
    var end = body.length;
    for (var k = i + 1; k < heads.length; k++) {
      if (int.parse(heads[k].group(1)!) <= level) {
        end = heads[k].start;
        break;
      }
    }
    out.add((_text(heads[i].group(2)!), body.substring(heads[i].end, end)));
  }
  return out;
}

/// Filas de una tabla como celdas (html), marcando cuáles son de cabecera.
List<List<(bool, int, String)>> _rows(String table) => [
      for (final r in RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true).allMatches(table))
        [
          for (final c in RegExp(r'<(th|td)([^>]*)>(.*?)</\1>', dotAll: true).allMatches(r.group(1)!))
            (
              c.group(1) == 'th',
              int.tryParse(RegExp(r'colspan="(\d+)"').firstMatch(c.group(2)!)?.group(1) ?? '') ?? 1,
              c.group(3)!,
            ),
        ],
    ];

/// Valores "Label:" de un párrafo con `<strong>Label:</strong> valor<br />`.
Map<String, String> _labels(String html) {
  final out = <String, String>{};
  for (final line in htmlToText(html).split('\n')) {
    final i = line.indexOf(':');
    if (i <= 0) continue;
    out.putIfAbsent(line.substring(0, i).trim().toLowerCase(), () => line.substring(i + 1).trim());
  }
  return out;
}

/// Lee la tabla de la clase (la primera con una columna "Level" y filas 1st..20th).
({List<String> columns, Map<int, Map<String, String>> table}) _classTable(String body) {
  for (final t in RegExp(r'<table[^>]*>(.*?)</table>', dotAll: true).allMatches(body)) {
    final rows = _rows(t.group(1)!);
    final headIdx = rows.indexWhere((r) => r.isNotEmpty && r.first.$1 && _text(r.first.$3) == 'Level');
    if (headIdx < 0) continue;
    // Grupos de la fila de arriba ("The Wizard" | "Spell Slots per Spell Level").
    final groups = <String>[];
    if (headIdx > 0) {
      final top = rows[headIdx - 1];
      for (var g = 0; g < top.length; g++) {
        for (var k = 0; k < top[g].$2; k++) {
          groups.add(g == 0 ? '' : _text(top[g].$3));
        }
      }
    }
    final head = rows[headIdx];
    final names = <String>[
      for (var c = 0; c < head.length; c++)
        (c < groups.length && groups[c].isNotEmpty) ? '${groups[c]}: ${_text(head[c].$3)}' : _text(head[c].$3),
    ];
    final table = <int, Map<String, String>>{};
    for (final r in rows.skip(headIdx + 1)) {
      if (r.isEmpty || r.first.$1) continue;
      final lvl = _ordinal(_text(r.first.$3));
      if (lvl == null) continue;
      table[lvl] = {
        for (var c = 1; c < r.length && c < names.length; c++) names[c]: _text(r[c].$3),
      };
    }
    if (table.isNotEmpty) return (columns: names.skip(1).toList(), table: table);
  }
  return (columns: const [], table: const {});
}

/// Subclases de una tabla con enlaces a `/clase:x` (o `/multisubclass:x`) y su libro.
List<WikiSubclassRef> _subclassTable(String html, String slug) {
  final out = <WikiSubclassRef>[];
  for (final t in RegExp(r'<table[^>]*>(.*?)</table>', dotAll: true).allMatches(html)) {
    var ua = false;
    for (final r in _rows(t.group(1)!)) {
      if (r.isEmpty) continue;
      if (r.first.$1) {
        if (_text(r.first.$3).toLowerCase().contains('unearthed arcana')) ua = true;
        continue;
      }
      final link = RegExp(r'href="(?:https?://dnd5e\.wikidot\.com)?/((?:' + RegExp.escape(slug) + r'|multisubclass):[^"#]+)"')
          .firstMatch(r.first.$3);
      if (link == null) continue;
      final source = r.length > 1 ? _text(r[1].$3) : '';
      out.add(WikiSubclassRef(
        name: _text(r.first.$3),
        path: link.group(1)!,
        source: source,
        ua: ua || source.toLowerCase().contains('unearthed arcana'),
      ));
    }
  }
  return out;
}

/// Rasgos de una lista de secciones; el nivel sale de la tabla ([levelOf]) o del texto.
List<WikiFeature> _features(List<(String, String)> sections, int Function(String name) levelOf) => [
      for (final (name, html) in sections)
        () {
          final text = htmlToText(html);
          final fromTable = levelOf(name);
          return WikiFeature(name: name, level: fromTable > 0 ? fromTable : _levelFromText(text), text: text);
        }(),
    ];

// ---------- Lectores ----------

/// Lee una página de clase (`/warlock`). null si no parece una página de clase.
WikiClass? parseClassPage(String html, String slug) {
  final body = _body(html);
  if (body.isEmpty) return null;
  final t = _classTable(body);
  if (t.table.isEmpty) return null;

  var name = _pageTitle(html);
  if (name.isEmpty) name = _titleCase(slug);

  // Aviso de multiclase ("You must have a Charisma score of 13 or higher...").
  final mc = RegExp(r'<p>((?:(?!</p>).)*?multiclass(?:(?!</p>).)*)</p>', dotAll: true, caseSensitive: false)
      .firstMatch(body);

  // Dado de golpe, competencias y equipo (encabezados h5 antes de los rasgos).
  var hitDie = 0;
  var armor = '', weapons = '', tools = '';
  var saves = <String>[];
  var skillCount = 0;
  var skillOptions = <String>[];
  final equipment = <String>[];
  for (final (title, html) in _sections(body, 5)) {
    final l = _labels(html);
    switch (title.toLowerCase()) {
      case 'hit points':
        final m = RegExp(r'd(\d+)').firstMatch(l['hit dice'] ?? '');
        if (m != null) hitDie = int.parse(m.group(1)!);
      case 'proficiencies':
        armor = l['armor'] ?? '';
        weapons = l['weapons'] ?? '';
        tools = l['tools'] ?? '';
        saves = [
          for (final s in (l['saving throws'] ?? '').split(RegExp(r',|\band\b')))
            if (_abilityNames[s.trim().toLowerCase()] != null) _abilityNames[s.trim().toLowerCase()]!,
        ];
        final sk = l['skills'] ?? '';
        final cm = RegExp(r'choose (\w+)', caseSensitive: false).firstMatch(sk);
        if (cm != null) {
          final w = cm.group(1)!.toLowerCase();
          skillCount = _numberWords[w] ?? int.tryParse(w) ?? 0;
          if (w == 'any') {
            final am = RegExp(r'any (\w+)', caseSensitive: false).firstMatch(sk);
            skillCount = _numberWords[am?.group(1)?.toLowerCase()] ?? 0;
          }
        }
        final from = RegExp(r'\bfrom\b(.*)$', caseSensitive: false).firstMatch(sk);
        if (from != null) {
          for (final p in from.group(1)!.split(RegExp(r',|\band\b|\bor\b'))) {
            final key = p.trim().toLowerCase().replaceAll(RegExp(r'[^a-z ]'), '').replaceAll(' ', '_');
            if (skillDefs.any((d) => d.key == key)) skillOptions.add(key);
          }
        }
      case 'equipment':
        for (final li in RegExp(r'<li[^>]*>(.*?)</li>', dotAll: true).allMatches(html)) {
          final s = _text(li.group(1)!);
          if (s.isNotEmpty) equipment.add(s);
        }
    }
  }

  // Rasgos: secciones h3. El nivel sale de la columna "Features" de la tabla.
  int levelOf(String feature) {
    final k = _featKey(feature);
    for (var lvl = 1; lvl <= 20; lvl++) {
      final cell = t.table[lvl]?['Features'] ?? '';
      if (_splitFeatures(cell).any((f) => _featKey(f) == k)) return lvl;
    }
    return 0;
  }

  final sections = _sections(body, 3);
  final features = _features(sections, levelOf);

  // Subclases: la sección que tiene la tabla de enlaces a `/clase:x`.
  var subclasses = <WikiSubclassRef>[];
  var subLevel = 0;
  var subTitle = '';
  for (final (title, html) in sections) {
    final list = _subclassTable(html, slug);
    if (list.isEmpty) continue;
    subclasses = list;
    subTitle = title;
    subLevel = features.firstWhere((f) => f.name == title).level;
    break;
  }

  return WikiClass(
    slug: slug,
    name: name,
    hitDie: hitDie,
    saves: saves,
    armor: armor,
    weapons: weapons,
    tools: tools,
    skillCount: skillCount,
    skillOptions: skillOptions,
    equipment: equipment,
    multiclass: mc == null ? '' : _text(mc.group(1)!),
    columns: t.columns,
    table: t.table,
    features: features,
    subclasses: subclasses,
    subclassLevel: subLevel,
    subclassTitle: subTitle,
  );
}

/// Lee una página de subclase (`/warlock:hexblade`). null si no tiene rasgos.
WikiSubclass? parseSubclassPage(String html, String path) {
  final body = _body(html);
  if (body.isEmpty) return null;
  final sections = _sections(body, 3);
  if (sections.isEmpty) return null;

  var name = _pageTitle(html);
  if (name.isEmpty) name = _titleCase(path.split(':').last);
  // El título suele ser "Warlock: Hexblade": solo el nombre de la subclase.
  if (name.contains(':')) name = name.substring(name.indexOf(':') + 1).trim();

  final src = RegExp(r'<p>\s*Source:\s*(.*?)</p>', dotAll: true).firstMatch(body);

  // Lista ampliada: tabla con filas "1st | hechizos".
  final expanded = <int, List<String>>{};
  for (final (title, html) in sections) {
    if (!title.toLowerCase().contains('spell')) continue;
    for (final t in RegExp(r'<table[^>]*>(.*?)</table>', dotAll: true).allMatches(html)) {
      for (final r in _rows(t.group(1)!)) {
        if (r.length < 2 || r.first.$1) continue;
        final lvl = _ordinal(_text(r.first.$3));
        if (lvl == null) continue;
        final names = [
          for (final s in _text(r[1].$3).split(','))
            if (s.trim().isNotEmpty) s.trim(),
        ];
        expanded.putIfAbsent(lvl, () => []).addAll(names);
      }
    }
  }

  return WikiSubclass(
    path: path,
    name: name,
    source: src == null ? '' : _text(src.group(1)!),
    expandedSpells: expanded,
    features: _features(sections, (_) => 0),
  );
}
