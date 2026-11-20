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
Future<String?> askReason(BuildContext context) {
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
void showRoll(BuildContext context, RollResult? r) {
  if (r == null) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(content: Text(L.t('invalid_formula'))));
    return;
  }
  final animate = AppScope.of(context).settings.animations;
  showDialog<void>(
    context: context,
    builder: (_) => _RollDialog(r: r, animate: animate),
  );
}

class _RollDialog extends StatefulWidget {
  const _RollDialog({required this.r, required this.animate});
  final RollResult r;
  final bool animate;

  @override
  State<_RollDialog> createState() => _RollDialogState();
}

class _RollDialogState extends State<_RollDialog> {
  late bool _done = widget.r.dieSides == 0;

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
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
            if (r.dieSides > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: RollingDie(
                  sides: r.dieSides,
                  value: r.dieValue,
                  animate: widget.animate,
                  size: 110,
                  color: color,
                  glow: r.nat20 || r.nat1,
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
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('close'))),
      ],
    );
  }
}

/// Varias tiradas a la vez (ej. los rayos de Eldritch Blast): todos los dados ruedan juntos
/// y debajo sale cada resultado. Con [showSum] se muestra además la suma (daño total).
void showRolls(
  BuildContext context,
  String title,
  List<RollResult?> results, {
  String itemLabel = '',
  bool showSum = false,
}) {
  final rs = results.whereType<RollResult>().toList();
  if (rs.isEmpty) {
    showRoll(context, null);
    return;
  }
  if (rs.length == 1) {
    showRoll(context, rs.first);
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
  });
  final String title;
  final List<RollResult> rs;
  final bool animate;
  final String itemLabel;
  final bool showSum;

  @override
  State<_MultiRollDialog> createState() => _MultiRollDialogState();
}

class _MultiRollDialogState extends State<_MultiRollDialog> {
  int _pending = 0;

  @override
  void initState() {
    super.initState();
    _pending = widget.rs.where((r) => r.dieSides > 0).length;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color colorOf(RollResult r) => r.nat20 ? Colors.green.shade700 : (r.nat1 ? cs.error : cs.primary);
    final done = _pending <= 0;
    final sum = widget.rs.fold<int>(0, (a, r) => a + r.total);
    return AlertDialog(
      title: Text(widget.title, textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                for (final r in widget.rs)
                  if (r.dieSides > 0)
                    RollingDie(
                      sides: r.dieSides,
                      value: r.dieValue,
                      animate: widget.animate,
                      size: 64,
                      color: colorOf(r),
                      glow: r.nat20 || r.nat1,
                      onDone: () {
                        if (mounted) setState(() => _pending--);
                      },
                    ),
              ],
            ),
            Opacity(
              opacity: done ? 1 : 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.rs.length; i++)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${widget.itemLabel} ${i + 1}'.trim(),
                          style: Theme.of(context).textTheme.labelLarge),
                      title: Text(
                        '${widget.rs[i].total}'
                        '${widget.rs[i].nat20 ? '  ${L.t('nat20')}' : (widget.rs[i].nat1 ? '  ${L.t('nat1')}' : '')}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorOf(widget.rs[i]),
                            ),
                      ),
                      subtitle: Text('${widget.rs[i].formula}  ·  ${widget.rs[i].detail}'),
                    ),
                  if (widget.showSum) ...[
                    const Divider(),
                    Text('${L.t('total')}: $sum',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('close'))),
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
  });

  final String id;
  final String label;
  final dynamic initial;
  final String type; // text | int | bool
  final bool nullable;
  final String? hint;
  final int lines;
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
