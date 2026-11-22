import 'dart:math';

import 'package:flutter/material.dart';

import '../data/wikidot.dart';
import '../data/wikidot_class.dart';
import '../i18n/l10n.dart';
import '../logic/choices.dart';
import '../logic/creator.dart';
import '../logic/dice.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'ability_roll.dart';
import 'choice_board.dart';
import 'spell_catalog_page.dart';
import 'widgets.dart';
import 'wiki_picker.dart';

/// Abre el creador paso a paso sobre el personaje activo (que debería estar en creación).
Future<void> openCreator(BuildContext context, {Random? rng}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CreatorPage(rng: rng)));

/// Pasos del creador, en orden.
const creatorSteps = [
  'race',
  'class',
  'abilities',
  'background',
  'skills',
  'choices',
  'spells',
  'equipment',
  'hp',
  'summary',
];

/// Creador paso a paso: raza, clase y nivel, atributos, trasfondo, habilidades, elecciones,
/// hechizos, equipo inicial, PV y resumen. Cada paso propone cambios con casillas y solo se
/// aplican los marcados al pulsar "Aplicar y seguir". Cualquier paso se puede saltar.
class CreatorPage extends StatefulWidget {
  const CreatorPage({super.key, this.rng});
  final Random? rng;

  @override
  State<CreatorPage> createState() => _CreatorPageState();
}

class _CreatorPageState extends State<CreatorPage> {
  final _wd = Wikidot.instance;
  int _step = 0;
  bool _busy = false;
  String? _error;

  // Raza
  WikiRace? _race;
  int _version = 0;
  List<Proposal> _raceProps = [];

  // Clase
  WikiClass? _cls;
  int _level = 1;
  WikiSubclassRef? _subRef;
  WikiSubclass? _sub;
  List<Proposal> _classProps = [];

  // Atributos
  Map<String, int>? _base;
  int _rollGen = 0; // cambia al tirar, para que los campos muestren los valores nuevos
  Set<String> _useIncrease = {};

  // Trasfondo
  WikiBackground? _bg;
  List<Proposal> _bgProps = [];

  // Habilidades
  final Set<String> _skillPicks = {};

  // Equipo: línea de la clase -> opción elegida (-1 = ninguna); partes del trasfondo marcadas.
  final Map<int, int> _eqChoice = {};
  final Set<int> _bgEqParts = {};
  bool _bgEqInit = false;

  // PV
  bool _hpRoll = false;
  List<int> _hpRolls = [];
  final _hpCtl = TextEditingController();
  bool _hpEdited = false;

  // Resumen
  final _nameCtl = TextEditingController();
  final _alignCtl = TextEditingController();

  @override
  void dispose() {
    _hpCtl.dispose();
    _nameCtl.dispose();
    _alignCtl.dispose();
    super.dispose();
  }

  AppState get _st => AppScope.of(context);
  Character get _c => _st.character;

