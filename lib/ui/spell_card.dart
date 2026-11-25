import 'package:flutter/material.dart';

import '../data/translator.dart';
import '../i18n/l10n.dart';
import '../i18n/spell_view.dart';
import '../models/spell.dart';

/// Color del borde por escuela (formato de Tarjetas_de_hechizos.pdf).
Color schoolColor(String school) {
  switch (school) {
    case 'evocation':
      return const Color(0xFFB3261E); // rojo
    case 'abjuration':
      return const Color(0xFF1F5FA8); // azul
    case 'illusion':
      return const Color(0xFF6A3FA0); // morado
    case 'enchantment':
      return const Color(0xFFC2185B); // magenta
    case 'conjuration':
      return const Color(0xFFD98A00); // ámbar
    case 'necromancy':
      return const Color(0xFF2E7D32); // verde
    case 'divination':
      return const Color(0xFF00838F); // turquesa (por definir)
    case 'transmutation':
      return const Color(0xFF8D5524); // marrón (por definir)
  }
  return const Color(0xFF6D6D6D);
}

String spellLevelLabel(Spell s) =>
    s.level == 0 ? L.t('cantrip') : '${L.t('level_n')} ${s.level}';

/// Subtítulo de la carta: "TRUCO DE EVOCACIÓN" o "ABJURACIÓN · NIVEL 1".
String spellSubtitle(Spell s) {
  final school = L.t('school_${s.school}');
  final base = s.level == 0
      ? (L.lang == AppLang.es ? '${L.t('cantrip')} de $school' : '$school ${L.t('cantrip')}')
      : '$school · ${L.t('level_n')} ${s.level}';
  return [
    base,
    if (s.concentration) L.t('concentration'),
    if (s.ritual) L.t('ritual'),
  ].join(' · ').toUpperCase();
}

/// Muestra la carta en una ventana con botones propios (añadir, quitar, editar...).
Future<void> showSpellDialog(BuildContext context, Spell spell, {List<Widget> actions = const []}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: SpellCard(spell),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  ...actions,
                  TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t('close'))),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Carta de hechizo: fondo crema, borde grueso del color de la escuela.
class SpellCard extends StatelessWidget {
  const SpellCard(this.spell, {super.key});
  final Spell spell;

  static const _cream = Color(0xFFFBF4E4);
  static const _ink = Color(0xFF2B2118);
  static const _beige = Color(0xFFEBDDC0);

  @override
  Widget build(BuildContext context) {
    // Se redibuja cuando llega una traducción automática.
    return ListenableBuilder(
      listenable: AutoTranslator.instance,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final s = spell;
    final v = spellView(s);
    // Lo que falta se traduce solo al abrir la carta (y se guarda).
    if (v.translating) AutoTranslator.instance.request(v.missing);
    final color = schoolColor(s.school);
    const serif = 'serif';

    Widget cell(String title, String value) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(),
                    style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.bold, color: color, letterSpacing: 0.6)),
                const SizedBox(height: 2),
                Text(value.isEmpty ? '—' : value,
                    style: const TextStyle(fontSize: 13, color: _ink)),
              ],
            ),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: _cream,
        border: Border.all(color: color, width: 7),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: DefaultTextStyle(
        style: const TextStyle(color: _ink),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.name.toUpperCase(),
                        style: const TextStyle(
                            fontFamily: serif, fontSize: 21, fontWeight: FontWeight.bold, color: _ink),
                      ),
                      // En español, el nombre original debajo (para buscarlo y hablar con el grupo).
                      if (v.nameEn.isNotEmpty)
                        Text(v.nameEn,
                            style: const TextStyle(fontFamily: serif, fontSize: 13, fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                  child: Text('${s.level}',
                      style: const TextStyle(
                          fontFamily: serif, fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(spellSubtitle(s),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color, letterSpacing: 0.8)),
            Divider(color: color.withAlpha(120), height: 14),
            Row(children: [cell(L.t('cast_time'), v.castTime), cell(L.t('range'), v.range)]),
            Row(children: [cell(L.t('components'), v.components), cell(L.t('duration'), v.duration)]),
            Divider(color: color.withAlpha(120), height: 14),
            Text(v.desc, style: const TextStyle(fontSize: 13.5, height: 1.35)),
            if (v.higher.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: _beige, borderRadius: BorderRadius.circular(8)),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: '${L.t('at_higher')} ',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: v.higher),
                  ]),
                  style: const TextStyle(fontSize: 12.5, height: 1.3),
                ),
              ),
            const SizedBox(height: 10),
            Text(
              [
                s.classes.map((c) => L.t('class_$c')).join(', '),
                if (s.source.isNotEmpty)
                  s.source
                else if (SpellCatalog.byId.containsKey(s.id))
                  'SRD 5.1',
              ].where((e) => e.isNotEmpty).join('  ·  '),
              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
            ),
            // Aviso de traducción automática o pendiente (se puede corregir editando el hechizo).
            if (v.translating || v.origin == TrOrigin.auto)
              Builder(builder: (context) {
                final tr = AutoTranslator.instance;
                final failed = v.translating &&
                    v.missing.every((t) => !tr.isPending(t)) &&
                    (tr.engine == null || v.missing.any(tr.hasFailed));
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          v.translating ? (failed ? L.d('tr_failed') : L.d('tr_working')) : L.d('tr_auto'),
                          style: TextStyle(fontSize: 10.5, color: color, fontStyle: FontStyle.italic),
                        ),
                      ),
                      if (failed)
                        TextButton.icon(
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text(L.t('tr_retry')),
                          onPressed: () => tr.request(v.missing, retry: true),
                        ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
