import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/wikidot.dart';
import '../data/wikidot_class.dart';
import '../i18n/l10n.dart';
import '../logic/choices.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'widgets.dart';

/// Elecciones de clase (invocaciones, metamagia, dotes...) como cartas, igual que los hechizos:
/// huecos según la clase y el nivel, y un mazo con las opciones de wikidot debajo.
/// Pulsación larga y arrastrar al hueco = elegir; devolver al mazo = quitar; tocar = ver la carta.

const _cream = Color(0xFFFBF4E4);
const _ink = Color(0xFF2B2118);

Color choiceColor(String kind) {
  switch (kind) {
    case 'pact':
      return const Color(0xFFD98A00);
    case 'invocation':
      return const Color(0xFF6A3FA0);
    case 'metamagic':
      return const Color(0xFFC2185B);
    case 'maneuver':
      return const Color(0xFFB3261E);
    case 'style':
      return const Color(0xFF8D5524);
    case 'expertise':
      return const Color(0xFF2E7D32);
    case 'asi':
      return const Color(0xFF1F5FA8);
  }
  return const Color(0xFF6D6D6D);
}

void _snack(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Texto de un aviso de requisito (`level:9`, `pact:Blade`, `spell:x`, `ability:str:13`).
String prereqWarning(String code) {
  final p = code.split(':');
  switch (p.first) {
    case 'level':
      return L.d('ch_pre_level').replaceAll('%s', p[1]);
    case 'pact':
      return L.d('ch_pre_pact').replaceAll('%s', p[1]);
    case 'spell':
      return L.d('ch_pre_spell').replaceAll('%s', p.sublist(1).join(':'));
    case 'ability':
      return '${L.t('ab_${p[1]}')} ${p[2]}';
  }
  return code;
}

/// Lo que se arrastra: una opción del mazo o una elección (o habilidad) ya puesta,
/// con su tipo para que solo entre en los huecos de su sección.
class _Drag {
  const _Drag.option(this.kind, WikiOption this.option)
      : choiceId = null,
        skill = null;
  const _Drag.choice(this.kind, String this.choiceId)
      : option = null,
        skill = null;
  const _Drag.skill(String this.skill)
      : kind = 'expertise',
        option = null,
        choiceId = null;
  final String kind;
  final WikiOption? option;
  final String? choiceId;
  final String? skill;
}

/// Carta arrastrable (pulsación larga). Al acercarla al borde superior o
/// inferior, la página se desplaza sola (igual que en los hechizos).
class _ScrollingDraggable extends StatefulWidget {
  const _ScrollingDraggable({required this.data, required this.card, required this.onTap, required this.width});
  final _Drag data;
  final Widget card;
  final VoidCallback onTap;
  final double width;

  @override
  State<_ScrollingDraggable> createState() => _ScrollingDraggableState();
}

class _ScrollingDraggableState extends State<_ScrollingDraggable> {
  EdgeDraggingAutoScroller? _scroller;

  void _start() {
    // La página (vertical), no la fila del mazo (horizontal).
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    _scroller = scrollable == null
        ? null
        : EdgeDraggingAutoScroller(scrollable, velocityScalar: 25, onScrollViewScrolled: () {});
  }

  void _update(DragUpdateDetails d) {
    final w = widget.width;
    _scroller?.startAutoScrollIfNecessary(
      Rect.fromCenter(center: d.globalPosition, width: w, height: w * 1.4),
    );
  }

  void _stop() {
    _scroller?.stopAutoScroll();
    _scroller = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    return LongPressDraggable<_Drag>(
      data: widget.data,
      hapticFeedbackOnStart: true,
      onDragStarted: _start,
      onDragUpdate: _update,
      onDragEnd: (_) => _stop(),
      onDraggableCanceled: (v, o) => _stop(),
      onDragCompleted: _stop,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.rotate(angle: -0.06, child: Transform.scale(scale: 1.1, child: card)),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: card),
      child: GestureDetector(onTap: widget.onTap, child: card),
    );
  }
}

