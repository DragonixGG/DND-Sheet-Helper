import '../data/translator.dart';
import '../models/spell.dart';
import 'l10n.dart';
import 'spell_es.dart';

/// Textos de un hechizo tal como se muestran en el idioma elegido.
/// El hechizo (en inglés) no cambia: esto es solo para la pantalla.
class SpellView {
  const SpellView({
    required this.name,
    this.nameEn = '',
    required this.castTime,
    required this.range,
    required this.components,
    required this.duration,
    required this.desc,
    required this.higher,
    this.origin,
    this.missing = const [],
  });

  /// Nombre a mostrar y, en modo español, el original en inglés para ponerlo debajo.
  final String name, nameEn;
  final String castTime, range, components, duration, desc, higher;

  /// De dónde sale la traducción (null = texto original en inglés).
  final TrOrigin? origin;

  /// Textos en inglés que aún no tienen traducción (se piden al traductor automático).
  final List<String> missing;

  bool get translating => missing.isNotEmpty;
}

/// Traducción con prioridad: manual > de fábrica (SRD) > automática.
SpellEs? spellTranslation(Spell s) {
  if (s.es != null && s.es!.origin == TrOrigin.manual) return s.es;
  return SpellCatalogEs.of(s) ?? s.es;
}

/// [lang] permite pedir la vista de otro idioma que el elegido (descarga en lote).
SpellView spellView(Spell s, {AppLang? lang}) {
  final lang0 = lang ?? L.lang;
  final comps0 = s.material.isEmpty ? s.components : '${s.components} (${s.material})';
  if (lang0 == AppLang.en) {
    return SpellView(
      name: s.name,
      castTime: s.castTime,
      range: s.range,
      components: comps0,
      duration: s.duration,
      desc: s.desc,
      higher: s.higher,
    );
  }
  final tr = spellTranslation(s);
  final missing = <String>[];
  var usedAuto = false;
  final auto = AutoTranslator.instance;

  /// Traducción de [own] si la hay; si no, la automática (o el inglés mientras llega).
  String pick(String english, String own) {
    if (english.trim().isEmpty) return '';
    if (own.isNotEmpty) return own;
    final c = auto.cached(english);
    if (c != null) {
      usedAuto = true;
      return c;
    }
    missing.add(english);
    return english;
  }

  final es = lang0 == AppLang.es;
  final name = es ? pick(s.name, tr?.name ?? '') : s.name;
  final material = pick(s.material, tr?.material ?? '');
  final comps = componentsEs(s.components) ?? s.components;
  return SpellView(
    name: name,
    nameEn: es && name.toLowerCase() != s.name.toLowerCase() ? s.name : '',
    castTime: castTimeEs(s.castTime) ?? pick(s.castTime, tr?.castTime ?? ''),
    range: rangeEs(s.range) ?? pick(s.range, tr?.range ?? ''),
    components: material.isEmpty ? comps : '$comps ($material)',
    duration: durationEs(s.duration) ?? pick(s.duration, tr?.duration ?? ''),
    desc: pick(s.desc, tr?.desc ?? ''),
    higher: pick(s.higher, tr?.higher ?? ''),
    origin: (tr != null && tr.origin != TrOrigin.auto) ? tr.origin : (usedAuto ? TrOrigin.auto : null),
    missing: missing,
  );
}

/// Nombre del hechizo para listas y botones (en español, solo el nombre traducido).
String spellName(Spell s) {
  final v = spellView(s);
  if (v.missing.contains(s.name)) AutoTranslator.instance.request([s.name]);
  return v.name;
}

/// Frase en inglés sacada por la app (nota de nivel): en español, la traducción
/// automática guardada; mientras no está, se pide y se muestra el inglés.
String noteText(String english) {
  if (L.lang == AppLang.en || english.isEmpty) return english;
  final c = AutoTranslator.instance.cached(english);
  if (c != null) return c;
  AutoTranslator.instance.request([english]);
  return english;
}
