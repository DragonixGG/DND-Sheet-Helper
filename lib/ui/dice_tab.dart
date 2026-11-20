import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../i18n/spell_view.dart';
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
        // Todos los hechizos preparados, cada uno con su ataque (d20 + ataque de hechizo).
        if (!c.spells.any((e) => e.prepared && e.spell != null))
          _chips([(L.t('spell_attack'), spellAttackBonus(c))]),
        for (final e in c.spells)
          if (e.spell != null && e.prepared) _SpellRollCard(spell: e.spell!, mode: _mode),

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

/// Tiradas de un hechizo preparado, escaladas automáticamente:
/// - Trucos: al nivel del personaje (más dados o más rayos).
/// - Hechizos con nivel: al espacio con el que se lanzan (el más bajo que tenga
///   la hoja; si hay varios niveles de espacio, se puede elegir). El aumento se lee
///   del texto "At Higher Levels" de cualquier hechizo (ver `upcastSpell`).
class _SpellRollCard extends StatefulWidget {
  const _SpellRollCard({required this.spell, required this.mode});
  final Spell spell;
  final RollMode mode;

  @override
  State<_SpellRollCard> createState() => _SpellRollCardState();
}

class _SpellRollCardState extends State<_SpellRollCard> {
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
    final bonus = spellAttackBonus(c);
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

    // Un solo botón tira todos los rayos a la vez (cada uno con su d20 y su daño).
    void rollAttack() {
      final label = '$name (${L.t('attack')})';
      showRolls(
        context,
        label,
        [for (var i = 0; i < beams; i++) st.doRoll('1d20${sign(bonus)}', label: label, mode: mode)],
        itemLabel: L.t('beam'),
      );
    }

    void rollDamage(String formula, {String extra = ''}) {
      final label = '$name (${L.t('damage')}${extra.isEmpty ? '' : ', $extra'})';
      showRolls(
        context,
        label,
        [for (var i = 0; i < beams; i++) st.doRoll(formula, label: label)],
        itemLabel: L.t('beam'),
        showSum: true,
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tocar el nombre abre la carta del hechizo sin salir de Dados.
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
                        '${L.t('abbr_$save')} ${L.t('save_vs')} · ${L.t('dc')} ${spellSaveDc(c)}'),
                  ),
                if (dmg.isNotEmpty)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.bolt),
                    label: Text('${L.t('damage')} $dmg$times'),
                    onPressed: () => rollDamage(dmg),
                  ),
                if (alt.isNotEmpty)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.bolt),
                    label: Text('$alt (${L.t('if_hurt')})'),
                    onPressed: () => rollDamage(alt, extra: L.t('if_hurt')),
                  ),
              ],
            ),
          ),
        ],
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
