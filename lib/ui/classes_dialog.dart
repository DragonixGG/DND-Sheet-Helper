import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../logic/choices.dart';
import '../logic/creator.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'widgets.dart';
import 'wiki_picker.dart';

/// "Warlock 5 (Hexblade) / Fighter 2": las clases con su nivel y subclase.
String classesLine(Character c) => [
      for (final k in c.classes)
        [
          if (k.name.trim().isNotEmpty) k.name.trim(),
          if (c.isMulticlass) '${k.level}',
          if (k.subclass.trim().isNotEmpty) '(${k.subclass.trim()})',
        ].join(' '),
    ].where((e) => e.isNotEmpty).join(' / ');

/// Campos de una clase para `editFields`: nombre y subclase (con lista de wikidot) y nivel.
List<FieldSpec> classFieldSpecs(ClassLevel k) => [
      FieldSpec('cls:${k.id}:name', L.t('f_className'), k.name,
          pick: (ctx, _) => pickWikiName(ctx, WikiKind.cls)),
      FieldSpec('cls:${k.id}:subclass', L.t('f_subclass'), k.subclass,
          pick: (ctx, cur) => pickWikiName(ctx, WikiKind.subclass, cls: cur['cls:${k.id}:name'] ?? '')),
      FieldSpec('cls:${k.id}:level', L.t('f_class_level'), k.level, type: 'int'),
    ];

/// Lista de clases del personaje (multiclase): editar, quitar (si queda otra) y añadir.
Future<void> showClassesDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const ClassesDialog());

class ClassesDialog extends StatelessWidget {
  const ClassesDialog({super.key});

  Future<void> _remove(BuildContext context, ClassLevel k) async {
    final st = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('remove_class_q').replaceAll('%s', k.name.trim().isEmpty ? '?' : k.name.trim())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(L.t('delete'))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final reason = await askReason(context);
    if (reason == null) return;
    st.changeEntity('class', k.id, null, reason: reason);
  }

  Future<void> _add(BuildContext context) async {
    final st = AppScope.of(context);
    final res = await showDialog<ClassLevel>(context: context, builder: (_) => const _NewClassDialog());
    if (res == null || !context.mounted) return;
    final reason = await askReason(context);
    if (reason == null) return;
    st.changeEntity('class', res.id, res.toJson(), reason: reason);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).character;
    return AlertDialog(
      title: Text(L.t('classes')),
      content: SizedBox(
        width: 340,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final (i, k) in c.classes.indexed)
              ListTile(
                key: Key('class_${k.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text('${k.name.trim().isEmpty ? L.t('class_n').replaceAll('%n', '${i + 1}') : k.name} ${k.level}'),
                subtitle: k.subclass.trim().isEmpty ? null : Text(k.subclass),
                onTap: () => editFields(context, L.t('class_n').replaceAll('%n', '${i + 1}'), classFieldSpecs(k)),
                trailing: c.classes.length > 1
                    ? IconButton(
                        tooltip: L.t('delete'),
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _remove(context, k),
                      )
                    : null,
              ),
            Text(
              '${L.t('f_char_level')}: ${c.level}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          key: const Key('add_class'),
          icon: const Icon(Icons.add),
          label: Text(L.t('add_class')),
          onPressed: () => _add(context),
        ),
        FilledButton(onPressed: () => Navigator.pop(context), child: Text(L.t('lu_done'))),
      ],
    );
  }
}

/// Clase nueva: nombre (escrito o de wikidot), subclase y nivel.
class _NewClassDialog extends StatefulWidget {
  const _NewClassDialog();

  @override
  State<_NewClassDialog> createState() => _NewClassDialogState();
}

class _NewClassDialogState extends State<_NewClassDialog> {
  final _name = TextEditingController();
  final _sub = TextEditingController();
  final _level = TextEditingController(text: '1');

  @override
  void dispose() {
    _name.dispose();
    _sub.dispose();
    _level.dispose();
    super.dispose();
  }

  Future<void> _pick(TextEditingController ctl, WikiKind kind) async {
    final v = await pickWikiName(context, kind, cls: _name.text);
    if (v != null) setState(() => ctl.text = v);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(L.t('add_class')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('new_class_name'),
            controller: _name,
            decoration: InputDecoration(
              labelText: L.t('f_className'),
              suffixIcon: IconButton(
                icon: const Icon(Icons.menu_book),
                onPressed: () => _pick(_name, WikiKind.cls),
              ),
            ),
          ),
          TextField(
            controller: _sub,
            decoration: InputDecoration(
              labelText: L.t('f_subclass'),
              suffixIcon: IconButton(
                icon: const Icon(Icons.menu_book),
                onPressed: () => _pick(_sub, WikiKind.subclass),
              ),
            ),
          ),
          TextField(
            key: const Key('new_class_level'),
            controller: _level,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: L.t('f_class_level')),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('cancel'))),
        FilledButton(
          key: const Key('new_class_ok'),
          onPressed: () => Navigator.pop(
            context,
            ClassLevel(
              name: _name.text.trim(),
              subclass: _sub.text.trim(),
              level: int.tryParse(_level.text.trim()) ?? 1,
              castAbility: castAbilityOf(classSlug(_name.text), _sub.text) ?? 'cha',
            ),
          ),
          child: Text(L.t('add_class')),
        ),
      ],
    );
  }
}
