import '../models/character.dart';
import '../models/spell.dart';

int scoreMod(int score) => ((score - 10) / 2).floor();

/// Modificador de atributo: el manual (si existe) manda sobre el calculado.
int abilityMod(Character c, String k) =>
    c.overrides['mod:$k'] ?? scoreMod(c.scores[k] ?? 10);

int profBonus(Character c) {
  final lvl = c.level < 1 ? 1 : c.level;
  return c.overrides['pb'] ?? (2 + (lvl - 1) ~/ 4);
}

int saveBonus(Character c, String k) =>
    c.overrides['save:$k'] ?? abilityMod(c, k) + (c.saveProf.contains(k) ? profBonus(c) : 0);

int skillBonus(Character c, SkillDef s) {
  final manual = c.overrides['skill:${s.key}'];
  if (manual != null) return manual;
  final prof = c.skillProf[s.key] ?? 0;
  return abilityMod(c, s.ability) + (prof > 0 ? profBonus(c) * prof : halfProfBonus(c, s.ability));
}

/// Aprendiz de todo (Bardo 2+): media competencia (abajo) en pruebas sin competencia.
/// Con multiclase cuenta el nivel de Bardo, no el del personaje.
bool jackOfAllTrades(Character c) {
  final manual = c.halfProf['jack'];
  if (manual != null) return manual;
  return c.classes.any((k) {
    final cls = k.name.trim().toLowerCase();
    return (cls == 'bard' || cls == 'bardo') && k.level >= 2;
  });
}

/// Atleta notable (Campeón 7+): media competencia (arriba) en pruebas de FUE, DES y CON sin competencia.
bool remarkableAthlete(Character c) {
  final manual = c.halfProf['athlete'];
  if (manual != null) return manual;
  return c.classes.any((k) {
    final sub = k.subclass.trim().toLowerCase();
    return (sub.contains('champion') || sub.contains('campeón') || sub.contains('campeon')) && k.level >= 7;
  });
}

/// Lo que suman Aprendiz de todo o Atleta notable a una prueba de [ability] sin competencia
/// (habilidades, pruebas de atributo e iniciativa). Si se dan los dos, cuenta el mayor.
int halfProfBonus(Character c, String ability) {
  final pb = profBonus(c);
  var best = 0;
  if (jackOfAllTrades(c)) best = pb ~/ 2;
  if (remarkableAthlete(c) && const {'str', 'dex', 'con'}.contains(ability)) {
    final up = (pb + 1) ~/ 2;
    if (up > best) best = up;
  }
  return best;
}

/// Prueba de atributo (sin habilidad): modificador + Aprendiz de todo o Atleta notable.
int checkBonus(Character c, String ability) => abilityMod(c, ability) + halfProfBonus(c, ability);

/// Clase con la que se lanza un hechizo: la de id [clsId] si existe; si no, la primera
/// clase lanzadora (o la principal si ninguna lo es).
ClassLevel spellClassOf(Character c, [String clsId = '']) {
  if (clsId.isNotEmpty) {
    final k = c.classById(clsId);
    if (k != null) return k;
  }
  for (final k in c.classes) {
    if (casterKind(k.name, k.subclass).isNotEmpty) return k;
  }
  return c.classes.first;
}

/// Clases del personaje que lanzan hechizos (incluido el Brujo).
List<ClassLevel> spellcastingClasses(Character c) =>
    [for (final k in c.classes) if (casterKind(k.name, k.subclass).isNotEmpty) k];

/// Clave del valor manual de ataque o CD de una clase: la principal usa la de siempre
/// (`spellAtk`, `spellDc`); las demás llevan su id (`spellAtk:<id>`).
String spellOverrideKey(Character c, ClassLevel k, String base) =>
    identical(k, c.classes.first) ? base : '$base:${k.id}';

/// Ataque de hechizo = competencia + característica de lanzamiento (o valor manual).
/// [clsId]: clase del hechizo (multiclase); vacío = la primera clase lanzadora.
int spellAttackBonus(Character c, [String clsId = '']) {
  final k = spellClassOf(c, clsId);
  return c.overrides[spellOverrideKey(c, k, 'spellAtk')] ?? profBonus(c) + abilityMod(c, k.castAbility);
}

