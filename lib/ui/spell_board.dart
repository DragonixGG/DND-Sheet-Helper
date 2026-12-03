import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../i18n/l10n.dart';
import '../i18n/spell_view.dart';
import '../logic/rules.dart';
import '../models/spell.dart';
import '../state/app_state.dart';
import 'spell_card.dart';
import 'spell_catalog_page.dart';
import 'spell_form_page.dart';
import 'widgets.dart';

const _cream = Color(0xFFFBF4E4);
const _ink = Color(0xFF2B2118);

void _openCatalog(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SpellCatalogPage()));

void _snack(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Huecos totales de un tipo: el límite fijado, o los usados + 1 si no hay límite.
int slotCount(AppState st, {required bool cantrip}) {
  final c = st.character;
  final limit = cantrip ? c.cantripSlots : c.preparedSlots;
  final used = st.preparedOf(cantrip: cantrip).length;
  return limit > 0 ? max(limit, used) : used + 1;
}

bool _hasFreeSlot(AppState st, {required bool cantrip}) =>
    st.preparedOf(cantrip: cantrip).length < slotCount(st, cantrip: cantrip);

/// Abre la carta grande de un hechizo de la hoja con sus acciones.
void openSpellEntry(BuildContext context, SpellEntry e) {
  final st = AppScope.of(context);
  final s = e.spell!;
  final cantrip = s.level == 0;
  final casters = spellcastingClasses(st.character);
  showSpellDialog(context, s, actions: [
    // Multiclase: con qué clase se lanza (su característica da el ataque y la CD).
    if (casters.length > 1)
      Builder(
        builder: (ctx) => TextButton.icon(
          key: const Key('spell_class'),
          icon: const Icon(Icons.school_outlined),
          label: Text('${L.t('spell_class')}: ${spellClassOf(st.character, e.cls).name}'),
          onPressed: () async {
            final id = await showDialog<String>(
              context: ctx,
              builder: (d) => SimpleDialog(
                title: Text(L.t('spell_class')),
                children: [
                  for (final k in casters)
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(d, k.id),
                      child: Text('${k.name} · ${L.t('abbr_${k.castAbility}')}'),
                    ),
                ],
              ),
            );
            if (id == null) return;
            e.cls = id;
            st.touchSpells();
            if (ctx.mounted) Navigator.pop(ctx);
          },
        ),
      ),
    Builder(
      builder: (ctx) => TextButton.icon(
        icon: const Icon(Icons.delete_outline),
        label: Text(L.t('remove_spell')),
        onPressed: () {
          st.removeSpell(e.id);
          Navigator.pop(ctx);
        },
      ),
    ),
    Builder(
      builder: (ctx) => TextButton.icon(
        icon: const Icon(Icons.edit),
        label: Text(L.t('edit_spell')),
        onPressed: () {
          Navigator.pop(ctx);
          Navigator.push(context, MaterialPageRoute(builder: (_) => SpellFormPage(entry: e)));
        },
      ),
    ),
    Builder(
      builder: (ctx) => FilledButton.tonal(
        onPressed: () {
          if (!e.prepared && st.settings.spellCards && !_hasFreeSlot(st, cantrip: cantrip)) {
            _snack(context, L.t('slots_full'));
            return;
          }
          st.setPrepared(e.id, !e.prepared);
          Navigator.pop(ctx);
        },
        child: Text(e.prepared ? L.t('unprepare') : L.t('prepare')),
      ),
    ),
  ]);
}

/// Carta pequeña con el formato de la carta grande (crema y borde de la escuela).
class SpellMiniCard extends StatelessWidget {
  const SpellMiniCard(this.spell, {super.key, required this.width, this.lifted = false});
  final Spell spell;
  final double width;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final s = spell;
    final color = schoolColor(s.school);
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
                  L.t('school_${s.school}').toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: color, letterSpacing: 0.4),
                ),
              ),
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                child: Text('${s.level}',
                    style: const TextStyle(
                        fontFamily: 'serif', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Center(
              child: Text(
                spellName(s).toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontFamily: 'serif', fontSize: 12.5, height: 1.1, fontWeight: FontWeight.bold, color: _ink),
              ),
            ),
          ),
          Divider(height: 6, color: color.withAlpha(110)),
          Text(s.castTime,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9, color: _ink)),
          Text(
            [s.range, if (s.concentration) 'C', if (s.ritual) 'R'].where((e) => e.isNotEmpty).join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9, color: _ink),
          ),
        ],
      ),
    );
  }
}

