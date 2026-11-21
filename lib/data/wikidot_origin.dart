part of 'wikidot_class.dart';

/// Lector de las páginas de raza (`/lineage:elf`) y trasfondo (`/background:acolyte`).
/// Igual que clase y subclase: solo lee, en inglés; nada se aplica sin que el usuario lo marque.

/// Una versión de una raza: la base de un libro ("Player's Handbook") o una subraza
/// ("High Elf"). La subraza no repite los rasgos de la base: el creador los juntará.
class WikiRaceVersion {
  WikiRaceVersion({
    required this.book,
    this.subrace = '',
    this.ua = false,
    this.abilityText = '',
    this.abilities = const {},
    this.size = '',
    this.speed = 0,
    this.traits = const [],
  });

  /// Libro (título h1 de la página) y subraza (h2; vacío = la base de ese libro).
  final String book, subrace;
  final bool ua;

  /// Texto del aumento de atributos tal cual y lo que se pudo leer como números
  /// (`str: 2, cha: 1`). Si es a elegir ("one other Ability Score of your choice"),
  /// solo queda la parte fija; el texto sigue ahí para el usuario.
  final String abilityText;
  final Map<String, int> abilities;

  /// "Medium", "Small"... y velocidad a pie en pies (0 = no se leyó).
  final String size;
  final int speed;

  /// Rasgos (Darkvision, Draconic Ancestry con su tabla...). Incluye también Age, Size, etc.
  final List<WikiFeature> traits;

  Map<String, dynamic> toJson() => {
        'b': book,
        'sr': subrace,
        'ua': ua,
        'at': abilityText,
        'ab': abilities,
        'sz': size,
        'sp': speed,
        'tr': [for (final t in traits) t.toJson()],
      };

  factory WikiRaceVersion.fromJson(Map<String, dynamic> j) => WikiRaceVersion(
        book: (j['b'] ?? '') as String,
        subrace: (j['sr'] ?? '') as String,
        ua: j['ua'] == true,
        abilityText: (j['at'] ?? '') as String,
        abilities: {
          if (j['ab'] is Map)
            for (final e in (j['ab'] as Map).entries) e.key.toString(): (e.value as num).toInt(),
        },
        size: (j['sz'] ?? '') as String,
        speed: (j['sp'] as num?)?.toInt() ?? 0,
        traits: [
          if (j['tr'] is List)
            for (final t in j['tr'] as List) WikiFeature.fromJson(Map<String, dynamic>.from(t as Map)),
        ],
      );
}

class WikiRace {
  WikiRace({required this.slug, required this.name, this.versions = const []});
  final String slug, name;
  final List<WikiRaceVersion> versions;

  /// La base del libro de una versión (para juntar los rasgos de una subraza).
  WikiRaceVersion? baseOf(WikiRaceVersion v) {
    for (final b in versions) {
      if (b.book == v.book && b.subrace.isEmpty) return b;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'n': name,
        'v': [for (final v in versions) v.toJson()],
      };

  factory WikiRace.fromJson(Map<String, dynamic> j) => WikiRace(
        slug: (j['slug'] ?? '') as String,
        name: (j['n'] ?? '') as String,
        versions: [
          if (j['v'] is List)
            for (final v in j['v'] as List) WikiRaceVersion.fromJson(Map<String, dynamic>.from(v as Map)),
        ],
      );
}

class WikiBackground {
  WikiBackground({
    required this.slug,
    required this.name,
    this.source = '',
    this.skillsText = '',
    this.skills = const [],
    this.skillCount = 0,
    this.skillOptions = const [],
    this.tools = '',
    this.languages = '',
    this.equipment = '',
    this.features = const [],
  });

  final String slug, name, source;

  /// Línea "Skill Proficiencies" tal cual; las fijas (`insight`, `religion`) o, si es
  /// a elegir, cuántas y de cuáles.
  final String skillsText;
  final List<String> skills;
  final int skillCount;
  final List<String> skillOptions;

  final String tools, languages, equipment;

  /// Rasgos de la sección "Features" (Shelter of the Faithful...).
  final List<WikiFeature> features;

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'n': name,
        's': source,
        'skt': skillsText,
        'sk': skills,
        'sc': skillCount,
        'so': skillOptions,
        'tl': tools,
        'lg': languages,
        'eq': equipment,
        'ft': [for (final f in features) f.toJson()],
      };