/// CD de salvación de hechizo = 8 + competencia + característica (o valor manual).
int spellSaveDc(Character c, [String clsId = '']) {
  final k = spellClassOf(c, clsId);
  return c.overrides[spellOverrideKey(c, k, 'spellDc')] ?? 8 + profBonus(c) + abilityMod(c, k.castAbility);
}

/// Espacios de pacto del Brujo (cantidad, nivel) según el nivel de clase.
(int, int) warlockPactSlots(int level) {
  final l = level.clamp(1, 20);
  final count = l == 1 ? 1 : (l < 11 ? 2 : (l < 17 ? 3 : 4));
  final slotLevel = l < 3 ? 1 : (l < 5 ? 2 : (l < 7 ? 3 : (l < 9 ? 4 : 5)));
  return (count, slotLevel);
}

/// Tabla de espacios de un lanzador completo (SRD 5.1) por nivel de lanzador 1-20.
const _fullCasterSlots = [
  [2],
  [3],
  [4, 2],
  [4, 3],
  [4, 3, 2],
  [4, 3, 3],
  [4, 3, 3, 1],
  [4, 3, 3, 2],
  [4, 3, 3, 3, 1],
  [4, 3, 3, 3, 2],
  [4, 3, 3, 3, 2, 1],
  [4, 3, 3, 3, 2, 1],
  [4, 3, 3, 3, 2, 1, 1],
  [4, 3, 3, 3, 2, 1, 1],
  [4, 3, 3, 3, 2, 1, 1, 1],
  [4, 3, 3, 3, 2, 1, 1, 1],
  [4, 3, 3, 3, 2, 1, 1, 1, 1],
  [4, 3, 3, 3, 3, 1, 1, 1, 1],
  [4, 3, 3, 3, 3, 2, 1, 1, 1],
  [4, 3, 3, 3, 3, 2, 2, 1, 1],
];

const _fullCasters = {
  'bard', 'bardo', 'cleric', 'clérigo', 'clerigo', 'druid', 'druida', //
  'sorcerer', 'hechicero', 'wizard', 'mago',
};
const _halfCasters = {'paladin', 'paladín', 'ranger', 'explorador'};
const _thirdCasterSubclasses = [
  'eldritch knight', 'arcane trickster', 'caballero arcano', 'caballero sobrenatural', //
  'embaucador arcano', 'bribón arcano', 'bribon arcano',
];

/// Tipo de lanzador de una clase: `full`, `half` (Paladín, Explorador), `artificer`,
/// `third` (Caballero arcano, Embaucador arcano), `pact` (Brujo) o vacío (no lanza).
/// Acepta los nombres en inglés o en español.
String casterKind(String className, String subclass) {
  final cls = className.trim().toLowerCase();
  final sub = subclass.trim().toLowerCase();
  if (cls == 'warlock' || cls == 'brujo') return 'pact';
  if (_fullCasters.contains(cls)) return 'full';
  if (cls == 'artificer' || cls == 'artífice' || cls == 'artifice') return 'artificer';
  if (_halfCasters.contains(cls)) return 'half';
  if (_thirdCasterSubclasses.any(sub.contains)) return 'third';
  return '';
}

/// Nivel de lanzador de una sola clase con sus propias reglas (sin multiclase).
int _singleCasterLevel(String kind, int lvl) => switch (kind) {
      'full' => lvl,
      'artificer' => (lvl + 1) ~/ 2, // mitad redondeando arriba, desde nivel 1
      'half' => lvl < 2 ? 0 : (lvl + 1) ~/ 2,
      'third' => lvl < 3 ? 0 : (lvl + 2) ~/ 3,
      _ => 0,
    };

/// Lo que suma una clase al nivel de lanzador combinado de la multiclase (SRD):
/// completos todo, Artífice la mitad hacia arriba, Paladín y Explorador la mitad hacia
/// abajo, Caballero arcano y Embaucador arcano un tercio hacia abajo.
int _multiCasterLevel(String kind, int lvl) => switch (kind) {
      'full' => lvl,
      'artificer' => (lvl + 1) ~/ 2,
      'half' => lvl ~/ 2,
      'third' => lvl ~/ 3,
      _ => 0,
    };

Map<int, int> _slotRow(int casterLevel) {
  if (casterLevel <= 0) return {};
  final row = _fullCasterSlots[casterLevel.clamp(1, 20) - 1];
  return {for (var i = 0; i < row.length; i++) i + 1: row[i]};
}

