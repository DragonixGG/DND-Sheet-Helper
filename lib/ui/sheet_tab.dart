import 'dart:async';

import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'ability_roll.dart';
import 'choice_board.dart';
import 'classes_dialog.dart';
import 'creator_page.dart';
import 'level_up_page.dart';
import 'widgets.dart';
import 'wiki_picker.dart';

/// Hoja del personaje: aquí todo se edita al tocar. Las tiradas están en la pestaña Dados.
class SheetTab extends StatelessWidget {
  const SheetTab({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(L.d('tap_to_edit'), style: Theme.of(context).textTheme.bodySmall),
        ),
        if (c.creating)
          Card(
            color: cs.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(L.t('creating_title'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(L.d('creating_d')),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('open_creator'),
                        icon: const Icon(Icons.auto_fix_high),
                        label: Text(L.t('creator')),
                        onPressed: () => openCreator(context),
                      ),
                      FilledButton.icon(
                        icon: const Icon(Icons.check),
                        label: Text(L.t('finish_creation')),
                        onPressed: st.finishCreation,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => editFields(context, L.t('identity'), [
              FieldSpec('name', L.t('f_name'), c.name),
              // Con multiclase, cada clase con su nivel; el del personaje es la suma.
              if (c.isMulticlass)
                for (final k in c.classes) ...classFieldSpecs(k)
              else ...[
                FieldSpec('className', L.t('f_className'), c.className,
                    pick: (ctx, _) => pickWikiName(ctx, WikiKind.cls)),
                FieldSpec('subclass', L.t('f_subclass'), c.subclass,
                    pick: (ctx, cur) => pickWikiName(ctx, WikiKind.subclass, cls: cur['className'] ?? '')),
                FieldSpec('level', L.t('f_level'), c.level, type: 'int'),
              ],
              FieldSpec('race', L.t('f_race'), c.race,
                  pick: (ctx, _) => pickWikiName(ctx, WikiKind.race)),
              FieldSpec('background', L.t('f_background'), c.background,
                  pick: (ctx, _) => pickWikiName(ctx, WikiKind.background)),
              FieldSpec('alignment', L.t('f_alignment'), c.alignment),
              FieldSpec('xp', L.t('f_xp'), c.xp, type: 'int'),
            ]),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.name, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (classesLine(c).isNotEmpty) classesLine(c),
                      '${L.t('f_level')} ${c.level}',
                    ].join(c.isMulticlass ? ' · ' : ' '),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: cs.primary),
                  ),
                  Text([c.race, c.background, c.alignment].where((e) => e.isNotEmpty).join(' · ')),
                  const SizedBox(height: 4),
                  Text('${L.t('f_pb')}: ${sign(profBonus(c))}  ·  ${L.t('f_xp')}: ${c.xp}',
                      style: Theme.of(context).textTheme.bodySmall),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        key: const Key('open_classes'),
                        icon: const Icon(Icons.school_outlined),
                        label: Text(L.t('classes')),
                        onPressed: () => showClassesDialog(context),
                      ),
                      if (!c.creating)
                        FilledButton.tonalIcon(
                          key: const Key('open_level_up'),
                          icon: const Icon(Icons.trending_up),
                          label: Text(L.t('level_up')),
                          onPressed: () => openLevelUp(context),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        SectionTitle(
          L.t('abilities'),
          // Al crear el personaje se pueden tirar los atributos.
          trailing: c.creating
              ? TextButton.icon(
                  icon: const Icon(Icons.casino),
                  label: Text(L.t('roll_abilities')),
                  onPressed: () => rollAbilities(context),
                )
              : null,
        ),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 1.05,
          children: [for (final k in abilityKeys) _AbilityCard(k)],
        ),

        SectionTitle(L.t('saves')),
        for (final k in abilityKeys) _SaveTile(k),

        SectionTitle(L.t('skills')),
        for (final s in skillDefs) _SkillTile(s),

        // Elecciones de clase (invocaciones, dotes...) como cartas.
        const ChoiceBoard(),

        SectionTitle(L.t('lore')),
        const _LoreNotebook(),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Libreta libre en varias páginas (pestañas arriba). Se escribe directamente y se guarda
/// sola (sin diálogo ni historial). Plegada muestra el principio con "Ver más".
class _LoreNotebook extends StatefulWidget {
  const _LoreNotebook();

