import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../i18n/spell_view.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../models/spell.dart';
import '../state/app_state.dart';
import 'spell_card.dart';
import 'spell_board.dart';
import 'spell_catalog_page.dart';
import 'widgets.dart';

/// Abre el catálogo para añadir hechizos (lo usa el botón + de la barra).
void openSpellCatalog(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SpellCatalogPage()),
    );

class SpellsTab extends StatelessWidget {
  const SpellsTab({super.key});

  Future<void> _pickAbility(BuildContext context, ClassLevel k) async {
    final st = AppScope.of(context);
    final a = await showDialog<String>(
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
    if (a != null) st.change('cls:${k.id}:cast', a);
  }

  /// Característica, ataque y CD de una clase (con multiclase, una fila por clase lanzadora).
  Widget _castRow(BuildContext context, Character c, ClassLevel k) {
    final atkKey = spellOverrideKey(c, k, 'spellAtk');
    final dcKey = spellOverrideKey(c, k, 'spellDc');
    return Row(
      children: [
        Expanded(
          child: StatBox(
            title: L.t('cast_ability'),
            value: L.t('abbr_${k.castAbility}'),
            onTap: () => _pickAbility(context, k),
          ),
        ),
        Expanded(
          child: StatBox(
            title: L.t('spell_attack'),
            value: sign(spellAttackBonus(c, k.id)),
            onTap: () => editFields(context, L.t('spell_attack'), [
              FieldSpec('ovr:$atkKey', L.t('manual_bonus'), c.overrides[atkKey], type: 'int', nullable: true),
            ]),
          ),
        ),
        Expanded(
          child: StatBox(
            title: L.t('spell_dc'),
            value: '${spellSaveDc(c, k.id)}',
            onTap: () => editFields(context, L.t('spell_dc'), [
              FieldSpec('ovr:$dcKey', L.t('manual_bonus'), c.overrides[dcKey], type: 'int', nullable: true),
            ]),
          ),
        ),
      ],
    );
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
    final casters = spellcastingClasses(c);
    final used = c.slotsUsed.isNotEmpty || c.pactUsed > 0;

    final cards = st.settings.spellCards;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, icon: const Icon(Icons.style), label: Text(L.t('view_cards'))),
            ButtonSegment(value: false, icon: const Icon(Icons.list), label: Text(L.t('view_list'))),
          ],
          selected: {cards},
          onSelectionChanged: (s) => st.updateSettings(spellCards: s.first),
        ),
        const SizedBox(height: 8),
        if (casters.length < 2)
          _castRow(context, c, spellClassOf(c))
        else
          for (final k in casters) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(k.name, style: Theme.of(context).textTheme.labelLarge),
            ),
            _castRow(context, c, k),
          ],

        SectionTitle(
          L.t('spell_slots'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => editSlots(context),
                child: Text(L.t('edit_slots')),
              ),
              TextButton(
                onPressed: used ? st.restoreSlots : null,
                child: Text(L.t('long_rest')),
              ),
            ],
          ),
        ),
        for (final lvl in slotLevels) SlotRow(level: lvl),
        if (c.pactSlots > 0) const SlotRow(level: 0),
        Text(L.d('slots_hint'), style: Theme.of(context).textTheme.bodySmall),

        if (cards) const SpellBoard(),
        if (!cards && entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(L.d('no_spells'), textAlign: TextAlign.center),
          ),
        if (!cards && cantrips.isNotEmpty) ...[
          SectionTitle('${L.t('cantrips')} (${cantrips.length})'),
          for (final e in cantrips) _SpellTile(e),
        ],
        if (!cards && prepared.isNotEmpty) ...[
          SectionTitle('${L.t('prepared')} (${prepared.length})'),
          for (final e in prepared) _SpellTile(e),
        ],
        if (!cards && book.isNotEmpty) ...[
          SectionTitle('${L.t('spellbook')} (${book.length})'),
          for (final e in book) _SpellTile(e),
        ],
        const SizedBox(height: 80),
      ],
    );
  }
}

/// Edita los espacios máximos: +/−, escribir el número o dejarlos automáticos
/// (según clase, subclase y nivel). Cambiar un número a mano apaga el automático.
/// Si hay espacios de pacto aparte (o un Brujo en la multiclase), también esos.
Future<void> editSlots(BuildContext context) async {
  final st = AppScope.of(context);
  final c = st.character;
  final showPact = c.pactSlots > 0 ||
      (c.isMulticlass && c.classes.any((k) => casterKind(k.name, k.subclass) == 'pact'));
  final res = await showDialog<(Map<int, int>, bool, (int, int))>(
    context: context,
    builder: (_) => SlotsDialog(
      initial: c.slots,
      auto: c.slotsAuto,
      computed: slotsForClass(c),
      pact: showPact ? (c.pactSlots, c.pactLevel) : null,
      computedPact: pactSlotsFor(c),
    ),
  );
  if (res == null) return;
  st.setSlots(res.$1, auto: res.$2, pact: showPact ? res.$3 : null);
}