/// Espacios de hechizo según las clases, subclases y niveles. Con una sola clase lanzadora
/// se usa su tabla; con varias, el nivel de lanzador combinado de la multiclase.
/// El Brujo sin otra clase lanzadora tiene aquí sus espacios de pacto (como siempre);
/// con otra, van aparte (ver [pactSlotsFor]). Clase desconocida = sin espacios.
Map<int, int> slotsForClass(Character c) {
  final casters = [
    for (final k in c.classes)
      if (const {'full', 'artificer', 'half', 'third'}.contains(casterKind(k.name, k.subclass))) k,
  ];
  if (casters.isEmpty) {
    final warlock = _warlockLevel(c);
    if (warlock <= 0) return {};
    final (count, slotLevel) = warlockPactSlots(warlock);
    return {slotLevel: count};
  }
  if (casters.length == 1) {
    final k = casters.first;
    return _slotRow(_singleCasterLevel(casterKind(k.name, k.subclass), k.level.clamp(1, 20)));
  }
  var total = 0;
  for (final k in casters) {
    total += _multiCasterLevel(casterKind(k.name, k.subclass), k.level);
  }
  return _slotRow(total);
}

int _warlockLevel(Character c) => c.classes
    .where((k) => casterKind(k.name, k.subclass) == 'pact')
    .fold(0, (s, k) => s + k.level);

/// Espacios de pacto aparte (cantidad, nivel): solo con multiclase de Brujo y otra clase
/// que tenga espacios. (0, 0) si no hay.
(int, int) pactSlotsFor(Character c) {
  final warlock = _warlockLevel(c);
  if (warlock <= 0) return (0, 0);
  final others = c.classes.any(
      (k) => const {'full', 'artificer', 'half', 'third'}.contains(casterKind(k.name, k.subclass)));
  return others ? warlockPactSlots(warlock) : (0, 0);
}

/// Escalón de los trucos según el nivel del personaje: 1 (niv. 1-4), 2 (5-10), 3 (11-16), 4 (17+).
int cantripTier(Character c) {
  final l = c.level;
  return 1 + (l >= 5 ? 1 : 0) + (l >= 11 ? 1 : 0) + (l >= 17 ? 1 : 0);
}

/// Trucos que en vez de más dados lanzan más rayos (Eldritch Blast): un ataque por rayo.
bool isBeamSpell(Spell s) =>
    s.level == 0 && (s.id.endsWith('eldritch-blast') || s.higher.toLowerCase().contains('beam'));

/// El hechizo pide una tirada de ataque de hechizo.
bool isAttackSpell(Spell s) => s.desc.toLowerCase().contains('spell attack');

/// Cuántos ataques/rayos hace el hechizo al nivel actual.
int beamCount(Character c, Spell s) => isBeamSpell(s) ? cantripTier(c) : 1;

/// Daño de una tirada al nivel actual: en los trucos normales se multiplica el
/// número de dados del primer término (Fire Bolt 1d10 → 2d10 a nivel 5).
/// Los rayos (Eldritch Blast) tiran el daño base una vez por rayo.
String scaledDamage(Character c, Spell s) {
  if (s.level != 0 || isBeamSpell(s)) return s.damage;
  return _scaleDice(s.damage, cantripTier(c));
}

String _scaleDice(String formula, int tier) {
  if (tier == 1) return formula;
  return formula.replaceFirstMapped(
    RegExp(r'(\d*)d(\d+)', caseSensitive: false),
    (m) => '${(int.tryParse(m.group(1)!) ?? 1) * tier}d${m.group(2)}',
  );
}

// ---------------------------------------------------------------------------
// Lanzar con un espacio superior ("At Higher Levels")
// ---------------------------------------------------------------------------

/// Niveles de espacio con los que el personaje puede lanzar el hechizo (los que
/// tiene en la hoja, del nivel del hechizo hacia arriba). Trucos: [0].
/// Si no tiene ninguno apuntado, el propio nivel del hechizo.
List<int> castSlotOptions(Character c, Spell s) {
  if (s.level == 0) return const [0];
  final opts = {
    for (final e in c.slots.entries)
      if (e.value > 0 && e.key >= s.level) e.key,
    if (c.pactSlots > 0 && c.pactLevel >= s.level) c.pactLevel,
  }.toList()
    ..sort();
  return opts.isEmpty ? [s.level] : opts;
}

/// Espacio por defecto: el más bajo que sirva (el Brujo solo tiene los de pacto).
int defaultCastSlot(Character c, Spell s) => castSlotOptions(c, s).first;