  Future<T?> _load<T>(Future<T> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      return await f();
    } catch (e) {
      _error = '${L.t('wd_error')} ($e)';
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------- Elegir de wikidot ----------

  Future<void> _pickRace() async {
    final name = await pickWikiName(context, WikiKind.race);
    if (name == null || !mounted) return;
    final r = await _load(() => _wd.racePage(name));
    if (r == null || !mounted) return;
    setState(() {
      _race = r;
      _version = 0;
      _rebuildRace();
    });
  }

  void _rebuildRace() {
    final r = _race;
    _raceProps = r == null || r.versions.isEmpty ? [] : raceProposals(_c, r, r.versions[_version]);
    _useIncrease = {..._increases().keys};
  }

  Map<String, int> _increases() {
    final r = _race;
    if (r == null || r.versions.isEmpty) return const {};
    return raceIncreases(r, r.versions[_version]);
  }

  Future<void> _pickClass() async {
    final name = await pickWikiName(context, WikiKind.cls);
    if (name == null || !mounted) return;
    final cls = await _load(() => _wd.classPage(classSlug(name)));
    if (cls == null || !mounted) return;
    setState(() {
      _cls = cls;
      _subRef = subclassRefOf(cls, _c.subclass);
      _sub = _subRef == null ? null : _wd.subclassPages[_subRef!.path];
      if (_c.level > 1) _level = _c.level;
      _rebuildClass();
    });
  }

  Future<void> _pickSubclass(WikiSubclassRef? ref) async {
    setState(() {
      _subRef = ref;
      _sub = null;
      _rebuildClass();
    });
    if (ref == null) return;
    final sub = await _load(() => _wd.subclassPage(ref.path));
    if (sub == null || !mounted) return;
    setState(() {
      _sub = sub;
      _rebuildClass();
    });
  }

  void _rebuildClass() {
    final cls = _cls;
    _classProps = cls == null ? [] : classProposals(_c, cls, _level, subRef: _subRef, sub: _sub);
  }

  Future<void> _pickBackground() async {
    final name = await pickWikiName(context, WikiKind.background);
    if (name == null || !mounted) return;
    final b = await _load(() => _wd.backgroundPage(name));
    if (b == null || !mounted) return;
    setState(() {
      _bg = b;
      _bgProps = backgroundProposals(_c, b);
      _bgEqInit = false;
    });
  }

  // ---------- Aplicar ----------

  void _applyStep() {
    final st = _st;
    switch (creatorSteps[_step]) {
      case 'race':
        applyProposals(st, _raceProps);
      case 'class':
        applyProposals(st, _classProps);
      case 'abilities':
        final base = _base;
        if (base != null || _useIncrease.isNotEmpty) {
          final scores = finalScores(base ?? {for (final k in abilityKeys) k: _c.scores[k] ?? 10}, _increases(),
              _useIncrease);
          scores.forEach((k, v) => st.change('score:$k', v));
          // Los aumentos ya están sumados: no se vuelven a sumar si se repite el paso.
          _base = {for (final k in abilityKeys) k: scores[k]!};
          _useIncrease = {};
        }
      case 'background':
        applyProposals(st, _bgProps);
      case 'skills':
        for (final s in _skillPicks) {
          if ((_c.skillProf[s] ?? 0) == 0) st.change('skillProf:$s', 1);
        }
        _skillPicks.clear();
      case 'equipment':
        for (final item in _equipmentItems()) {
          st.changeEntity('item', item.id, item.toJson());
        }
        _eqChoice.clear();
        _bgEqParts.clear();
      case 'hp':
        final hp = int.tryParse(_hpCtl.text.trim());
        if (hp != null) {
          st.change('maxHp', hp);
          st.change('hp', hp);
        }
      case 'summary':
        if (_nameCtl.text.trim().isNotEmpty) st.change('name', _nameCtl.text.trim());
        if (_alignCtl.text.trim().isNotEmpty) st.change('alignment', _alignCtl.text.trim());
    }
  }

  void _next({required bool apply}) {
    if (apply) _applyStep();
    if (_step == creatorSteps.length - 1) {
      _st.finishCreation();
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _step++;
      _error = null;
      // Las propuestas se recalculan con la hoja actual (lo aplicado en pasos anteriores cuenta).
      switch (creatorSteps[_step]) {
        case 'class':
          _rebuildClass();
        case 'background':
          if (_bg != null) _bgProps = backgroundProposals(_c, _bg!);
        case 'hp':
          if (!_hpEdited) _hpCtl.text = _hpValue();
        case 'summary':
          _nameCtl.text = _c.name;
          _alignCtl.text = _c.alignment;
      }
    });
  }

  void _back() {
    if (_step == 0) return;
    setState(() {
      _step--;
      _error = null;
    });
  }

  // ---------- Equipo ----------

  List<Item> _equipmentItems() {
    final out = <Item>[];
    final lines = _cls?.equipment ?? const <String>[];
    for (var i = 0; i < lines.length; i++) {
      final opts = equipmentOptions(lines[i]);
      final pick = _eqChoice[i] ?? (opts.length == 1 ? 0 : -1);
      if (pick < 0 || pick >= opts.length) continue;
      out.add(itemFromText(_c, opts[pick]));
    }
    final parts = equipmentParts(_bg?.equipment ?? '');
    for (final i in _bgEqParts) {
      if (i < parts.length) out.add(itemFromText(_c, parts[i]));
    }
    return out;
  }

  // ---------- PV ----------

  int get _hitDie {
    if (_cls != null && _cls!.hitDie > 0) return _cls!.hitDie;
    final m = RegExp(r'd(\d+)').firstMatch(_c.hitDice);
    return m == null ? 0 : int.parse(m.group(1)!);
  }