/// Carta pequeña de una elección u opción.
class ChoiceMiniCard extends StatelessWidget {
  const ChoiceMiniCard({
    super.key,
    required this.kind,
    required this.name,
    required this.width,
    this.footer = '',
    this.warning = false,
    this.ua = false,
    this.lifted = false,
  });
  final String kind, name, footer;
  final double width;
  final bool warning, ua, lifted;

  @override
  Widget build(BuildContext context) {
    final color = choiceColor(kind);
    return Container(
      width: width,
      height: width * 1.4,
      padding: const EdgeInsets.fromLTRB(7, 6, 7, 6),
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(lifted ? 90 : 40),
            blurRadius: lifted ? 14 : 3,
            offset: Offset(0, lifted ? 8 : 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  L.t('ck_$kind').toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: color, letterSpacing: 0.4),
                ),
              ),
              if (ua)
                Text('UA', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: color)),
              if (warning) const Icon(Icons.warning_amber, size: 14, color: Color(0xFFB3261E)),
            ],
          ),
          Expanded(
            child: Center(
              child: Text(
                name.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontFamily: 'serif', fontSize: 12, height: 1.1, fontWeight: FontWeight.bold, color: _ink),
              ),
            ),
          ),
          if (footer.isNotEmpty) ...[
            Divider(height: 6, color: color.withAlpha(110)),
            Text(footer,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9, color: _ink)),
          ],
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.width, required this.highlight});
  final double width;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = highlight ? cs.primary : cs.outline;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: width,
      height: width * 1.4,
      decoration: BoxDecoration(
        color: highlight ? cs.primary.withAlpha(30) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(highlight ? 255 : 120), width: highlight ? 2.5 : 1.5),
      ),
      child: Center(child: Icon(Icons.add, color: color.withAlpha(highlight ? 255 : 150))),
    );
  }
}

/// Carta grande: nombre, tipo y libro, requisito (con aviso), texto y acciones.
Future<void> showChoiceCard(
  BuildContext context, {
  required String kind,
  required String name,
  String source = '',
  String prerequisite = '',
  String text = '',
  String detail = '',
  String note = '',
  List<String> warnings = const [],
  List<Widget> actions = const [],
}) {
  final color = choiceColor(kind);
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: _cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 6),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name.toUpperCase(),
                  style: const TextStyle(
                      fontFamily: 'serif', fontSize: 20, fontWeight: FontWeight.bold, color: _ink)),
              const SizedBox(height: 2),
              Text(
                [L.t('ck_$kind').toUpperCase(), if (source.isNotEmpty) source].join(' · '),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color, letterSpacing: 0.5),
              ),
              if (prerequisite.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('${L.t('ch_prereq')}: $prerequisite',
                    style: const TextStyle(fontStyle: FontStyle.italic, color: _ink)),
              ],
              for (final w in warnings)
                Row(children: [
                  const Icon(Icons.warning_amber, size: 16, color: Color(0xFFB3261E)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('${L.d('ch_pre_unmet')}: ${prereqWarning(w)}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFB3261E))),
                  ),
                ]),
              if (detail.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(detail, style: const TextStyle(fontWeight: FontWeight.bold, color: _ink)),
              ],
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(text.isEmpty ? L.d('ch_no_text') : text,
                      style: const TextStyle(fontSize: 13.5, height: 1.3, color: _ink)),
                ),
              ),
              if (note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(note, style: const TextStyle(fontStyle: FontStyle.italic, color: _ink)),
              ],
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 4,
                children: [
                  ...actions,
                  TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('close'))),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Sección "Elecciones de clase" de la Hoja.
class ChoiceBoard extends StatefulWidget {
  const ChoiceBoard({super.key});

  @override
  State<ChoiceBoard> createState() => _ChoiceBoardState();
}

