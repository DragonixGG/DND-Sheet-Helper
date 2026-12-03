import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/dice.dart';
import '../state/app_state.dart';
import 'die_widget.dart';

String sign(int n) => n >= 0 ? '+$n' : '$n';

String fmtDate(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts);
  String p(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}';
}

/// Pide la razón de un cambio. Devuelve null si se cancela.
/// En una hoja en creación no se pregunta (razón vacía).
Future<String?> askReason(BuildContext context) {
  if (AppScope.of(context).character.creating) return Future.value('');
  final ctl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(L.t('reason_title')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(L.d('reason_hint')),
          const SizedBox(height: 8),
          TextField(
            controller: ctl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: L.t('reason')),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(L.t('cancel'))),
        FilledButton(
          onPressed: () => Navigator.pop(c, ctl.text.trim()),
          child: Text(L.t('save')),
        ),
      ],
    ),
  );
}

/// Muestra la tirada: un dado dibujado que rueda y, al detenerse, el total y los detalles.
/// Con [reroll] la ventana tiene un botón para repetir la tirada sin cerrarla.
/// [breakdown]: de dónde sale cada número ("STR +6 · PROF +3"), en letra pequeña.
void showRoll(BuildContext context, RollResult? r, {RollResult? Function()? reroll, String breakdown = ''}) {
  if (r == null) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(content: Text(L.t('invalid_formula'))));
    return;
  }
  final animate = AppScope.of(context).settings.animations;
  showDialog<void>(
    context: context,
    builder: (_) => _RollDialog(r: r, animate: animate, reroll: reroll, breakdown: breakdown),
  );
}

/// Línea pequeña con el desglose de la tirada.
Widget _breakdownText(BuildContext context, String text) => Padding(
      key: const Key('roll_breakdown'),
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
      ),
    );

class _RollDialog extends StatefulWidget {
  const _RollDialog({required this.r, required this.animate, this.reroll, this.breakdown = ''});
  final RollResult r;
  final bool animate;
  final RollResult? Function()? reroll;
  final String breakdown;

  @override
  State<_RollDialog> createState() => _RollDialogState();
}

class _RollDialogState extends State<_RollDialog> {
  late RollResult _r = widget.r;
  late bool _done = _r.diceSides.isEmpty;
  int _turn = 0; // cambia la clave de los dados para que vuelvan a rodar

  void _reroll() {
    final r = widget.reroll?.call();
    if (r == null) return;
    setState(() {
      _r = r;
      _done = r.diceSides.isEmpty;
      _turn++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    final cs = Theme.of(context).colorScheme;
    final color = r.nat20 ? Colors.green.shade700 : (r.nat1 ? cs.error : cs.primary);
    return AlertDialog(
      title: Text(
        r.label.isEmpty ? L.t('rolled') : r.label,
        textAlign: TextAlign.center,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (r.diceSides.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: DiceTray(
                  key: ValueKey(_turn),
                  rolls: [r],
                  animate: widget.animate,
                  maxSize: 110,
                  colorOf: (_) => color,
                  onDone: () {
                    if (mounted) setState(() => _done = true);
                  },
                ),
              ),
            // Se reserva el espacio desde el principio para que la ventana no salte.
            Opacity(
              opacity: _done ? 1 : 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${r.total}',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                  Text('${r.formula}   ·   ${r.detail}', textAlign: TextAlign.center),
                  if (widget.breakdown.isNotEmpty) _breakdownText(context, widget.breakdown),
                  if (r.nat20)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(L.t('nat20'),
                          style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 18)),
                    ),
                  if (r.nat1)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(L.t('nat1'),
                          style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 18)),
                    ),
                  if (r.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(r.note,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.reroll != null)
          TextButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text(L.t('reroll')),
            onPressed: _done ? _reroll : null,
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('close'))),
      ],
    );
  }
}