const _numberWords = {
  'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5,
  'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10,
};

/// Qué gana un hechizo al lanzarlo con un espacio de nivel [slot], leído del texto
/// "At Higher Levels". Sirve para cualquier hechizo, sin casos especiales:
/// - "the damage increases by 2d4 for each slot level above 2nd" → dados extra.
/// - "for every two slot levels above" → un aumento cada dos niveles.
/// - "one additional ray / one more dart for each slot level above" → más proyectiles.
/// - Otros efectos (objetivos, duración, curación...) → solo la nota con el texto.
class Upcast {
  const Upcast({
    this.slot = 0,
    this.steps = 0,
    this.damage = '',
    this.extraDice = '',
    this.count = 1,
    this.extraCount = 0,
    this.extraTargets = 0,
    this.projectiles = 0,
    this.others = const [],
    this.note = '',
  });

  /// Otros daños del hechizo, ya escalados (Ice Knife: el frío de la explosión).
  final List<OtherDamage> others;

  /// Total de proyectiles al lanzarlo así (Magic Missile con espacio 3: 5 dardos).
  final int projectiles;

  /// Nivel del espacio usado y cuántos "pasos" por encima de la base.
  final int slot, steps;

  /// Daño ya escalado (vacío si el hechizo no tiene daño).
  final String damage;

  /// Dados que se añaden (ej. "2d4"), vacío si el aumento no es de daño.
  final String extraDice;

  /// Proyectiles/ataques (Scorching Ray, Magic Missile); 1 si no aplica.
  final int count;

  /// Proyectiles de más (Scorching Ray +1 rayo) y objetivos de más (Bless +1 criatura).
  final int extraCount, extraTargets;

  /// Frase del texto que describe la mejora (vacía si no hay mejora a este espacio).
  final String note;

  bool get improved => steps > 0;
}

/// Un daño escrito en el texto: dados y tipos ("2d6", {cold}).
class DamagePart {
  DamagePart(this.dice, this.types);
  final String dice;
  final Set<String> types;
}

/// Daño aparte del principal: dados del texto, dados al espacio usado y lo que añade el espacio.
class OtherDamage {
  const OtherDamage({required this.base, required this.dice, required this.types, this.extraDice = ''});
  final String base, dice, extraDice;
  final Set<String> types;
}

const damageTypes = [
  'acid', 'bludgeoning', 'cold', 'fire', 'force', 'lightning', 'necrotic',
  'piercing', 'poison', 'psychic', 'radiant', 'slashing', 'thunder',
];

/// Daños distintos que nombra el texto de un hechizo con nivel, en orden: "1d10 piercing
/// damage ... 2d6 cold damage". Los que usan los mismos dados se juntan (un solo botón vale
/// para todos), salvo que se hagan a la vez ("4d6 fire damage and 4d6 radiant damage").
/// Con un solo daño (o en los trucos, que escalan de otra forma) devuelve una lista vacía.
List<DamagePart> damageParts(Spell s) {
  if (s.level == 0) return const [];
  final desc = s.desc.replaceAllMapped(RegExp(r'(\d)dl0'), (m) => '${m.group(1)}d10');
  final cut = desc.toLowerCase().indexOf('at higher levels');
  final text = cut < 0 ? desc : desc.substring(0, cut);
  final re = RegExp('(\\d+d\\d+(?:\\s*\\+\\s*\\d+\\b(?!d))?)\\s+(${damageTypes.join('|')})\\b(?:\\s+damage)?',
      caseSensitive: false);
  final parts = <DamagePart>[];
  var end = -1;
  for (final m in re.allMatches(text)) {
    final before = text.substring(end < 0 ? 0 : end, m.start).toLowerCase();
    final together = end >= 0 && RegExp(r'^\s*(?:,\s*)?(?:and|plus|as well as)\s+(?:another\s+)?$').hasMatch(before);
    end = m.end;
    // "instead takes 2d12" es el daño alternativo (ver altDamage).
    if (RegExp(r'instead takes\s+$').hasMatch(before)) continue;
    final dice = m.group(1)!.toLowerCase().replaceAll(RegExp(r'\s*\+\s*'), ' + ');
    final type = m.group(2)!.toLowerCase();
    final same = parts.where((p) => p.dice == dice);
    if (same.isEmpty || (together && !same.any((p) => p.types.contains(type)))) {
      parts.add(DamagePart(dice, {type}));
    } else {
      same.first.types.add(type);
    }
  }
  return parts.length < 2 ? const [] : parts;
}

