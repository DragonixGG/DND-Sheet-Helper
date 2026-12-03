import '../data/wikidot.dart';
import '../data/wikidot_class.dart';
import '../models/character.dart';

/// Tipos de elección de clase, en el orden en que se muestran.
/// `expertise` no se guarda como elección: son las habilidades con pericia de la hoja.
const choiceKinds = ['pact', 'invocation', 'metamagic', 'maneuver', 'style', 'expertise', 'asi', 'other'];

/// Nombre de la clase en wikidot (slug) a partir del de la hoja, en inglés o en español.
String classSlug(String className) {
  const es = {
    'artífice': 'artificer',
    'artifice': 'artificer',
    'bárbaro': 'barbarian',
    'barbaro': 'barbarian',
    'bardo': 'bard',
    'brujo': 'warlock',
    'clérigo': 'cleric',
    'clerigo': 'cleric',
    'druida': 'druid',
    'explorador': 'ranger',
    'guerrero': 'fighter',
    'hechicero': 'sorcerer',
    'mago': 'wizard',
    'monje': 'monk',
    'paladín': 'paladin',
    'pícaro': 'rogue',
    'picaro': 'rogue',
  };
  final k = className.trim().toLowerCase();
  return es[k] ?? Wikidot.slugFrom(k);
}

/// Páginas de wikidot de la clase y la subclase de la hoja (la principal), si ya están en la caché.
({WikiClass? cls, WikiSubclass? sub}) cachedClassData(Character c) => cachedClassDataOf(c.classes.first);

/// Páginas de wikidot de una clase del personaje (multiclase) y su subclase, si están en la caché.
({WikiClass? cls, WikiSubclass? sub}) cachedClassDataOf(ClassLevel k) {
  final wd = Wikidot.instance;
  final cls = wd.classPages[classSlug(k.name)];
  final ref = cls == null ? null : subclassRefOf(cls, k.subclass);
  return (cls: cls, sub: ref == null ? null : wd.subclassPages[ref.path]);
}

/// Cuántas elecciones tocan sumando todas las clases, cada una con su nivel de clase.
/// Solo cuentan las clases que ya están en la caché.
Map<String, int> classChoiceCounts(Character c) {
  final out = <String, int>{};
  for (final k in c.classes) {
    final d = cachedClassDataOf(k);
    if (d.cls == null) continue;
    choiceCounts(d.cls!, d.sub, k.level).forEach((kind, n) => out[kind] = (out[kind] ?? 0) + n);
  }
  return out;
}

/// Clases con nombre que aún no están en la caché de wikidot.
List<ClassLevel> classesWithoutData(Character c) => [
      for (final k in c.classes)
        if (k.name.trim().isNotEmpty && cachedClassDataOf(k).cls == null) k,
    ];

/// La clase que da un tipo de elección (la primera que lo tenga hasta nivel 20);
/// si ninguna lo tiene (o no hay datos), la principal.
ClassLevel classForKind(Character c, String kind) {
  for (final k in c.classes) {
    final d = cachedClassDataOf(k);
    if (d.cls != null && choiceCounts(d.cls!, d.sub, 20).containsKey(kind)) return k;
  }
  return c.classes.first;
}

/// La subclase de la lista de la clase que corresponde al nombre escrito en la hoja.
/// "Hexblade" encuentra "The Hexblade"; no distingue mayúsculas.
WikiSubclassRef? subclassRefOf(WikiClass cls, String subclass) {
  final k = subclass.trim().toLowerCase().replaceFirst(RegExp(r'^the '), '');
  if (k.isEmpty) return null;
  final slug = Wikidot.slugFrom(k);
  for (final s in cls.subclasses) {
    final n = s.name.toLowerCase().replaceFirst(RegExp(r'^the '), '');
    if (n == k || s.path.endsWith(':$slug') || s.path.endsWith(':the-$slug')) return s;
  }
  return null;
}

