/// Fórmulas por bloques: cada bloque es un número, unos dados, un modificador de atributo
/// (con tope opcional) o la competencia. Se guardan como el texto de siempre
/// ("1d6 + STR + PROF", "14 + DEX MAX 2"), así lo escrito a mano sigue valiendo.
library;

enum TermKind { number, dice, ability, prof }

class FormulaTerm {
  FormulaTerm.number(this.value, {this.negative = false})
      : kind = TermKind.number,
        count = 0,
        sides = 0,
        ability = '',
        max = null;
  FormulaTerm.dice(this.count, this.sides, {this.negative = false})
      : kind = TermKind.dice,
        value = 0,
        ability = '',
        max = null;
  FormulaTerm.ability(this.ability, {this.max, this.negative = false})
      : kind = TermKind.ability,
        value = 0,
        count = 0,
        sides = 0;
  FormulaTerm.prof({this.negative = false})
      : kind = TermKind.prof,
        value = 0,
        count = 0,
        sides = 0,
        ability = '',
        max = null;

  final TermKind kind;
  final int value, count, sides;
  final String ability; // str, dex...
  final int? max; // tope del modificador
  bool negative;

  /// Texto del bloque sin signo ("1d6", "STR", "DEX MAX 2", "PROF", "3").
  String get text => switch (kind) {
        TermKind.number => '$value',
        TermKind.dice => '${count}d$sides',
        TermKind.ability => '${_abbr[ability]}${max == null ? '' : ' MAX $max'}',
        TermKind.prof => 'PROF',
      };
}

const _abbr = {'str': 'STR', 'dex': 'DEX', 'con': 'CON', 'int': 'INT', 'wis': 'WIS', 'cha': 'CHA'};
const _alias = {
  'STR': 'str', 'FUE': 'str', 'DEX': 'dex', 'DES': 'dex', 'CON': 'con', //
  'INT': 'int', 'WIS': 'wis', 'SAB': 'wis', 'CHA': 'cha', 'CAR': 'cha',
};

/// Lee una fórmula como bloques. null si tiene algo que no se puede mostrar en bloques
/// (entonces se deja como texto escrito a mano). Vacía = lista vacía.
List<FormulaTerm>? parseFormula(String formula) {
  final s = formula.toUpperCase().replaceAll(' ', '');
  if (s.isEmpty) return [];
  final re = RegExp(
      r'([+-]?)(?:(\d*)D(\d+)|(STR|FUE|DEX|DES|CON|INT|WIS|SAB|CHA|CAR)(?:MAX(-?\d+))?|(PROF|PB|COMP)|(\d+))');
  final out = <FormulaTerm>[];
  var pos = 0;
  for (final m in re.allMatches(s)) {
    if (m.start != pos) return null;
    pos = m.end;
    final neg = m.group(1) == '-';
    if (m.group(3) != null) {
      final n = m.group(2)!.isEmpty ? 1 : int.parse(m.group(2)!);
      out.add(FormulaTerm.dice(n, int.parse(m.group(3)!), negative: neg));
    } else if (m.group(4) != null) {
      out.add(FormulaTerm.ability(_alias[m.group(4)]!,
          max: m.group(5) == null ? null : int.parse(m.group(5)!), negative: neg));
    } else if (m.group(6) != null) {
      out.add(FormulaTerm.prof(negative: neg));
    } else {
      out.add(FormulaTerm.number(int.parse(m.group(7)!), negative: neg));
    }
  }
  return pos == s.length ? out : null;
}

/// Escribe los bloques como texto: "1d6 + STR + PROF". Un primer bloque negativo lleva "-".
String formulaText(List<FormulaTerm> terms) {
  final b = StringBuffer();
  for (var i = 0; i < terms.length; i++) {
    final t = terms[i];
    if (i == 0) {
      if (t.negative) b.write('-');
    } else {
      b.write(t.negative ? ' - ' : ' + ');
    }
    b.write(t.text);
  }
  return b.toString();
}
