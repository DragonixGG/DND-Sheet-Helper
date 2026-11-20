/// Traducción al español de los campos cortos de un hechizo con reglas fijas
/// (tiempo de lanzamiento, alcance, duración, componentes) y paso de pies a metros.
/// Devuelven null si el texto no encaja con ninguna regla (entonces se usa la
/// traducción del hechizo o, si no hay, la automática).
library;

/// 5 pies = 1,5 m (como los libros oficiales en español). 1 milla = 1,5 km.
String feetToMeters(num feet) => _num(feet * 0.3);

String _num(num v) {
  final r = (v * 10).round() / 10;
  final s = r == r.roundToDouble() ? r.toInt().toString() : r.toString();
  return s.replaceAll('.', ',');
}

String _miles(num miles) => '${_num(miles * 1.5)} km';

/// Cambia las distancias en pies de un texto en inglés a metros, también en inglés
/// ("60 feet" → "18 meters", "20-foot radius" → "6-meter radius"). Se usa antes de
/// traducir automáticamente, así la traducción ya sale en metros.
String metersInEnglish(String text) {
  var t = text.replaceAllMapped(
    RegExp(r'(\d[\d,]*)\s*(?:-|\s)\s*(feet|foot|ft\.?)\b', caseSensitive: false),
    (m) {
      final n = int.tryParse(m.group(1)!.replaceAll(',', ''));
      if (n == null) return m.group(0)!;
      final sep = m.group(0)!.contains('-') ? '-' : ' ';
      final unit = sep == '-' ? 'meter' : 'meters';
      return '${feetToMeters(n)}$sep$unit';
    },
  );
  t = t.replaceAllMapped(RegExp(r'(\d[\d,]*)\s*(?:-|\s)\s*(miles?)\b', caseSensitive: false), (m) {
    final n = int.tryParse(m.group(1)!.replaceAll(',', ''));
    if (n == null) return m.group(0)!;
    return '${_num(n * 1.5)} kilometers';
  });
  return t;
}

const _units = {
  'action': ['acción', 'acciones'],
  'bonus action': ['acción adicional', 'acciones adicionales'],
  'reaction': ['reacción', 'reacciones'],
  'round': ['asalto', 'asaltos'],
  'minute': ['minuto', 'minutos'],
  'hour': ['hora', 'horas'],
  'day': ['día', 'días'],
  'week': ['semana', 'semanas'],
  'month': ['mes', 'meses'],
  'year': ['año', 'años'],
};

String? _amount(String s) {
  final m = RegExp(r'^(\d+)\s+(bonus action|action|reaction|round|minute|hour|day|week|month|year)s?$',
          caseSensitive: false)
      .firstMatch(s.trim());
  if (m == null) return null;
  final n = int.parse(m.group(1)!);
  final u = _units[m.group(2)!.toLowerCase()]!;
  return '$n ${n == 1 ? u[0] : u[1]}';
}

/// "1 action" → "1 acción". Lo que sigue a la coma (reacciones) no se traduce con reglas.
String? castTimeEs(String s) => _amount(s);

const _shapes = {
  'radius': 'de radio',
  'cone': 'cono',
  'cube': 'cubo',
  'line': 'línea',
  'sphere': 'esfera',
  'hemisphere': 'hemisferio',
  'cylinder': 'cilindro',
};

String? rangeEs(String s) {
  final t = s.trim();
  const words = {
    'self': 'Personal',
    'touch': 'Toque',
    'sight': 'Vista',
    'unlimited': 'Ilimitado',
    'special': 'Especial',
  };
  final w = words[t.toLowerCase()];
  if (w != null) return w;
  final d = _distance(t);
  if (d != null) return d;
  // "Self (15-foot cone)" / "Self (30-foot radius)"
  final m = RegExp(r'^self\s*\((\d+)[- ](foot|feet|mile)[- ](radius|cone|cube|line|sphere|hemisphere|cylinder)\)$',
          caseSensitive: false)
      .firstMatch(t);
  if (m != null) {
    final n = int.parse(m.group(1)!);
    final dist = m.group(2)!.toLowerCase() == 'mile' ? _miles(n) : '${feetToMeters(n)} m';
    final shape = m.group(3)!.toLowerCase();
    final shapeEs = _shapes[shape]!;
    return shape == 'radius' ? 'Personal ($dist $shapeEs)' : 'Personal ($shapeEs de $dist)';
  }
  return null;
}

String? _distance(String t) {
  final m = RegExp(r'^(\d[\d,]*)\s+(feet|foot|miles?)$', caseSensitive: false).firstMatch(t);
  if (m == null) return null;
  final n = int.parse(m.group(1)!.replaceAll(',', ''));
  if (m.group(2)!.toLowerCase().startsWith('mile')) return _miles(n);
  final v = feetToMeters(n);
  return '$v ${v == '1' ? 'metro' : 'metros'}';
}

String? durationEs(String s) {
  final t = s.trim();
  const words = {
    'instantaneous': 'Instantánea',
    'until dispelled': 'Hasta que se disipe',
    'until dispelled or triggered': 'Hasta que se disipe o se active',
    'special': 'Especial',
    'permanent': 'Permanente',
  };
  final w = words[t.toLowerCase()];
  if (w != null) return w;
  final m = RegExp(r'^(concentration,\s*)?(up to\s+)?(.+)$', caseSensitive: false).firstMatch(t);
  if (m == null) return null;
  final amount = _amount(m.group(3)!);
  if (amount == null) return null;
  final conc = m.group(1) != null;
  final upTo = m.group(2) != null;
  if (conc) return 'Concentración, hasta $amount';
  return upTo ? 'Hasta $amount' : amount;
}

/// "V, S, M" se escribe igual en español (verbal, somático, material).
String? componentsEs(String s) {
  final t = s.trim();
  if (RegExp(r'^[VSM](\s*,\s*[VSM])*$').hasMatch(t)) {
    return t.split(',').map((e) => e.trim()).join(', ');
  }
  return null;
}
