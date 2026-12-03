import 'dart:math';

import 'package:flutter/material.dart';

import '../data/wikidot.dart';
import '../data/wikidot_class.dart';
import '../i18n/l10n.dart';
import '../logic/choices.dart';
import '../logic/creator.dart';
import '../logic/dice.dart';
import '../logic/level_up.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'choice_board.dart';
import 'creator_page.dart';
import 'widgets.dart';
import 'wiki_picker.dart';

/// Abre "Subir de nivel" para el personaje activo.
Future<void> openLevelUp(BuildContext context, {Random? rng}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LevelUpPage(rng: rng)));

/// Subir un nivel: PV (media o tirada), rasgos nuevos, subclase si toca, huecos de la tabla
/// y espacios, con casillas. Al aplicar, todo va al historial con la misma razón, y después
/// se muestran las elecciones de clase nuevas para elegirlas ahí mismo.
class LevelUpPage extends StatefulWidget {
  const LevelUpPage({super.key, this.rng});
  final Random? rng;

  @override
  State<LevelUpPage> createState() => _LevelUpPageState();
}

class _LevelUpPageState extends State<LevelUpPage> {
  final _wd = Wikidot.instance;
  bool _init = false;
  bool _busy = false;
  bool _done = false;
  String? _error;

  late int _old;

  /// Clase que sube (multiclase) o la clase nueva ([_isNew]: entra a nivel 1).
  late ClassLevel _target;
  bool _isNew = false;
  final ClassLevel _newClass = ClassLevel(name: '', level: 1);
  final _newNameCtl = TextEditingController();
  WikiClass? _cls;
  WikiSubclassRef? _subRef;
  WikiSubclass? _sub;
  List<Proposal> _props = [];
  Map<String, int> _gained = {};

  bool _roll = false;
  int? _rolled;
  bool _useHp = true;
  final _hpCtl = TextEditingController();
  final _reasonCtl = TextEditingController();

  AppState get _st => AppScope.of(context);

  int get _new => _old + 1;

  /// Nivel de la clase que sube, antes y después.
  int get _clsOld => _isNew ? 0 : _target.level;
  int get _clsNew => _clsOld + 1;
  bool get _single => !_isNew && _st.character.classes.length == 1;
  ClassLevel get _k => _isNew ? _newClass : _target;

