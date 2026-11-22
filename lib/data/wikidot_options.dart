part of 'wikidot_class.dart';

/// Listas de opciones de wikidot: invocaciones, maniobras (páginas con una sección por
/// opción), metamagia y estilos de combate (viñetas dentro de un rasgo de clase) y dotes.
/// Los requisitos se leen como texto y, si se puede, como números; solo servirán de aviso.

/// Páginas de opciones conocidas (se piden con `Wikidot.optionPage`).
const wikiOptionPages = {
  'invocations': 'warlock:eldritch-invocations',
  'maneuvers': 'fighter:battle-master:maneuvers',
};

class WikiOption {
  WikiOption({
    required this.name,
    this.path = '',
    this.source = '',
    this.prerequisite = '',
    this.text = '',
    this.ua = false,
    this.minLevel = 0,
    this.prereqSpell = '',
    this.prereqPact = '',
    this.prereqAbility = const {},
    this.abilityChoices = const [],
    this.abilityAmount = 0,
  });

  final String name;

  /// Enlace de la página propia (dotes: `feat:alert`). Vacío si va dentro de otra página.
  final String path;
  final String source, prerequisite, text;
  final bool ua;

  /// Lo que se pudo leer del requisito: nivel ("9th level"), hechizo ("eldritch blast"),
  /// pacto ("Pact of the Blade" → "Blade") y atributo mínimo ("Strength 13 or higher" → `str: 13`).
  final int minLevel;
  final String prereqSpell, prereqPact;
  final Map<String, int> prereqAbility;

  /// Dotes con aumento: "Increase your Strength or Dexterity score by 1" → [str, dex], 1.
  final List<String> abilityChoices;
  final int abilityAmount;

  Map<String, dynamic> toJson() => {
        'n': name,
        if (path.isNotEmpty) 'p': path,
        if (source.isNotEmpty) 's': source,
        if (prerequisite.isNotEmpty) 'pr': prerequisite,
        if (text.isNotEmpty) 'x': text,
        if (ua) 'ua': true,
        if (minLevel > 0) 'ml': minLevel,
        if (prereqSpell.isNotEmpty) 'ps': prereqSpell,
        if (prereqPact.isNotEmpty) 'pp': prereqPact,
        if (prereqAbility.isNotEmpty) 'pa': prereqAbility,
        if (abilityChoices.isNotEmpty) 'ac': abilityChoices,
        if (abilityAmount > 0) 'aa': abilityAmount,
      };

  factory WikiOption.fromJson(Map<String, dynamic> j) => WikiOption(
        name: (j['n'] ?? '') as String,
        path: (j['p'] ?? '') as String,
        source: (j['s'] ?? '') as String,
        prerequisite: (j['pr'] ?? '') as String,
        text: (j['x'] ?? '') as String,
        ua: j['ua'] == true,
        minLevel: (j['ml'] as num?)?.toInt() ?? 0,
        prereqSpell: (j['ps'] ?? '') as String,
        prereqPact: (j['pp'] ?? '') as String,
        prereqAbility: {
          if (j['pa'] is Map)
            for (final e in (j['pa'] as Map).entries) e.key.toString(): (e.value as num).toInt(),
        },
        abilityChoices: [if (j['ac'] is List) for (final e in j['ac'] as List) e.toString()],
        abilityAmount: (j['aa'] as num?)?.toInt() ?? 0,
      );
}

// ---------- Ayudas ----------