  @override
  State<_LoreNotebook> createState() => _LoreNotebookState();
}

class _LoreNotebookState extends State<_LoreNotebook> {
  static const _previewLines = 6;

  TextEditingController? _ctl;
  AppState? _st;
  Timer? _timer;
  String? _pageId; // página elegida (null = la primera)
  String? _ctlPage; // página cuyo texto tiene el controlador
  Object? _ctlChar; // personaje del controlador (al cambiar de personaje se recarga)
  bool _expanded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _st = AppScope.of(context);
  }

  /// La página mostrada: la elegida si sigue existiendo, si no la primera (o ninguna).
  LorePage? _pageOf(List<LorePage> pages) {
    for (final p in pages) {
      if (p.id == _pageId) return p;
    }
    return pages.isEmpty ? null : pages.first;
  }

  String _titleOf(LorePage p, int i) => p.title.trim().isNotEmpty
      ? p.title
      : (i == 0 ? L.t('lore_first') : L.t('lore_page').replaceAll('%s', '${i + 1}'));

  void _save() {
    _timer?.cancel();
    final st = _st, ctl = _ctl;
    if (st == null || ctl == null) return;
    final id = _ctlPage;
    if (id == null) {
      st.change('lore', ctl.text); // sin páginas: crea la primera
    } else {
      st.change('loreText:$id', ctl.text);
    }
  }

  void _saveIfPending() {
    if (_timer?.isActive ?? false) _save();
  }

  void _select(String? id) {
    _saveIfPending();
    setState(() {
      _pageId = id;
      _expanded = false;
    });
  }

  Future<void> _rename(LorePage p, int i) async {
    final ctl = TextEditingController(text: _titleOf(p, i));
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('lore_rename')),
        content: TextField(controller: ctl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text.trim()), child: Text(L.t('ok'))),
        ],
      ),
    );
    if (name != null) _st!.change('loreTitle:${p.id}', name);
  }

  Future<void> _delete(LorePage p) async {
    _saveIfPending();
    if (p.text.trim().isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(L.t('lore_delete')),
          content: Text(L.d('lore_delete_q')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(L.t('delete'))),
          ],
        ),
      );
      if (ok != true) return;
    }
    _timer?.cancel();
    _st!.deleteLorePage(p.id);
    _select(null);
  }

  void _addPage(AppState st) {
    _saveIfPending();
    // Sin páginas, la primera (la que se ve) pasa a existir antes de añadir otra.
    if (st.character.lorePages.isEmpty) st.addLorePage();
    final id = st.addLorePage();
    setState(() {
      _pageId = id;
      _expanded = true;
    });
  }

  @override
  void dispose() {
    _saveIfPending();
    _timer?.cancel();
    _ctl?.dispose();
    super.dispose();
  }

  Widget _editor(TextStyle? style, bool autofocus) => TextField(
        controller: _ctl,
        autofocus: autofocus,
        minLines: 8,
        maxLines: null,
        style: style,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(border: InputBorder.none, hintText: L.d('lore_hint')),
        onChanged: (_) {
          _timer?.cancel();
          _timer = Timer(const Duration(milliseconds: 700), _save);
        },
        onTapOutside: (_) {
          FocusManager.instance.primaryFocus?.unfocus();
          _saveIfPending();
        },
      );

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final pages = st.character.lorePages;
    final page = _pageOf(pages);
    // El controlador sigue a la página mostrada (y al personaje activo).
    if (_ctl == null || _ctlPage != page?.id || !identical(_ctlChar, st.character)) {
      _ctl?.dispose();
      _ctl = TextEditingController(text: page?.text ?? '');
      _ctlPage = page?.id;
      _ctlChar = st.character;
    }
    final text = _ctl!.text;
    final style = Theme.of(context).textTheme.bodyLarge;
    final pageIndex = page == null ? 0 : pages.indexOf(page);

    final Widget body;
    if (_expanded || text.isEmpty) {
      body = _editor(style, _expanded && text.isEmpty);
    } else {
      // Plegada: el principio del texto; "Ver más" si no cabe entero.
      body = LayoutBuilder(builder: (context, box) {
        final tp = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: _previewLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: box.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = true),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(text, style: style, maxLines: _previewLines, overflow: TextOverflow.ellipsis),
              ),
            ),
            if (tp.didExceedMaxLines)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _expanded = true),
                  child: Text(L.t('show_more')),
                ),
              ),
          ],
        );
      });
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pestañas: una por página, el botón + y el menú de la página elegida.
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (pages.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(label: Text(L.t('lore_first')), selected: true, onSelected: (_) {}),
                          ),
                        for (var i = 0; i < pages.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(_titleOf(pages[i], i)),
                              selected: pages[i].id == page?.id,
                              onSelected: (_) => _select(pages[i].id),
                            ),
                          ),
                        IconButton(
                          tooltip: L.t('lore_add'),
                          icon: const Icon(Icons.add),
                          onPressed: () => _addPage(st),
                        ),
                      ],
                    ),
                  ),
                ),
                if (page != null)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (v) => v == 'rename' ? _rename(page, pageIndex) : _delete(page),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'rename', child: Text(L.t('lore_rename'))),
                      PopupMenuItem(value: 'delete', child: Text(L.t('lore_delete'))),
                    ],
                  ),
              ],
            ),
            body,
            if (_expanded && text.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    _saveIfPending();
                    setState(() => _expanded = false);
                  },
                  child: Text(L.t('show_less')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AbilityCard extends StatelessWidget {
  const _AbilityCard(this.k);
  final String k;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).character;
    final manual = c.overrides.containsKey('mod:$k');
    return StatBox(
      title: L.t('ab_$k'),
      value: sign(abilityMod(c, k)),
      sub: '${c.scores[k]}${manual ? ' · ${L.t('manual')}' : ''}',
      onTap: () => editFields(context, L.t('ab_$k'), [
        FieldSpec('score:$k', L.t('score'), c.scores[k], type: 'int'),
        FieldSpec('ovr:mod:$k', L.t('manual_mod'), c.overrides['mod:$k'], type: 'int', nullable: true),
      ]),
    );
  }
}