/// Varias tiradas a la vez (ej. los rayos de Eldritch Blast): todos los dados ruedan juntos
/// y debajo sale cada resultado. Con [showSum] se muestra además la suma (daño total).
/// Con [reroll] hay un botón para repetirlas todas. Con [onHits] (ataques de varios rayos)
/// cada resultado lleva una casilla "Impacta" y un botón tira el daño de los marcados.
void showRolls(
  BuildContext context,
  String title,
  List<RollResult?> results, {
  String itemLabel = '',
  bool showSum = false,
  List<RollResult?> Function()? reroll,
  void Function(int hits)? onHits,
  String breakdown = '',
}) {
  final rs = results.whereType<RollResult>().toList();
  if (rs.isEmpty) {
    showRoll(context, null);
    return;
  }
  if (rs.length == 1 && onHits == null) {
    showRoll(
      context,
      rs.first,
      reroll: reroll == null ? null : () => reroll().whereType<RollResult>().firstOrNull,
      breakdown: breakdown,
    );
    return;
  }
  final animate = AppScope.of(context).settings.animations;
  showDialog<void>(
    context: context,
    builder: (_) => _MultiRollDialog(
      title: title,
      rs: rs,
      animate: animate,
      itemLabel: itemLabel,
      showSum: showSum,
      reroll: reroll,
      onHits: onHits,
      breakdown: breakdown,
    ),
  );
}

class _MultiRollDialog extends StatefulWidget {
  const _MultiRollDialog({
    required this.title,
    required this.rs,
    required this.animate,
    required this.itemLabel,
    required this.showSum,
    this.reroll,
    this.onHits,
    this.breakdown = '',
  });
  final String breakdown;
  final String title;
  final List<RollResult> rs;
  final bool animate;
  final String itemLabel;
  final bool showSum;
  final List<RollResult?> Function()? reroll;
  final void Function(int hits)? onHits;

  @override
  State<_MultiRollDialog> createState() => _MultiRollDialogState();
}

class _MultiRollDialogState extends State<_MultiRollDialog> {
  late List<RollResult> _rs = widget.rs;
  late List<bool> _hit = _defaultHits(_rs);
  late bool _done = !_rs.any((r) => r.diceSides.isNotEmpty);
  int _turn = 0; // cambia la clave de los dados para que vuelvan a rodar

  // Por defecto impactan todos menos el 1 natural (la CA del objetivo la sabe el DM).
  static List<bool> _defaultHits(List<RollResult> rs) => [for (final r in rs) !r.nat1];

  void _reroll() {
    final rs = widget.reroll?.call().whereType<RollResult>().toList() ?? const <RollResult>[];
    if (rs.isEmpty) return;
    setState(() {
      _rs = rs;
      _hit = _defaultHits(rs);
      _done = !rs.any((r) => r.diceSides.isNotEmpty);
      _turn++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color colorOf(RollResult r) => r.nat20 ? Colors.green.shade700 : (r.nat1 ? cs.error : cs.primary);
    final done = _done;
    final sum = _rs.fold<int>(0, (a, r) => a + r.total);
    final hits = _hit.where((h) => h).length;
    return AlertDialog(
      title: Text(widget.title, textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DiceTray(
              key: ValueKey(_turn),
              rolls: _rs,
              animate: widget.animate,
              maxSize: 64,
              colorOf: colorOf,
              onDone: () {
                if (mounted) setState(() => _done = true);
              },
            ),
            Opacity(
              opacity: done ? 1 : 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < _rs.length; i++)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${widget.itemLabel} ${i + 1}'.trim(),
                          style: Theme.of(context).textTheme.labelLarge),
                      title: Text(
                        '${_rs[i].total}'
                        '${_rs[i].nat20 ? '  ${L.t('nat20')}' : (_rs[i].nat1 ? '  ${L.t('nat1')}' : '')}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorOf(_rs[i]),
                            ),
                      ),
                      subtitle: Text('${_rs[i].formula}  ·  ${_rs[i].detail}'),
                      trailing: widget.onHits == null
                          ? null
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: 28,
                                  child: Checkbox(
                                    value: _hit[i],
                                    onChanged: done ? (v) => setState(() => _hit[i] = v ?? false) : null,
                                  ),
                                ),
                                Text(L.t('hit'), style: Theme.of(context).textTheme.labelSmall),
                              ],
                            ),
                      onTap: widget.onHits == null || !done ? null : () => setState(() => _hit[i] = !_hit[i]),
                    ),
                  if (widget.showSum) ...[
                    const Divider(),
                    Text('${L.t('total')}: $sum',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                  if (widget.breakdown.isNotEmpty) _breakdownText(context, widget.breakdown),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.reroll != null)
          TextButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text(L.t('reroll')),
            onPressed: done ? _reroll : null,
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('close'))),
        if (widget.onHits != null)
          FilledButton.icon(
            icon: const Icon(Icons.bolt),
            label: Text(L.t('roll_hits').replaceAll('%s', '$hits')),
            onPressed: done && hits > 0
                ? () {
                    Navigator.pop(context);
                    widget.onHits!(hits);
                  }
                : null,
          ),
      ],
    );
  }
}

