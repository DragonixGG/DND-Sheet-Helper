import '../data/wikidot_class.dart';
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
int hitDieOf(Character c, WikiClass? cls) {
  if (cls != null && cls.hitDie > 0) return cls.hitDie;
  final m = RegExp(r'd\s*(\d+)').firstMatch(c.hitDice);
  return m == null ? 0 : int.parse(m.group(1)!);
}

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

/// Cambios al pasar de `c.level` a [newLevel]. [subRef]/[sub] = subclase elegida ahora o la
/// de la hoja. Sin datos de wikidot ([cls] null) solo propone el nivel y los dados de golpe.
List<Proposal> levelUpProposals(
  Character c,
  int newLevel, {
  WikiClass? cls,
  WikiSubclassRef? subRef,
  WikiSubclass? sub,
}) {
  final old = c.level;
  final out = <Proposal>[
    Proposal.field('level', newLevel, label: 'level'),
  ];
  final hd = nextHitDice(c, cls, newLevel);
  if (hd != null) {
    final expected = cls != null && cls.hitDie > 0 ? '${old}d${cls.hitDie}' : c.hitDice;
    out.add(_advance(c, 'hitDice', hd, expected));
  }
  if (cls == null) return out;

  // La subclase se elige ahora si la hoja no tiene.
  final choosing = subRef != null && c.subclass.trim().isEmpty;
  if (choosing) out.add(fieldProposal(c, 'subclass', subRef.name, 'subclass'));

  for (final col in [('Cantrips Known', 'cantripSlots'), ('Spells Known', 'preparedSlots')]) {
    final n = cls.number(newLevel, col.$1);
    if (n == null || n <= 0) continue;
    final was = cls.number(old, col.$1);
    if (c.get(col.$2) != n) out.add(_advance(c, col.$2, n, was));
  }

  // Espacios escritos a mano: se proponen los de la tabla, sin marcar. En automático se
  // recalculan solos al cambiar el nivel.
  if (!c.slotsAuto) {
    final next = slotsForClass(Character.fromJson(c.toJson())
      ..level = newLevel
      ..subclass = choosing ? subRef.name : c.subclass);
    for (final lvl in {...c.slots.keys, ...next.keys}.toList()..sort()) {
      final n = next[lvl] ?? 0;
      if ((c.slots[lvl] ?? 0) != n) {
        out.add(Proposal.field('slots:$lvl', n, label: 'slots:$lvl', before: c.slots[lvl] ?? 0, checked: false));
      }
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
