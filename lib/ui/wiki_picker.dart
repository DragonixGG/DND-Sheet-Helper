import 'package:flutter/material.dart';

import '../data/wikidot.dart';
import '../i18n/l10n.dart';

/// Qué lista de wikidot se muestra.
enum WikiKind { cls, subclass, race, background }

/// Elegir un nombre de wikidot (clase, subclase, raza o trasfondo). Solo devuelve el nombre
/// en inglés; el campo se puede seguir escribiendo a mano. [cls] = clase escrita en la hoja
/// (para las subclases). La lista se baja la primera vez y queda en la caché.
Future<String?> pickWikiName(BuildContext context, WikiKind kind, {String cls = ''}) {
  return showDialog<String>(
    context: context,
    builder: (_) => WikiPickerDialog(kind: kind, cls: cls),
  );
}

class WikiPickerDialog extends StatefulWidget {
  const WikiPickerDialog({super.key, required this.kind, this.cls = ''});
  final WikiKind kind;
  final String cls;

  @override
  State<WikiPickerDialog> createState() => _WikiPickerDialogState();
}

class _WikiPickerDialogState extends State<WikiPickerDialog> {
  final _wd = Wikidot.instance;
  String _query = '';
  bool _busy = false;
  String? _error;

  Future<void> _download() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _wd.refreshOptions();
    } catch (e) {
      _error = '${L.t('wd_error')} ($e)';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<String> _names() {
    final o = _wd.options;
    switch (widget.kind) {
      case WikiKind.cls:
        return o.classes;
      case WikiKind.subclass:
        return o.subclassesOf(widget.cls);
      case WikiKind.race:
        return o.races;
      case WikiKind.background:
        return o.backgrounds;
    }
  }

  String get _title => switch (widget.kind) {
        WikiKind.cls => L.t('f_className'),
        WikiKind.subclass => L.t('f_subclass'),
        WikiKind.race => L.t('f_race'),
        WikiKind.background => L.t('f_background'),
      };

  @override
  Widget build(BuildContext context) {
    final empty = _wd.options.isEmpty;
    final q = _query.trim().toLowerCase();
    final names = [for (final n in _names()) if (q.isEmpty || n.toLowerCase().contains(q)) n];
    String? message;
    if (empty) {
      message = L.d('wd_options_get');
    } else if (widget.kind == WikiKind.subclass && widget.cls.trim().isEmpty) {
      message = L.d('wd_subclass_need_class');
    } else if (_names().isEmpty) {
      message = L.d('wd_subclass_none').replaceAll('%s', widget.cls.trim());
    }

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(_title)),
          if (!empty)
            IconButton(
              tooltip: L.t('wd_refresh'),
              icon: const Icon(Icons.refresh),
              onPressed: _busy ? null : _download,
            ),
        ],
      ),
      content: SizedBox(
        width: 360,
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            if (message != null) ...[
              Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(message)),
              if (empty)
                FilledButton.icon(
                  icon: const Icon(Icons.cloud_download),
                  label: Text(L.t('wd_download')),
                  onPressed: _busy ? null : _download,
                ),
            ] else ...[
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: L.t('search'),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 4),
              Text(L.d('wd_names_note'), style: Theme.of(context).textTheme.bodySmall),
              Expanded(
                child: ListView.builder(
                  itemCount: names.length,
                  itemBuilder: (context, i) => ListTile(
                    dense: true,
                    title: Text(names[i]),
                    onTap: () => Navigator.pop(context, names[i]),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('cancel'))),
      ],
    );
  }
}
