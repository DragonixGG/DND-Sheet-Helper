import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'gear_tab.dart';
import 'widgets.dart';

/// Combate: CA, iniciativa, velocidad, PV y armas. Todo se edita al tocar;
/// las tiradas están en la pestaña Dados.
class CombatTab extends StatelessWidget {
  const CombatTab({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final weapons = c.items.where((i) => i.kind == 'weapon').toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: StatBox(
                title: L.t('f_ac'),
                value: '${armorClass(c)}',
                sub: c.overrides.containsKey('ac') ? L.t('manual') : c.acFormula,
                onTap: () => editFields(context, L.t('f_ac'), [
                  FieldSpec('acFormula', L.t('f_acFormula'), c.acFormula,
                      hint: L.d('ac_formula_hint')),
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
        for (final w in weapons) _WeaponCard(w),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _WeaponCard extends StatelessWidget {
  const _WeaponCard(this.w);
  final Item w;

  @override
  Widget build(BuildContext context) {
    final bonus = attackBonus(AppScope.of(context).character, w);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.gavel),
        title: Text(w.name),
        subtitle: Text(
          '${L.t('attack')} ${sign(bonus)}  ·  ${L.t('damage')} ${w.damage.isEmpty ? '—' : w.damage}'
          '${w.nat20Damage != null ? '\n${L.t('nat20_damage')}: ${w.nat20Damage}' : ''}'
          '${w.notes.isNotEmpty ? '\n${w.notes}' : ''}',
        ),
        isThreeLine: w.nat20Damage != null || w.notes.isNotEmpty,
        trailing: const Icon(Icons.edit, size: 18),
        onTap: () => editItem(context, w),
      ),
    );
  }
}
