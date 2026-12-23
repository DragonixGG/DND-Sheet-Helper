import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../i18n/spell_view.dart';
import '../logic/breakdown.dart';
import '../logic/dice.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../models/spell.dart';
import '../state/app_state.dart';
import 'gear_tab.dart';
import 'spell_card.dart';
import 'widgets.dart';

/// Arma en Combate: tocar el nombre (o el lápiz) edita; los botones tiran ataque y daño.
class WeaponRollCard extends StatelessWidget {
  const WeaponRollCard({super.key, required this.w, required this.mode});
  final Item w;
  final RollMode mode;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final bonus = attackBonus(st.character, w);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.casino),
                  label: Text('${L.t('attack')} ${sign(bonus)}'),
                  onPressed: () {
                    RollResult? roll() => st.doRoll(
                          '1d20${sign(bonus)}',
                          label: '${w.name} (${L.t('attack')})',
                          mode: mode,
                          nat20Note: w.nat20Damage == null
                              ? null
                              : '${L.t('nat20_damage')}: ${w.nat20Damage}',
                        );
                    showRoll(context, roll(),
                        reroll: roll, breakdown: formulaBreakdown(st.character, w.attackFormula));
                  },
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.bolt),
                  label: Text(L.t('damage')),
                  onPressed: w.damage.isEmpty
                      ? null
                      : () {
                          RollResult? roll() => st.doRoll(w.damage, label: '${w.name} (${L.t('damage')})');
                          showRoll(context, roll(),
                              reroll: roll, breakdown: formulaBreakdown(st.character, w.damage));
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiradas de un hechizo preparado, escaladas automáticamente:
/// - Trucos: al nivel del personaje (más dados o más rayos).
/// - Hechizos con nivel: al espacio con el que se lanzan (el más bajo que tenga
///   la hoja; si hay varios niveles de espacio, se puede elegir). El aumento se lee
///   del texto "At Higher Levels" de cualquier hechizo (ver `upcastSpell`).
class SpellRollCard extends StatefulWidget {
  const SpellRollCard({super.key, required this.spell, required this.mode, this.cls = ''});
  final Spell spell;

  /// Clase del hechizo (multiclase): da el ataque y la CD. Vacío = la primera lanzadora.
  final String cls;
  final RollMode mode;

  @override
  State<SpellRollCard> createState() => _SpellRollCardState();
}

class _SpellRollCardState extends State<SpellRollCard> {
  int? _slot;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final s = widget.spell;
    final mode = widget.mode;
    final slots = castSlotOptions(c, s);
    final slot = (_slot != null && slots.contains(_slot)) ? _slot! : slots.first;
    final up = upcastSpell(s, slot);
    final cantrip = s.level == 0;
    final beams = cantrip ? beamCount(c, s) : up.count;
    final dmg = cantrip ? scaledDamage(c, s) : up.damage;
    final attack = isAttackSpell(s);
    final bonus = spellAttackBonus(c, widget.cls);
    // Con varias clases lanzadoras se dice de cuál sale la característica.
    final castCls = spellClassOf(c, widget.cls);
    final attackWhy = spellAttackBreakdown(c, castCls.castAbility,
        manual: c.overrides.containsKey(spellOverrideKey(c, castCls, 'spellAtk')),
        className: spellcastingClasses(c).length > 1 ? castCls.name : '');
    final slotLabel = L.t('cast_slot').replaceAll('%s', '$slot');
    final name = spellName(s);
    // Las notas se calculan siempre con el texto en inglés; luego se muestran en el idioma elegido:
    // casos conocidos con frases de la app, el resto con la traducción de fábrica o la automática.
    final tr = spellTranslation(s);
    final ownTr = L.lang != AppLang.en && tr != null && tr.origin != TrOrigin.auto;
    String note;
    if (cantrip) {
      final en = cantripLevelNote(c, s);
      final es = ownTr && en.isNotEmpty
          ? cantripNoteIn(tr.higher.isNotEmpty ? tr.higher : tr.desc, c.level, es: true)
          : '';
      note = es.isNotEmpty ? es : noteText(en);
    } else if (!up.improved) {
      note = '';
    } else if (up.extraDice.isNotEmpty && s.damage.isNotEmpty) {
      note = '${L.t('damage')} +${up.extraDice} (${s.damage} → ${up.damage})';
    } else if (up.extraTargets > 0) {
      note = up.extraTargets == 1
          ? L.t('up_target')
          : L.t('up_targets').replaceAll('%s', '${up.extraTargets}');
    } else if (up.extraCount > 0) {
      note = L.t('up_projectiles')
          .replaceAll('%s', '${up.extraCount}')
          .replaceAll('%t', '${up.projectiles}');
    } else {
      note = ownTr && tr.higher.isNotEmpty ? tr.higher : noteText(up.note);
    }
    final noteHead = cantrip ? '${L.t('level_n')} ${c.level}' : slotLabel;
    final save = spellSaveAbility(s);
    final alt = cantrip ? altDamage(c, s) : upcastFormula(altDamage(c, s), up);
    final times = beams > 1 ? ' ×$beams' : '';

    // Desglose del daño principal: escalado del truco o del espacio, y atributos de la fórmula.
    final dmgWhy = cantrip
        ? spellDamageBreakdown(c, s.damage, dmg, why: '${L.t('level_n')} ${c.level}')
        : spellDamageBreakdown(c, s.damage, dmg, extraDice: up.extraDice, why: slotLabel);

    // Hechizos con varios daños (Ice Knife: perforante y luego frío): cada uno con su botón y su tipo.
    String typesLabel(Set<String> types) => types.map((t) => L.t('dt_$t').toLowerCase()).join(' / ');
    final parts = up.others.isEmpty ? const <DamagePart>[] : damageParts(s);
    final mainType = parts.isEmpty ? '' : typesLabel(parts[mainDamageIndex(s, parts)].types);

    // Tira [n] veces el daño (un dado por rayo) y lo suma.
    void rollDamage(String formula, {String extra = '', int? n, String breakdown = ''}) {
      final count = n ?? beams;
      final label = '$name (${L.t('damage')}${extra.isEmpty ? '' : ', $extra'})';
      List<RollResult?> roll() => [for (var i = 0; i < count; i++) st.doRoll(formula, label: label)];
      showRolls(context, label, roll(),
          itemLabel: L.t('beam'), showSum: true, reroll: roll, breakdown: breakdown);
    }

    // Un solo botón tira los ataques de todos los rayos. Con varios rayos se marcan los que
    // impactan y el daño se tira solo para esos (en dos pasos).
    void rollAttack() {
      final label = '$name (${L.t('attack')})';
      List<RollResult?> roll() =>
          [for (var i = 0; i < beams; i++) st.doRoll('1d20${sign(bonus)}', label: label, mode: mode)];
      showRolls(
        context,
        label,
        roll(),
        itemLabel: L.t('beam'),
        reroll: roll,
        onHits: beams > 1 && dmg.isNotEmpty ? (hits) => rollDamage(dmg, n: hits, breakdown: dmgWhy) : null,
        breakdown: attackWhy,
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tocar el nombre abre la carta del hechizo.
          InkWell(
            onTap: () => showSpellDialog(context, s),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 4),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 36,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: schoolColor(s.school),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          [
                            spellLevelLabel(s),
                            if (!cantrip) slotLabel.toLowerCase(),
                            if (beams > 1) '$beams ${L.t('beams')}',
                            if (spellcastingClasses(c).length > 1) spellClassOf(c, widget.cls).name,
                          ].join(' · '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.style, size: 20, color: Theme.of(context).colorScheme.primary),
                ],
              ),
            ),
          ),
          // Varios niveles de espacio en la hoja: se elige con cuál se lanza.
          if (slots.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 12, 4),
              child: Wrap(
                spacing: 6,
                children: [
                  for (final l in slots)
                    ChoiceChip(
                      label: Text('$l'),
                      selected: l == slot,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _slot = l),
                    ),
                ],
              ),
            ),
          if (note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 12, 4),
              child: Text(
                '$noteHead: $note',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                // Todos los hechizos tienen su tirada de ataque (el DM puede pedirla);
                // en los que piden "spell attack" es el botón principal.
                if (attack)
                  FilledButton.icon(
                    icon: const Icon(Icons.casino),
                    label: Text('${L.t('attack')} ${sign(bonus)}$times'),
                    onPressed: rollAttack,
                  )
                else
                  OutlinedButton.icon(
                    icon: const Icon(Icons.casino),
                    label: Text('${L.t('attack')} ${sign(bonus)}$times'),
                    onPressed: rollAttack,
                  ),
                if (save.isNotEmpty)
                  // La salvación la tira el objetivo (el DM) contra tu CD.
                  Chip(
                    avatar: const Icon(Icons.shield_outlined, size: 18),
                    label: Text(
                        '${L.t('abbr_$save')} ${L.t('save_vs')} · ${L.t('dc')} ${spellSaveDc(c, widget.cls)}'),
                  ),
                if (dmg.isNotEmpty)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.bolt),
                    label: Text('${L.t('damage')} $dmg$times${mainType.isEmpty ? '' : ' ($mainType)'}'),
                    onPressed: () => rollDamage(dmg, extra: mainType, breakdown: dmgWhy),
                  ),
                for (final o in up.others)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.bolt),
                    label: Text('${L.t('damage')} ${o.dice} (${typesLabel(o.types)})'),
                    onPressed: () => rollDamage(o.dice,
                        n: 1,
                        extra: typesLabel(o.types),
                        breakdown:
                            spellDamageBreakdown(c, o.base, o.dice, extraDice: o.extraDice, why: slotLabel)),
                  ),
                if (alt.isNotEmpty)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.bolt),
                    label: Text('$alt (${L.t('if_hurt')})'),
                    onPressed: () => rollDamage(alt,
                        extra: L.t('if_hurt'), breakdown: spellDamageBreakdown(c, '', alt)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