class _ChoiceBoardState extends State<ChoiceBoard> {
  bool _loading = false;

  Future<void> _download() async {
    final st = AppScope.of(context);
    setState(() => _loading = true);
    try {
      await downloadClassData(st.character);
    } catch (_) {
      if (mounted) _snack(context, L.t('wd_error'));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    // Multiclase: se suman las elecciones de cada clase con su nivel de clase.
    final auto = classChoiceCounts(c);
    final noClass = c.classes.every((k) => k.name.trim().isEmpty);
    final missing = classesWithoutData(c);
    final kinds = [
      for (final k in choiceKinds)
        if (auto.containsKey(k) ||
            (c.choiceSlots[k] ?? 0) > 0 ||
            (k == 'expertise' ? c.skillProf.values.any((v) => v >= 2) : c.choices.any((ch) => ch.kind == k)))
          k,
    ];

    return LayoutBuilder(builder: (context, box) {
      final w = ((box.maxWidth - 16) / 3).clamp(88.0, 130.0);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            L.t('class_choices'),
            trailing: IconButton(
              tooltip: L.t('ch_add_kind'),
              icon: const Icon(Icons.add),
              onPressed: () => _addKind(context, kinds),
            ),
          ),
          if (noClass || missing.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(noClass ? L.d('ch_need_class') : L.d('ch_get_d')),
                    if (!noClass)
                      Align(
                        alignment: Alignment.centerRight,
                        child: _loading
                            ? const Padding(
                                padding: EdgeInsets.all(8),
                                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                              )
                            : TextButton.icon(
                                icon: const Icon(Icons.cloud_download),
                                label: Text(L.t('ch_get')),
                                onPressed: _download,
                              ),
                      ),
                  ],
                ),
              ),
            ),
          for (final k in kinds)
            _KindSection(kind: k, auto: auto, cls: cachedClassDataOf(classForKind(c, k)).cls, width: w),
          const _HalfProfSwitches(),
        ],
      );
    });
  }

  /// Añade una sección que la clase no tiene (o sin datos de wikidot): se le pone un hueco.
  Future<void> _addKind(BuildContext context, List<String> shown) async {
    final st = AppScope.of(context);
    final k = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final k in choiceKinds)
              if (!shown.contains(k))
                ListTile(
                  leading: CircleAvatar(radius: 10, backgroundColor: choiceColor(k)),
                  title: Text(L.t('ck_$k')),
                  onTap: () => Navigator.pop(ctx, k),
                ),
          ],
        ),
      ),
    );
    if (k != null) st.change('choiceSlots:$k', 1);
  }
}

/// Interruptores de Aprendiz de todo y Atleta notable (automáticos según la clase).
class _HalfProfSwitches extends StatelessWidget {
  const _HalfProfSwitches();

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final pb = profBonus(c);
    Widget tile(String key, String title, bool on, int bonus) {
      final manual = c.halfProf.containsKey(key);
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text('$title (${sign(bonus)})'),
        subtitle: Text('${L.d('${key}_d')} · ${manual ? L.t('manual') : L.t('ch_auto')}'),
        value: on,
        onChanged: (v) => st.setHalfProf(key, v),
        secondary: manual
            ? IconButton(
                tooltip: L.t('ch_auto'),
                icon: const Icon(Icons.restart_alt),
                onPressed: () => st.setHalfProf(key, null),
              )
            : null,
      );
    }

    return Column(
      children: [
        tile('jack', L.t('jack'), jackOfAllTrades(c), pb ~/ 2),
        tile('athlete', L.t('athlete'), remarkableAthlete(c), (pb + 1) ~/ 2),
      ],
    );
  }
}

class _KindSection extends StatefulWidget {
  const _KindSection({required this.kind, required this.auto, required this.cls, required this.width});
  final String kind;
  final Map<String, int> auto;
  final WikiClass? cls;
  final double width;