/// Posición del daño principal (`Spell.damage`) entre las partes. Si se escribió otro a mano,
/// ese sustituye al primero.
int mainDamageIndex(Spell s, List<DamagePart> parts) {
  final i = parts.indexWhere((p) => p.dice == s.damage.trim().toLowerCase());
  return i < 0 ? 0 : i;
}

/// Dados que añade cada paso de espacio superior a cada parte, según el texto:
/// - "the cold damage increases by 1d6" → solo la parte de ese tipo.
/// - "the initial damage increases by 2d4" → solo la primera.
/// - "increases by 2d6, and ... increases by 1d6" → una para cada parte, en orden.
/// - "the damage increases by 1d4" → todas.
List<(int, String)?> _partIncreases(String higher, List<DamagePart> parts) {
  final out = List<(int, String)?>.filled(parts.length, null);
  final incs = RegExp(r'(?:increases? by|extra|additional)\s+(\d+)d(\d+)', caseSensitive: false)
      .allMatches(higher)
      .toList();
  var from = 0;
  for (var k = 0; k < incs.length; k++) {
    final m = incs[k];
    final clause = higher.substring(from, m.start).toLowerCase();
    from = m.end;
    final inc = (int.parse(m.group(1)!), m.group(2)!);
    final named = [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].types.any((t) => RegExp('\\b$t\\b').hasMatch(clause))) i,
    ];
    if (named.isNotEmpty) {
      // "the fire damage or the radiant damage (your choice)": se aplica a la primera.
      for (final i in clause.contains(' or ') && clause.contains('choice') ? named.take(1) : named) {
        out[i] = inc;
      }
    } else if (incs.length > 1) {
      if (k < parts.length) out[k] = inc;
    } else if (clause.contains('initial') && !clause.contains('both')) {
      out[0] = inc;
    } else {
      out.fillRange(0, parts.length, inc);
    }
  }
  return out;
}

Upcast upcastSpell(Spell s, int slot) {
  final up = _upcastMain(s, slot);
  final parts = s.damage.isEmpty ? const <DamagePart>[] : damageParts(s);
  if (parts.isEmpty) return up;
  final main = mainDamageIndex(s, parts);
  // Solo hay dados que repartir si el texto dice que el espacio superior los añade.
  final incs = up.extraDice.isEmpty
      ? List<(int, String)?>.filled(parts.length, null)
      : _partIncreases(_higherText(s), parts);
  String extra(int i) => incs[i] == null ? '' : '${incs[i]!.$1 * up.steps}d${incs[i]!.$2}';
  String scaled(int i, String base) =>
      incs[i] == null ? base : _addDice(base, incs[i]!.$1 * up.steps, incs[i]!.$2);
  return Upcast(
    slot: up.slot,
    steps: up.steps,
    damage: up.extraDice.isEmpty ? up.damage : scaled(main, s.damage),
    extraDice: extra(main),
    count: up.count,
    extraCount: up.extraCount,
    extraTargets: up.extraTargets,
    projectiles: up.projectiles,
    others: [
      for (var i = 0; i < parts.length; i++)
        if (i != main)
          OtherDamage(
              base: parts[i].dice, dice: scaled(i, parts[i].dice), types: parts[i].types, extraDice: extra(i)),
    ],
    note: up.note,
  );
}

/// Texto "At Higher Levels" con las erratas frecuentes arregladas ("1dl0").
String _higherText(Spell s) => (s.higher.isNotEmpty ? s.higher : _higherFromDesc(s.desc))
    .replaceAllMapped(RegExp(r'(\d)dl0'), (m) => '${m.group(1)}d10');

