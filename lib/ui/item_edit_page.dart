import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../models/character.dart';

class ItemEditResult {
  ItemEditResult({this.item, this.delete = false});
  final Item? item;
  final bool delete;
}

const _kinds = ['weapon', 'armor', 'gear', 'magic', 'other'];

class ItemEditPage extends StatefulWidget {
  const ItemEditPage({super.key, required this.item, this.isNew = false});
  final Item item;
  final bool isNew;

  @override
  State<ItemEditPage> createState() => _ItemEditPageState();
}

class _ItemEditPageState extends State<ItemEditPage> {
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _damage;
  late final TextEditingController _attack;
  late final TextEditingController _nat20;
  late final TextEditingController _notes;
  late final TextEditingController _qty;
  late String _kind;
  late bool _equipped;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _name = TextEditingController(text: i.name);
    _desc = TextEditingController(text: i.description);
    _damage = TextEditingController(text: i.damage);
    _attack = TextEditingController(text: i.attackFormula);
    _nat20 = TextEditingController(text: i.nat20Damage?.toString() ?? '');
    _notes = TextEditingController(text: i.notes);
    _qty = TextEditingController(text: '${i.quantity}');
    _kind = _kinds.contains(i.kind) ? i.kind : 'other';
    _equipped = i.equipped;
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _damage, _attack, _nat20, _notes, _qty]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(L.t('name_required'))));
      return;
    }
    final i = widget.item;
    i.name = _name.text.trim();
    i.kind = _kind;
    i.description = _desc.text.trim();
    i.damage = _damage.text.trim();
    i.attackFormula = _attack.text.trim();
    i.notes = _notes.text.trim();
    i.quantity = int.tryParse(_qty.text.trim()) ?? 1;
    i.nat20Damage = int.tryParse(_nat20.text.trim());
    i.equipped = _equipped;
    Navigator.pop(context, ItemEditResult(item: i));
  }

  @override
  Widget build(BuildContext context) {
    final isWeapon = _kind == 'weapon';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? L.t('item_new') : L.t('item_edit')),
        actions: [
          if (!widget.isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: L.t('delete'),
              onPressed: () => Navigator.pop(context, ItemEditResult(delete: true)),
            ),
          IconButton(icon: const Icon(Icons.check), tooltip: L.t('save'), onPressed: _save),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: L.t('f_name')),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _kind,
            decoration: InputDecoration(labelText: L.t('kind')),
            items: [
              for (final k in _kinds) DropdownMenuItem(value: k, child: Text(L.t('k_$k'))),
            ],
            onChanged: (v) => setState(() => _kind = v ?? _kind),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _qty,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: L.t('quantity')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: L.t('description')),
          ),
          if (isWeapon) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _damage,
              decoration: InputDecoration(
                labelText: L.t('damage_formula'),
                hintText: L.d('formula_hint'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _attack,
              decoration: InputDecoration(
                labelText: L.t('attack_formula'),
                hintText: L.d('attack_hint'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nat20,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: L.t('nat20_field')),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: L.t('special_notes')),
          ),
        ],
      ),
    );
  }
}
