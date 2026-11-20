import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/dice.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../models/spell.dart';
import '../state/app_state.dart';
import 'die_widget.dart';
import 'spell_card.dart';
import 'widgets.dart';

/// Todas las tiradas de la app están aquí: dados libres, pruebas, salvaciones,
/// habilidades, iniciativa y ataques/daño de las armas.
class DiceTab extends StatefulWidget {
  const DiceTab({super.key});

  @override
  State<DiceTab> createState() => _DiceTabState();
}

class _DiceTabState extends State<DiceTab> {
  int _count = 1;
  int _mod = 0;
  RollMode _mode = RollMode.normal;
  final _formula = TextEditingController();

  @override
  void dispose() {
    _formula.dispose();
    super.dispose();
  }

  void _rollSides(int sides) {
    final f = '${_count}d$sides${_mod == 0 ? '' : sign(_mod)}';
    _formula.text = f;
    showRoll(context, AppScope.of(context).doRoll(f, mode: _mode));
  }

  void _d20(String label, int bonus, {String? nat20Note}) {
    showRoll(
      context,
      AppScope.of(context).doRoll(
        '1d20${sign(bonus)}',
        label: label,
        mode: _mode,
        nat20Note: nat20Note,
      ),
    );
  }

  Widget _chips(List<(String, int)> items) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final (name, bonus) in items)
            ActionChip(
              avatar: const Icon(Icons.casino, size: 16),
              label: Text('$name ${sign(bonus)}'),
              onPressed: () => _d20(name, bonus),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final weapons = c.items.where((i) => i.kind == 'weapon').toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Ventaja / desventaja: afecta a todos los d20 de esta pestaña.
        SegmentedButton<RollMode>(
          segments: [
            ButtonSegment(value: RollMode.disadvantage, label: Text(L.t('disadvantage'))),
            ButtonSegment(value: RollMode.normal, label: Text(L.t('normal'))),
            ButtonSegment(value: RollMode.advantage, label: Text(L.t('advantage'))),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(L.d('mode_hint'), style: Theme.of(context).textTheme.bodySmall),
        ),

        SectionTitle(L.t('quick_rolls')),
        Text(L.t('f_init'), style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        _chips([(L.t('f_init'), initiative(c))]),

        SectionTitle(L.t('abilities')),
        _chips([for (final k in abilityKeys) (L.t('ab_$k'), abilityMod(c, k))]),

        SectionTitle(L.t('saves')),
        _chips([for (final k in abilityKeys) ('${L.t('ab_$k')} (${L.t('save_short')})', saveBonus(c, k))]),

        SectionTitle(L.t('skills')),
        _chips([for (final s in skillDefs) (L.t('sk_${s.key}'), skillBonus(c, s))]),

        SectionTitle(L.t('attacks')),
        if (weapons.isEmpty) Text(L.d('no_weapons')),
        for (final w in weapons) _WeaponRow(w: w, mode: _mode),

        SectionTitle(L.t('spells_roll')),
        _chips([(L.t('spell_attack'), spellAttackBonus(c))]),
        for (final e in c.spells)
          if (e.spell != null &&
              e.prepared &&
              (e.spell!.damage.isNotEmpty || isAttackSpell(e.spell!)))
            _SpellRollCard(spell: e.spell!, mode: _mode),

        SectionTitle(L.t('free_dice')),
        Row(
          children: [
            Expanded(
              child: _Stepper(
                label: L.t('count'),
                value: _count,
                min: 1,
                max: 20,
                onChanged: (v) => setState(() => _count = v),
              ),
            ),
            Expanded(
              child: _Stepper(
                label: L.t('modifier'),
                value: _mod,
                min: -20,
                max: 30,
                signed: true,
                onChanged: (v) => setState(() => _mod = v),
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final s in [4, 6, 8, 10, 12, 20, 100])
              DieButton(sides: s, onPressed: () => _rollSides(s)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _formula,
                decoration: InputDecoration(
                  labelText: L.t('custom_formula'),
                  hintText: L.d('formula_hint'),
                ),
                onSubmitted: (_) => showRoll(context, st.doRoll(_formula.text, mode: _mode)),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => showRoll(context, st.doRoll(_formula.text, mode: _mode)),
              child: Text(L.t('roll')),
            ),
          ],
        ),

        SectionTitle(
          L.t('dice_log'),
          trailing: TextButton(
            onPressed: st.rolls.isEmpty ? null : st.clearRolls,
            child: Text(L.t('clear')),
          ),
        ),
        if (st.rolls.isEmpty) Padding(padding: const EdgeInsets.all(8), child: Text(L.d('no_rolls'))),
        for (final r in st.rolls)
          ListTile(
            dense: true,
            title: Text('${r.label.isEmpty ? r.formula : r.label}  →  ${r.total}'
                '${r.nat20 ? '  ★' : (r.nat1 ? '  ✗' : '')}'),
            subtitle: Text('${r.detail}${r.note.isEmpty ? '' : '\n${r.note}'}'),
            trailing: Text(fmtDate(r.ts).substring(11), style: Theme.of(context).textTheme.bodySmall),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _WeaponRow extends StatelessWidget {
  const _WeaponRow({required this.w, required this.mode});
  final Item w;
  final RollMode mode;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final bonus = attackBonus(st.character, w);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(w.name, style: Theme.of(context).textTheme.titleMedium),
            Text('${L.t('attack')} ${sign(bonus)}  ·  ${L.t('damage')} ${w.damage.isEmpty ? '—' : w.damage}'),
            if (w.nat20Damage != null) Text('${L.t('nat20_damage')}: ${w.nat20Damage}'),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.casino),
                  label: Text(L.t('attack')),
                  onPressed: () => showRoll(
                    context,
                    st.doRoll(
                      '1d20${sign(bonus)}',
                      label: '${w.name} (${L.t('attack')})',
                      mode: mode,
                      nat20Note: w.nat20Damage == null
                          ? null
                          : '${L.t('nat20_damage')}: ${w.nat20Damage}',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.bolt),
                  label: Text(L.t('damage')),
                  onPressed: w.damage.isEmpty
                      ? null
                      : () => showRoll(
                            context,
                            st.doRoll(w.damage, label: '${w.name} (${L.t('damage')})'),
                          ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiradas de un hechizo preparado, escaladas al nivel del personaje.
/// Eldritch Blast y similares: una fila de ataque y daño por cada rayo.
class _SpellRollCard extends StatelessWidget {
  const _SpellRollCard({required this.spell, required this.mode});
  final Spell spell;
  final RollMode mode;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final s = spell;
    final beams = beamCount(c, s);
    final dmg = scaledDamage(c, s);
    final attack = isAttackSpell(s);
    final bonus = spellAttackBonus(c);
    final scaled = s.level == 0 && (beams > 1 || dmg != s.damage);

    Widget buttons(String suffix) => Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (suffix.isNotEmpty)
              SizedBox(width: 64, child: Text(suffix, style: Theme.of(context).textTheme.labelLarge)),
            if (attack)
              FilledButton.icon(
                icon: const Icon(Icons.casino),
                label: Text('${L.t('attack')} ${sign(bonus)}'),
                onPressed: () => showRoll(
                  context,
                  st.doRoll('1d20${sign(bonus)}',
                      label: '${s.name}${suffix.isEmpty ? '' : ' $suffix'} (${L.t('attack')})', mode: mode),
                ),
              ),
            if (dmg.isNotEmpty)
              OutlinedButton.icon(
                icon: const Icon(Icons.bolt),
                label: Text('${L.t('damage')} $dmg'),
                onPressed: () => showRoll(
                  context,
                  st.doRoll(dmg, label: '${s.name}${suffix.isEmpty ? '' : ' $suffix'} (${L.t('damage')})'),
                ),
              ),
          ],
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.name, style: Theme.of(context).textTheme.titleMedium),
            Text(
              [
                spellLevelLabel(s),
                if (beams > 1) '$beams ${L.t('beams')}',
                if (scaled) '${L.t('scaled_at')} ${c.level}',
              ].join(' · '),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (beams > 1)
              for (var i = 1; i <= beams; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: buttons('${L.t('beam')} $i'),
                )
            else
              buttons(''),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.signed = false,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final bool signed;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(signed ? sign(value) : '$value', style: Theme.of(context).textTheme.titleLarge),
            IconButton(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }
}