/// Aumento del daño principal y de los proyectiles (sin repartir entre varios daños).
Upcast _upcastMain(Spell s, int slot) {
  if (s.level == 0 || slot <= s.level) {
    return Upcast(slot: slot, damage: s.damage, count: _baseCount(s));
  }
  final h = _higherText(s);
  if (h.isEmpty) return Upcast(slot: slot, damage: s.damage, count: _baseCount(s));
  final lower = h.toLowerCase();

  // Nivel desde el que se cuenta: "above 2nd", "beyond the fifth"... (por defecto, el del hechizo).
  var base = s.level;
  final above = RegExp(r'(?:above|beyond)\s+(?:the\s+)?(\d+|first|second|third|fourth|fifth|sixth|seventh|eighth)',
          caseSensitive: false)
      .firstMatch(h);
  if (above != null) {
    const ord = {
      'first': 1, 'second': 2, 'third': 3, 'fourth': 4,
      'fifth': 5, 'sixth': 6, 'seventh': 7, 'eighth': 8,
    };
    final g = above.group(1)!.toLowerCase();
    base = int.tryParse(g) ?? ord[g] ?? base;
  }
  var steps = slot - base;
  if (steps <= 0) return Upcast(slot: slot, damage: s.damage, count: _baseCount(s));
  if (lower.contains('every two slot levels') || lower.contains('every two levels')) {
    steps = steps ~/ 2;
  }
  final note = _tidy(h.replaceFirst(RegExp(r'^\s*at higher levels\.?\s*', caseSensitive: false), ''));
  if (steps <= 0) return Upcast(slot: slot, damage: s.damage, count: _baseCount(s));

  // Más proyectiles: "one additional ray", "one more dart", "one additional bolt/beam".
  final proj = RegExp(r'\b(?:one|1)\s+(?:additional|more)\s+(ray|dart|beam|bolt|missile)',
          caseSensitive: false)
      .firstMatch(h);
  if (proj != null) {
    final baseCount = _baseCount(s);
    final count = baseCount + steps;
    var dmg = s.damage;
    // Si el daño apuntado es el total de todos los proyectiles (Magic Missile "3d4 + 3"),
    // se recalcula para el nuevo número; si es por proyectil (Scorching Ray 2d6), se deja.
    final m = RegExp(r'^(\d+)d(\d+)\s*\+\s*(\d+)$').firstMatch(dmg.trim());
    if (m != null && int.parse(m.group(1)!) == baseCount && int.parse(m.group(3)!) == baseCount) {
      dmg = '${count}d${m.group(2)} + $count';
    }
    return Upcast(
        slot: slot,
        steps: steps,
        damage: dmg,
        count: isAttackSpell(s) ? count : 1,
        extraCount: steps,
        projectiles: count,
        note: note);
  }

  // Más objetivos: "you can target one additional creature for each slot level above 1st".
  final targets = RegExp(
          r'\b(one|two|three|four|\d+)\s+additional\s+(?:willing\s+)?(creature|target|humanoid|beast|undead)s?\b',
          caseSensitive: false)
      .firstMatch(h);
  if (targets != null && !RegExp(r'\d+d\d+').hasMatch(h)) {
    final g = targets.group(1)!.toLowerCase();
    final per = int.tryParse(g) ?? _numberWords[g] ?? 1;
    return Upcast(
        slot: slot,
        steps: steps,
        damage: s.damage,
        count: _baseCount(s),
        extraTargets: per * steps,
        note: note);
  }

  // Dados extra de daño o curación: "increases by 2d4", "an extra 1d6", "additional 1d8".
  final dice = RegExp(r'(?:increases? by|extra|additional)\s+(\d+)d(\d+)', caseSensitive: false)
      .firstMatch(h);
  if (dice != null) {
    final n = int.parse(dice.group(1)!) * steps;
    final sides = dice.group(2)!;
    final extra = '${n}d$sides';
    return Upcast(
      slot: slot,
      steps: steps,
      damage: s.damage.isEmpty ? '' : _addDice(s.damage, n, sides),
      extraDice: extra,
      count: _baseCount(s),
      note: note,
    );
  }
  return Upcast(slot: slot, steps: steps, damage: s.damage, count: _baseCount(s), note: note);
}

/// Aplica el mismo aumento de dados a otra fórmula del hechizo (daño alternativo).
String upcastFormula(String formula, Upcast u) {
  final m = RegExp(r'^(\d+)d(\d+)$').firstMatch(u.extraDice);
  if (formula.isEmpty || m == null) return formula;
  return _addDice(formula, int.parse(m.group(1)!), m.group(2)!);
}

/// Suma n dados de [sides] caras: si el primer término usa el mismo dado se juntan
/// (4d4 + 2d4 → 6d4); si no, se añaden al final (8d6 + 1d8).
String _addDice(String formula, int n, String sides) {
  final first = RegExp(r'(\d*)d(\d+)', caseSensitive: false).firstMatch(formula);
  if (first != null && first.group(2) == sides) {
    final total = (int.tryParse(first.group(1)!) ?? 1) + n;
    return formula.replaceRange(first.start, first.end, '${total}d$sides');
  }
  return '$formula + ${n}d$sides';
}

