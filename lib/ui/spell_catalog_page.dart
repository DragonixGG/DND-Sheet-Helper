import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../models/spell.dart';
import '../state/app_state.dart';
import 'spell_card.dart';
import 'spell_form_page.dart';

/// Catálogo SRD con búsqueda y filtros por clase y nivel.
class SpellCatalogPage extends StatefulWidget {
  const SpellCatalogPage({super.key});

  @override
  State<SpellCatalogPage> createState() => _SpellCatalogPageState();
}

class _SpellCatalogPageState extends State<SpellCatalogPage> {
  String _query = '';
  String? _class;
  int? _level;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    // Por defecto, los hechizos de la clase del personaje (si es una del SRD).
    final cls = AppScope.of(context).character.className.trim().toLowerCase();
    if (spellClasses.contains(cls)) _class = cls;
  }

  void _add(AppState st, Spell s) {
    st.addSpell(SpellEntry(id: s.id, prepared: s.level == 0));
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final q = _query.trim().toLowerCase();
    final results = [
      for (final s in SpellCatalog.all)
        if ((_class == null || s.classes.contains(_class)) &&
            (_level == null || s.level == _level) &&
            (q.isEmpty || s.name.toLowerCase().contains(q)))
          s,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(L.t('catalog')),
        actions: [
          IconButton(
            tooltip: L.t('new_spell'),
            icon: const Icon(Icons.edit_note),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SpellFormPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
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
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    initialValue: _class,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: L.t('f_class'), isDense: true),
                    items: [
                      DropdownMenuItem(value: null, child: Text(L.t('any'))),
                      for (final c in spellClasses)
                        DropdownMenuItem(value: c, child: Text(L.t('class_$c'))),
                    ],
                    onChanged: (v) => setState(() => _class = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    initialValue: _level,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: L.t('f_level_short'), isDense: true),
                    items: [
                      DropdownMenuItem(value: null, child: Text(L.t('any'))),
                      DropdownMenuItem(value: 0, child: Text(L.t('cantrip'))),
                      for (var i = 1; i <= 9; i++) DropdownMenuItem(value: i, child: Text('$i')),
                    ],
                    onChanged: (v) => setState(() => _level = v),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(L.d('srd_note'), style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, i) {
                final s = results[i];
                final has = st.hasSpell(s.id);
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: schoolColor(s.school),
                    child: Text('${s.level}',
                        style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                  title: Text(s.name),
                  subtitle: Text('${L.t('school_${s.school}')} · ${s.castTime}'),
                  trailing: has
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: L.t('add_spell'),
                          onPressed: () => _add(st, s),
                        ),
                  onTap: () => showSpellDialog(
                    context,
                    s,
                    actions: [
                      if (!has)
                        FilledButton.icon(
                          icon: const Icon(Icons.add),
                          label: Text(L.t('add_spell')),
                          onPressed: () {
                            _add(st, s);
                            Navigator.pop(context);
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
