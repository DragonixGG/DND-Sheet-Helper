import 'package:flutter/foundation.dart';

import '../i18n/l10n.dart';
import '../i18n/spell_view.dart';
import 'translator.dart';
import 'wikidot.dart';

/// Lo que mantiene viva la app mientras dura la descarga (en el móvil, un servicio de
/// Android con notificación; en los tests, nada).
abstract class BulkKeepAlive {
  Future<void> start(String title, String text);
  Future<void> update(String title, String text);
  Future<void> stop();
}

enum BulkPhase { idle, list, download, translate, done, cancelled, error }

/// Descarga y traducción de una vez de todos los hechizos de wikidot (Ajustes).
/// Lo ya bajado o traducido queda en las cachés, así que al volver a empezar
/// después de cancelar o de un error se retoma donde iba.
class BulkSpells extends ChangeNotifier {
  BulkSpells._();
  static final instance = BulkSpells._();

  /// Pausa entre páginas para no saturar wikidot (en los tests, cero).
  Duration pause = const Duration(milliseconds: 300);

  /// Fallos seguidos de descarga a partir de los cuales se para (sin conexión).
  static const maxFailsInRow = 5;

  BulkPhase phase = BulkPhase.idle;
  int done = 0, total = 0;

  /// Hechizos que no se pudieron bajar (página no reconocida); se reintentan la próxima vez.
  int failed = 0;
  String error = '';
  bool _cancel = false;

  /// Se asigna al arrancar la app (`ForegroundKeeper`).
  BulkKeepAlive? keepAlive;
  int _lastNotified = -1;

  String get _progressText => switch (phase) {
        BulkPhase.list => L.t('bulk_list'),
        BulkPhase.translate => L.t('bulk_translating').replaceAll('%a', '$done').replaceAll('%b', '$total'),
        _ => L.t('bulk_downloading').replaceAll('%a', '$done').replaceAll('%b', '$total'),
      };

  /// Progreso en la notificación, cada 10 hechizos (y al cambiar de fase).
  void _notify({bool force = false}) {
    final k = keepAlive;
    if (k == null) return;
    if (!force && (done - _lastNotified).abs() < 10) return;
    _lastNotified = done;
    k.update(L.t('bulk_spells'), _progressText);
  }

  bool get running =>
      phase == BulkPhase.list || phase == BulkPhase.download || phase == BulkPhase.translate;

  /// Hechizos de la lista ya bajados.
  int get downloadedCount {
    final wd = Wikidot.instance;
    return wd.rows.where((r) => wd.spells.containsKey(r.slug)).length;
  }

  /// Hechizos bajados que ya tienen todo su texto en español.
  int get translatedCount {
    final wd = Wikidot.instance;
    var n = 0;
    for (final r in wd.rows) {
      final s = wd.spells[r.slug];
      if (s != null && spellView(s, lang: AppLang.es).missing.isEmpty) n++;
    }
    return n;
  }

  void cancel() {
    if (running) _cancel = true;
  }

  void _set(BulkPhase p, {int? done, int? total}) {
    phase = p;
    if (done != null) this.done = done;
    if (total != null) this.total = total;
    if (running) _notify(force: true);
    notifyListeners();
  }

  Future<void> start() async {
    if (running) return;
    _cancel = false;
    failed = 0;
    error = '';
    final wd = Wikidot.instance;
    final tr = AutoTranslator.instance;
    _lastNotified = -1;
    await keepAlive?.start(L.t('bulk_spells'), L.t('bulk_list'));
    try {
      // 1. Lista de hechizos (si aún no está).
      if (wd.rows.isEmpty) {
        _set(BulkPhase.list, done: 0, total: 0);
        await wd.refreshList();
      }

      // 2. Páginas de los hechizos que faltan.
      final todo = [for (final r in wd.rows) if (!wd.spells.containsKey(r.slug)) r.slug];
      _set(BulkPhase.download, done: wd.rows.length - todo.length, total: wd.rows.length);
      var failsInRow = 0;
      var sinceSave = 0;
      for (final slug in todo) {
        if (_cancel) return _set(BulkPhase.cancelled);
        try {
          await wd.spell(slug, save: false);
          failsInRow = 0;
          done++;
          if (++sinceSave >= 20) {
            sinceSave = 0;
            await wd.saveCache();
          }
        } catch (e) {
          failed++;
          if (++failsInRow >= maxFailsInRow) {
            error = e.toString();
            return _set(BulkPhase.error);
          }
        }
        _notify();
        notifyListeners();
        if (pause > Duration.zero) await Future<void>.delayed(pause);
      }
      await wd.saveCache();

      // 3. Traducción automática de lo que no tiene traducción manual ni de fábrica.
      final spells = [for (final r in wd.rows) if (wd.spells[r.slug] != null) wd.spells[r.slug]!];
      _set(BulkPhase.translate, done: 0, total: spells.length);
      sinceSave = 0;
      for (final s in spells) {
        if (_cancel) return _set(BulkPhase.cancelled);
        final missing = spellView(s, lang: AppLang.es).missing;
        if (missing.isNotEmpty) {
          if (tr.engine == null) {
            error = 'sin traductor';
            return _set(BulkPhase.error);
          }
          await tr.request(missing, save: false, retry: true);
          if (missing.any((t) => tr.cached(t) == null)) {
            error = tr.lastError.isEmpty ? 'sin traducción' : tr.lastError;
            return _set(BulkPhase.error);
          }
          if (++sinceSave >= 10) {
            sinceSave = 0;
            await tr.saveCache();
          }
        }
        done++;
        _notify();
        notifyListeners();
      }
      _set(BulkPhase.done);
    } catch (e) {
      error = e.toString();
      _set(BulkPhase.error);
    } finally {
      await wd.saveCache();
      await tr.saveCache();
      await keepAlive?.stop();
    }
  }

  @visibleForTesting
  void resetForTest() {
    phase = BulkPhase.idle;
    done = total = failed = 0;
    error = '';
    _cancel = false;
  }
}
