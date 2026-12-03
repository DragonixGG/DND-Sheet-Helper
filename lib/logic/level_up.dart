import '../data/wikidot_class.dart';
import '../i18n/l10n.dart';
import '../models/character.dart';
import 'choices.dart';
import 'creator.dart';
import 'rules.dart';

/// "Subir de nivel": propone con casillas lo que cambia al pasar de un nivel al siguiente
/// (como el creador). Lo que avanza solo con el nivel (nivel, dados de golpe, huecos de la
/// tabla) va marcado si la hoja tenía el valor esperado; si estaba escrito a mano, sin marcar.

/// Rasgos de la clase que se ganan justo en ese nivel (sin las mejoras de característica,
/// que se eligen como cartas).
List<WikiFeature> classFeaturesAt(WikiClass cls, int level) => [
      for (final f in cls.features)
        if (f.level == level && !f.name.toLowerCase().startsWith('ability score improvement')) f,
    ];

/// Rasgos de la subclase de ese nivel. Si la subclase se elige ahora ([choosing]), también
/// los de niveles anteriores (y los que no dicen nivel).
List<WikiFeature> subclassFeaturesAt(WikiSubclass sub, int level, {bool choosing = false}) => [
      for (final f in sub.features)
        if (choosing ? f.level <= level : f.level == level) f,
    ];

/// Dados de golpe del nuevo nivel: "5d8" → "6d8". Con la clase de wikidot, `nivel`d`dado`.
/// null si no se puede saber.
String? nextHitDice(Character c, WikiClass? cls, int newLevel) {
  if (cls != null && cls.hitDie > 0) return '${newLevel}d${cls.hitDie}';
  final m = RegExp(r'^\s*(\d+)\s*d\s*(\d+)\s*$').firstMatch(c.hitDice);
  if (m == null) return null;
  return '${int.parse(m.group(1)!) + 1}d${m.group(2)}';
}

/// Caras del dado de golpe: de la clase o de la hoja ("5d8" → 8). 0 si no se sabe.
/// Con multiclase la hoja mezcla dados: sin la clase de wikidot no se sabe ([fromSheet] false).
int hitDieOf(Character c, WikiClass? cls, {bool fromSheet = true}) {
  if (cls != null && cls.hitDie > 0) return cls.hitDie;
  if (!fromSheet) return 0;
  final m = RegExp(r'd\s*(\d+)').firstMatch(c.hitDice);
  return m == null ? 0 : int.parse(m.group(1)!);
}

/// Suma un dado de golpe de [die] caras a los de la hoja (multiclase):
/// "5d8 + 2d10" con d10 → "5d8 + 3d10"; con d6 → "5d8 + 2d10 + 1d6". Vacío → "1d6".
/// null si lo escrito no se entiende (se deja a mano).
String? bumpHitDice(String current, int die) {
  if (die <= 0) return null;
  final text = current.trim();
  if (text.isEmpty) return '1d$die';
  final parts = text.split('+').map((e) => e.trim()).toList();
  final re = RegExp(r'^(\d+)\s*d\s*(\d+)$', caseSensitive: false);
  if (parts.any((p) => re.firstMatch(p) == null)) return null;
  var found = false;
  final out = [
    for (final p in parts)
      () {
        final m = re.firstMatch(p)!;
        if (int.parse(m.group(2)!) != die || found) return '${m.group(1)}d${m.group(2)}';
        found = true;
        return '${int.parse(m.group(1)!) + 1}d$die';
      }(),
  ];
  if (!found) out.add('1d$die');
  return out.join(' + ');
}

/// Competencias que da una clase al entrar en ella por multiclase (SRD), en inglés como los
/// datos de wikidot. Vacío si no da ninguna o no se conoce la clase.
const multiclassProficiencies = {
  'artificer': "Light armor, medium armor, shields, thieves' tools, tinker's tools",
  'barbarian': 'Shields, simple weapons, martial weapons',
  'bard': 'Light armor, one skill of your choice, one musical instrument of your choice',
  'cleric': 'Light armor, medium armor, shields',
  'druid': 'Light armor, medium armor, shields (druids will not wear armor or use shields made of metal)',
  'fighter': 'Light armor, medium armor, shields, simple weapons, martial weapons',
  'monk': 'Simple weapons, shortswords',
  'paladin': 'Light armor, medium armor, shields, simple weapons, martial weapons',
  'ranger': "Light armor, medium armor, shields, simple weapons, martial weapons, one skill from the class's skill list",
  'rogue': "Light armor, one skill from the class's skill list, thieves' tools",
  'warlock': 'Light armor, simple weapons',
};

/// PV que se ganan en un nivel: la media del dado (d8 → 5) o la tirada, más la Constitución.
/// Como mínimo 1.
int hpGain(int hitDie, int conMod, {int? roll}) {
  if (hitDie <= 0) return 0;
  final n = (roll ?? hitDie ~/ 2 + 1) + conMod;
  return n < 1 ? 1 : n;
}

/// Elecciones de clase que se ganan al subir: tipo → cuántas más.
Map<String, int> newChoices(WikiClass cls, WikiSubclass? sub, int oldLevel, int newLevel) {
  final before = choiceCounts(cls, sub, oldLevel);
  final after = choiceCounts(cls, sub, newLevel);
  return {
    for (final e in after.entries)
      if (e.value > (before[e.key] ?? 0)) e.key: e.value - (before[e.key] ?? 0),
  };
}