/// Dibuja todos los dados de una o varias tiradas (6d4 = seis d4), rodando a la vez.
/// El tamaño se reduce cuantos más dados haya; llama a [onDone] cuando paran todos.
class DiceTray extends StatefulWidget {
  const DiceTray({
    super.key,
    required this.rolls,
    required this.animate,
    required this.maxSize,
    required this.colorOf,
    this.onDone,
  });

  final List<RollResult> rolls;
  final bool animate;
  final double maxSize;
  final Color Function(RollResult) colorOf;
  final VoidCallback? onDone;

  /// Tamaño de cada dado según cuántos hay.
  static double sizeFor(int n, double maxSize) {
    final s = n <= 1 ? maxSize : (n <= 3 ? 80.0 : (n <= 6 ? 60.0 : (n <= 12 ? 48.0 : 38.0)));
    return s > maxSize ? maxSize : s;
  }

  @override
  State<DiceTray> createState() => _DiceTrayState();
}

class _DiceTrayState extends State<DiceTray> {
  late int _pending = widget.rolls.fold(0, (a, r) => a + r.diceSides.length);

  void _one() {
    _pending--;
    if (_pending == 0) widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = widget.rolls.fold<int>(0, (a, r) => a + r.diceSides.length);
    final size = DiceTray.sizeFor(n, widget.maxSize);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final r in widget.rolls)
          for (var i = 0; i < r.diceSides.length; i++)
            RollingDie(
              sides: r.diceSides[i],
              value: r.diceValues[i],
              animate: widget.animate,
              size: size,
              // El color de 20/1 natural solo en el d20; el resto, el color normal.
              color: r.diceSides[i] == 20 ? widget.colorOf(r) : cs.primary,
              glow: r.diceSides[i] == 20 && (r.nat20 || r.nat1),
              onDone: _one,
            ),
      ],
    );
  }
}

/// Descripción de un campo editable en un diálogo genérico.
class FieldSpec {
  FieldSpec(
    this.id,
    this.label,
    this.initial, {
    this.type = 'text',
    this.nullable = false,
    this.hint,
    this.lines = 1,
    this.pick,
    this.pickIcon = Icons.menu_book,
    this.pickTooltip,
  });

  final String id;
  final String label;
  final dynamic initial;
  final String type; // text | int | bool
  final bool nullable;
  final String? hint;
  final int lines;

  /// Botón opcional para elegir el texto de una lista (recibe lo escrito en los demás campos).
  /// Lo elegido se escribe en el campo; se puede seguir editando a mano.
  final Future<String?> Function(BuildContext context, Map<String, String> current)? pick;
  final IconData pickIcon;
  final String? pickTooltip; // null = "Elegir de wikidot"
}

