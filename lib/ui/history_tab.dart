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
  final what = switch (e.kind) {
    'item' => L.t('item'),
    'choice' => L.t('class_choice'),
    'class' => L.t('f_className'),
    _ => L.t('feature'),
  };
  if (e.before == null) return '${L.t('added')} · $what: ${_entityName(e.after)}';
  if (e.after == null) return '${L.t('removed')} · $what: ${_entityName(e.before)}';
  return '${L.t('edited')} · $what: ${_entityName(e.after)}';
}

/// Cambios entre [from] y [to] (ambos incluidos; null = sin límite).
List<ChangeEntry> filterHistory(List<ChangeEntry> h, DateTime? from, DateTime? to) => [
      for (final e in h)
        if ((from == null || e.ts >= from.millisecondsSinceEpoch) &&
            (to == null || e.ts <= to.millisecondsSinceEpoch))
          e,
    ];

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  DateTime? _from;
  DateTime? _to;

  /// Elegir fecha y luego hora. [end]: si se cancela la hora, se toma el final del día.
  Future<DateTime?> _pick(DateTime? current, {required bool end}) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
      cancelText: L.t('cancel'),
      confirmText: L.t('ok'),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: current == null
          ? (end ? const TimeOfDay(hour: 23, minute: 59) : const TimeOfDay(hour: 0, minute: 0))
          : TimeOfDay.fromDateTime(current),
      cancelText: L.t('cancel'),
      confirmText: L.t('ok'),
    );
    final t = time ?? (end ? const TimeOfDay(hour: 23, minute: 59) : const TimeOfDay(hour: 0, minute: 0));
    return DateTime(date.year, date.month, date.day, t.hour, t.minute, end ? 59 : 0, end ? 999 : 0);
  }

  Widget _rangeButton(String label, DateTime? v, {required bool end}) => Expanded(
        child: OutlinedButton.icon(
          key: Key(end ? 'hist_to' : 'hist_from'),
          icon: const Icon(Icons.event, size: 18),
          label: Text(
            v == null ? label : '$label ${fmtDate(v.millisecondsSinceEpoch)}',
            overflow: TextOverflow.ellipsis,
          ),
          onPressed: () async {
            final d = await _pick(v, end: end);
            if (d != null) setState(() => end ? _to = d : _from = d);
          },
        ),
      );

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
    final list = filterHistory(st.history, _from, _to);
    final filtered = _from != null || _to != null;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              _rangeButton(L.t('hist_from'), _from, end: false),
              const SizedBox(width: 6),
              _rangeButton(L.t('hist_to'), _to, end: true),
              IconButton(
                tooltip: L.t('hist_clear_filter'),
                icon: const Icon(Icons.filter_alt_off),
                onPressed: filtered ? () => setState(() => _from = _to = null) : null,
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(child: Text(L.d('hist_none_filtered')))
              : ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final e = list[i];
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
                ),
        ),
      ],
    );
  }
}
