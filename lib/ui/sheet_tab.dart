import 'dart:async';

import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'ability_roll.dart';
import 'choice_board.dart';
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
              FieldSpec('className', L.t('f_className'), c.className,
                  pick: (ctx, _) => pickWikiName(ctx, WikiKind.cls)),
              FieldSpec('subclass', L.t('f_subclass'), c.subclass,
                  pick: (ctx, cur) => pickWikiName(ctx, WikiKind.subclass, cls: cur['className'] ?? '')),
              FieldSpec('level', L.t('f_level'), c.level, type: 'int'),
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
                      if (c.className.isNotEmpty) c.className,
                      if (c.subclass.isNotEmpty) '(${c.subclass})',
                      '${L.t('f_level')} ${c.level}',
                    ].join(' '),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: cs.primary),
                  ),
                  Text([c.race, c.background, c.alignment].where((e) => e.isNotEmpty).join(' · ')),
                  const SizedBox(height: 4),
                  Text('${L.t('f_pb')}: ${sign(profBonus(c))}  ·  ${L.t('f_xp')}: ${c.xp}',
                      style: Theme.of(context).textTheme.bodySmall),
                  if (!c.creating)
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
                        key: const Key('open_level_up'),
                        icon: const Icon(Icons.trending_up),
                        label: Text(L.t('level_up')),
                        onPressed: () => openLevelUp(context),
                      ),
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

/// Libreta libre: se escribe directamente y se guarda sola (sin diálogo ni historial).
class _LoreNotebook extends StatefulWidget {
  const _LoreNotebook();

  @override
  State<_LoreNotebook> createState() => _LoreNotebookState();
}

class _LoreNotebookState extends State<_LoreNotebook> {
  TextEditingController? _ctl;
  AppState? _st;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _st = AppScope.of(context);
    _ctl ??= TextEditingController(text: _st!.character.lore);
  }

  void _save() {
    _timer?.cancel();
    final st = _st, ctl = _ctl;
    if (st != null && ctl != null) st.change('lore', ctl.text);
  }

  @override
  void dispose() {
    if (_timer?.isActive ?? false) _save();
    _timer?.cancel();
    _ctl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: TextField(
          controller: _ctl,
          minLines: 8,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: L.d('lore_hint'),
          ),
          onChanged: (_) {
            _timer?.cancel();
            _timer = Timer(const Duration(milliseconds: 700), _save);
          },
          onTapOutside: (_) {
            FocusManager.instance.primaryFocus?.unfocus();
            _save();
          },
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
