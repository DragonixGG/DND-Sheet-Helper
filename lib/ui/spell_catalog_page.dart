import 'package:flutter/material.dart';

import '../data/wikidot.dart';
import '../i18n/l10n.dart';
import '../i18n/spell_view.dart';
import '../models/spell.dart';
import '../state/app_state.dart';
import 'spell_card.dart';
import 'spell_form_page.dart';

/// Elemento de la lista del catálogo: del SRD (ya completo) o de wikidot (se baja al abrirlo).
class _Item {
  _Item({required this.id, required this.name, required this.level, required this.school,
      required this.castTime, this.local, this.slug, this.classes = const []});
  final String id, name, school, castTime;
  final int level;
  final Spell? local;
  final String? slug;
  final List<String> classes;
}

/// Catálogo de hechizos. Con la lista de wikidot descargada muestra todos los hechizos
/// de 2014 (PHB, Xanathar, Tasha...); si no, el SRD que viene con la app.
class SpellCatalogPage extends StatefulWidget {
  const SpellCatalogPage({super.key});

  @override
  State<SpellCatalogPage> createState() => _SpellCatalogPageState();
}

class _SpellCatalogPageState extends State<SpellCatalogPage> {
  final _wd = Wikidot.instance;
  String _query = '';
  // Filtros: vacío = cualquiera. Se pueden marcar varios valores de cada uno.
  final Set<String> _classes = {};
  final Set<int> _levels = {};
  final Set<String> _schools = {};
  bool _init = false;
  bool _busy = false;
  final Map<String, Set<String>> _classSlugs = {}; // hechizos de cada clase en modo wikidot