/// Proyectiles de base del texto ("three rays", "three glowing darts"); 1 si no hay.
int _baseCount(Spell s) {
  final m = RegExp(r'\b(one|two|three|four|five|six|seven|eight|nine|ten|\d+)\s+(?:\w+\s+)?(rays|darts|beams|bolts|missiles)\b',
          caseSensitive: false)
      .firstMatch(s.desc);
  if (m == null) return 1;
  final g = m.group(1)!.toLowerCase();
  return int.tryParse(g) ?? _numberWords[g] ?? 1;
}

/// Algunos textos traen "At Higher Levels" dentro de la descripción.
String _higherFromDesc(String desc) {
  final i = desc.toLowerCase().indexOf('at higher levels');
  return i < 0 ? '' : desc.substring(i);
}

const _abilityNames = {
  'strength': 'str',
  'dexterity': 'dex',
  'constitution': 'con',
  'intelligence': 'int',
  'wisdom': 'wis',
  'charisma': 'cha',
};

/// Salvación que pide el hechizo al objetivo ('wis', 'dex'...), o '' si no pide ninguna.
/// Los hechizos de ataque no cuentan aunque mencionen alguna salvación.
String spellSaveAbility(Spell s) {
  if (isAttackSpell(s)) return '';
  final m = RegExp(r'\b(strength|dexterity|constitution|intelligence|wisdom|charisma) saving throw',
          caseSensitive: false)
      .firstMatch(s.desc);
  return m == null ? '' : _abilityNames[m.group(1)!.toLowerCase()]!;
}

/// Daño alternativo escrito en el texto ("...it instead takes 1d12"), escalado al nivel.
/// Ej. Toll the Dead: 1d8, o 1d12 si el objetivo ya está herido.
String altDamage(Character c, Spell s) {
  final m = RegExp(r'instead takes (\d+d\d+)', caseSensitive: false).firstMatch(s.desc);
  if (m == null) return '';
  final base = m.group(1)!;
  if (base == s.damage) return '';
  return s.level == 0 ? _scaleDice(base, cantripTier(c)) : base;
}

/// Qué cambia en un truco al nivel actual, sacado del texto "At Higher Levels"
/// (ej. "two beams at 5th level" o "At 5th level, the melee attack deals an extra 1d8...").
/// Vacío si no es un truco o el personaje aún no llega al nivel 5.
String cantripLevelNote(Character c, Spell s) {
  if (s.level != 0) return '';
  return cantripNoteIn(s.higher.isNotEmpty ? s.higher : s.desc, c.level);
}

/// Igual que [cantripLevelNote] pero sobre un texto dado. Con [es] busca "nivel 5"
/// en un texto en español (traducciones de fábrica del SRD).
String cantripNoteIn(String text, int level, {bool es = false}) {
  final l = level;
  final t = l >= 17 ? 17 : (l >= 11 ? 11 : (l >= 5 ? 5 : 0));
  if (t == 0 || text.isEmpty) return '';
  final mark = es
      ? RegExp('\\bnivel $t\\b', caseSensitive: false)
      : RegExp('\\b${t}th level', caseSensitive: false);
  final anyLevel = es
      ? RegExp(r'\bnivel \d+\b', caseSensitive: false)
      : RegExp(r'\b\d+th level', caseSensitive: false);
  final sentences = text.split(RegExp(r'(?<=\.)\s+'));
  for (final sentence in sentences) {
    if (!mark.hasMatch(sentence)) continue;
    // Si la frase habla de varios niveles, nos quedamos con el trozo de este nivel.
    final levels = anyLevel.allMatches(sentence).length;
    if (levels > 1) {
      for (final part in sentence.split(RegExp(r':\s*|,\s*(?:and\s+|y\s+)?|\s+and\s+|\s+y\s+'))) {
        if (mark.hasMatch(part)) return _tidy(part);
      }
    }
    return _tidy(sentence);
  }
  return '';
}

String _tidy(String s) {
  var t = s.trim();
  if (t.endsWith('.')) t = t.substring(0, t.length - 1);
  return t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);
}