/// Lo que se puede leer de un requisito como datos.
({int level, String spell, String pact, Map<String, int> ability}) _prereq(String text, String html) {
  final lv = RegExp(r'(\d+)(?:st|nd|rd|th) level', caseSensitive: false).firstMatch(text);
  final sp = RegExp(r'href="[^"]*/spell:[^"]*"[^>]*>(.*?)</a>', dotAll: true).firstMatch(html);
  final ability = <String, int>{};
  for (final m in RegExp('($_abilityWord) (\\d+) or higher').allMatches(text)) {
    ability[_abilityNames[m.group(1)!.toLowerCase()]!] = int.parse(m.group(2)!);
  }
  final pact = RegExp(r'Pact of the (\w+)', caseSensitive: false).firstMatch(text);
  return (
    level: lv == null ? 0 : int.parse(lv.group(1)!),
    spell: sp == null ? '' : _text(sp.group(1)!),
    pact: pact?.group(1) ?? '',
    ability: ability,
  );
}

/// Saca "Source:" / "Souce:" y "Prerequisite:" del principio de una sección.
/// Devuelve (libro, requisito, html del requisito, resto del texto).
(String, String, String, String) _sourceAndPrereq(String html) {
  var source = '', prereq = '', prereqHtml = '';
  final body = <String>[];
  final paras = RegExp(r'<p[^>]*>(.*?)</p>|<ul[^>]*>.*?</ul>|<table[^>]*>.*?</table>', dotAll: true)
      .allMatches(html)
      .map((m) => m.group(0)!)
      .toList();
  for (final p in paras) {
    var rest = <String>[];
    // Un párrafo puede llevar las dos cosas separadas por <br />.
    for (final part in p.split(RegExp(r'<br\s*/?>'))) {
      final t = _text(part);
      final l = t.toLowerCase();
      if (source.isEmpty && (l.startsWith('source:') || l.startsWith('souce:'))) {
        source = t.substring(t.indexOf(':') + 1).trim();
      } else if (prereq.isEmpty && l.startsWith('prerequisite')) {
        prereq = t.substring(t.indexOf(':') + 1).trim();
        prereqHtml = part;
      } else {
        rest.add(part);
      }
    }
    final t = htmlToText(rest.join('<br />'));
    if (t.isNotEmpty) body.add(t);
  }
  return (source, prereq, prereqHtml, body.join('\n\n'));
}

/// Viñetas "• Nombre. Texto" de un texto ya limpio. Las viñetas que siguen a una opción
/// y no parecen un nombre (frases largas) se le añaden.
List<WikiFeature> _bullets(String text) {
  final out = <WikiFeature>[];
  String? name;
  final lines = <String>[];
  void flush() {
    final n = name;
    if (n != null) {
      out.add(WikiFeature(name: n, text: lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim()));
    }
  }

  for (final line in text.split('\n')) {
    final s = line.trim();
    // "• Nombre. Texto", o "• Pact of the Blade" sola (el texto va en las viñetas de debajo).
    final m = RegExp(r'^•\s*([^.]{1,60})(?:\.\s*(.*))?$').firstMatch(s);
    if (m != null && m.group(1)!.trim().split(RegExp(r'\s+')).length <= 6) {
      flush();
      name = m.group(1)!.trim();
      lines
        ..clear()
        ..add((m.group(2) ?? '').trim());
    } else if (name != null) {
      lines.add(s);
    }
  }
  flush();
  return out;
}

// ---------- Lectores ----------

/// Página con una sección h2 por opción (invocaciones, maniobras). Las que van bajo un
/// título h1 "Unearthed Arcana" quedan marcadas.
List<WikiOption> parseOptionPage(String html) {
  final body = _body(html);
  final out = <WikiOption>[];
  final heads = RegExp(r'<h([12])[^>]*>(.*?)</h\1>', dotAll: true).allMatches(body).toList();
  var ua = false;
  for (var i = 0; i < heads.length; i++) {
    final title = _text(heads[i].group(2)!);
    if (heads[i].group(1) == '1') {
      ua = title.toLowerCase().contains('unearthed arcana');
      continue;
    }
    final end = i + 1 < heads.length ? heads[i + 1].start : body.length;
    final (source, prereq, prereqHtml, text) = _sourceAndPrereq(body.substring(heads[i].end, end));
    final p = _prereq(prereq, prereqHtml);
    out.add(WikiOption(
      name: title,
      source: source,
      prerequisite: prereq,
      text: text,
      ua: ua || source.toLowerCase().contains('unearthed arcana'),
      minLevel: p.level,
      prereqSpell: p.spell,
      prereqPact: p.pact,
      prereqAbility: p.ability,
    ));
  }
  return out;
}