const _words = {'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6};
int? _num(String w) => _words[w.toLowerCase()] ?? int.tryParse(w);

/// Cuántas opciones da un rasgo a nivel [level], leyendo frases como
/// "You gain two of the following... You gain another one at 10th and 17th level",
/// "You learn three maneuvers... two additional maneuvers... at 7th, 10th, and 15th level"
/// o "At 6th level, you can choose two more". [from] es el nivel del rasgo.
int countFromText(String text, int from, int level) {
  if (level < from) return 0;
  final first = RegExp(r'\b(?:learn|gain|choose)\s+(one|two|three|four|five|six|\d+)\b', caseSensitive: false)
      .firstMatch(text);
  var n = first == null ? 0 : _num(first.group(1)!)!;
  final ordinals = RegExp(r'(\d+)(?:st|nd|rd|th)');
  // "another one at 10th and 17th level", "two additional maneuvers of your choice at 7th, 10th, and 15th level".
  final more = RegExp(
      r'(?:another\s+(one|two|three)?|(one|two|three|four|\d+)\s+(?:additional|more))\b[^.]*?\bat\s+((?:\d+(?:st|nd|rd|th)(?:,?\s*(?:and\s+)?)?)+)\s*levels?',
      caseSensitive: false);
  // Frase a frase: "You gain another superiority die at 7th level and one more at 15th level"
  // habla de dados, no de opciones, y no cuenta.
  for (final sentence in text.split(RegExp(r'(?<=\.)\s+'))) {
    if (RegExp(r'\bdi(?:e|ce)\b', caseSensitive: false).hasMatch(sentence)) continue;
    for (final m in more.allMatches(sentence)) {
      final k = _num(m.group(1) ?? m.group(2) ?? 'one') ?? 1;
      for (final o in ordinals.allMatches(m.group(3)!)) {
        if (int.parse(o.group(1)!) <= level) n += k;
      }
    }
  }
  // "At 6th level, you can choose two more..." / "At 10th level, you can choose another two...".
  for (final m in RegExp(r'At (\d+)(?:st|nd|rd|th) level, you can choose (?:another (\w+)|(\w+) more)',
          caseSensitive: false)
      .allMatches(text)) {
    if (int.parse(m.group(1)!) <= level) n += _num(m.group(2) ?? m.group(3)!) ?? 0;
  }
  return n;
}

WikiFeature? _feature(List<WikiFeature> list, String name) {
  final k = name.toLowerCase();
  for (final f in list) {
    if (f.name.toLowerCase().replaceAll(RegExp(r'\s*\(.*?\)'), '') == k) return f;
  }
  return null;
}

/// Cuántas elecciones de cada tipo tocan a ese nivel según la clase y la subclase de wikidot.
/// Solo aparecen los tipos que la clase tiene. Lo que no se pueda leer no sale (se añade a mano).
Map<String, int> choiceCounts(WikiClass cls, WikiSubclass? sub, int level) {
  final out = <String, int>{};
  void add(String kind, int n) {
    if (n > 0) out[kind] = (out[kind] ?? 0) + n;
  }

  // Columnas de la tabla: "Invocations Known".
  final inv = cls.number(level, 'Invocations Known');
  if (inv != null) add('invocation', inv);

  final pact = _feature(cls.features, 'Pact Boon');
  if (pact != null && pact.level > 0 && pact.level <= level) add('pact', 1);

  final style = _feature(cls.features, 'Fighting Style');
  if (style != null && style.level > 0 && style.level <= level) add('style', 1);
  final extraStyle = sub == null ? null : _feature(sub.features, 'Additional Fighting Style');
  if (extraStyle != null && extraStyle.level > 0 && extraStyle.level <= level) add('style', 1);

  final meta = _feature(cls.features, 'Metamagic');
  if (meta != null) add('metamagic', countFromText(meta.text, meta.level, level));

  if (sub != null) {
    for (final f in sub.features) {
      if (f.text.toLowerCase().contains('maneuvers of your choice')) {
        add('maneuver', countFromText(f.text, f.level, level));
      }
    }
  }

  for (final f in cls.features) {
    if (f.name.toLowerCase() == 'expertise') add('expertise', countFromText(f.text, f.level, level));
  }

  var asi = 0;
  for (var l = 1; l <= level; l++) {
    if (cls.featuresAt(l).any((f) => f.toLowerCase().startsWith('ability score improvement'))) asi++;
  }
  add('asi', asi);
  return out;
}

/// Huecos de un tipo: el número escrito a mano, el de la clase, o los usados + 1.
int choiceSlotCount(Character c, String kind, Map<String, int> auto, int used) {
  final manual = c.choiceSlots[kind] ?? 0;
  if (manual > 0) return manual > used ? manual : used;
  final n = auto[kind];
  if (n != null) return n > used ? n : used;
  return used + 1;
}

/// Avisos de requisitos no cumplidos (solo avisan: la elección se guarda igual).
/// Se compara lo que se pudo leer del requisito con la hoja.
/// [level]: nivel de la clase que da la elección (multiclase); null = el del personaje.
List<String> unmetPrereqs(Character c, WikiOption o, {int? level}) {
  final out = <String>[];
  if (o.minLevel > 0 && (level ?? c.level) < o.minLevel) out.add('level:${o.minLevel}');
  if (o.prereqPact.isNotEmpty) {
    final k = o.prereqPact.toLowerCase();
    final has = c.choices.any((ch) => ch.kind == 'pact' && ch.name.toLowerCase().contains(k)) ||
        c.traits.any((t) => '${t.name} ${t.description}'.toLowerCase().contains('pact of the $k'));
    if (!has) out.add('pact:${o.prereqPact}');
  }
  if (o.prereqSpell.isNotEmpty) {
    final k = o.prereqSpell.toLowerCase();
    if (!c.spells.any((e) => e.spell?.name.toLowerCase() == k)) out.add('spell:${o.prereqSpell}');
  }
  for (final e in o.prereqAbility.entries) {
    if ((c.scores[e.key] ?? 10) < e.value) out.add('ability:${e.key}:${e.value}');
  }
  return out;
}

/// Opción de wikidot a partir de una elección guardada (para volver a comprobar requisitos).
WikiOption optionOfChoice(ClassChoice ch) {
  final cached = ch.path.isNotEmpty ? Wikidot.instance.featPages[ch.path] : null;
  if (cached != null) return cached;
  for (final list in Wikidot.instance.optionPages.values) {
    for (final o in list) {
      if (o.name == ch.name) return o;
    }
  }
  return WikiOption(name: ch.name, prerequisite: ch.prerequisite);
}

/// Opciones de wikidot para un tipo de elección (las que ya están en la caché).
List<WikiOption> optionsForKind(String kind, WikiClass? cls) {
  final wd = Wikidot.instance;
  List<WikiOption> fromFeature(String name) {
    final f = cls == null ? null : _feature(cls.features, name);
    return f == null ? const [] : optionsFromFeature(f);
  }

  switch (kind) {
    case 'invocation':
      return wd.optionPages[wikiOptionPages['invocations']] ?? const [];
    case 'maneuver':
      return wd.optionPages[wikiOptionPages['maneuvers']] ?? const [];
    case 'metamagic':
      return fromFeature('Metamagic');
    case 'style':
      return fromFeature('Fighting Style');
    case 'pact':
      return fromFeature('Pact Boon');
    case 'asi':
      return wd.featList;
  }
  return const [];
}

/// Baja de wikidot lo que hace falta para las elecciones de la hoja: cada clase (o solo
/// [only]), su subclase, las páginas de opciones que usen y la lista de dotes.
/// Lanza una excepción si falla.
Future<void> downloadClassData(Character c, {ClassLevel? only}) async {
  final wd = Wikidot.instance;
  for (final k in only == null ? c.classes : [only]) {
    if (k.name.trim().isEmpty) continue;
    final cls = await wd.classPage(classSlug(k.name));
    final ref = subclassRefOf(cls, k.subclass);
    WikiSubclass? sub;
    if (ref != null) sub = await wd.subclassPage(ref.path);
    final counts = choiceCounts(cls, sub, 20);
    if (counts.containsKey('invocation')) await wd.optionPage(wikiOptionPages['invocations']!);
    if (counts.containsKey('maneuver')) await wd.optionPage(wikiOptionPages['maneuvers']!);
  }
  if (wd.featList.isEmpty) await wd.refreshFeatList();
}
