import 'package:flutter/material.dart';

import '../data/wikidot.dart';
import '../i18n/l10n.dart';
import '../logic/wiki_item.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'formula_builder.dart';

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
  late final TextEditingController _ac;
  late String _kind;
  late bool _equipped;
  final _nameFocus = FocusNode();
  bool _downloading = false;
  String? _wdError;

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
    _ac = TextEditingController(text: i.acFormula);
    _kind = _kinds.contains(i.kind) ? i.kind : 'other';
    _equipped = i.equipped;
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _damage, _attack, _nat20, _notes, _qty, _ac]) {
      c.dispose();
    }
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _downloadItems() async {
    setState(() {
      _downloading = true;
      _wdError = null;
    });
    try {
      await Wikidot.instance.refreshItems();
    } catch (e) {
      _wdError = '${L.t('wd_error')} ($e)';
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  /// Sugerencia elegida: nombre y tipo, y solo los campos que estén vacíos.
  void _applySuggestion(WikiItem w) {
    final s = suggestFrom(AppScope.of(context).character, w);
    void fill(TextEditingController c, String v) {
      if (c.text.trim().isEmpty && v.isNotEmpty) c.text = v;
    }

    setState(() {
      _name.text = w.name;
      _kind = s.kind;
      fill(_damage, s.damage);
      fill(_attack, s.attack);
      fill(_ac, s.ac);
      fill(_desc, s.description);
    });
  }

  Widget _nameField() {
    final wd = Wikidot.instance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RawAutocomplete<WikiItem>(
          textEditingController: _name,
          focusNode: _nameFocus,
          displayStringForOption: (w) => w.name,
          optionsBuilder: (v) {
            final q = v.text.trim().toLowerCase();
            if (q.length < 2) return const Iterable<WikiItem>.empty();
            return wd.items.where((w) => w.name.toLowerCase().contains(q)).take(30);
          },
          onSelected: _applySuggestion,
          fieldViewBuilder: (context, ctl, focus, onSubmit) => TextField(
            controller: ctl,
            focusNode: focus,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: L.t('f_name'),
              helperText: wd.items.isEmpty ? null : L.d('item_suggest_hint'),
              helperMaxLines: 2,
            ),
          ),
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280, maxWidth: 360),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final w in options)
                      ListTile(
                        dense: true,
                        title: Text(w.name),
                        subtitle: Text([
                          L.t('k_${w.kind}'),
                          if (w.damage.isNotEmpty) w.damage,
                          if (w.ac.isNotEmpty) 'AC ${w.ac}',
                          if (w.kind == 'magic' && w.extra.isNotEmpty) w.extra,
                        ].join(' · ')),
                        onTap: () => onSelected(w),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (wd.items.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: _downloading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.cloud_download),
              label: Text(L.t('item_suggest_get')),
              onPressed: _downloading ? null : _downloadItems,
            ),
          ),
        if (_wdError != null)
          Text(_wdError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ],
    );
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
    i.acFormula = _ac.text.trim();
    i.equipped = _equipped;
    Navigator.pop(context, ItemEditResult(item: i));
  }

  /// Botón al final del campo: abre el constructor por bloques con lo escrito.
  Widget _builderButton(TextEditingController ctl, String title, {bool dice = false}) => IconButton(
        icon: const Icon(Icons.construction),
        tooltip: L.t('build_formula'),
        onPressed: () async {
          final v = await buildFormula(context, title: title, initial: ctl.text, dice: dice);
          if (v != null && mounted) setState(() => ctl.text = v);
        },
      );

  @override
  Widget build(BuildContext context) {
    final isWeapon = _kind == 'weapon';
    final isArmor = _kind == 'armor';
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
          _nameField(),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('kind_$_kind'),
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
                suffixIcon: _builderButton(_damage, L.t('damage_formula'), dice: true),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _attack,
              decoration: InputDecoration(
                labelText: L.t('attack_formula'),
                hintText: L.d('attack_hint'),
                suffixIcon: _builderButton(_attack, L.t('attack_formula')),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nat20,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: L.t('nat20_field')),
            ),
          ],
          if (isArmor) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _ac,
              decoration: InputDecoration(
                labelText: L.t('item_ac_formula'),
                hintText: '14 + DEX MAX 2',
                helperText: L.d('item_ac_hint'),
                helperMaxLines: 3,
                suffixIcon: _builderButton(_ac, L.t('item_ac_formula')),
              ),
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
