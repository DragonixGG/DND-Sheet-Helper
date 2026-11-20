import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../models/character.dart';
import '../models/spell.dart';
import '../state/app_state.dart';

/// Crea un hechizo propio o edita uno que ya está en la hoja (todo se puede escribir a mano).
/// Al editar un hechizo del catálogo se guarda una copia propia en la hoja.
class SpellFormPage extends StatefulWidget {
  const SpellFormPage({super.key, this.entry});
  final SpellEntry? entry;

  @override
  State<SpellFormPage> createState() => _SpellFormPageState();
}

class _SpellFormPageState extends State<SpellFormPage> {
  late final Spell _base;
  late final Map<String, TextEditingController> _c;
  late int _level;
  late String _school;
  late bool _conc, _ritual;
  late Set<String> _classes;

  @override
  void initState() {
    super.initState();
    final s = widget.entry?.spell;
    _base = s ?? Spell(id: 'custom-${newId()}');
    _level = _base.level;
    _school = _base.school;
    _conc = _base.concentration;
    _ritual = _base.ritual;
    _classes = {..._base.classes};
    _c = {
      'name': TextEditingController(text: _base.name),
      'cast': TextEditingController(text: _base.castTime.isEmpty ? '1 action' : _base.castTime),
      'range': TextEditingController(text: _base.range),
      'comp': TextEditingController(text: _base.components),
      'mat': TextEditingController(text: _base.material),
      'dur': TextEditingController(text: _base.duration.isEmpty ? 'Instantaneous' : _base.duration),
      'desc': TextEditingController(text: _base.desc),
      'higher': TextEditingController(text: _base.higher),
      'dmg': TextEditingController(text: _base.damage),
    };
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(String key, String label, {int lines = 1, String? hint}) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: TextField(
          controller: _c[key],
          minLines: lines,
          maxLines: lines == 1 ? 1 : null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: label, hintText: hint),
        ),
      );

  void _save() {
    final name = _c['name']!.text.trim();
    if (name.isEmpty) return;
    final st = AppScope.of(context);
    final spell = Spell(
      id: _base.id,
      name: name,
      level: _level,
      school: _school,
      castTime: _c['cast']!.text.trim(),
      range: _c['range']!.text.trim(),
      components: _c['comp']!.text.trim(),
      material: _c['mat']!.text.trim(),
      duration: _c['dur']!.text.trim(),
      concentration: _conc,
      ritual: _ritual,
      desc: _c['desc']!.text.trim(),
      higher: _c['higher']!.text.trim(),
      classes: _classes.toList(),
      damage: _c['dmg']!.text.trim(),
    );
    final e = widget.entry;
    if (e != null) {
      e.custom = spell;
      st.touchSpells();
    } else {
      st.addSpell(SpellEntry(id: spell.id, prepared: _level == 0, custom: spell));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? L.t('new_spell') : L.t('edit_spell')),
        actions: [
          IconButton(icon: const Icon(Icons.check), tooltip: L.t('save'), onPressed: _save),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _c['name'],
            autofocus: widget.entry == null,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: L.t('spell_name')),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _level,
                  decoration: InputDecoration(labelText: L.t('f_level_short')),
                  items: [
                    DropdownMenuItem(value: 0, child: Text(L.t('cantrip'))),
                    for (var i = 1; i <= 9; i++) DropdownMenuItem(value: i, child: Text('$i')),
                  ],
                  onChanged: (v) => setState(() => _level = v ?? 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _school,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'School'),
                  items: [
                    for (final s in spellSchools)
                      DropdownMenuItem(value: s, child: Text(L.t('school_$s'))),
                  ],
                  onChanged: (v) => setState(() => _school = v ?? 'evocation'),
                ),
              ),
            ],
          ),
          _field('cast', L.t('cast_time')),
          _field('range', L.t('range')),
          _field('comp', L.t('components'), hint: 'V, S, M'),
          _field('mat', L.t('spell_material')),
          _field('dur', L.t('duration')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(L.t('concentration')),
            value: _conc,
            onChanged: (v) => setState(() => _conc = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(L.t('ritual')),
            value: _ritual,
            onChanged: (v) => setState(() => _ritual = v),
          ),
          _field('desc', L.t('spell_desc'), lines: 6),
          _field('higher', L.t('spell_higher'), lines: 3),
          _field('dmg', L.t('spell_damage'), hint: '2d6, 1d10+CHA'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            children: [
              for (final c in spellClasses)
                FilterChip(
                  label: Text(L.t('class_$c')),
                  selected: _classes.contains(c),
                  onSelected: (v) => setState(() => v ? _classes.add(c) : _classes.remove(c)),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