  String _defaultReason() => _single
      ? L.d('lu_reason_default').replaceAll('%n', '$_new')
      : L.d('lu_reason_class').replaceAll('%c', _k.name).replaceAll('%n', '$_clsNew');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final c = _st.character;
    _old = c.level;
    _target = c.classes.first;
    _reasonCtl.text = _defaultReason();
    _loadCached();
  }

  @override
  void dispose() {
    _hpCtl.dispose();
    _reasonCtl.dispose();
    _newNameCtl.dispose();
    super.dispose();
  }

  /// Clase que sube y su subclase desde la caché de wikidot.
  void _loadCached() {
    final data = cachedClassDataOf(_k);
    _cls = data.cls;
    _subRef = data.cls == null ? null : subclassRefOf(data.cls!, _k.subclass);
    _sub = data.sub;
    if (_isNew && _cls != null) {
      _newClass.castAbility = castAbilityOf(_cls!.slug, _newClass.subclass) ?? _newClass.castAbility;
    }
    _rebuild();
  }

  int get _hitDie => hitDieOf(_st.character, _cls, fromSheet: _single);

  void _rebuild() {
    final c = _st.character;
    _props = levelUpProposals(c, _clsNew,
        cls: _cls, subRef: _subRef, sub: _sub, target: _k, isNew: _isNew);
    _hpCtl.text = '${hpGain(_hitDie, abilityModOf(), roll: _roll ? _rolled : null)}';
  }

  /// Cambia la clase que sube (null = clase nueva).
  void _pickTarget(ClassLevel? k) {
    setState(() {
      _isNew = k == null;
      if (k != null) _target = k;
      _roll = false;
      _rolled = null;
      _reasonCtl.text = _defaultReason();
      _loadCached();
    });
  }

  void _setNewName(String v) {
    setState(() {
      _newClass.name = v.trim();
      _reasonCtl.text = _defaultReason();
      _loadCached();
    });
  }

  Future<void> _pickNewName() async {
    final v = await pickWikiName(context, WikiKind.cls);
    if (v == null || !mounted) return;
    _newNameCtl.text = v;
    _setNewName(v);
  }

  int abilityModOf() => conModOf(_st.character);

  Future<void> _download() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await downloadClassData(_st.character, only: _k);
    } catch (e) {
      _error = '${L.t('wd_error')} ($e)';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _loadCached();
    });
  }

  Future<void> _pickSubclass(WikiSubclassRef? ref) async {
    setState(() {
      _subRef = ref;
      _sub = ref == null ? null : _wd.subclassPages[ref.path];
      _rebuild();
    });
    if (ref == null || _sub != null) return;
    setState(() => _busy = true);
    try {
      _sub = await _wd.subclassPage(ref.path);
    } catch (e) {
      _error = '${L.t('wd_error')} ($e)';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _rebuild();
    });
  }

  void _rollHp() {
    final hd = _hitDie;
    setState(() {
      _roll = true;
      _rolled = rollDice('1d$hd', rng: widget.rng)?.total;
      _hpCtl.text = '${hpGain(hd, abilityModOf(), roll: _rolled)}';
    });
  }

  void _apply() {
    final st = _st;
    final c = st.character;
    final reason = _reasonCtl.text.trim();
    // Elecciones nuevas: con la subclase que se use después de aplicar (nivel de la clase).
    _gained = _cls == null ? {} : newChoices(_cls!, _sub, _clsOld, _clsNew);
    // La clase nueva entra antes que las propuestas (que ya usan su id).
    if (_isNew) st.changeEntity('class', _newClass.id, _newClass.toJson(), reason: reason);
    applyProposals(st, _props, reason: reason);
    final gain = int.tryParse(_hpCtl.text.trim());
    if (_useHp && gain != null && gain != 0) {
      st.change('maxHp', c.maxHp + gain, reason: reason);
      st.change('hp', c.hp + gain, reason: reason);
    }
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = _st.character;
    return Scaffold(
      appBar: AppBar(
        title: Text(L.t('level_up')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(L.t('lu_from_to').replaceAll('%a', '$_old').replaceAll('%b', '$_new')),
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
              padding: const EdgeInsets.all(12),
              children: _done ? _doneBody() : _planBody(c),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _done
                  ? FilledButton(
                      key: const Key('lu_done'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(L.t('lu_done')),
                    )
                  : FilledButton.icon(
                      key: const Key('lu_apply'),
                      icon: const Icon(Icons.trending_up),
                      label: Text(L.t('level_up')),
                      onPressed: _busy || (_isNew && _newClass.name.isEmpty) ? null : _apply,
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.bodySmall),
      );

  List<Widget> _planBody(Character c) {
    final cls = _cls;
    final hd = _hitDie;
    final (pbOld, pbNew) = profChange(c, _new);
    final chooseSub = cls != null &&
        cls.subclasses.isNotEmpty &&
        _k.subclass.trim().isEmpty &&
        (cls.subclassLevel == 0 || cls.subclassLevel <= _clsNew);
    return [
      // Qué clase sube: una de la hoja o una nueva (multiclase).
      SectionTitle(L.t('lu_which_class')),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final k in c.classes)
            ChoiceChip(
              key: Key('lu_class_${k.id}'),
              label: Text('${k.name.trim().isEmpty ? '?' : k.name} ${k.level}'),
              selected: !_isNew && identical(k, _target),
              onSelected: (_) => _pickTarget(k),
            ),
          ChoiceChip(
            key: const Key('lu_new_class'),
            avatar: const Icon(Icons.add, size: 18),
            label: Text(L.t('lu_new_class')),
            selected: _isNew,
            onSelected: (_) => _pickTarget(null),
          ),
        ],
      ),
      if (_isNew)
        TextField(
          key: const Key('lu_new_class_name'),
          controller: _newNameCtl,
          decoration: InputDecoration(
            labelText: L.t('f_className'),
            helperText: _newClass.name.isEmpty ? L.d('lu_mc_need') : null,
            suffixIcon: IconButton(icon: const Icon(Icons.menu_book), onPressed: _pickNewName),
          ),
          onChanged: _setNewName,
        ),
      if (!_single && _k.name.isNotEmpty)
        _hint(L
            .t('lu_class_from_to')
            .replaceAll('%c', _k.name)
            .replaceAll('%a', '$_clsOld')
            .replaceAll('%b', '$_clsNew')),
      // Requisito de multiclase tal como sale en wikidot (solo avisa).
      if (_isNew && cls != null && cls.multiclass.isNotEmpty) _hint(cls.multiclass),
      if (cls == null)
        Card(
          child: ListTile(
            key: const Key('lu_download'),
            leading: const Icon(Icons.cloud_download),
            title: Text(L.t('lu_download')),
            subtitle: Text(L.d('lu_need_data')),
            onTap: _busy || _k.name.trim().isEmpty ? null : _download,
          ),
        ),
      // PV
      SectionTitle(L.t('cr_hp')),
      if (hd > 0) ...[
        _hint(L.d('lu_hp_d').replaceAll('%d', '$hd').replaceAll('%s', sign(abilityModOf()))),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              key: const Key('lu_hp_avg'),
              label: Text(L.t('cr_hp_average')),
              selected: !_roll,
              onSelected: (_) => setState(() {
                _roll = false;
                _hpCtl.text = '${hpGain(hd, abilityModOf())}';
              }),
            ),
            ChoiceChip(
              key: const Key('lu_hp_roll'),
              label: Text(L.t('roll')),
              selected: _roll,
              onSelected: (_) => _rollHp(),
            ),
            if (_roll && _rolled != null) Text('d$hd: $_rolled'),
            if (_roll) IconButton(tooltip: L.t('reroll'), icon: const Icon(Icons.refresh), onPressed: _rollHp),
          ],
        ),
      ] else
        _hint(L.d('lu_hp_manual')),
      CheckboxListTile(
        key: const Key('lu_use_hp'),
        contentPadding: EdgeInsets.zero,
        value: _useHp,
        onChanged: (v) => setState(() => _useHp = v == true),
        title: TextField(
          key: const Key('lu_hp'),
          controller: _hpCtl,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          decoration: InputDecoration(
            labelText: L.t('lu_hp_gain'),
            helperText: L
                .d('lu_hp_total')
                .replaceAll('%a', '${c.maxHp}')
                .replaceAll('%b', '${c.maxHp + (int.tryParse(_hpCtl.text.trim()) ?? 0)}'),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      // Competencia
      _hint(pbNew == null
          ? L.d('lu_pb_manual').replaceAll('%s', sign(pbOld))
          : L.d('lu_pb').replaceAll('%a', sign(pbOld)).replaceAll('%b', sign(pbNew))),
      if (chooseSub) ...[
        SectionTitle(L.t('f_subclass')),
        DropdownButtonFormField<String>(
          key: const Key('lu_subclass'),
          initialValue: _subRef?.path ?? '',
          isExpanded: true,
          decoration: InputDecoration(labelText: cls.subclassTitle.isEmpty ? L.t('f_subclass') : cls.subclassTitle),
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
      ],
      SectionTitle(L.t('cr_proposals')),
      _hint(L.d('lu_proposals_d')),
      for (final p in _props) ProposalTile(p, onChanged: (v) => setState(() => p.checked = v)),
      if (cls != null &&
          classFeaturesAt(cls, _clsNew).isEmpty &&
          (_sub == null || subclassFeaturesAt(_sub!, _clsNew).isEmpty))
        _hint(L.d('lu_no_features')),
      const SizedBox(height: 8),
      TextField(
        key: const Key('lu_reason'),
        controller: _reasonCtl,
        decoration: InputDecoration(labelText: L.t('reason'), helperText: L.d('reason_hint')),
      ),
    ];
  }

  List<Widget> _doneBody() {
    final c = _st.character;
    return [
      Card(
        child: ListTile(
          leading: const Icon(Icons.check_circle),
          title: Text(L.t('lu_applied').replaceAll('%n', '${c.level}')),
          subtitle: Text('${L.t('f_maxHp')}: ${c.maxHp}  ·  ${L.t('f_hitDice')}: ${c.hitDice}'),
        ),
      ),
      SectionTitle(L.t('lu_new_choices')),
      if (_gained.isEmpty)
        _hint(L.d('lu_no_choices'))
      else ...[
        _hint([for (final e in _gained.entries) '+${e.value} ${L.t('ck_${e.key}')}'].join('  ·  ')),
        _hint(L.d('cr_choices_d')),
        const ChoiceBoard(),
      ],
    ];
  }
}
