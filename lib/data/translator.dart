import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../i18n/spell_es.dart';

/// Motor de traducción inglés → español. En el móvil es Google ML Kit (en el propio
/// teléfono); en los tests, uno falso. Devuelve null si no puede traducir.
typedef TranslateEngine = Future<String?> Function(String english);

/// Traducción automática con caché local (`translations_cache.json`).
/// Clave = texto en inglés (ya con los pies pasados a metros), valor = español.
/// Solo se usa para lo que no tiene traducción manual ni de fábrica.
class AutoTranslator extends ChangeNotifier {
  AutoTranslator._();
  static final instance = AutoTranslator._();

  /// Se asigna al arrancar la app (ML Kit) o en los tests.
  TranslateEngine? engine;

  final Map<String, String> _cache = {};
  final Set<String> _pending = {};

  /// Textos que fallaron y cuándo (ms). No se vuelven a pedir solos hasta pasado
  /// [retryAfter]: la carta pide lo que falta cada vez que se redibuja.
  final Map<String, int> _failedAt = {};
  static const retryAfter = Duration(seconds: 30);
  File? _file;

  /// Último error (sin internet para bajar el modelo, etc.), para avisar en la carta.
  String lastError = '';

  Future<void> loadCache() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      _file = File('${dir.path}/translations_cache.json');
      if (await _file!.exists()) {
        final j = jsonDecode(await _file!.readAsString()) as Map;
        _cache.addAll({for (final e in j.entries) e.key.toString(): e.value.toString()});
      }
    } catch (e) {
      debugPrint('No se pudo cargar la caché de traducciones: $e');
    }
  }

  Future<void> _save() async {
    try {
      await _file?.writeAsString(jsonEncode(_cache));
    } catch (e) {
      debugPrint('No se pudo guardar la caché de traducciones: $e');
    }
  }

  static String _key(String english) => metersInEnglish(english.trim());

  /// Traducción ya guardada (sin esperar). null si aún no está.
  String? cached(String english) {
    if (english.trim().isEmpty) return '';
    return _cache[_key(english)];
  }

  bool isPending(String english) => _pending.contains(_key(english));

  /// El último intento de traducir [english] falló (y no hay traducción guardada).
  bool hasFailed(String english) => _failedAt.containsKey(_key(english));

  bool _waiting(String key) {
    final t = _failedAt[key];
    return t != null && DateTime.now().millisecondsSinceEpoch - t < retryAfter.inMilliseconds;
  }

  /// Pide traducir varios textos; avisa (notifyListeners) cuando hay novedades.
  /// No hace nada con los que ya están en caché o en curso.
  /// Con [save] en false no escribe la caché en disco (la descarga en lote usa [saveCache]).
  /// Lo que falló hace poco no se repite salvo con [retry] (botón "Reintentar").
  Future<void> request(Iterable<String> texts, {bool save = true, bool retry = false}) async {
    final list = texts.toList();
    // Se puede llamar durante el build: se avisa a la pantalla después.
    await Future<void>.microtask(() {});
    final todo = <String>[
      for (final t in list)
        if (t.trim().isNotEmpty &&
            !_cache.containsKey(_key(t)) &&
            !_pending.contains(_key(t)) &&
            (retry || !_waiting(_key(t))))
          _key(t),
    ];
    if (todo.isEmpty) return;
    if (engine == null) {
      lastError = 'sin traductor';
      return;
    }
    _pending.addAll(todo);
    notifyListeners();
    var changed = false;
    for (final english in todo) {
      try {
        // Párrafo a párrafo: el traductor trabaja mejor con textos cortos.
        final parts = english.split('\n');
        final out = <String>[];
        for (final p in parts) {
          if (p.trim().isEmpty) {
            out.add(p);
            continue;
          }
          final es = await engine!(p);
          if (es == null) throw Exception('sin traducción');
          out.add(es);
        }
        _cache[english] = out.join('\n');
        _failedAt.remove(english);
        changed = true;
        lastError = '';
      } catch (e) {
        lastError = e.toString();
        _failedAt[english] = DateTime.now().millisecondsSinceEpoch;
      } finally {
        _pending.remove(english);
      }
    }
    if (changed && save) await _save();
    notifyListeners();
  }

  /// Guarda la caché en disco.
  Future<void> saveCache() => _save();

  @visibleForTesting
  void clearForTest() {
    _cache.clear();
    _pending.clear();
    _failedAt.clear();
    lastError = '';
  }
}
