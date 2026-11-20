import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'widgets.dart';

String _fmt(dynamic v) {
  if (v == null) return '—';
  if (v is bool) return v ? '✓' : '✗';
  final s = v.toString();
  return s.isEmpty ? '—' : s;
}

String _entityName(dynamic json) =>
    json is Map ? (json['name'] ?? '').toString() : '';

String describe(ChangeEntry e) {
  if (e.kind == 'field') {
    return '${L.fieldLabel(e.target)}: ${_fmt(e.before)} → ${_fmt(e.after)}';
  }
  final what = e.kind == 'item' ? L.t('item') : L.t('feature');
  if (e.before == null) return '${L.t('added')} · $what: ${_entityName(e.after)}';
  if (e.after == null) return '${L.t('removed')} · $what: ${_entityName(e.before)}';
  return '${L.t('edited')} · $what: ${_entityName(e.after)}';
}

class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    if (st.history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(L.d('no_history'), textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: st.history.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final e = st.history[i];
        return ListTile(
          title: Text(describe(e)),
          subtitle: Text(
            '${fmtDate(e.ts)}${e.reason.isEmpty ? '' : '\n${L.t('reason')}: ${e.reason}'}',
          ),
          isThreeLine: e.reason.isNotEmpty,
          trailing: IconButton(
            tooltip: L.t('undo'),
            icon: const Icon(Icons.undo),
            onPressed: () => st.undo(e),
          ),
        );
      },
    );
  }
}
