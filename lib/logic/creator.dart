import '../data/wikidot.dart';
import '../data/wikidot_class.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'rules.dart';
import 'wiki_item.dart';

/// Creador paso a paso: cada paso propone cambios sacados de wikidot y el usuario marca
/// cuáles se aplican. Nada se sobrescribe sin marcar: lo que cambiaría un valor ya escrito
/// sale desmarcado, y los rasgos u objetos que ya están en la hoja también.

/// Un cambio propuesto: un campo de la hoja (`race`, `saveProf:wis`, `score:str`...),
/// un rasgo o un objeto.
class Proposal {
  Proposal.field(this.target, this.value, {required this.label, this.before, this.checked = true})
      : trait = null,
        item = null;
  Proposal.trait(Trait this.trait, {this.checked = true})
      : target = '',
        value = null,
        before = null,
        item = null,
        label = trait.name;
  Proposal.item(Item this.item, {this.checked = true})
      : target = '',
        value = null,
        before = null,
        trait = null,
        label = item.name;

  final String target;
  final dynamic value;

  /// Valor que hay ahora en la hoja (solo si es distinto y no está vacío).
  final dynamic before;
  final Trait? trait;
  final Item? item;
  final String label;
  bool checked;

  bool get isField => trait == null && item == null;

  /// Texto largo (descripción del rasgo o del objeto).
  String get detail => trait?.description ?? item?.description ?? '';
}

final _blank = Character();

/// Vacío o con el valor de una hoja en blanco (nivel 1, velocidad 30, puntuación 10...).
bool _emptyValue(String target, dynamic v) =>
    v == null || v == '' || v == false || v == 0 || v == _blank.get(target);

/// Propuesta de campo: marcada si la hoja está vacía o ya tiene ese valor; si cambiaría
/// algo escrito, sale desmarcada y con el valor de antes.
Proposal fieldProposal(Character c, String target, dynamic value, String label) {
  final now = c.get(target);
  final overwrite = !_emptyValue(target, now) && now != value;
  return Proposal.field(target, value, label: label, before: overwrite ? now : null, checked: !overwrite);
}

/// Rasgo propuesto: desmarcado si ya hay uno con el mismo nombre.
Proposal traitProposal(Character c, String name, String text) {
  final has = c.traits.any((t) => t.name.trim().toLowerCase() == name.trim().toLowerCase());
  return Proposal.trait(Trait(id: newId(), name: name, description: text.trim()), checked: !has);
}

/// Aplica las propuestas marcadas. Cada cambio entra en el historial con [reason]
/// (en el creador va vacía: la hoja está en creación).
void applyProposals(AppState st, List<Proposal> list, {String reason = ''}) {
  for (final p in list) {
    if (!p.checked) continue;
    if (p.trait != null) {
      st.changeEntity('trait', p.trait!.id, p.trait!.toJson(), reason: reason);
    } else if (p.item != null) {
      st.changeEntity('item', p.item!.id, p.item!.toJson(), reason: reason);
    } else {
      st.change(p.target, p.value, reason: reason);
    }
  }
}

// ---------- Raza ----------

/// Nombre de una versión de raza para la lista ("High Elf · Player's Handbook").
String raceVersionLabel(WikiRaceVersion v) =>
    [if (v.subrace.isNotEmpty) v.subrace, if (v.book.isNotEmpty) v.book].join(' · ');

/// Rasgos de raza que no van como rasgo (ya son campos de la hoja o solo describen).
const _raceInfoTraits = {'ability score increase', 'age', 'alignment', 'size', 'speed'};

/// Rasgos de una versión con los de su base (una subraza no repite los de la raza).
List<WikiFeature> raceTraits(WikiRace race, WikiRaceVersion v) {
  final base = v.subrace.isEmpty ? null : race.baseOf(v);
  return [
    if (base != null) ...base.traits,
    ...v.traits,
  ];
}

/// Aumentos de atributos de una versión con los de su base.
Map<String, int> raceIncreases(WikiRace race, WikiRaceVersion v) {
  final out = <String, int>{};
  final base = v.subrace.isEmpty ? null : race.baseOf(v);
  for (final m in [if (base != null) base.abilities, v.abilities]) {
    m.forEach((k, n) => out[k] = (out[k] ?? 0) + n);
  }
  return out;
}

/// Velocidad de la versión (o la de su base si la subraza no la dice).
int raceSpeed(WikiRace race, WikiRaceVersion v) {
  if (v.speed > 0) return v.speed;
  return race.baseOf(v)?.speed ?? 0;
}