  void _rollHp() {
    final hd = _hitDie;
    setState(() {
      _hpRoll = true;
      _hpRolls = [
        for (var l = 2; l <= _c.level; l++) rollDice('1d$hd', rng: widget.rng)?.total ?? 1,
      ];
      _hpEdited = false;
      _hpCtl.text = _hpValue();
    });
  }

  String _hpValue() {
    final hd = _hitDie;
    final con = conModOf(_c);
    final hp = _hpRoll ? rolledHp(hd, _hpRolls, con) : averageHp(hd, _c.level, con);
    return hp > 0 ? '$hp' : '';
  }

  // ---------- Interfaz ----------

  @override
  Widget build(BuildContext context) {
    final step = creatorSteps[_step];
    final last = _step == creatorSteps.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(L.t('creator')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${L.t('cr_step').replaceAll('%n', '${_step + 1}').replaceAll('%t', '${creatorSteps.length}')}'
              ' · ${L.t('cr_$step')}',
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (_busy) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          Expanded(
            child: ListView(
              key: ValueKey('step_$step'),
              padding: const EdgeInsets.all(12),
              children: _stepBody(step),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: L.t('cr_back'),
                icon: const Icon(Icons.arrow_back),
                onPressed: _step == 0 ? null : _back,
              ),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (!last)
                      TextButton(
                        key: const Key('cr_skip'),
                        onPressed: _busy ? null : () => _next(apply: false),
                        child: Text(L.t('cr_skip')),
                      ),
                    FilledButton(
                      key: const Key('cr_next'),
                      onPressed: _busy ? null : () => _next(apply: true),
                      child: Text(last ? L.t('finish_creation') : L.t('cr_apply_next')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _stepBody(String step) {
    switch (step) {
      case 'race':
        return _raceStep();
      case 'class':
        return _classStep();
      case 'abilities':
        return _abilitiesStep();
      case 'background':
        return _backgroundStep();
      case 'skills':
        return _skillsStep();
      case 'choices':
        return _choicesStep();
      case 'spells':
        return _spellsStep();
      case 'equipment':
        return _equipmentStep();
      case 'hp':
        return _hpStep();
      default:
        return _summaryStep();
    }
  }

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.bodySmall),
      );

  Widget _pickButton(String label, String current, VoidCallback onTap, Key key) => Card(
        child: ListTile(
          key: key,
          leading: const Icon(Icons.menu_book),
          title: Text(label),
          subtitle: current.isEmpty ? null : Text(current),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : onTap,
        ),
      );

  List<Widget> _proposalList(List<Proposal> props) => [
        if (props.isNotEmpty) ...[
          SectionTitle(L.t('cr_proposals')),
          _hint(L.d('cr_proposals_d')),
        ],
        for (final p in props) ProposalTile(p, onChanged: (v) => setState(() => p.checked = v)),
      ];

  List<Widget> _raceStep() {
    final r = _race;
    final versions = r?.versions ?? const <WikiRaceVersion>[];
    final v = versions.isEmpty ? null : versions[_version];
    return [
      _hint(L.d('creator_d')),
      _pickButton(L.t('cr_pick_race'), r?.name ?? '', _pickRace, const Key('cr_pick_race')),
      if (versions.length > 1)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: DropdownButtonFormField<int>(
            key: ValueKey('cr_version_${r!.slug}'),
            initialValue: _version,
            isExpanded: true,
            decoration: InputDecoration(labelText: L.t('cr_version')),
            items: [
              for (var i = 0; i < versions.length; i++)
                DropdownMenuItem(
                  value: i,
                  child: Text(
                    '${raceVersionLabel(versions[i]).isEmpty ? r.name : raceVersionLabel(versions[i])}'
                    '${versions[i].ua ? ' (UA)' : ''}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (i) => setState(() {
              _version = i ?? 0;
              _rebuildRace();
            }),
          ),
        ),
      if (v != null && v.abilityText.isNotEmpty)
        Card(
          child: ListTile(
            leading: const Icon(Icons.trending_up),
            title: Text(v.abilityText),
            subtitle: Text(L.d('cr_asi_note')),
          ),
        ),
      ..._proposalList(_raceProps),
    ];
  }

  List<Widget> _classStep() {
    final cls = _cls;
    return [
      _pickButton(L.t('cr_pick_class'), cls?.name ?? '', _pickClass, const Key('cr_pick_class')),
      if (cls != null) ...[
        Row(
          children: [
            Expanded(child: Text(L.t('f_level'), style: Theme.of(context).textTheme.titleMedium)),
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: _level <= 1
                  ? null
                  : () => setState(() {
                        _level--;
                        _rebuildClass();
                      }),
            ),
            Text('$_level', key: const Key('cr_level'), style: Theme.of(context).textTheme.titleLarge),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _level >= 20
                  ? null
                  : () => setState(() {
                        _level++;
                        _rebuildClass();
                      }),
            ),
          ],
        ),
        if (cls.subclasses.isNotEmpty)
          DropdownButtonFormField<String>(
            key: ValueKey('cr_sub_${cls.slug}'),
            initialValue: _subRef?.path ?? '',
            isExpanded: true,
            decoration: InputDecoration(
              labelText: cls.subclassLevel > 0
                  ? L.t('cr_subclass_at').replaceAll('%n', '${cls.subclassLevel}')
                  : L.t('f_subclass'),
              helperText: cls.subclassLevel > _level ? L.d('cr_subclass_later') : null,
            ),
            items: [
              DropdownMenuItem(value: '', child: Text(L.t('cr_no_subclass'))),
              for (final s in cls.subclasses)
                DropdownMenuItem(
                  value: s.path,
                  child: Text('${s.name}${s.ua ? ' (UA)' : ''}', overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (p) => _pickSubclass(
              p == null || p.isEmpty ? null : cls.subclasses.firstWhere((s) => s.path == p),
            ),
          ),
        if (cls.multiclass.isNotEmpty) _hint(cls.multiclass),
      ],
      ..._proposalList(_classProps),
    ];
  }

  List<Widget> _abilitiesStep() {
    final base = _base ?? {for (final k in abilityKeys) k: _c.scores[k] ?? 10};
    final inc = _increases();
    final total = finalScores(base, inc, _useIncrease);
    return [
      _hint(L.d('cr_abilities_d')),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          key: const Key('cr_roll_abilities'),
          icon: const Icon(Icons.casino),
          label: Text(L.t('roll_abilities')),
          onPressed: () async {
            final res = await showDialog<Map<String, int>>(
              context: context,
              builder: (_) => AbilityRollDialog(rng: widget.rng),
            );
            if (res == null || !mounted) return;
            setState(() {
              _base = {...base, ...res};
              _rollGen++;
            });
          },
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          const Expanded(flex: 3, child: SizedBox()),
          Expanded(flex: 2, child: Text(L.t('cr_base'), textAlign: TextAlign.center)),
          Expanded(flex: 3, child: Text(L.t('cr_race_bonus'), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text(L.t('cr_total'), textAlign: TextAlign.center)),
        ],
      ),
      for (final k in abilityKeys)
        Row(
          children: [
            Expanded(flex: 3, child: Text(L.t('ab_$k'))),
            Expanded(
              flex: 2,
              child: TextFormField(
                key: Key('cr_base_${k}_$_rollGen'),
                initialValue: '${base[k]}',
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                onChanged: (t) {
                  final n = int.tryParse(t.trim());
                  if (n != null) setState(() => _base = {...base, k: n});
                },
              ),
            ),
            Expanded(
              flex: 3,
              child: (inc[k] ?? 0) == 0
                  ? const Text('—', textAlign: TextAlign.center)
                  : CheckboxListTile(
                      key: Key('cr_inc_$k'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(sign(inc[k]!)),
                      value: _useIncrease.contains(k),
                      onChanged: (v) => setState(() => v == true ? _useIncrease.add(k) : _useIncrease.remove(k)),
                    ),
            ),
            Expanded(
              flex: 2,
              child: Text('${total[k]}',
                  key: Key('cr_total_$k'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ],
        ),
      const SizedBox(height: 8),
      _hint(L.d('cr_abilities_manual')),
    ];
  }

  List<Widget> _backgroundStep() => [
        _pickButton(L.t('cr_pick_background'), _bg?.name ?? '', _pickBackground, const Key('cr_pick_bg')),
        if (_bg != null && _bg!.skillsText.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.psychology),
              title: Text(_bg!.skillsText),
              subtitle: _bg!.skills.isEmpty ? Text(L.d('cr_bg_skills_later')) : null,
            ),
          ),
        ..._proposalList(_bgProps),
      ];

  Widget _skillGroup(String title, int count, List<String> options) {
    final list = options.isEmpty ? [for (final s in skillDefs) s.key] : options;
    final picked = list.where(_skillPicks.contains).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('$title · ${L.t('cr_choose_n').replaceAll('%n', '$count')} ($picked/$count)'),
        for (final s in list)
          () {
            final has = (_c.skillProf[s] ?? 0) > 0;
            return CheckboxListTile(
              key: Key('cr_skill_$s'),
              dense: true,
              title: Text(L.t('sk_$s')),
              subtitle: has ? Text(L.d('cr_already')) : null,
              value: has || _skillPicks.contains(s),
              onChanged: has ? null : (v) => setState(() => v == true ? _skillPicks.add(s) : _skillPicks.remove(s)),
            );
          }(),
      ],
    );
  }

  List<Widget> _skillsStep() {
    final cls = _cls;
    final bg = _bg;
    final groups = [
      if (cls != null && cls.skillCount > 0) _skillGroup(L.t('cr_class_skills'), cls.skillCount, cls.skillOptions),
      if (bg != null && bg.skills.isEmpty && bg.skillCount > 0)
        _skillGroup(L.t('cr_bg_skills'), bg.skillCount, bg.skillOptions),
    ];
    return [
      _hint(L.d('cr_skills_d')),
      if (groups.isEmpty) _hint(L.d('cr_no_data')),
      ...groups,
    ];
  }

  List<Widget> _choicesStep() => [
        _hint(L.d('cr_choices_d')),
        const ChoiceBoard(),
      ];

  List<Widget> _spellsStep() {
    final c = _c;
    return [
      _hint(L.d('cr_spells_d')),
      Card(
        child: ListTile(
          leading: const Icon(Icons.auto_awesome),
          title: Text('${L.t('cast_ability')}: ${L.t('ab_${c.castAbility}')}'),
          subtitle: Text(L.t('cr_spell_count').replaceAll('%n', '${c.spells.length}')),
        ),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.icon(
          key: const Key('cr_open_catalog'),
          icon: const Icon(Icons.library_books),
          label: Text(L.t('cr_open_catalog')),
          onPressed: () async {
            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpellCatalogPage()));
            if (mounted) setState(() {});
          },
        ),
      ),
    ];
  }

  List<Widget> _equipmentStep() {
    final lines = _cls?.equipment ?? const <String>[];
    final bgParts = equipmentParts(_bg?.equipment ?? '');
    if (!_bgEqInit) {
      _bgEqInit = true;
      _bgEqParts
        ..clear()
        ..addAll([for (var i = 0; i < bgParts.length; i++) i]);
    }
    return [
      _hint(L.d('cr_equipment_d')),
      if (_wd.items.isEmpty)
        Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_download),
            title: Text(L.t('cr_items_get')),
            subtitle: Text(L.d('cr_items_d')),
            onTap: _busy ? null : () => _load(_wd.refreshItems),
          ),
        ),
      if (lines.isEmpty && bgParts.isEmpty) _hint(L.d('cr_no_data')),
      if (lines.isNotEmpty) SectionTitle(L.t('cr_class_eq')),
      for (var i = 0; i < lines.length; i++)
        () {
          final opts = equipmentOptions(lines[i]);
          final sel = _eqChoice[i] ?? (opts.length == 1 ? 0 : -1);
          return Card(
            child: RadioGroup<int>(
              groupValue: sel,
              onChanged: (v) => setState(() => _eqChoice[i] = v ?? -1),
              child: Column(
                children: [
                  for (var k = 0; k < opts.length; k++)
                    RadioListTile<int>(key: Key('cr_eq_${i}_$k'), dense: true, value: k, title: Text(opts[k])),
                  RadioListTile<int>(dense: true, value: -1, title: Text(L.t('cr_none'))),
                ],
              ),
            ),
          );
        }(),
      if (bgParts.isNotEmpty) SectionTitle(L.t('cr_bg_eq')),
      for (var i = 0; i < bgParts.length; i++)
        CheckboxListTile(
          dense: true,
          title: Text(bgParts[i]),
          value: _bgEqParts.contains(i),
          onChanged: (v) => setState(() => v == true ? _bgEqParts.add(i) : _bgEqParts.remove(i)),
        ),
    ];
  }

  List<Widget> _hpStep() {
    final hd = _hitDie;
    if (hd <= 0) {
      return [
        _hint(L.d('cr_hp_need_class')),
        TextField(
          key: const Key('cr_hp'),
          controller: _hpCtl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: L.t('f_maxHp')),
          onChanged: (_) => _hpEdited = true,
        ),
      ];
    }
    return [
      _hint(L.d('cr_hp_d').replaceAll('%s', sign(conModOf(_c)))),
      Text('${L.t('f_hitDice')}: d$hd · ${L.t('f_level')} ${_c.level}'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            key: const Key('cr_hp_avg'),
            label: Text(L.t('cr_hp_average')),
            selected: !_hpRoll,
            onSelected: (_) => setState(() {
              _hpRoll = false;
              _hpEdited = false;
              _hpCtl.text = _hpValue();
            }),
          ),
          ChoiceChip(
            key: const Key('cr_hp_roll'),
            label: Text(L.t('roll')),
            selected: _hpRoll,
            onSelected: (_) => _rollHp(),
          ),
          if (_hpRoll)
            IconButton(tooltip: L.t('reroll'), icon: const Icon(Icons.refresh), onPressed: _rollHp),
        ],
      ),
      if (_hpRoll && _hpRolls.isNotEmpty) _hint(L.t('cr_rolls').replaceAll('%s', _hpRolls.join(', '))),
      const SizedBox(height: 8),
      TextField(
        key: const Key('cr_hp'),
        controller: _hpCtl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: L.t('f_maxHp')),
        onChanged: (_) => _hpEdited = true,
      ),
    ];
  }

  List<Widget> _summaryStep() {
    final c = _c;
    return [
      _hint(L.d('cr_summary_d')),
      TextField(
        key: const Key('cr_name'),
        controller: _nameCtl,
        decoration: InputDecoration(labelText: L.t('f_name')),
      ),
      TextField(
        controller: _alignCtl,
        decoration: InputDecoration(labelText: L.t('f_alignment')),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  if (c.className.isNotEmpty) c.className,
                  if (c.subclass.isNotEmpty) '(${c.subclass})',
                  '${L.t('f_level')} ${c.level}',
                ].join(' '),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text([c.race, c.background].where((e) => e.isNotEmpty).join(' · ')),
              const SizedBox(height: 6),
              Text([for (final k in abilityKeys) '${L.t('abbr_$k')} ${c.scores[k]}'].join('  ')),
              Text('${L.t('f_maxHp')}: ${c.maxHp}  ·  ${L.t('f_speed')}: ${c.speed}'),
              Text('${L.t('skills')}: ${[
                for (final s in skillDefs)
                  if ((c.skillProf[s.key] ?? 0) > 0) L.t('sk_${s.key}'),
              ].join(', ')}'),
              Text('${L.t('features')}: ${c.traits.length}  ·  ${L.t('items')}: ${c.items.length}'
                  '  ·  ${L.t('cr_choices')}: ${c.choices.length}  ·  ${L.t('cr_spells')}: ${c.spells.length}'),
            ],
          ),
        ),
      ),
    ];
  }
}