/// Hueco vacío con borde punteado.
class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.width, required this.highlight, this.icon = Icons.add});
  final double width;
  final bool highlight;
  final IconData icon;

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
      ),
      child: CustomPaint(
        painter: _DashedRRect(color, highlight ? 2.5 : 1.5),
        child: Center(child: Icon(icon, color: color.withAlpha(highlight ? 255 : 150))),
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  _DashedRRect(this.color, this.width);
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(10)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, min(d + 7, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRect old) => old.color != color || old.width != width;
}

/// Carta que se puede arrastrar (pulsación larga) y tocar para verla en grande.
/// Al acercarla al borde superior o inferior, la página se desplaza sola.
class _DraggableCard extends StatefulWidget {
  const _DraggableCard({required this.entry, required this.width});
  final SpellEntry entry;
  final double width;

  @override
  State<_DraggableCard> createState() => _DraggableCardState();
}

class _DraggableCardState extends State<_DraggableCard> {
  EdgeDraggingAutoScroller? _scroller;

  void _start() {
    // La página (vertical), no la fila del grimorio (horizontal).
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    _scroller = scrollable == null
        ? null
        : EdgeDraggingAutoScroller(
            scrollable,
            velocityScalar: 25,
            onScrollViewScrolled: () {},
          );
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
    final entry = widget.entry;
    final width = widget.width;
    final card = SpellMiniCard(entry.spell!, width: width);
    return LongPressDraggable<String>(
      data: entry.id,
      hapticFeedbackOnStart: true,
      onDragStarted: _start,
      onDragUpdate: _update,
      onDragEnd: (_) => _stop(),
      onDraggableCanceled: (v, o) => _stop(),
      onDragCompleted: _stop,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.rotate(
          angle: -0.06,
          child: Transform.scale(scale: 1.1, child: SpellMiniCard(entry.spell!, width: width, lifted: true)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: card),
      child: GestureDetector(onTap: () => openSpellEntry(context, entry), child: card),
    );
  }
}

/// Vista de cartas: huecos de trucos y de hechizos preparados, y el grimorio debajo.
class SpellBoard extends StatelessWidget {
  const SpellBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = ((box.maxWidth - 16) / 3).clamp(88.0, 130.0);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SlotSection(cantrip: true, width: w),
          _SlotSection(cantrip: false, width: w),
          _Grimoire(width: w * 0.85),
        ],
      );
    });
  }
}

class _SlotSection extends StatelessWidget {
  const _SlotSection({required this.cantrip, required this.width});
  final bool cantrip;
  final double width;

  bool _fits(AppState st, String id) {
    final e = st.entry(id);
    final s = e?.spell;
    return s != null && (s.level == 0) == cantrip;
  }

  void _drop(BuildContext context, String id, {SpellEntry? onto}) {
    final st = AppScope.of(context);
    if (!_fits(st, id)) {
      _snack(context, cantrip ? L.d('only_cantrips') : L.d('no_cantrips_here'));
      return;
    }
    if (onto != null && onto.id != id) {
      st.swapPrepared(onto.id, id);
    } else if (onto == null) {
      st.setPrepared(id, true);
    }
    if (st.settings.haptics) HapticFeedback.selectionClick();
  }