/// Raza: nombre (la subraza si la hay), velocidad y rasgos. Los aumentos de atributos
/// se suman en el paso de atributos.
List<Proposal> raceProposals(Character c, WikiRace race, WikiRaceVersion v) {
  final name = v.subrace.isNotEmpty ? v.subrace : race.name;
  final speed = raceSpeed(race, v);
  return [
    fieldProposal(c, 'race', name, 'race'),
    if (speed > 0) fieldProposal(c, 'speed', speed, 'speed'),
    for (final t in raceTraits(race, v))
      if (!_raceInfoTraits.contains(t.name.toLowerCase())) traitProposal(c, t.name, t.text),
  ];
}

// ---------- Clase ----------

/// Característica de lanzamiento de cada clase (y de las subclases que lanzan con INT).
String? castAbilityOf(String classSlug, String subclass) {
  const byClass = {
    'artificer': 'int',
    'bard': 'cha',
    'cleric': 'wis',
    'druid': 'wis',
    'paladin': 'cha',
    'ranger': 'wis',
    'sorcerer': 'cha',
    'warlock': 'cha',
    'wizard': 'int',
  };
  final s = subclass.toLowerCase();
  if (s.contains('eldritch knight') || s.contains('arcane trickster')) return 'int';
  return byClass[classSlug];
}

/// Rasgos de la clase hasta ese nivel. Las mejoras de característica no van: se eligen
/// como cartas en la Hoja.
List<WikiFeature> classFeaturesUpTo(WikiClass cls, int level) => [
      for (final f in cls.features)
        if (f.level > 0 && f.level <= level && !f.name.toLowerCase().startsWith('ability score improvement')) f,
    ];

/// Rasgos de la subclase hasta ese nivel (los que no dicen nivel también salen).
List<WikiFeature> subclassFeaturesUpTo(WikiSubclass sub, int level) => [
      for (final f in sub.features)
        if (f.level <= level) f,
    ];

/// Clase y nivel: nombre, subclase, nivel, dados de golpe, salvaciones, competencias,
/// característica de lanzamiento, huecos de trucos y conocidos, y rasgos.
List<Proposal> classProposals(Character c, WikiClass cls, int level, {WikiSubclassRef? subRef, WikiSubclass? sub}) {
  final out = <Proposal>[
    fieldProposal(c, 'className', cls.name, 'className'),
    if (subRef != null) fieldProposal(c, 'subclass', subRef.name, 'subclass'),
    fieldProposal(c, 'level', level, 'level'),
    if (cls.hitDie > 0) fieldProposal(c, 'hitDice', '${level}d${cls.hitDie}', 'hitDice'),
    for (final s in cls.saves) fieldProposal(c, 'saveProf:$s', true, 'saveProf:$s'),
  ];
  final cast = castAbilityOf(cls.slug, subRef?.name ?? '');
  // castAbility siempre tiene valor ('cha' por defecto): solo se marca si es el mismo
  // o si la hoja no tiene hechizos todavía.
  if (cast != null) {
    out.add(Proposal.field('castAbility', cast,
        label: 'castAbility',
        before: c.castAbility == cast ? null : c.castAbility,
        checked: c.castAbility == cast || c.spells.isEmpty));
  }
  final cantrips = cls.number(level, 'Cantrips Known');
  if (cantrips != null && cantrips > 0) out.add(fieldProposal(c, 'cantripSlots', cantrips, 'cantripSlots'));
  final known = cls.number(level, 'Spells Known');
  if (known != null && known > 0) out.add(fieldProposal(c, 'preparedSlots', known, 'preparedSlots'));

  final prof = [
    if (cls.armor.isNotEmpty) 'Armor: ${cls.armor}',
    if (cls.weapons.isNotEmpty) 'Weapons: ${cls.weapons}',
    if (cls.tools.isNotEmpty) 'Tools: ${cls.tools}',
  ];
  if (prof.isNotEmpty) out.add(traitProposal(c, 'Proficiencies (${cls.name})', prof.join('\n')));
  for (final f in classFeaturesUpTo(cls, level)) {
    out.add(traitProposal(c, f.name, f.text));
  }
  if (sub != null) {
    for (final f in subclassFeaturesUpTo(sub, level)) {
      out.add(traitProposal(c, f.name, f.text));
    }
  }
  return out;
}

// ---------- Atributos ----------

/// Puntuación final de cada atributo: la base más el aumento de raza si está marcado.
Map<String, int> finalScores(Map<String, int> base, Map<String, int> increases, Set<String> useIncrease) => {
      for (final k in abilityKeys) k: (base[k] ?? 10) + (useIncrease.contains(k) ? (increases[k] ?? 0) : 0),
    };

// ---------- Trasfondo ----------