/// Fila de una propuesta con su casilla. Los campos muestran el valor nuevo y el de antes
/// (si cambiaría algo ya escrito); los rasgos y objetos, el principio del texto.
class ProposalTile extends StatelessWidget {
  const ProposalTile(this.p, {super.key, required this.onChanged});
  final Proposal p;
  final ValueChanged<bool> onChanged;

  String _value(dynamic v) {
    if (v is bool) return v ? '✓' : '✗';
    if (p.target == 'castAbility') return L.t('ab_$v');
    return '$v';
  }

  @override
  Widget build(BuildContext context) {
    final String title;
    String? sub;
    if (p.isField) {
      title = '${L.fieldLabel(p.target)}: ${_value(p.value)}';
      if (p.before != null) sub = L.d('cr_before').replaceAll('%s', _value(p.before));
    } else {
      title = '${p.trait != null ? L.t('feature') : L.t('item')}: ${p.label}';
      final d = p.detail.trim();
      if (d.isNotEmpty) sub = d;
    }
    return CheckboxListTile(
      dense: true,
      value: p.checked,
      onChanged: (v) => onChanged(v == true),
      title: Text(title),
      subtitle: sub == null
          ? null
          : Text(
              sub,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: p.before != null ? TextStyle(color: Theme.of(context).colorScheme.error) : null,
            ),
    );
  }
}