  Future<void> _pick(BuildContext context) async {
    final st = AppScope.of(context);
    final options = st.grimoire(cantrip: cantrip);
    if (options.isEmpty) {
      _snack(context, L.d('empty_grimoire'));
      _openCatalog(context);
      return;
    }
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(L.t('pick_spell'), style: Theme.of(ctx).textTheme.titleMedium),
            ),
            for (final e in options)
              ListTile(
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: schoolColor(e.spell!.school),
                  child: Text('${e.spell!.level}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                ),
                title: Text(spellName(e.spell!)),
                subtitle: Text(L.t('school_${e.spell!.school}')),
                onTap: () => Navigator.pop(ctx, e.id),
              ),
          ],
        ),
      ),
    );
    if (id != null && context.mounted) _drop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.character;
    final prepared = st.preparedOf(cantrip: cantrip);
    final total = slotCount(st, cantrip: cantrip);
    final limit = cantrip ? c.cantripSlots : c.preparedSlots;
    final title = cantrip ? L.t('cantrips') : L.t('hand');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          limit > 0 ? '$title  ${prepared.length}/$limit' : title,
          trailing: IconButton(
            tooltip: L.t('card_slots'),
            icon: const Icon(Icons.tune, size: 20),
            onPressed: () => editFields(context, L.t('card_slots'), [
              FieldSpec(cantrip ? 'cantripSlots' : 'preparedSlots',
                  cantrip ? L.t('cantrip_slots') : L.t('prepared_slots'), limit,
                  type: 'int', hint: '0 = ∞'),
            ]),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < total; i++)
              if (i < prepared.length)
                DragTarget<String>(
                  onWillAcceptWithDetails: (d) => d.data != prepared[i].id,
                  onAcceptWithDetails: (d) => _drop(context, d.data, onto: prepared[i]),
                  builder: (context, cand, _) => AnimatedScale(
                    duration: const Duration(milliseconds: 150),
                    scale: cand.isNotEmpty ? 1.06 : 1,
                    child: _DraggableCard(entry: prepared[i], width: width),
                  ),
                )
              else
                DragTarget<String>(
                  onWillAcceptWithDetails: (d) => !prepared.any((p) => p.id == d.data),
                  onAcceptWithDetails: (d) => _drop(context, d.data),
                  builder: (context, cand, _) => GestureDetector(
                    onTap: () => _pick(context),
                    child: _EmptySlot(width: width, highlight: cand.isNotEmpty),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

class _Grimoire extends StatelessWidget {
  const _Grimoire({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final cards = [...st.grimoire(cantrip: true), ...st.grimoire(cantrip: false)];
    final hidden = st.settings.hiddenDecks.contains('grimoire');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          '${L.t('grimoire')} (${cards.length})',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.auto_stories, size: 18),
                label: Text(L.t('catalog')),
                onPressed: () => _openCatalog(context),
              ),
              IconButton(
                tooltip: L.t(hidden ? 'deck_show' : 'deck_hide'),
                icon: Icon(hidden ? Icons.expand_more : Icons.expand_less),
                onPressed: () => st.toggleDeck('grimoire'),
              ),
            ],
          ),
        ),
        if (!hidden) ...[
        DragTarget<String>(
          // Soltar aquí una carta preparada la devuelve al grimorio.
          onWillAcceptWithDetails: (d) => st.entry(d.data)?.prepared ?? false,
          onAcceptWithDetails: (d) {
            st.setPrepared(d.data, false);
            if (st.settings.haptics) HapticFeedback.selectionClick();
          },
          builder: (context, cand, _) => AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: cand.isNotEmpty ? cs.primary.withAlpha(30) : cs.surfaceContainerHighest.withAlpha(120),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cand.isNotEmpty ? cs.primary : Colors.transparent, width: 2),
            ),
            child: SizedBox(
              height: width * 1.4 + 6,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _openCatalog(context),
                      child: _EmptySlot(width: width, highlight: false, icon: Icons.library_add),
                    ),
                  ),
                  for (final e in cards)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _DraggableCard(entry: e, width: width),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(cards.isEmpty ? L.d('empty_grimoire') : L.d('grimoire_hint'),
              style: Theme.of(context).textTheme.bodySmall),
        ),
        ],
      ],
    );
  }
}