  factory WikiBackground.fromJson(Map<String, dynamic> j) {
    List<String> list(dynamic v) => [if (v is List) for (final e in v) e.toString()];
    return WikiBackground(
      slug: (j['slug'] ?? '') as String,
      name: (j['n'] ?? '') as String,
      source: (j['s'] ?? '') as String,
      skillsText: (j['skt'] ?? '') as String,
      skills: list(j['sk']),
      skillCount: (j['sc'] as num?)?.toInt() ?? 0,
      skillOptions: list(j['so']),
      tools: (j['tl'] ?? '') as String,
      languages: (j['lg'] ?? '') as String,
      equipment: (j['eq'] ?? '') as String,
      features: [
        if (j['ft'] is List)
          for (final f in j['ft'] as List) WikiFeature.fromJson(Map<String, dynamic>.from(f as Map)),
      ],
    );
  }
}

// ---------- Ayudas ----------

const _abilityWord = r'(?:Strength|Dexterity|Constitution|Intelligence|Wisdom|Charisma)';

/// Aumentos fijos de un texto "Ability Score Increase".
Map<String, int> abilityIncreases(String text) {
  final out = <String, int>{};
  if (RegExp(r'ability scores each increase by (\d)', caseSensitive: false).firstMatch(text) case final m?) {
    for (final a in abilityKeys) {
      out[a] = int.parse(m.group(1)!);
    }
    return out;
  }
  final re = RegExp('((?:$_abilityWord(?:,\\s*|\\s+and\\s+|,\\s*and\\s+)?)+)\\s+scores?\\s+(?:each\\s+)?increases?\\s+by\\s+(\\d)');
  for (final m in re.allMatches(text)) {
    for (final w in RegExp(_abilityWord).allMatches(m.group(1)!)) {
      out[_abilityNames[w.group(0)!.toLowerCase()]!] = int.parse(m.group(2)!);
    }
  }
  return out;
}

/// Clave de habilidad a partir del nombre ("Sleight of Hand" → `sleight_of_hand`). null si no es una.
String? _skillKey(String name) {
  final key = name.trim().toLowerCase().replaceAll(RegExp(r'[^a-z ]'), '').trim().replaceAll(' ', '_');
  return skillDefs.any((d) => d.key == key) ? key : null;
}

/// "Choose two of A, B, or C" / "Choose two from ..." → (2, [a, b, c]). null si no es a elegir.
(int, List<String>)? _skillChoice(String text) {
  final cm = RegExp(r'choose (\w+)', caseSensitive: false).firstMatch(text);
  if (cm == null) return null;
  final w = cm.group(1)!.toLowerCase();
  var count = _numberWords[w] ?? int.tryParse(w) ?? 0;
  if (w == 'any') {
    count = _numberWords[RegExp(r'any (\w+)', caseSensitive: false).firstMatch(text)?.group(1)?.toLowerCase()] ?? 0;
  }
  final opts = <String>[];
  final from = RegExp(r'\b(?:from|of)\b(.*)$', caseSensitive: false).firstMatch(text);
  if (from != null) {
    for (final p in from.group(1)!.split(RegExp(r',|\band\b|\bor\b'))) {
      final k = _skillKey(p);
      if (k != null && !opts.contains(k)) opts.add(k);
    }
  }
  return (count, opts);
}

/// Rasgos de una lista con viñetas "• Nombre. Texto". Los párrafos y tablas que siguen
/// a un rasgo se le añaden (la tabla de colores de dracónido va con Draconic Ancestry).
/// Lo que va antes del primer rasgo (la introducción) no se guarda.
List<WikiFeature> _bulletTraits(String html) => _bullets(htmlToText(html));