/// Abre el diálogo, pide la razón (si algo registrable cambió) y aplica los cambios.
Future<bool> editFields(BuildContext context, String title, List<FieldSpec> specs) async {
  final st = AppScope.of(context);
  final res = await showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) => _FieldsDialog(title: title, specs: specs),
  );
  if (res == null) return false;
  final changed = <String, dynamic>{};
  res.forEach((k, v) {
    if (st.character.get(k) != v) changed[k] = v;
  });
  if (changed.isEmpty) return false;
  var reason = '';
  if (changed.keys.any(st.isLogged)) {
    if (!context.mounted) return false;
    final r = await askReason(context);
    if (r == null) return false;
    reason = r;
  }
  changed.forEach((k, v) => st.change(k, v, reason: reason));
  return true;
}

class _FieldsDialog extends StatefulWidget {
  const _FieldsDialog({required this.title, required this.specs});
  final String title;
  final List<FieldSpec> specs;

  @override
  State<_FieldsDialog> createState() => _FieldsDialogState();
}

class _FieldsDialogState extends State<_FieldsDialog> {
  final Map<String, TextEditingController> _ctl = {};
  final Map<String, bool> _bools = {};

  @override
  void initState() {
    super.initState();
    for (final s in widget.specs) {
      if (s.type == 'bool') {
        _bools[s.id] = s.initial == true;
      } else {
        _ctl[s.id] = TextEditingController(text: s.initial == null ? '' : '${s.initial}');
      }
    }
  }

  @override
  void dispose() {
    for (final c in _ctl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _result() {
    final out = <String, dynamic>{};
    for (final s in widget.specs) {
      if (s.type == 'bool') {
        out[s.id] = _bools[s.id] ?? false;
      } else if (s.type == 'int') {
        final t = _ctl[s.id]!.text.trim();
        if (t.isEmpty) {
          out[s.id] = s.nullable ? null : s.initial;
        } else {
          out[s.id] = int.tryParse(t) ?? s.initial;
        }
      } else {
        out[s.id] = _ctl[s.id]!.text.trim();
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in widget.specs)
              if (s.type == 'bool')
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.label),
                  value: _bools[s.id] ?? false,
                  onChanged: (v) => setState(() => _bools[s.id] = v),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextField(
                    controller: _ctl[s.id],
                    minLines: s.lines,
                    maxLines: s.lines,
                    keyboardType: s.type == 'int'
                        ? const TextInputType.numberWithOptions(signed: true)
                        : (s.lines > 1 ? TextInputType.multiline : TextInputType.text),
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: s.label,
                      hintText: s.hint,
                      helperText: s.nullable ? L.d('auto_hint') : null,
                      suffixIcon: s.pick == null
                          ? null
                          : IconButton(
                              key: Key('pick_${s.id}'),
                              icon: Icon(s.pickIcon),
                              tooltip: s.pickTooltip ?? L.t('pick_from_list'),
                              onPressed: () async {
                                final v = await s.pick!(context, {
                                  for (final e in _ctl.entries) e.key: e.value.text.trim(),
                                });
                                if (v != null && mounted) setState(() => _ctl[s.id]!.text = v);
                              },
                            ),
                    ),
                  ),
                ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('cancel'))),
        FilledButton(
          onPressed: () => Navigator.pop(context, _result()),
          child: Text(L.t('save')),
        ),
      ],
    );
  }
}

/// Recuadro con un valor grande (CA, iniciativa, velocidad...).
class StatBox extends StatelessWidget {
  const StatBox({
    super.key,
    required this.title,
    required this.value,
    this.sub,
    this.onTap,
    this.onLongPress,
    this.icon,
  });

  final String title;
  final String value;
  final String? sub;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Icono de esquina: dado si tocar tira, lápiz si tocar edita.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            if (icon != null)
              Positioned(
                top: 6,
                right: 6,
                child: Icon(icon, size: 16, color: cs.primary),
              ),
            _content(context, cs),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ColorScheme cs) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Text(title, style: Theme.of(context).textTheme.labelMedium, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold, color: cs.primary)),
              if (sub != null && sub!.isNotEmpty)
                Text(sub!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(text.toUpperCase(),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}
