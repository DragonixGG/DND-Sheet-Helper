import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../models/spell.dart';
import '../state/app_state.dart';
import 'spell_card.dart';
import 'spell_catalog_page.dart';
import 'spell_form_page.dart';
import 'widgets.dart';

/// Abre el catálogo para añadir hechizos (lo usa el botón + de la barra).
void openSpellCatalog(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SpellCatalogPage()),
    );

class SpellsTab extends StatelessWidget {
  const SpellsTab({super.key});

  Future<void> _pickAbility(BuildContext context) async {
    final st = AppScope.of(context);
    final k = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(L.t('cast_ability')),
        children: [
          for (final a in abilityKeys)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, a),
              child: Text(L.t('ab_$a')),
            ),
        ],
      ),
    );
    if (k != null) st.change('castAbility', k);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final entries = [
      for (final e in c.spells)
        if (e.spell != null) e,
    ];
    final cantrips = entries.where((e) => e.spell!.level == 0).toList();
    final prepared = entries.where((e) => e.spell!.level > 0 && e.prepared).toList();
    final book = entries.where((e) => e.spell!.level > 0 && !e.prepared).toList();
    final slotLevels = [for (var i = 1; i <= 9; i++) if ((c.slots[i] ?? 0) > 0) i];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: StatBox(
                title: L.t('cast_ability'),
                value: L.t('abbr_${c.castAbility}'),
                onTap: () => _pickAbility(context),
              ),
            ),
            Expanded(
              child: StatBox(
                title: L.t('spell_attack'),
                value: sign(spellAttackBonus(c)),
                onTap: () => editFields(context, L.t('spell_attack'), [
                  FieldSpec('ovr:spellAtk', L.t('manual_bonus'), c.overrides['spellAtk'],
                      type: 'int', nullable: true),
                ]),
              ),
            ),
            Expanded(
              child: StatBox(
                title: L.t('spell_dc'),
                value: '${spellSaveDc(c)}',
                onTap: () => editFields(context, L.t('spell_dc'), [
                  FieldSpec('ovr:spellDc', L.t('manual_bonus'), c.overrides['spellDc'],
                      type: 'int', nullable: true),
                ]),
              ),
            ),
          ],
        ),

        SectionTitle(
          L.t('spell_slots'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => editFields(context, L.t('edit_slots'), [
                  for (var i = 1; i <= 9; i++)
                    FieldSpec('slots:$i', '${L.t('slots_level')} $i', c.slots[i] ?? 0, type: 'int'),
                ]),
                child: Text(L.t('edit_slots')),
              ),
              TextButton(
                onPressed: c.slotsUsed.isEmpty ? null : st.restoreSlots,
                child: Text(L.t('long_rest')),
              ),
            ],
          ),
        ),
        if (slotLevels.isEmpty)
          Text(L.d('slots_hint'), style: Theme.of(context).textTheme.bodySmall)
        else ...[
          for (final lvl in slotLevels) _SlotRow(level: lvl),
          Text(L.d('slots_hint'), style: Theme.of(context).textTheme.bodySmall),
        ],

        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(L.d('no_spells'), textAlign: TextAlign.center),
          ),
        if (cantrips.isNotEmpty) ...[
          SectionTitle('${L.t('cantrips')} (${cantrips.length})'),
          for (final e in cantrips) _SpellTile(e),
        ],
        if (prepared.isNotEmpty) ...[
          SectionTitle('${L.t('prepared')} (${prepared.length})'),
          for (final e in prepared) _SpellTile(e),
        ],
        if (book.isNotEmpty) ...[
          SectionTitle('${L.t('spellbook')} (${book.length})'),
          for (final e in book) _SpellTile(e),
        ],
        const SizedBox(height: 80),
      ],
    );
  }
}

/// Fila de espacios de un nivel: círculos llenos = disponibles, vacíos = gastados.
class _SlotRow extends StatelessWidget {
  const _SlotRow({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final max = st.character.slots[level] ?? 0;
    final used = (st.character.slotsUsed[level] ?? 0).clamp(0, max);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text('${L.t('level_n')} $level', style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (var i = 0; i < max; i++)
                  GestureDetector(
                    onTap: () => st.toggleSlot(level, i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < max - used ? cs.primary : Colors.transparent,
                        border: Border.all(color: cs.primary, width: 2),
                        boxShadow: i < max - used
                            ? [BoxShadow(color: cs.primary.withAlpha(90), blurRadius: 6)]
                            : null,
                      ),
                      child: i < max - used
                          ? Icon(Icons.auto_awesome, size: 16, color: cs.onPrimary)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          Text('${max - used}/$max'),
        ],
      ),
    );
  }
}

class _SpellTile extends StatelessWidget {
  const _SpellTile(this.e);
  final SpellEntry e;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = e.spell!;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: schoolColor(s.school)),
            Expanded(
              child: ListTile(
                dense: true,
                title: Text(s.name),
                subtitle: Text(
                  [
                    spellLevelLabel(s),
                    L.t('school_${s.school}'),
                    if (s.concentration) 'C',
                    if (s.ritual) 'R',
                  ].join(' · '),
                ),
                onTap: () => _openCard(context, st),
                trailing: s.level == 0
                    ? null
                    : Tooltip(
                        message: L.t('prepared'),
                        child: Switch(
                          value: e.prepared,
                          onChanged: (v) => st.setPrepared(e.id, v),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCard(BuildContext context, AppState st) {
    final s = e.spell!;
    showSpellDialog(
      context,
      s,
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.delete_outline),
          label: Text(L.t('remove_spell')),
          onPressed: () {
            st.removeSpell(e.id);
            Navigator.pop(context);
          },
        ),
        TextButton.icon(
          icon: const Icon(Icons.edit),
          label: Text(L.t('edit_spell')),
          onPressed: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SpellFormPage(entry: e)),
            );
          },
        ),
      ],
    );
  }
}