  @override
  State<_KindSection> createState() => _KindSectionState();
}

class _KindSectionState extends State<_KindSection> {
  String _query = '';

  String get kind => widget.kind;

  /// Clase que da este tipo de elección (multiclase) y su nivel, para los requisitos.
  ClassLevel get _from => classForKind(AppScope.of(context).character, kind);

  // ---------- Pericias: son las habilidades con pericia de la hoja ----------

  Future<void> _setExpertise(String skill, bool on) async {
    final st = AppScope.of(context);
    final reason = await askReason(context);
    if (reason == null) return;
    st.change('skillProf:$skill', on ? 2 : 1, reason: reason);
    if (st.settings.haptics) HapticFeedback.selectionClick();
  }

  // ---------- Elecciones ----------

  Future<void> _choose(WikiOption o) async {
    final st = AppScope.of(context);
    final c = st.character;
    var opt = o;
    // Las dotes se bajan al elegirlas (la lista solo tiene el nombre).
    if (kind == 'asi' && o.path.isNotEmpty && o.text.isEmpty) {
      try {
        opt = await Wikidot.instance.featPage(o.path);
      } catch (_) {}
    }
    var detail = '';
    if (kind == 'asi' && opt.path.isEmpty) {
      if (!mounted) return;
      final d = await _askText(L.t('ch_asi'), L.d('ch_asi_hint'));
      if (d == null) return;
      detail = d;
    }
    if (!mounted) return;
    final warnings = unmetPrereqs(c, opt, level: _from.level);
    final reason = await askReason(context);
    if (reason == null || !mounted) return;
    final ch = ClassChoice(
      id: newId(),
      kind: kind,
      name: opt.name,
      cls: _from.name,
      level: _from.level,
      source: opt.source,
      path: opt.path,
      prerequisite: opt.prerequisite,
      text: opt.text,
      detail: detail,
    );
    st.changeEntity('choice', ch.id, ch.toJson(), reason: reason);
    if (st.settings.haptics) HapticFeedback.selectionClick();
    if (warnings.isNotEmpty && mounted) {
      _snack(context, '${L.d('ch_pre_unmet')}: ${warnings.map(prereqWarning).join(', ')}');
    }
  }

  Future<void> _remove(String id) async {
    final st = AppScope.of(context);
    final reason = await askReason(context);
    if (reason == null) return;
    st.changeEntity('choice', id, null, reason: reason);
  }

