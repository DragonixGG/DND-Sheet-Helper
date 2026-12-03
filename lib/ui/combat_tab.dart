import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/breakdown.dart';
import '../logic/dice.dart';
import '../logic/rules.dart';
import '../state/app_state.dart';
import 'combat_rolls.dart';
import 'formula_builder.dart';
import 'gear_tab.dart';
import 'spells_tab.dart';
import 'widgets.dart';

/// Combate: CA, iniciativa, velocidad y PV (se editan al tocar), y todo lo que se tira
/// en la pelea: ataque y daño de las armas y de los hechizos preparados, con los espacios.
/// Las pruebas, salvaciones, habilidades y dados libres siguen en la pestaña Dados.
class CombatTab extends StatefulWidget {
  const CombatTab({super.key});

  @override
  State<CombatTab> createState() => _CombatTabState();
}

class _CombatTabState extends State<CombatTab> {
  RollMode _mode = RollMode.normal;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final weapons = c.items.where((i) => i.kind == 'weapon').toList();
    final prepared = [
      for (final e in c.spells)
        if (e.spell != null && e.prepared) e,
    ];
    final slotLevels = [for (var i = 1; i <= 9; i++) if ((c.slots[i] ?? 0) > 0) i];
    final magic = prepared.isNotEmpty || slotLevels.isNotEmpty || c.pactSlots > 0;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: StatBox(
                title: L.t('f_ac'),
                value: '${armorClass(c)}',
                sub: c.overrides.containsKey('ac')
                    ? L.t('manual')
                    : (c.acFormula.trim().isNotEmpty || armorFromItems(c) == null
                        ? c.acFormula
                        : L.t('ac_from_armor')),
                onTap: () => editFields(context, L.t('f_ac'), [
                  FieldSpec('acFormula', L.t('f_acFormula'), c.acFormula,
                      hint: L.d('ac_formula_hint'),
                      pickIcon: Icons.construction,
                      pickTooltip: L.t('build_formula'),
                      pick: (ctx, cur) => buildFormula(ctx,
                          title: L.t('f_acFormula'), initial: cur['acFormula'] ?? '')),
                  FieldSpec('ovr:ac', L.t('manual'), c.overrides['ac'], type: 'int', nullable: true),
                ]),
              ),
            ),
            Expanded(
              child: StatBox(
                title: L.t('f_init'),
                value: sign(initiative(c)),
                sub: c.overrides.containsKey('init') ? L.t('manual') : null,
                onTap: () => editFields(context, L.t('f_init'), [
                  FieldSpec('ovr:init', L.t('manual'), c.overrides['init'], type: 'int', nullable: true),
                ]),
              ),
            ),
            Expanded(
              child: StatBox(
                title: L.t('f_speed'),
                value: '${c.speed}',
                onTap: () => editFields(context, L.t('f_speed'), [
                  FieldSpec('speed', L.t('f_speed'), c.speed, type: 'int'),
                ]),
              ),
            ),
          ],
        ),

        // Puntos de golpe
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(L.t('f_hp'), style: Theme.of(context).textTheme.titleMedium),
                    InkWell(
                      onTap: () => editFields(context, L.t('f_hp'), [
                        FieldSpec('maxHp', L.t('f_maxHp'), c.maxHp, type: 'int'),
                        FieldSpec('hitDice', L.t('f_hitDice'), c.hitDice),
                      ]),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Text('${c.hp} / ${c.maxHp}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: c.maxHp <= 0 ? 0 : (c.hp / c.maxHp).clamp(0.0, 1.0),
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final d in [-5, -1, 1, 5])
                      OutlinedButton(
                        onPressed: () => st.setHp(c.hp + d),
                        child: Text(d > 0 ? '+$d' : '$d'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('${L.t('f_tempHp')}: ${c.tempHp}'),
                    const Spacer(),
                    IconButton(
                      onPressed: () => st.change('tempHp', c.tempHp > 0 ? c.tempHp - 1 : 0),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    IconButton(
                      onPressed: () => st.change('tempHp', c.tempHp + 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                if (c.hitDice.isNotEmpty)
                  Text('${L.t('f_hitDice')}: ${c.hitDice}', style: Theme.of(context).textTheme.bodySmall),
                Text(L.d('hp_note'), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),

        Row(
          children: [
            Expanded(
              child: StatBox(
                title: L.t('f_passive'),
                value: '${passivePerception(c)}',
                sub: c.overrides.containsKey('passive') ? L.t('manual') : null,
                onTap: () => editFields(context, L.t('f_passive'), [
                  FieldSpec('ovr:passive', L.t('manual'), c.overrides['passive'], type: 'int', nullable: true),
                ]),
              ),
            ),
            Expanded(
              child: StatBox(
                title: L.t('f_pb'),
                value: sign(profBonus(c)),
                sub: c.overrides.containsKey('pb') ? L.t('manual') : null,
                onTap: () => editFields(context, L.t('f_pb'), [
                  FieldSpec('ovr:pb', L.t('manual'), c.overrides['pb'], type: 'int', nullable: true),
                ]),
              ),
            ),
          ],
        ),
        SwitchListTile(
          title: Text(L.t('f_inspiration')),
          value: c.inspiration,
          onChanged: (v) => st.change('inspiration', v),
        ),

        // Ventaja / desventaja: afecta a los ataques de esta pestaña.
        SegmentedButton<RollMode>(
          segments: [
            ButtonSegment(value: RollMode.disadvantage, label: Text(L.t('disadvantage'))),
            ButtonSegment(value: RollMode.normal, label: Text(L.t('normal'))),
            ButtonSegment(value: RollMode.advantage, label: Text(L.t('advantage'))),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),

        SectionTitle(
          L.t('attacks'),
          trailing: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(L.t('add_weapon')),
            onPressed: () => addItem(context, kind: 'weapon'),
          ),
        ),
        if (weapons.isEmpty)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(L.d('no_weapons')),
          ),
        for (final w in weapons) WeaponRollCard(w: w, mode: _mode),

        if (magic) ...[
          SectionTitle(
            L.t('spells_roll'),
            trailing: TextButton(
              onPressed: c.slotsUsed.isEmpty && c.pactUsed == 0 ? null : st.restoreSlots,
              child: Text(L.t('long_rest')),
            ),
          ),
          // Espacios: disponibles / totales; tocar un círculo gasta o recupera.
          for (final lvl in slotLevels) SlotRow(level: lvl),
          if (c.pactSlots > 0) const SlotRow(level: 0),
          if (prepared.isEmpty)
            Wrap(
              children: [
                ActionChip(
                  avatar: const Icon(Icons.casino, size: 16),
                  label: Text('${L.t('spell_attack')} ${sign(spellAttackBonus(c))}'),
                  onPressed: () => showRoll(
                    context,
                    st.doRoll('1d20${sign(spellAttackBonus(c))}',
                        label: L.t('spell_attack'), mode: _mode),
                    breakdown: spellAttackBreakdown(c, spellClassOf(c).castAbility,
                        manual: c.overrides.containsKey(spellOverrideKey(c, spellClassOf(c), 'spellAtk'))),
                  ),
                ),
              ],
            ),
          for (final e in prepared) SpellRollCard(spell: e.spell!, cls: e.cls, mode: _mode),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
