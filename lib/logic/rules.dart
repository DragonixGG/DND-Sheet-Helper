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

int skillBonus(Character c, SkillDef s) =>
    c.overrides['skill:${s.key}'] ??
    abilityMod(c, s.ability) + profBonus(c) * (c.skillProf[s.key] ?? 0);

/// Ataque de hechizo = competencia + característica de lanzamiento (o valor manual).
int spellAttackBonus(Character c) =>
    c.overrides['spellAtk'] ?? profBonus(c) + abilityMod(c, c.castAbility);

/// CD de salvación de hechizo = 8 + competencia + característica (o valor manual).
int spellSaveDc(Character c) =>
    c.overrides['spellDc'] ?? 8 + profBonus(c) + abilityMod(c, c.castAbility);

/// Espacios de pacto del Brujo (cantidad, nivel) según el nivel de clase.
(int, int) warlockPactSlots(int level) {
  final l = level.clamp(1, 20);
  final count = l == 1 ? 1 : (l < 11 ? 2 : (l < 17 ? 3 : 4));
  final slotLevel = l < 3 ? 1 : (l < 5 ? 2 : (l < 7 ? 3 : (l < 9 ? 4 : 5)));
  return (count, slotLevel);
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
  final l = c.level;
  final t = l >= 17 ? 17 : (l >= 11 ? 11 : (l >= 5 ? 5 : 0));
  if (t == 0) return '';
  final text = s.higher.isNotEmpty ? s.higher : s.desc;
  final mark = RegExp('\\b${t}th level', caseSensitive: false);
  final sentences = text.split(RegExp(r'(?<=\.)\s+'));
  for (final sentence in sentences) {
    if (!mark.hasMatch(sentence)) continue;
    // Si la frase habla de varios niveles, nos quedamos con el trozo de este nivel.
    final levels = RegExp(r'\b\d+th level', caseSensitive: false).allMatches(sentence).length;
    if (levels > 1) {
      for (final part in sentence.split(RegExp(r':\s*|,\s*(?:and\s+)?|\s+and\s+'))) {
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

int initiative(Character c) => c.overrides['init'] ?? abilityMod(c, 'dex');

int passivePerception(Character c) {
  final perception = skillDefs.firstWhere((s) => s.key == 'perception');
  return c.overrides['passive'] ?? 10 + skillBonus(c, perception);
}

int armorClass(Character c) =>
    c.overrides['ac'] ?? evalFormula(c, c.acFormula) ?? 10 + abilityMod(c, 'dex');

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

/// Evalúa sumas y restas de números y nombres (STR, DEX, ..., PROF). null si no es válida.
int? evalFormula(Character c, String formula) {
  final s = formula.toUpperCase().replaceAll(' ', '');
  if (s.isEmpty) return null;
  final re = RegExp(r'([+-]?)([A-Z]+|\d+)');
  var total = 0;
  var pos = 0;
  for (final m in re.allMatches(s)) {
    if (m.start != pos) return null;
    pos = m.end;
    final sign = m.group(1) == '-' ? -1 : 1;
    final tok = m.group(2)!;
    final v = int.tryParse(tok) ?? _tokenValue(c, tok);
    if (v == null) return null;
    total += sign * v;
  }
  if (pos != s.length) return null;
  return total;
}

/// Sustituye STR, DEX, ..., PROF por su valor dentro de una fórmula de dados.
String expandTokens(Character c, String formula) {
  final re = RegExp(r'\b(STR|FUE|DEX|DES|CON|INT|WIS|SAB|CHA|CAR|PROF|PB|COMP)\b',
      caseSensitive: false);
  final out = formula.replaceAllMapped(re, (m) {
    final v = _tokenValue(c, m.group(0)!.toUpperCase());
    return v == null ? m.group(0)! : '$v';
  });
  return out.replaceAll('+-', '-').replaceAll('--', '+');
}