  Future<String?> _askText(String title, String hint) {
    final ctl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctl, autofocus: true, decoration: InputDecoration(hintText: hint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text.trim()), child: Text(L.t('ok'))),
        ],
      ),
    );
  }

  /// Escribir una elección a mano (o editar una guardada).
  Future<void> _edit({ClassChoice? ch}) async {
    final st = AppScope.of(context);
    final name = TextEditingController(text: ch?.name ?? '');
    final level = TextEditingController(text: '${ch?.level ?? _from.level}');
    final detail = TextEditingController(text: ch?.detail ?? '');
    final text = TextEditingController(text: ch?.text ?? '');
    final note = TextEditingController(text: ch?.note ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t('ck_$kind')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: InputDecoration(labelText: L.t('f_name'))),
              TextField(
                controller: level,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: L.t('ch_level')),
              ),
              TextField(
                controller: detail,
                decoration: InputDecoration(labelText: L.t('ch_detail'), hintText: kind == 'asi' ? L.d('ch_asi_hint') : null),
              ),
              TextField(controller: text, minLines: 2, maxLines: 6, decoration: InputDecoration(labelText: L.t('ch_text'))),
              TextField(controller: note, decoration: InputDecoration(labelText: L.t('ch_note'))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(L.t('save'))),
        ],
      ),
    );
    if (ok != true || name.text.trim().isEmpty || !mounted) return;
    final reason = await askReason(context);
    if (reason == null) return;
    final upd = ch == null
        ? ClassChoice(id: newId(), kind: kind, cls: _from.name)
        : ClassChoice.fromJson(ch.toJson());
    upd
      ..name = name.text.trim()
      ..level = int.tryParse(level.text.trim()) ?? 0
      ..detail = detail.text.trim()
      ..text = text.text.trim()
      ..note = note.text.trim();
    st.changeEntity('choice', upd.id, upd.toJson(), reason: reason);
  }

  void _openChoice(ClassChoice ch) {
    final c = AppScope.of(context).character;
    showChoiceCard(
      context,
      kind: kind,
      name: ch.name,
      source: [if (ch.source.isNotEmpty) ch.source, if (ch.level > 0) '${L.t('f_level')} ${ch.level}'].join(' · '),
      prerequisite: ch.prerequisite,
      text: ch.text,
      detail: ch.detail,
      note: ch.note,
      warnings: unmetPrereqs(c, optionOfChoice(ch), level: _from.level),
      actions: [
        Builder(
          builder: (ctx) => TextButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: Text(L.t('ch_remove')),
            onPressed: () {
              Navigator.pop(ctx);
              _remove(ch.id);
            },
          ),
        ),
        Builder(
          builder: (ctx) => TextButton.icon(
            icon: const Icon(Icons.edit),
            label: Text(L.t('ch_edit')),
            onPressed: () {
              Navigator.pop(ctx);
              _edit(ch: ch);
            },
          ),
        ),
      ],
    );
  }

  Future<void> _openOption(WikiOption o, {required bool canChoose}) async {
    // Las dotes de la lista solo traen el nombre: su página se baja al abrir la carta.
    if (kind == 'asi' && o.path.isNotEmpty && o.text.isEmpty) {
      try {
        o = await Wikidot.instance.featPage(o.path);
      } catch (_) {
        if (mounted) _snack(context, L.t('wd_error'));
      }
      if (!mounted) return;
    }
    final c = AppScope.of(context).character;
    showChoiceCard(
      context,
      kind: kind,
      name: o.name,
      source: o.source,
      prerequisite: o.prerequisite,
      text: o.text,
      warnings: unmetPrereqs(c, o, level: _from.level),
      actions: [
        if (canChoose)
          Builder(
            builder: (ctx) => FilledButton.tonal(
              onPressed: () {
                Navigator.pop(ctx);
                _choose(o);
              },
              child: Text(L.t('ch_choose')),
            ),
          ),
      ],
    );
  }

  /// Tocar un hueco vacío: lista de opciones con buscador, o escribir a mano.
  Future<void> _pick(List<WikiOption> options) async {
    if (kind == 'expertise') {
      final skills = _expertiseDeck();
      final k = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: ListView(shrinkWrap: true, children: [
            if (skills.isEmpty) ListTile(title: Text(L.d('ch_no_prof'))),
            for (final s in skills) ListTile(title: Text(L.t('sk_$s')), onTap: () => Navigator.pop(ctx, s)),
          ]),
        ),
      );
      if (k != null && mounted) _setExpertise(k, true);
      return;
    }
    final picked = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _OptionPicker(kind: kind, options: options),
    );
    if (!mounted) return;
    if (picked is WikiOption) {
      _choose(picked);
    } else if (picked == 'manual') {
      _edit();
    }
  }

  List<String> _expertiseDeck() {
    final c = AppScope.of(context).character;
    return [for (final s in skillDefs) if ((c.skillProf[s.key] ?? 0) == 1) s.key];
  }

  Widget _draggable(_Drag data, Widget card, VoidCallback onTap) =>
      _ScrollingDraggable(data: data, card: card, onTap: onTap, width: widget.width);

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final w = widget.width;
    final expertise = kind == 'expertise';

    // Lo puesto en los huecos.
    final chosen = expertise ? const <ClassChoice>[] : [for (final ch in c.choices) if (ch.kind == kind) ch];
    final expertSkills = [for (final s in skillDefs) if ((c.skillProf[s.key] ?? 0) >= 2) s.key];
    final used = expertise ? expertSkills.length : chosen.length;
    final total = choiceSlotCount(c, kind, widget.auto, used);
    final expected = (c.choiceSlots[kind] ?? 0) > 0 ? c.choiceSlots[kind] : widget.auto[kind];

    // El mazo: opciones de wikidot que aún no están elegidas (las de UA al final).
    final options = [
      if (kind == 'asi') WikiOption(name: L.t('ch_asi')),
      ...optionsForKind(kind, widget.cls),
    ];
    final taken = {for (final ch in chosen) ch.name.toLowerCase()};
    var deck = [
      for (final o in options)
        if (!taken.contains(o.name.toLowerCase()) || (kind == 'asi' && o.path.isEmpty)) o,
    ]..sort((a, b) => (a.ua ? 1 : 0) - (b.ua ? 1 : 0));
    if (_query.isNotEmpty) {
      deck = [for (final o in deck) if (o.name.toLowerCase().contains(_query)) o];
    }

    Widget slotFor(int i) {
      if (expertise && i < expertSkills.length) {
        final s = expertSkills[i];
        final card = ChoiceMiniCard(kind: kind, name: L.t('sk_$s'), width: w);
        return _draggable(_Drag.skill(s), card, () {});
      }
      if (!expertise && i < chosen.length) {
        final ch = chosen[i];
        final card = ChoiceMiniCard(
          kind: kind,
          name: ch.name,
          width: w,
          footer: [if (ch.detail.isNotEmpty) ch.detail, if (ch.level > 0) '${L.t('f_level')} ${ch.level}']
              .join(' · '),
          warning: unmetPrereqs(c, optionOfChoice(ch), level: _from.level).isNotEmpty,
        );
        return _draggable(_Drag.choice(kind, ch.id), card, () => _openChoice(ch));
      }
      return DragTarget<_Drag>(
        onWillAcceptWithDetails: (d) =>
            d.data.kind == kind && (expertise ? d.data.skill != null : d.data.option != null),
        onAcceptWithDetails: (d) {
          if (d.data.option != null) _choose(d.data.option!);
          if (d.data.skill != null) _setExpertise(d.data.skill!, true);
        },
        builder: (context, cand, _) => GestureDetector(
          onTap: () => _pick(options),
          child: _EmptySlot(width: w, highlight: cand.isNotEmpty),
        ),
      );
    }

    final deckCards = <Widget>[
      if (expertise)
        for (final s in _expertiseDeck())
          _draggable(_Drag.skill(s), ChoiceMiniCard(kind: kind, name: L.t('sk_$s'), width: w * 0.85), () {})
      else
        for (final o in deck)
          _draggable(
            _Drag.option(kind, o),
            ChoiceMiniCard(
              kind: kind,
              name: o.name,
              width: w * 0.85,
              footer: o.prerequisite.isNotEmpty ? o.prerequisite : o.source,
              ua: o.ua,
              warning: unmetPrereqs(c, o, level: _from.level).isNotEmpty,
            ),
            () => _openOption(o, canChoose: true),
          ),
    ];

    final cs = Theme.of(context).colorScheme;
    final missing = expected == null ? 0 : expected - used;
    final hidden = st.settings.hiddenDecks.contains(kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Row(
            children: [
              CircleAvatar(radius: 6, backgroundColor: choiceColor(kind)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  expected == null ? L.t('ck_$kind') : '${L.t('ck_$kind')}  $used/$expected',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: L.t(hidden ? 'deck_show' : 'deck_hide'),
                icon: Icon(hidden ? Icons.expand_more : Icons.expand_less, size: 20),
                onPressed: () => st.toggleDeck(kind),
              ),
              IconButton(
                tooltip: L.t('ch_slots'),
                icon: const Icon(Icons.tune, size: 20),
                onPressed: () => editFields(context, L.t('ch_slots'), [
                  FieldSpec('choiceSlots:$kind', L.t('ck_$kind'), c.choiceSlots[kind] ?? 0,
                      type: 'int', hint: L.d('ch_slots_hint')),
                ]),
              ),
            ],
          ),
        ),
        if (missing != 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              missing > 0
                  ? L.d('ch_missing').replaceAll('%s', '$missing')
                  : L.d('ch_extra').replaceAll('%s', '${-missing}'),
              style: TextStyle(color: missing > 0 ? cs.error : cs.onSurfaceVariant, fontSize: 12),
            ),
          ),
        Wrap(spacing: 8, runSpacing: 8, children: [for (var i = 0; i < total; i++) slotFor(i)]),
        if (!hidden && (deckCards.isNotEmpty || options.length > 12 || !expertise)) ...[
          if (options.length > 12)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search, size: 18),
                  hintText: L.t('ch_search'),
                ),
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
          const SizedBox(height: 8),
          DragTarget<_Drag>(
            // Soltar aquí una carta puesta la quita.
            onWillAcceptWithDetails: (d) =>
                d.data.kind == kind &&
                (d.data.choiceId != null || (d.data.skill != null && expertSkills.contains(d.data.skill))),
            onAcceptWithDetails: (d) {
              if (d.data.choiceId != null) _remove(d.data.choiceId!);
              if (d.data.skill != null) _setExpertise(d.data.skill!, false);
            },
            builder: (context, cand, _) => AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: cand.isNotEmpty ? cs.primary.withAlpha(30) : cs.surfaceContainerHighest.withAlpha(120),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cand.isNotEmpty ? cs.primary : Colors.transparent, width: 2),
              ),
              child: SizedBox(
                height: w * 0.85 * 1.4 + 6,
                child: deckCards.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(L.d(expertise ? 'ch_no_prof' : 'ch_deck_empty'),
                              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        itemCount: deckCards.length,
                        itemBuilder: (_, i) =>
                            Padding(padding: const EdgeInsets.only(right: 8), child: deckCards[i]),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(L.d('ch_deck_hint'), style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ],
    );
  }
}