/// Opciones en viñetas dentro de un rasgo de clase (Metamagic, Fighting Style, Pact Boon).
/// "Archery (PHB)" → nombre "Archery", libro "PHB". Una viñeta "Prerequisite: ..." es el
/// requisito de la opción anterior.
List<WikiOption> optionsFromFeature(WikiFeature feature) {
  final out = <WikiOption>[];
  for (final b in _bullets(feature.text)) {
    if (b.name.toLowerCase().startsWith('prerequisite') && out.isNotEmpty) {
      final prev = out.removeLast();
      final pre = b.name.substring(b.name.indexOf(':') + 1).trim();
      final p = _prereq(pre, '');
      out.add(WikiOption(
        name: prev.name,
        source: prev.source,
        text: [prev.text, b.text].where((t) => t.isNotEmpty).join('\n\n'),
        ua: prev.ua,
        prerequisite: pre,
        minLevel: p.level,
        prereqPact: p.pact,
        prereqAbility: p.ability,
      ));
      continue;
    }
    final m = RegExp(r'^(.*?)\s*\(([^)]+)\)$').firstMatch(b.name);
    out.add(WikiOption(
      name: m == null ? b.name : m.group(1)!,
      source: m == null ? '' : m.group(2)!,
      text: b.text,
      ua: m != null && m.group(2)!.toUpperCase() == 'UA',
    ));
  }
  return out;
}

/// Lista de dotes de la portada (enlaces `/feat:x`), sin texto: cada página se baja aparte.
List<WikiOption> parseFeatList(String frontHtml) {
  final out = <WikiOption>[];
  for (final m in RegExp(r'<a href="(?:https?://dnd5e\.wikidot\.com)?/(feat:[^"#]+)"[^>]*>(.*?)</a>', dotAll: true)
      .allMatches(frontHtml)) {
    final path = m.group(1)!;
    if (out.any((o) => o.path == path)) continue;
    out.add(WikiOption(name: _text(m.group(2)!), path: path, ua: RegExp(r'-ua(-|$)').hasMatch(path)));
  }
  return out;
}

/// Página de una dote (`/feat:grappler`). null si no tiene texto.
WikiOption? parseFeatPage(String html, String path) {
  final body = _body(html);
  if (body.isEmpty) return null;
  final (source, prereq, prereqHtml, text) = _sourceAndPrereq(body);
  if (text.isEmpty || text.contains('does not exist')) return null;
  var name = _pageTitle(html);
  if (name.isEmpty) name = _titleCase(path.split(':').last);
  final p = _prereq(prereq, prereqHtml);

  // "Increase your Strength, Dexterity, or Charisma score by 1".
  final inc = RegExp('Increase your ((?:$_abilityWord(?:,\\s*|,?\\s+or\\s+)?)+) score by (\\d)').firstMatch(text);
  return WikiOption(
    name: name,
    path: path,
    source: source,
    prerequisite: prereq,
    text: text,
    ua: RegExp(r'-ua(-|$)').hasMatch(path) || source.toLowerCase().contains('unearthed arcana'),
    minLevel: p.level,
    prereqSpell: p.spell,
    prereqPact: p.pact,
    prereqAbility: p.ability,
    abilityChoices: inc == null
        ? const []
        : [for (final w in RegExp(_abilityWord).allMatches(inc.group(1)!)) _abilityNames[w.group(0)!.toLowerCase()]!],
    abilityAmount: inc == null ? 0 : int.parse(inc.group(2)!),
  );
}
