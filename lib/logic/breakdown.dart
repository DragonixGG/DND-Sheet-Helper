import '../i18n/l10n.dart';
import '../models/character.dart';
import 'formula.dart';
import 'rules.dart';

/// Desglose corto de dónde sale cada número de una tirada, para la ventana del resultado:
/// "STR +6 (manual) · PROF +3". Vacío si no hay nada que explicar (solo dados o números,
/// o una fórmula escrita a mano que no se puede leer por partes).

String _sign(int n) => n >= 0 ? '+$n' : '$n';

String _manual(bool on) => on ? ' (${L.t('manual')})' : '';

String _ability(Character c, String ab, {int? max}) {
  var v = abilityMod(c, ab);
  final capped = max != null && v > max;
  if (capped) v = max;
  return '${L.t('abbr_$ab')} ${_sign(v)}${_manual(c.overrides.containsKey('mod:$ab'))}'
      '${capped ? ' (MAX $max)' : ''}';
}

String _prof(Character c) => '${L.t('abbr_prof')} ${_sign(profBonus(c))}${_manual(c.overrides.containsKey('pb'))}';

String _term(Character c, FormulaTerm t) {
  final s = switch (t.kind) {
    TermKind.dice => t.text,
    TermKind.number => '${t.value}',
    TermKind.ability => _ability(c, t.ability, max: t.max),
    TermKind.prof => _prof(c),
  };
  return t.negative ? '−$s' : s;
}

/// Desglose de una fórmula de arma o de daño ("1d6 + STR" → "1d6 · STR +6 (manual)").
/// Solo si usa atributos o la competencia.
String formulaBreakdown(Character c, String formula) {
  final terms = parseFormula(formula);
  if (terms == null || terms.isEmpty) return '';
  if (!terms.any((t) => t.kind == TermKind.ability || t.kind == TermKind.prof)) return '';
  return [for (final t in terms) _term(c, t)].join(' · ');
}

/// Ataque de hechizo: competencia + característica de lanzamiento ([className] con multiclase).
/// [manual]: el valor está escrito a mano.
String spellAttackBreakdown(Character c, String ability, {bool manual = false, String className = ''}) {
  if (manual) return L.t('manual');
  return '${_prof(c)} · ${_ability(c, ability)}${className.isEmpty ? '' : ' ($className)'}';
}

/// Daño de hechizo: de dónde sale el escalado ([why]: "Level 5", "Level 3 slot") y los
/// atributos de la fórmula. [extraDice]: lo que añade el espacio superior.
String spellDamageBreakdown(Character c, String base, String rolled, {String extraDice = '', String why = ''}) {
  final parts = <String>[];
  if (extraDice.isNotEmpty && base.isNotEmpty) {
    parts.add('$base ${L.t('base')} + $extraDice ($why)');
  } else if (base.isNotEmpty && rolled.isNotEmpty && base != rolled) {
    parts.add('$base ${L.t('base')} → $rolled ($why)');
  }
  final f = formulaBreakdown(c, rolled);
  if (f.isNotEmpty) parts.add(f);
  return parts.join(' · ');
}