class _SaveTile extends StatelessWidget {
  const _SaveTile(this.k);
  final String k;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).character;
    final prof = c.saveProf.contains(k);
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: Icon(prof ? Icons.circle : Icons.circle_outlined, size: 16),
      title: Text(L.t('ab_$k')),
      trailing: Text(sign(saveBonus(c, k)), style: Theme.of(context).textTheme.titleMedium),
      onTap: () => editFields(context, '${L.t('saves')}: ${L.t('ab_$k')}', [
        FieldSpec('saveProf:$k', L.t('proficiency'), prof, type: 'bool'),
        FieldSpec('ovr:save:$k', L.t('manual_bonus'), c.overrides['save:$k'], type: 'int', nullable: true),
      ]),
    );
  }
}

class _SkillTile extends StatelessWidget {
  const _SkillTile(this.s);
  final SkillDef s;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final lvl = c.skillProf[s.key] ?? 0;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      // Tocar el círculo cambia la competencia: ninguna → competente → pericia → ninguna.
      leading: IconButton(
        key: Key('prof_${s.key}'),
        visualDensity: VisualDensity.compact,
        tooltip: L.t(lvl == 0 ? 'prof_none' : (lvl == 1 ? 'proficiency' : 'expertise')),
        icon: Icon(lvl == 0 ? Icons.circle_outlined : (lvl == 1 ? Icons.circle : Icons.stars), size: 18),
        onPressed: () async {
          final reason = await askReason(context);
          if (reason == null) return;
          st.change('skillProf:${s.key}', (lvl + 1) % 3, reason: reason);
        },
      ),
      title: Text('${L.t('sk_${s.key}')} (${L.t('abbr_${s.ability}')})'),
      trailing: Text(sign(skillBonus(c, s)), style: Theme.of(context).textTheme.titleMedium),
      onTap: () => editFields(context, L.t('sk_${s.key}'), [
        FieldSpec('skillProf:${s.key}', L.t('proficiency_lvl'), lvl, type: 'int'),
        FieldSpec('ovr:skill:${s.key}', L.t('manual_bonus'), c.overrides['skill:${s.key}'],
            type: 'int', nullable: true),
      ]),
    );
  }
}
