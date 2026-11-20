import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'item_edit_page.dart';
import 'widgets.dart';

IconData _kindIcon(String kind) {
  switch (kind) {
    case 'weapon':
      return Icons.gavel;
    case 'armor':
      return Icons.shield;
    case 'magic':
      return Icons.auto_awesome;
    case 'gear':
      return Icons.backpack;
    default:
      return Icons.category;
  }
}

/// Crea un objeto nuevo (lo usa el botón + de la pantalla principal).
Future<void> addItem(BuildContext context, {String kind = 'gear'}) async {
  final st = AppScope.of(context);
  final res = await Navigator.push<ItemEditResult>(
    context,
    MaterialPageRoute(
      // Las armas nuevas atacan con Fuerza por defecto (editable).
      builder: (_) => ItemEditPage(
        item: Item(id: newId(), kind: kind, attackFormula: 'STR + PROF'),
        isNew: true,
      ),
    ),
  );
  if (res == null || res.item == null || !context.mounted) return;
  final reason = await askReason(context);
  if (reason == null) return;
  st.changeEntity('item', res.item!.id, res.item!.toJson(), reason: reason);
}

Future<void> editItem(BuildContext context, Item item) async {
  final st = AppScope.of(context);
  final res = await Navigator.push<ItemEditResult>(
    context,
    MaterialPageRoute(builder: (_) => ItemEditPage(item: Item.fromJson(item.toJson()))),
  );
  if (res == null || !context.mounted) return;
  final reason = await askReason(context);
  if (reason == null) return;
  st.changeEntity('item', item.id, res.delete ? null : res.item!.toJson(), reason: reason);
}

Future<void> _editTrait(BuildContext context, Trait? trait) async {
  final st = AppScope.of(context);
  final isNew = trait == null;
  final t = trait == null ? Trait(id: newId()) : Trait.fromJson(trait.toJson());
  final nameCtl = TextEditingController(text: t.name);
  final descCtl = TextEditingController(text: t.description);
  // 'save' | 'delete' | null
  final action = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(L.t('feature')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtl,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: L.t('f_name')),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtl,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: L.t('description')),
            ),
          ],
        ),
      ),
      actions: [
        if (!isNew)
          TextButton(onPressed: () => Navigator.pop(c, 'delete'), child: Text(L.t('delete'))),
        TextButton(onPressed: () => Navigator.pop(c), child: Text(L.t('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(c, 'save'), child: Text(L.t('save'))),
      ],
    ),
  );
  if (action == null || !context.mounted) return;
  if (action == 'save' && nameCtl.text.trim().isEmpty) return;
  final reason = await askReason(context);
  if (reason == null) return;
  if (action == 'delete') {
    st.changeEntity('trait', t.id, null, reason: reason);
  } else {
    t.name = nameCtl.text.trim();
    t.description = descCtl.text.trim();
    st.changeEntity('trait', t.id, t.toJson(), reason: reason);
  }
}

class GearTab extends StatelessWidget {
  const GearTab({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SectionTitle(L.t('items')),
        if (c.items.isEmpty) Padding(padding: const EdgeInsets.all(8), child: Text(L.d('no_items'))),
        for (final i in c.items)
          Card(
            child: ListTile(
              leading: Icon(_kindIcon(i.kind)),
              title: Text('${i.name}${i.quantity > 1 ? '  ×${i.quantity}' : ''}'),
              subtitle: Text(
                [
                  L.t('k_${i.kind}'),
                  if (i.damage.isNotEmpty) '${L.t('damage')} ${i.damage}',
                  if (i.description.isNotEmpty) i.description,
                ].join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.edit, size: 18),
              onTap: () => editItem(context, i),
            ),
          ),
        SectionTitle(
          L.t('features'),
          trailing: IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _editTrait(context, null),
          ),
        ),
        if (c.traits.isEmpty)
          Padding(padding: const EdgeInsets.all(8), child: Text(L.d('no_features'))),
        for (final t in c.traits)
          Card(
            child: ListTile(
              title: Text(t.name),
              subtitle: t.description.isEmpty ? null : Text(t.description),
              onTap: () => _editTrait(context, t),
            ),
          ),
        SectionTitle(L.t('f_notes')),
        Card(
          child: ListTile(
            title: Text(c.notes.isEmpty ? '—' : c.notes),
            trailing: const Icon(Icons.edit),
            onTap: () => editFields(context, L.t('f_notes'), [
              FieldSpec('notes', L.t('f_notes'), c.notes, lines: 8),
            ]),
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}