/// Trasfondo: nombre, habilidades fijas, rasgos (Feature) y competencias de herramientas
/// e idiomas como rasgo. El equipo va en el paso de equipo; las habilidades a elegir, en
/// el paso de habilidades.
List<Proposal> backgroundProposals(Character c, WikiBackground b) {
  final extra = [
    if (b.tools.isNotEmpty) 'Tools: ${b.tools}',
    if (b.languages.isNotEmpty) 'Languages: ${b.languages}',
  ];
  return [
    fieldProposal(c, 'background', b.name, 'background'),
    for (final s in b.skills) fieldProposal(c, 'skillProf:$s', 1, 'skillProf:$s'),
    if (extra.isNotEmpty) traitProposal(c, 'Proficiencies (${b.name})', extra.join('\n')),
    for (final f in b.features) traitProposal(c, f.name, f.text),
  ];
}

// ---------- Equipo ----------

/// Opciones de una línea de equipo: "(a) a rapier or (b) a longsword" → [a rapier, a longsword].
/// Una línea sin (a)/(b) es una sola opción.
List<String> equipmentOptions(String line) {
  if (!RegExp(r'\([a-z]\)').hasMatch(line)) return [line.trim()];
  return [
    for (final p in line.split(RegExp(r'\([a-z]\)\s*')))
      if (_cleanOption(p).isNotEmpty) _cleanOption(p),
  ];
}

String _cleanOption(String s) =>
    s.trim().replaceAll(RegExp(r'(,\s*)?\bor\s*$'), '').replaceAll(RegExp(r'[,;]\s*$'), '').trim();

/// Partes de un texto de equipo: "A holy symbol, a prayer book, and 15 gp" → 3 partes.
List<String> equipmentParts(String text) => [
      for (final p in text.split(RegExp(r',\s*(?:and\s+)?|\s+and\s+')))
        if (p.trim().isNotEmpty) p.trim(),
    ];

/// Objeto a partir de un texto de equipo. Si el nombre coincide con un arma o armadura de
/// la lista de wikidot (ya en la caché), lleva su daño, ataque o CA.
Item itemFromText(Character c, String text) {
  final clean = text.trim();
  var qty = 1;
  final q = RegExp(r'^(two|three|four|five|ten|twenty|\d+)\s+', caseSensitive: false).firstMatch(clean);
  if (q != null) {
    const words = {'two': 2, 'three': 3, 'four': 4, 'five': 5, 'ten': 10, 'twenty': 20};
    qty = words[q.group(1)!.toLowerCase()] ?? int.tryParse(q.group(1)!) ?? 1;
  }
  final wiki = matchWikiItem(clean);
  if (wiki == null || wiki.kind == 'magic') {
    return Item(id: newId(), name: clean, kind: 'gear', quantity: qty);
  }
  final s = suggestFrom(c, wiki);
  return Item(
    id: newId(),
    name: wiki.name,
    kind: s.kind,
    quantity: qty,
    damage: s.damage,
    attackFormula: s.attack,
    acFormula: s.ac,
    description: s.description,
    notes: clean == wiki.name ? '' : clean,
  );
}

/// Arma o armadura de la caché de wikidot cuyo nombre aparece en el texto ("a light crossbow
/// and 20 bolts" → Crossbow, light no; "Light Crossbow" sí). La coincidencia más larga gana.
WikiItem? matchWikiItem(String text) {
  final t = ' ${text.toLowerCase().replaceAll(RegExp(r'[^a-z ]'), ' ')} ';
  WikiItem? best;
  for (final w in Wikidot.instance.items) {
    if (w.kind == 'magic') continue;
    final n = w.name.toLowerCase().replaceAll(RegExp(r'[^a-z ]'), ' ').trim();
    if (n.isEmpty) continue;
    // Singular o plural ("javelins", "daggers").
    if (t.contains(' $n ') || t.contains(' ${n}s ')) {
      if (best == null || w.name.length > best.name.length) best = w;
    }
  }
  return best;
}

// ---------- Puntos de golpe ----------

/// PV máximos con la media: el dado entero a nivel 1 y después la media redondeada
/// hacia arriba (d8 → 5), más el modificador de Constitución en cada nivel.
int averageHp(int hitDie, int level, int conMod) {
  if (hitDie <= 0 || level <= 0) return 0;
  final perLevel = hitDie ~/ 2 + 1;
  final hp = hitDie + conMod + (level - 1) * (perLevel + conMod);
  return hp < level ? level : hp;
}

/// PV máximos con tiradas: el dado entero a nivel 1 y los valores tirados en los demás.
int rolledHp(int hitDie, List<int> rolls, int conMod) {
  if (hitDie <= 0) return 0;
  var hp = hitDie + conMod;
  for (final r in rolls) {
    final n = r + conMod;
    hp += n < 1 ? 1 : n;
  }
  return hp;
}

/// Modificador de Constitución que usa el paso de PV (el manual de la hoja manda).
int conModOf(Character c) => abilityMod(c, 'con');