/// Trucos y hechizos conocidos del Brujo (PHB 2014) según el nivel.
(int, int) warlockKnown(int level) {
  const spells = [2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14, 14, 15, 15];
  final l = level.clamp(1, 20);
  final cantrips = l < 4 ? 2 : (l < 10 ? 3 : 4);
  return (cantrips, spells[l - 1]);
}

/// Iniciativa: manual > DES + Aprendiz de todo o Atleta notable (es una prueba de DES).
int initiative(Character c) => c.overrides['init'] ?? checkBonus(c, 'dex');

int passivePerception(Character c) {
  final perception = skillDefs.firstWhere((s) => s.key == 'perception');
  return c.overrides['passive'] ?? 10 + skillBonus(c, perception);
}

/// CA: valor manual > fórmula de CA del personaje > armaduras del equipo > 10 + DES.
int armorClass(Character c) =>
    c.overrides['ac'] ??
    evalFormula(c, c.acFormula) ??
    armorFromItems(c) ??
    10 + abilityMod(c, 'dex');

/// CA según las armaduras y escudos del equipo que tengan fórmula de CA.
/// Un valor de 10 o más es una armadura (cuenta la mejor); uno menor es un extra
/// que se suma (escudo +2, anillo +1...). Sin armadura: 10 + DES + extras. null si no hay ninguna.
int? armorFromItems(Character c) {
  int? base;
  var bonus = 0;
  var any = false;
  for (final i in c.items) {
    if (i.kind != 'armor' || i.acFormula.trim().isEmpty) continue;
    final v = evalFormula(c, i.acFormula);
    if (v == null) continue;
    any = true;
    if (v >= 10) {
      if (base == null || v > base) base = v;
    } else {
      bonus += v;
    }
  }
  if (!any) return null;
  return (base ?? 10 + abilityMod(c, 'dex')) + bonus;
}

int attackBonus(Character c, Item i) => evalFormula(c, i.attackFormula) ?? 0;

const _tokenAliases = {
  'STR': 'str',
  'FUE': 'str',
  'DEX': 'dex',
  'DES': 'dex',
  'CON': 'con',
  'INT': 'int',
  'WIS': 'wis',
  'SAB': 'wis',
  'CHA': 'cha',
  'CAR': 'cha',
};

int? _tokenValue(Character c, String tok) {
  final ab = _tokenAliases[tok];
  if (ab != null) return abilityMod(c, ab);
  if (tok == 'PROF' || tok == 'PB' || tok == 'COMP') return profBonus(c);
  return null;
}

const _tokenPattern = 'STR|FUE|DEX|DES|CON|INT|WIS|SAB|CHA|CAR|PROF|PB|COMP';

/// Valor de un nombre con tope opcional: "DEX MAX 2" = el modificador de Destreza, como mucho 2.
int? _cappedValue(Character c, String tok, String? max) {
  final v = _tokenValue(c, tok);
  if (v == null) return null;
  final cap = max == null ? null : int.tryParse(max);
  return cap != null && v > cap ? cap : v;
}

/// Evalúa sumas y restas de números y nombres (STR, DEX, ..., PROF), con tope opcional
/// ("14 + DEX MAX 2"). null si no es válida.
int? evalFormula(Character c, String formula) {
  final s = formula.toUpperCase().replaceAll(' ', '');
  if (s.isEmpty) return null;
  final re = RegExp('([+-]?)(?:($_tokenPattern)(?:MAX(-?\\d+))?|(\\d+))');
  var total = 0;
  var pos = 0;
  for (final m in re.allMatches(s)) {
    if (m.start != pos) return null;
    pos = m.end;
    final sign = m.group(1) == '-' ? -1 : 1;
    final v = m.group(4) != null ? int.parse(m.group(4)!) : _cappedValue(c, m.group(2)!, m.group(3));
    if (v == null) return null;
    total += sign * v;
  }
  if (pos != s.length) return null;
  return total;
}

/// Sustituye STR, DEX, ..., PROF (y su tope "MAX n") por su valor dentro de una fórmula de dados.
String expandTokens(Character c, String formula) {
  final re = RegExp('\\b($_tokenPattern)(?:\\s*MAX\\s*(-?\\d+))?\\b', caseSensitive: false);
  final out = formula.replaceAllMapped(re, (m) {
    final v = _cappedValue(c, m.group(1)!.toUpperCase(), m.group(2));
    return v == null ? m.group(0)! : '$v';
  });
  return out.replaceAll('+-', '-').replaceAll('--', '+');
}
