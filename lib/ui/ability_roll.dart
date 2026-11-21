import 'dart:math';

import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/dice.dart';
import '../models/character.dart';
import '../state/app_state.dart';

/// Tirar los atributos al crear el personaje: se tiran 6 valores (1d20 por defecto, la
/// fórmula se puede cambiar), se puede repetir cada uno o todos, y cada valor se asigna
/// a un atributo. Solo cambia las puntuaciones; los modificadores manuales no se tocan.
Future<void> rollAbilities(BuildContext context, {Random? rng}) async {
  final st = AppScope.of(context);
  final res = await showDialog<Map<String, int>>(
    context: context,
    builder: (_) => AbilityRollDialog(rng: rng),
  );
  if (res == null) return;
  res.forEach((k, v) => st.change('score:$k', v));
}

class AbilityRollDialog extends StatefulWidget {
  const AbilityRollDialog({super.key, this.rng});
  final Random? rng;

  @override
  State<AbilityRollDialog> createState() => _AbilityRollDialogState();
}

class _AbilityRollDialogState extends State<AbilityRollDialog> {
  final _formula = TextEditingController(text: '1d20');
  final List<int?> _values = List.filled(6, null);
  final Map<String, int> _assign = {}; // atributo → índice del valor
  bool _invalid = false;

  @override
  void dispose() {
    _formula.dispose();
    super.dispose();
  }

  int? _roll() => rollDice(_formula.text, rng: widget.rng)?.total;

  void _rollOne(int i) {
    final v = _roll();
    setState(() {
      _invalid = v == null;
      if (v != null) _values[i] = v;
    });
  }

  void _rollAll() {
    final first = _roll();
    if (first == null) {
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _invalid = false;
      _values[0] = first;
      for (var i = 1; i < 6; i++) {
        _values[i] = _roll();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rolled = _values.any((v) => v != null);
    return AlertDialog(
      title: Text(L.t('roll_abilities')),
      content: SizedBox(
        width: 340,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(L.d('roll_abilities_d'), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _formula,
                    decoration: InputDecoration(
                      labelText: L.t('custom_formula'),
                      isDense: true,
                      errorText: _invalid ? L.t('invalid_formula') : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  icon: const Icon(Icons.casino),
                  label: Text(rolled ? L.t('reroll_all') : L.t('roll')),
                  onPressed: _rollAll,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Los valores tirados, cada uno con su botón para repetirlo.
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < 6; i++)
                  InputChip(
                    label: Text(_values[i] == null ? '—' : '${_values[i]}'),
                    avatar: const Icon(Icons.refresh, size: 16),
                    tooltip: L.t('reroll'),
                    onPressed: () => _rollOne(i),
                  ),
              ],
            ),
            if (rolled) ...[
              const SizedBox(height: 12),
              for (final k in abilityKeys)
                Row(
                  children: [
                    Expanded(child: Text(L.t('ab_$k'))),
                    DropdownButton<int?>(
                      key: Key('assign_$k'),
                      value: _assign[k],
                      hint: const Text('—'),
                      items: [
                        const DropdownMenuItem<int?>(value: null, child: Text('—')),
                        for (var i = 0; i < 6; i++)
                          if (_values[i] != null &&
                              (_assign[k] == i || !_assign.values.contains(i)))
                            DropdownMenuItem<int?>(value: i, child: Text('${_values[i]}')),
                      ],
                      onChanged: (i) => setState(() => i == null ? _assign.remove(k) : _assign[k] = i),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('cancel'))),
        FilledButton(
          onPressed: _assign.isEmpty
              ? null
              : () => Navigator.pop(context, {
                    for (final e in _assign.entries)
                      if (_values[e.value] != null) e.key: _values[e.value]!,
                  }),
          child: Text(L.t('apply')),
        ),
      ],
    );
  }
}