/// Lista de opciones para un hueco: buscador, aviso de requisitos y "Escribir a mano".
class _OptionPicker extends StatefulWidget {
  const _OptionPicker({required this.kind, required this.options});
  final String kind;
  final List<WikiOption> options;

  @override
  State<_OptionPicker> createState() => _OptionPickerState();
}

class _OptionPickerState extends State<_OptionPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).character;
    final list = [
      for (final o in widget.options)
        if (_q.isEmpty || o.name.toLowerCase().contains(_q)) o,
    ]..sort((a, b) => (a.ua ? 1 : 0) - (b.ua ? 1 : 0));
    return SafeArea(
      child: SizedBox(
        height: min(MediaQuery.of(context).size.height * 0.75, 600),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                autofocus: widget.options.length > 12,
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: L.t('ch_search')),
                onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(L.t('ch_manual')),
              onTap: () => Navigator.pop(context, 'manual'),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final o = list[i];
                  final warn = unmetPrereqs(c, o, level: classForKind(c, widget.kind).level);
                  return ListTile(
                    leading: CircleAvatar(radius: 8, backgroundColor: choiceColor(widget.kind)),
                    title: Text(o.ua ? '${o.name}  (UA)' : o.name),
                    subtitle: o.prerequisite.isEmpty && o.source.isEmpty
                        ? null
                        : Text(o.prerequisite.isNotEmpty ? '${L.t('ch_prereq')}: ${o.prerequisite}' : o.source),
                    trailing: warn.isEmpty ? null : const Icon(Icons.warning_amber, color: Color(0xFFB3261E)),
                    onTap: () => Navigator.pop(context, o),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