WikiRaceVersion _raceVersion(String book, String subrace, String html, bool ua) {
  final traits = _bulletTraits(html);
  String find(String n) =>
      traits.firstWhere((t) => t.name.toLowerCase() == n, orElse: () => WikiFeature(name: '')).text;
  final asi = find('ability score increase');
  final sizeM = RegExp(r'Your size is (\w+)', caseSensitive: false).firstMatch(find('size'));
  final speedText = find('speed');
  final speedM = RegExp(r'(\d+) feet').firstMatch(
      speedText.isNotEmpty ? speedText : traits.map((t) => t.text).firstWhere(
            (t) => t.contains('walking speed'),
            orElse: () => '',
          ));
  return WikiRaceVersion(
    book: book,
    subrace: subrace,
    ua: ua,
    abilityText: asi,
    abilities: abilityIncreases(asi),
    size: sizeM?.group(1) ?? '',
    speed: speedM == null ? 0 : int.parse(speedM.group(1)!),
    traits: traits,
  );
}

/// Quita los cuadros emergentes de wikidot ("vestments<span>Value:0 Weight:0</span>").
String _noHover(String html) =>
    html.replaceAllMapped(RegExp(r'<span class="hover">(.*?)<span>.*?</span></span>', dotAll: true), (m) => m.group(1)!);

// ---------- Lectores ----------

/// Lee una página de raza (`/lineage:elf`). Cada libro (h1) es una versión base y cada
/// subraza (h2) otra. Las páginas sin libros (una sola versión) también valen.
WikiRace? parseRacePage(String html, String slug) {
  final body = _body(html);
  if (body.isEmpty) return null;
  var name = _pageTitle(html);
  if (name.isEmpty) name = _titleCase(slug.split(':').last);

  final versions = <WikiRaceVersion>[];
  final books = _sections(body, 1);
  if (books.isEmpty) {
    final v = _raceVersion('', '', body, false);
    if (v.traits.isNotEmpty) versions.add(v);
  }
  for (final (book, html) in books) {
    final ua = book.toLowerCase().contains('unearthed arcana');
    // La base: lo que va antes de la primera subraza.
    final h2 = RegExp(r'<h2[^>]*>').firstMatch(html);
    final base = _raceVersion(book, '', h2 == null ? html : html.substring(0, h2.start), ua);
    if (base.traits.isNotEmpty) versions.add(base);
    for (final (sub, shtml) in _sections(html, 2)) {
      final v = _raceVersion(book, sub, shtml, ua);
      if (v.traits.isNotEmpty) versions.add(v);
    }
  }
  if (versions.isEmpty) return null;
  return WikiRace(slug: slug, name: name, versions: versions);
}

/// Lee una página de trasfondo (`/background:acolyte`). null si no tiene competencias.
WikiBackground? parseBackgroundPage(String html, String slug) {
  final body = _body(html);
  if (body.isEmpty) return null;
  final l = _labels(_noHover(body));
  final skillsText = l['skill proficiencies'] ?? '';
  if (skillsText.isEmpty) return null;

  var name = _pageTitle(html);
  if (name.isEmpty) name = _titleCase(slug.split(':').last);
  if (name.contains(':')) name = name.substring(name.indexOf(':') + 1).trim();

  final choice = _skillChoice(skillsText);
  final fixed = choice != null
      ? <String>[]
      : [
          for (final p in skillsText.split(RegExp(r',|\band\b')))
            if (_skillKey(p) != null) _skillKey(p)!,
        ];

  // Rasgos: los h2 de la sección "Features".
  final features = <WikiFeature>[];
  for (final (title, html) in _sections(body, 1)) {
    if (title.toLowerCase() != 'features') continue;
    for (final (fname, fhtml) in _sections(html, 2)) {
      features.add(WikiFeature(name: fname, text: htmlToText(fhtml)));
    }
  }

  final src = RegExp(r'<p>\s*Source:\s*(.*?)</p>', dotAll: true).firstMatch(body);
  return WikiBackground(
    slug: slug,
    name: name,
    source: src == null ? '' : _text(src.group(1)!),
    skillsText: skillsText,
    skills: fixed,
    skillCount: choice?.$1 ?? fixed.length,
    skillOptions: choice?.$2 ?? const [],
    tools: l['tool proficiencies'] ?? '',
    languages: l['languages'] ?? '',
    equipment: _text(RegExp(r'<strong>Equipment:</strong>(.*?)</p>', dotAll: true)
            .firstMatch(_noHover(body))
            ?.group(1) ??
        ''),
    features: features,
  );
}
