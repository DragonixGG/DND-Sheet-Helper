import 'dart:math';

enum RollMode { normal, advantage, disadvantage }

class RollResult {
  RollResult({
    required this.label,
    required this.formula,
    required this.total,
    required this.detail,
    required this.ts,
    this.nat20 = false,
    this.nat1 = false,
    this.note = '',
    this.dieSides = 0,
    this.dieValue = 0,
    List<int>? diceSides,
    List<int>? diceValues,
  })  : diceSides = diceSides ?? (dieSides > 0 ? [dieSides] : const []),
        diceValues = diceValues ?? (dieSides > 0 ? [dieValue] : const []);

  /// Caras y valor del primer dado de la tirada (0 si no hay dados).
  final int dieSides;
  final int dieValue;

  /// Todos los dados tirados (caras y valor), para dibujarlos todos.
  /// Con ventaja/desventaja solo va el d20 que cuenta.
  final List<int> diceSides;
  final List<int> diceValues;
  final String label;
  final String formula;
  final String detail;
  final String note;
  final int total;
  final int ts;
  final bool nat20;
  final bool nat1;

  RollResult withNote(String n) => RollResult(
        label: label,
        formula: formula,
        total: total,
        detail: detail,
        ts: ts,
        nat20: nat20,
        nat1: nat1,
        note: n,
        dieSides: dieSides,
        dieValue: dieValue,
        diceSides: diceSides,
        diceValues: diceValues,
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'formula': formula,
        'total': total,
        'detail': detail,
        'ts': ts,
        'nat20': nat20,
        'nat1': nat1,
        'note': note,
        'dieSides': dieSides,
        'dieValue': dieValue,
        'diceSides': diceSides,
        'diceValues': diceValues,
      };

  factory RollResult.fromJson(Map<String, dynamic> j) => RollResult(
        label: (j['label'] ?? '') as String,
        formula: (j['formula'] ?? '') as String,
        total: (j['total'] ?? 0) as int,
        detail: (j['detail'] ?? '') as String,
        ts: (j['ts'] ?? 0) as int,
        nat20: j['nat20'] == true,
        nat1: j['nat1'] == true,
        note: (j['note'] ?? '') as String,
        dieSides: (j['dieSides'] ?? 0) as int,
        dieValue: (j['dieValue'] ?? 0) as int,
        diceSides: (j['diceSides'] as List?)?.cast<int>(),
        diceValues: (j['diceValues'] as List?)?.cast<int>(),
      );
}

/// Tira una fórmula como `2d6+3`, `1d20-1` o `1d8+1d6+2`.
/// Con ventaja/desventaja solo afecta si el primer término es un único d20.
/// Devuelve null si la fórmula no es válida.
RollResult? rollDice(
  String formula, {
  String label = '',
  RollMode mode = RollMode.normal,
  Random? rng,
}) {
  final r = rng ?? Random();
  final s = formula.toLowerCase().replaceAll(' ', '');
  if (s.isEmpty) return null;
  final re = RegExp(r'([+-]?)(?:(\d*)d(\d+)|(\d+))');
  var pos = 0;
  var terms = 0;
  var total = 0;
  var nat20 = false;
  var nat1 = false;
  var dieSides = 0;
  var dieValue = 0;
  final allSides = <int>[];
  final allValues = <int>[];
  final detail = StringBuffer();

  for (final m in re.allMatches(s)) {
    if (m.start != pos) return null;
    pos = m.end;
    terms++;
    final neg = m.group(1) == '-';
    final sign = neg ? -1 : 1;
    final prefix = neg ? '-' : (terms == 1 ? '' : '+');

    if (m.group(3) != null) {
      final count = m.group(2)!.isEmpty ? 1 : int.parse(m.group(2)!);
      final sides = int.parse(m.group(3)!);
      if (count < 1 || count > 100 || sides < 2 || sides > 1000) return null;

      final isD20Test = terms == 1 && count == 1 && sides == 20 && !neg;
      if (isD20Test) {
        final a = r.nextInt(20) + 1;
        var kept = a;
        if (mode == RollMode.normal) {
          detail.write('[$a]');
        } else {
          final b = r.nextInt(20) + 1;
          kept = mode == RollMode.advantage ? max(a, b) : min(a, b);
          detail.write('[$a, $b → $kept]');
        }
        nat20 = kept == 20;
        nat1 = kept == 1;
        total += kept;
        allSides.add(20);
        allValues.add(kept);
        if (dieSides == 0) {
          dieSides = 20;
          dieValue = kept;
        }
      } else {
        final rolls = [for (var i = 0; i < count; i++) r.nextInt(sides) + 1];
        total += sign * rolls.fold<int>(0, (a, b) => a + b);
        for (final v in rolls) {
          allSides.add(sides);
          allValues.add(v);
        }
        if (dieSides == 0) {
          dieSides = sides;
          dieValue = rolls.first;
        }
        detail.write('$prefix[${rolls.join(', ')}]');
      }
    } else {
      final v = int.parse(m.group(4)!);
      total += sign * v;
      detail.write('${neg ? '-' : '+'}$v');
    }
  }
  if (pos != s.length || terms == 0) return null;

  return RollResult(
    label: label,
    formula: formula,
    total: total,
    detail: detail.toString(),
    ts: DateTime.now().millisecondsSinceEpoch,
    nat20: nat20,
    nat1: nat1,
    dieSides: dieSides,
    dieValue: dieValue,
    diceSides: allSides,
    diceValues: allValues,
  );
}