/// Propuesta de algo que avanza con el nivel: marcada si la hoja tenía el valor esperado
/// del nivel anterior (o nada); si tenía otro, escrito a mano, sale sin marcar.
Proposal _advance(Character c, String target, dynamic value, dynamic expectedOld) {
  final now = c.get(target);
  final manual = now != null && now != 0 && now != '' && now != expectedOld && now != value;
  return Proposal.field(target, value, label: target, before: manual ? now : null, checked: !manual);
}

/// Cambios al subir [target] (una clase de la hoja, o una clase nueva con [isNew]: nivel 1)
/// hasta [newLevel] (nivel de esa clase; con una sola clase es el del personaje).
/// [subRef]/[sub] = subclase elegida ahora o la de la hoja. Sin datos de wikidot ([cls] null)
/// solo propone el nivel y los dados de golpe. La clase nueva la añade quien aplica, antes
/// de las propuestas (que ya usan su id).
List<Proposal> levelUpProposals(
  Character c,
  int newLevel, {
  WikiClass? cls,
  WikiSubclassRef? subRef,
  WikiSubclass? sub,
  ClassLevel? target,
  bool isNew = false,
}) {
  final k = target ?? c.classes.first;
  final single = !isNew && c.classes.length == 1;
  final old = isNew ? 0 : k.level;
  String field(String name) => single ? name : 'cls:${k.id}:$name';
  final out = <Proposal>[
    if (!isNew) Proposal.field(field('level'), newLevel, label: 'level'),
  ];
  if (single) {
    final hd = nextHitDice(c, cls, newLevel);
    if (hd != null) {
      final expected = cls != null && cls.hitDie > 0 ? '${old}d${cls.hitDie}' : c.hitDice;
      out.add(_advance(c, 'hitDice', hd, expected));
    }
  } else {
    // Multiclase: un dado más de esta clase en la lista ("5d8 + 2d10").
    final hd = bumpHitDice(c.hitDice, cls?.hitDie ?? 0);
    if (hd != null) out.add(_advance(c, 'hitDice', hd, c.hitDice));
  }
  if (isNew) {
    final profs = multiclassProficiencies[classSlug(k.name)] ?? '';
    if (profs.isNotEmpty) {
      out.add(traitProposal(c, '${L.t('lu_mc_profs')} (${cls?.name ?? k.name})', profs));
    }
  }
  if (cls == null) return out;

  // La subclase se elige ahora si la hoja no tiene.
  final choosing = subRef != null && k.subclass.trim().isEmpty;
  if (choosing) out.add(fieldProposal(c, field('subclass'), subRef.name, 'subclass'));

  for (final col in [('Cantrips Known', 'cantripSlots'), ('Spells Known', 'preparedSlots')]) {
    final n = cls.number(newLevel, col.$1);
    if (n == null || n <= 0) continue;
    final was = cls.number(old, col.$1);
    if (single) {
      if (c.get(col.$2) != n) out.add(_advance(c, col.$2, n, was));
    } else {
      // Multiclase: los huecos son de todas las clases; se suma lo que gana esta.
      final now = c.get(col.$2) as int;
      final gain = n - (was ?? 0);
      if (now > 0 && gain > 0) out.add(Proposal.field(col.$2, now + gain, label: col.$2, before: now));
    }
  }

  // Espacios escritos a mano: se proponen los de la tabla, sin marcar. En automático se
  // recalculan solos al cambiar el nivel.
  if (!c.slotsAuto) {
    final copy = Character.fromJson(c.toJson());
    final ck = isNew ? (ClassLevel.fromJson(k.toJson())..level = newLevel) : copy.classById(k.id)!;
    if (isNew) copy.classes.add(ck);
    ck
      ..level = newLevel
      ..subclass = choosing ? subRef.name : ck.subclass;
    final next = slotsForClass(copy);
    for (final lvl in {...c.slots.keys, ...next.keys}.toList()..sort()) {
      final n = next[lvl] ?? 0;
      if ((c.slots[lvl] ?? 0) != n) {
        out.add(Proposal.field('slots:$lvl', n, label: 'slots:$lvl', before: c.slots[lvl] ?? 0, checked: false));
      }
    }
    final (pactCount, pactLevel) = pactSlotsFor(copy);
    if (pactCount != c.pactSlots) {
      out.add(Proposal.field('pactSlots', pactCount, label: 'pactSlots', before: c.pactSlots, checked: false));
    }
    if (pactLevel != c.pactLevel) {
      out.add(Proposal.field('pactLevel', pactLevel, label: 'pactLevel', before: c.pactLevel, checked: false));
    }
  }

  for (final f in classFeaturesAt(cls, newLevel)) {
    out.add(traitProposal(c, f.name, f.text));
  }
  if (sub != null) {
    for (final f in subclassFeaturesAt(sub, newLevel, choosing: choosing)) {
      out.add(traitProposal(c, f.name, f.text));
    }
  }
  return out;
}

/// Bonificador de competencia antes y después (null en "después" si está escrito a mano).
(int, int?) profChange(Character c, int newLevel) {
  final now = profBonus(c);
  if (c.overrides.containsKey('pb')) return (now, null);
  final lvl = newLevel < 1 ? 1 : newLevel;
  return (now, 2 + (lvl - 1) ~/ 4);
}
