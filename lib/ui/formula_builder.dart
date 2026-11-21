import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/formula.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../state/app_state.dart';

/// Abre el constructor por bloques y devuelve el texto de la fórmula (null = cancelar).
/// [dice]: se pueden añadir dados (daño); sin dados es un valor fijo (CA, ataque).
Future<String?> buildFormula(BuildContext context,
    {required String title, String initial = '', bool dice = false}) {
  return showDialog<String>(
    context: context,
    builder: (_) => FormulaBuilderDialog(title: title, initial: initial, dice: dice),
  );
}

class FormulaBuilderDialog extends StatefulWidget {
  const FormulaBuilderDialog({super.key, required this.title, this.initial = '', this.dice = false});
  final String title;
  final String initial;
  final bool dice;

  @override
  State<FormulaBuilderDialog> createState() => _FormulaBuilderDialogState();
}

class _FormulaBuilderDialogState extends State<FormulaBuilderDialog> {
  late List<FormulaTerm> _terms;
  late bool _unreadable;

  @override
  void initState() {
    super.initState();
    final parsed = parseFormula(widget.initial);
    _unreadable = parsed == null;
    _terms = parsed ?? [];
  }

  String _label(FormulaTerm t) => switch (t.kind) {
        TermKind.number => '${t.value}',
        TermKind.dice => '${t.count}d${t.sides}',
        TermKind.ability =>
          '${L.t('abbr_${t.ability}')}${t.max == null ? '' : ' (${L.t('fb_max')} ${t.max})'}',
        TermKind.prof => L.t('fb_prof'),
      };

  void _add(FormulaTerm t) => setState(() => _terms.add(t));

  Future<void> _addDice() async {
    var count = 1;
    var sides = 6;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(L.t('fb_dice')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: count > 1 ? () => setD(() => count--) : null,
                  ),
                  Text('$count', style: Theme.of(ctx).textTheme.headlineSmall),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setD(() => count++),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in [2, 4, 6, 8, 10, 12, 20, 100])
                    ChoiceChip(
                      label: Text('d$s'),
                      selected: sides == s,
                      onSelected: (_) => setD(() => sides = s),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(L.t('add'))),
          ],
        ),
      ),
    );
    if (ok == true) _add(FormulaTerm.dice(count, sides));
  }

  Future<void> _addAbility() async {
    String? ability;
    final maxCtl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(L.t('fb_ability')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final k in abilityKeys)
                    ChoiceChip(
                      label: Text(L.t('ab_$k')),
                      selected: ability == k,
                      onSelected: (_) => setD(() => ability = k),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: maxCtl,
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                decoration: InputDecoration(labelText: L.t('fb_max_field'), helperText: L.d('fb_max_hint')),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
            FilledButton(
              onPressed: ability == null ? null : () => Navigator.pop(ctx, true),
              child: Text(L.t('add')),
            ),
          ],
        ),
      ),
    );
    final max = int.tryParse(maxCtl.text.trim());
    maxCtl.dispose();
    if (ok == true && ability != null) _add(FormulaTerm.ability(ability!, max: max));
  }

  Future<void> _addNumber() async {
    final ctl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('fb_number')),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: L.t('fb_number')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(L.t('add'))),
        ],
      ),
    );
    final n = int.tryParse(ctl.text.trim());
    ctl.dispose();
    if (ok == true && n != null) _add(FormulaTerm.number(n.abs(), negative: n < 0));
  }

  /// Vista previa con los valores del personaje: total (sin dados) o fórmula a tirar.
  String _preview(Character c) {
    final text = formulaText(_terms);
    if (text.isEmpty) return '—';
    final hasDice = _terms.any((t) => t.kind == TermKind.dice);
    if (!hasDice) {
      final v = evalFormula(c, text);
      return v == null ? text : '$text = $v';
    }
    return '$text → ${expandTokens(c, text).replaceAll(' ', '')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).character;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_unreadable)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${L.d('fb_unreadable')}\n"${widget.initial}"',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              Text(L.d('fb_hint'), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              // Bloques: tocar cambia + / −; la x lo quita.
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < _terms.length; i++)
                    InputChip(
                      label: Text('${_terms[i].negative ? '−' : '+'} ${_label(_terms[i])}'),
                      onPressed: () => setState(() => _terms[i].negative = !_terms[i].negative),
                      onDeleted: () => setState(() => _terms.removeAt(i)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (widget.dice)
                    ActionChip(
                      avatar: const Icon(Icons.casino, size: 18),
                      label: Text(L.t('fb_dice')),
                      onPressed: _addDice,
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.fitness_center, size: 18),
                    label: Text(L.t('fb_ability')),
                    onPressed: _addAbility,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.school, size: 18),
                    label: Text(L.t('fb_prof')),
                    onPressed: () => _add(FormulaTerm.prof()),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.pin, size: 18),
                    label: Text(L.t('fb_number')),
                    onPressed: _addNumber,
                  ),
                ],
              ),
              const Divider(height: 24),
              Text(L.t('fb_result'), style: Theme.of(context).textTheme.labelLarge),
              Text(_preview(c), key: const Key('fb_preview'), style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('cancel'))),
        FilledButton(
          onPressed: () => Navigator.pop(context, formulaText(_terms)),
          child: Text(L.t('apply')),
        ),
      ],
    );
  }
}