  bool get _wiki => _wd.rows.isNotEmpty;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    // Por defecto, los hechizos de la clase del personaje.
    final cls = AppScope.of(context).character.className.trim().toLowerCase();
    if (wikidotClasses.contains(cls)) _setClasses({cls});
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<T?> _run<T>(Future<T> Function() job) async {
    setState(() => _busy = true);
    try {
      return await job();
    } catch (e) {
      _snack('${L.t('wd_error')} ($e)');
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Cambia las clases elegidas. En modo wikidot baja la lista de cada clase que falte.
  Future<void> _setClasses(Set<String> cls, {bool reload = false}) async {
    setState(() {
      _classes
        ..clear()
        ..addAll(cls);
      if (reload) _classSlugs.clear();
    });
    if (!_wiki) return;
    for (final c in cls) {
      if (_classSlugs.containsKey(c)) continue;
      final slugs = await _run(() => _wd.classList(c));
      if (!mounted) return;
      if (slugs != null) setState(() => _classSlugs[c] = slugs.toSet());
    }
  }

  bool _classMatch(_Item it) {
    if (_classes.isEmpty) return true;
    if (!_wiki) return _classes.any(it.classes.contains);
    // Mientras no llega la lista de una clase, no se filtra por ella.
    if (_classes.any((c) => !_classSlugs.containsKey(c))) return true;
    return _classes.any((c) => _classSlugs[c]!.contains(it.slug));
  }

  /// Elegir varios valores de un filtro (vacío = cualquiera).
  Future<void> _pick<T>(String title, List<T> options, Set<T> selected, String Function(T) label,
      void Function(Set<T>) apply) async {
    final res = await showDialog<Set<T>>(
      context: context,
      builder: (ctx) {
        final sel = Set<T>.of(selected);
        return StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final o in options)
                    FilterChip(
                      label: Text(label(o)),
                      selected: sel.contains(o),
                      onSelected: (v) => setD(() => v ? sel.add(o) : sel.remove(o)),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, <T>{}), child: Text(L.t('any'))),
              FilledButton(onPressed: () => Navigator.pop(ctx, sel), child: Text(L.t('ok'))),
            ],
          ),
        );
      },
    );
    if (res != null) apply(res);
  }

  Widget _filterButton(String title, Iterable<String> chosen, VoidCallback onTap) {
    final text = chosen.isEmpty ? L.t('any') : chosen.join(', ');
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(labelText: title, isDense: true),
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }

  String _levelLabel(int l) => l == 0 ? L.t('cantrip') : '$l';

  Future<void> _refresh() async {
    final ok = await _run(() async {
      await _wd.refreshList();
      return true;
    });
    if (ok == true) {
      _snack('${L.t('wd_done')}: ${_wd.rows.length}');
      await _setClasses(Set.of(_classes), reload: true);
    }
  }

  List<_Item> _items() {
    if (_wiki) {
      return [
        for (final r in _wd.rows)
          _Item(id: 'wd:${r.slug}', name: r.name, level: r.level, school: r.school,
              castTime: r.castTime, slug: r.slug),
      ];
    }
    return [
      for (final s in SpellCatalog.all)
        _Item(id: s.id, name: s.name, level: s.level, school: s.school, castTime: s.castTime,
            local: s, classes: s.classes),
    ];
  }

  bool _has(AppState st, _Item it) =>
      st.hasSpell(it.id) || (it.slug != null && st.hasSpell(it.slug!));

  /// Hechizo completo: del SRD, de la caché o descargado. Sin conexión usa el SRD si existe.
  Future<Spell?> _resolve(_Item it) async {
    if (it.local != null) return it.local;
    final slug = it.slug!;
    final cached = _wd.spells[slug];
    if (cached != null) return cached;
    setState(() => _busy = true);
    try {
      return await _wd.spell(slug);
    } catch (e) {
      final srd = SpellCatalog.byId[slug];
      if (srd == null) _snack('${L.t('wd_error')} ($e)');
      return srd;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _add(AppState st, Spell s) {
    st.addSpell(SpellEntry(
      id: s.id,
      prepared: false,
      custom: s.id.startsWith('wd:') ? s : null,
    ));
    _snack('${s.name}: ${L.t('added_to_grimoire')}');
  }

  Future<void> _open(AppState st, _Item it) async {
    final s = await _resolve(it);
    if (s == null || !mounted) return;
    final has = _has(st, it);
    await showSpellDialog(context, s, actions: [
      if (!has)
        Builder(
          builder: (ctx) => FilledButton.icon(
            icon: const Icon(Icons.add),
            label: Text(L.t('add_spell')),
            onPressed: () {
              _add(st, s);
              Navigator.pop(ctx);
            },
          ),
        ),
    ]);
  }

  Future<void> _quickAdd(AppState st, _Item it) async {
    final s = await _resolve(it);
    if (s != null && mounted) _add(st, s);
  }

  /// Importa un hechizo por nombre o enlace de wikidot.
  Future<void> _importLink(AppState st) async {
    final ctl = TextEditingController();
    final input = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('wd_import')),
        content: TextField(
          controller: ctl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: L.t('wd_name_or_link'),
            hintText: 'Hex  ·  dnd5e.wikidot.com/spell:hex',
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: Text(L.t('search'))),
        ],
      ),
    );
    ctl.dispose();
    if (input == null || input.trim().isEmpty) return;
    final slug = Wikidot.slugFrom(input);
    final s = await _run(() => _wd.spell(slug));
    if (s == null || !mounted) return;
    await _open(st, _Item(id: s.id, name: s.name, level: s.level, school: s.school,
        castTime: s.castTime, local: s));
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final q = _query.trim().toLowerCase();
    final results = [
      for (final it in _items())
        if (_classMatch(it) &&
            (_levels.isEmpty || _levels.contains(it.level)) &&
            (_schools.isEmpty || _schools.contains(it.school)) &&
            (q.isEmpty ||
                it.name.toLowerCase().contains(q) ||
                spellView(Spell(id: it.id, name: it.name)).name.toLowerCase().contains(q)))
          it,
    ];
    final classes = _wiki ? wikidotClasses : spellClasses;

    return Scaffold(
      appBar: AppBar(
        title: Text(L.t('catalog')),
        actions: [
          IconButton(
            tooltip: L.t('wd_import'),
            icon: const Icon(Icons.travel_explore),
            onPressed: _busy ? null : () => _importLink(st),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'refresh') _refresh();
              if (v == 'new') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SpellFormPage()));
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'refresh', child: Text(L.t('wd_refresh'))),
              PopupMenuItem(value: 'new', child: Text(L.t('new_spell'))),
            ],
          ),
        ],
        bottom: _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator())
            : null,
      ),
      body: Column(
        children: [
          if (!_wiki)
            Card(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: ListTile(
                leading: const Icon(Icons.cloud_download),
                title: Text(L.t('wd_get_all')),
                subtitle: Text(L.d('wd_get_all_hint')),
                trailing: FilledButton(
                  onPressed: _busy ? null : _refresh,
                  child: Text(L.t('wd_download')),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: L.t('search'),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                _filterButton(
                  L.t('f_class'),
                  [for (final c in classes) if (_classes.contains(c)) L.t('class_$c')],
                  () => _pick<String>(L.t('f_class'), classes, _classes, (c) => L.t('class_$c'),
                      (v) => _setClasses(v)),
                ),
                const SizedBox(width: 8),
                _filterButton(
                  L.t('f_level_short'),
                  [for (var l = 0; l <= 9; l++) if (_levels.contains(l)) _levelLabel(l)],
                  () => _pick<int>(L.t('f_level_short'), [for (var l = 0; l <= 9; l++) l], _levels,
                      _levelLabel, (v) => setState(() => _levels..clear()..addAll(v))),
                ),
                const SizedBox(width: 8),
                _filterButton(
                  L.t('f_school'),
                  [for (final s in spellSchools) if (_schools.contains(s)) L.t('school_$s')],
                  () => _pick<String>(L.t('f_school'), spellSchools, _schools, (s) => L.t('school_$s'),
                      (v) => setState(() => _schools..clear()..addAll(v))),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              _wiki ? '${L.d('wd_note')} (${_wd.rows.length})' : L.d('srd_note'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, i) {
                final it = results[i];
                final has = _has(st, it);
                final cached = it.slug != null && _wd.spells.containsKey(it.slug);
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: schoolColor(it.school),
                    child: Text('${it.level}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                  title: Text(spellName(Spell(id: it.id, name: it.name))),
                  subtitle: Text('${L.t('school_${it.school}')} · ${it.castTime}'
                      '${cached ? '  ·  ✓ offline' : ''}'),
                  trailing: has
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: L.t('add_spell'),
                          onPressed: _busy ? null : () => _quickAdd(st, it),
                        ),
                  onTap: _busy ? null : () => _open(st, it),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