class SlotsDialog extends StatefulWidget {
  const SlotsDialog({
    super.key,
    required this.initial,
    required this.auto,
    required this.computed,
    this.pact,
    this.computedPact = (0, 0),
  });
  final Map<int, int> initial;
  final Map<int, int> computed;
  final bool auto;

  /// Espacios de pacto aparte (cantidad, nivel); null = no se muestran.
  final (int, int)? pact;
  final (int, int) computedPact;

  @override
  State<SlotsDialog> createState() => _SlotsDialogState();
}

class _SlotsDialogState extends State<SlotsDialog> {
  late bool _auto = widget.auto;
  late final List<TextEditingController> _ctl = [
    for (var i = 1; i <= 9; i++)
      TextEditingController(text: '${(widget.auto ? widget.computed[i] : widget.initial[i]) ?? 0}'),
  ];

  // Pacto aparte: cantidad y nivel.
  late final _pactCount = TextEditingController(
      text: '${widget.auto ? widget.computedPact.$1 : (widget.pact?.$1 ?? 0)}');
  late final _pactLevel = TextEditingController(
      text: '${widget.auto ? widget.computedPact.$2 : (widget.pact?.$2 ?? 0)}');

  @override
  void dispose() {
    for (final c in _ctl) {
      c.dispose();
    }
    _pactCount.dispose();
    _pactLevel.dispose();
    super.dispose();
  }

  int _value(int i) => int.tryParse(_ctl[i].text.trim()) ?? 0;
  int _num(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  void _set(int i, int v) {
    setState(() {
      _ctl[i].text = '${v < 0 ? 0 : v}';
      _auto = false;
    });
  }

  void _setAuto(bool v) {
    setState(() {
      _auto = v;
      if (v) {
        for (var i = 0; i < 9; i++) {
          _ctl[i].text = '${widget.computed[i + 1] ?? 0}';
        }
        _pactCount.text = '${widget.computedPact.$1}';
        _pactLevel.text = '${widget.computedPact.$2}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(L.t('edit_slots')),
      content: SizedBox(
        width: 320,
        child: ListView(
          shrinkWrap: true,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(L.t('slots_auto')),
              subtitle: Text(widget.computed.isEmpty ? L.d('slots_auto_none') : L.d('slots_auto_d')),
              value: _auto,
              onChanged: _setAuto,
            ),
            for (var i = 0; i < 9; i++)
              Row(
                children: [
                  SizedBox(width: 64, child: Text('${L.t('level_n')} ${i + 1}')),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: '−1',
                    onPressed: _value(i) > 0 ? () => _set(i, _value(i) - 1) : null,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _ctl[i],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(isDense: true),
                      onChanged: (_) => setState(() => _auto = false),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: '+1',
                    onPressed: () => _set(i, _value(i) + 1),
                  ),
                ],
              ),
            if (widget.pact != null) ...[
              const Divider(),
              Text(L.t('pact'), style: Theme.of(context).textTheme.labelLarge),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('pact_count'),
                      controller: _pactCount,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(isDense: true, labelText: L.t('f_pactSlots')),
                      onChanged: (_) => setState(() => _auto = false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('pact_level'),
                      controller: _pactLevel,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(isDense: true, labelText: L.t('f_pactLevel')),
                      onChanged: (_) => setState(() => _auto = false),
                    ),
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
          onPressed: () => Navigator.pop(context, (
            {for (var i = 0; i < 9; i++) if (_value(i) > 0) i + 1: _value(i)},
            _auto,
            (_num(_pactCount), _num(_pactLevel)),
          )),
          child: Text(L.t('save')),
        ),
      ],
    );
  }
}

/// Fila de espacios de un nivel: círculos llenos = disponibles, vacíos = gastados.
/// [level] 0 = espacios de pacto aparte (multiclase de Brujo).
class SlotRow extends StatelessWidget {
  const SlotRow({super.key, required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final c = st.character;
    final pact = level == 0;
    final max = pact ? c.pactSlots : c.slots[level] ?? 0;
    final used = (pact ? c.pactUsed : c.slotsUsed[level] ?? 0).clamp(0, max);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              pact ? '${L.t('pact')} ${c.pactLevel}' : '${L.t('level_n')} $level',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (var i = 0; i < max; i++)
                  GestureDetector(
                    onTap: () => pact ? st.togglePact(i) : st.toggleSlot(level, i),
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
                title: Text(spellName(s)),
                subtitle: Text(
                  [
                    spellLevelLabel(s),
                    L.t('school_${s.school}'),
                    if (s.concentration) 'C',
                    if (s.ritual) 'R',
                    if (spellcastingClasses(st.character).length > 1) spellClassOf(st.character, e.cls).name,
                  ].join(' · '),
                ),
                onTap: () => openSpellEntry(context, e),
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

}
