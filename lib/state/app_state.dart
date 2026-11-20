import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../i18n/l10n.dart';
import '../logic/dice.dart';
import '../logic/rules.dart';
import '../models/character.dart';
import '../models/spell.dart';

class Settings {
  Settings({
    this.lang = AppLang.mixed,
    this.logHp = false,
    this.haptics = true,
    this.animations = true,
  });
  AppLang lang;
  bool logHp;
  bool haptics;
  bool animations;

  Map<String, dynamic> toJson() =>
      {'lang': lang.name, 'logHp': logHp, 'haptics': haptics, 'animations': animations};

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        lang: AppLang.values.firstWhere(
          (e) => e.name == j['lang'],
          orElse: () => AppLang.mixed,
        ),
        logHp: j['logHp'] == true,
        haptics: j['haptics'] != false,
        animations: j['animations'] != false,
      );
}

class AppState extends ChangeNotifier {
  Character character = Character.khorath();
  List<ChangeEntry> history = [];
  List<RollResult> rolls = [];
  Settings settings = Settings();
  File? _file;

  // ---------- Persistencia ----------

  /// Versión del formato guardado. Subirla al añadir una migración en [_migrate].
  static const dataVersion = 3;

  Future<void> load() async {
    await SpellCatalog.load();
    var from = dataVersion; // instalación nueva: nada que migrar
    try {
      final dir = await getApplicationDocumentsDirectory();
      _file = File('${dir.path}/dnd_sheet.json');
      if (await _file!.exists()) {
        final j = jsonDecode(await _file!.readAsString()) as Map<String, dynamic>;
        from = j['dataVersion'] is int ? j['dataVersion'] as int : 1;
        settings = Settings.fromJson(Map<String, dynamic>.from(j['settings'] as Map? ?? {}));
        character = Character.fromJson(Map<String, dynamic>.from(j['character'] as Map));
        history = _entries(j['history']);
        rolls = [
          if (j['rolls'] is List)
            for (final e in j['rolls'] as List)
              RollResult.fromJson(Map<String, dynamic>.from(e as Map)),
        ];
      }
    } catch (e) {
      debugPrint('No se pudo cargar: $e');
    }
    L.lang = settings.lang;
    if (from < dataVersion) migrate(from);
  }

  /// Corrige datos guardados por versiones anteriores. Cada cambio queda en el historial.
  @visibleForTesting
  void migrate(int from) {
    if (from < 2) {
      // v1 suponía que las armas atacaban con Carisma; el usuario usa Fuerza.
      for (final i in List.of(character.items)) {
        final atk = i.attackFormula.replaceAll(' ', '').toUpperCase();
        if (i.kind != 'weapon' || atk != 'CHA+PROF') continue;
        final upd = Item.fromJson(i.toJson())..attackFormula = 'STR + PROF';
        if (upd.damage.isNotEmpty && !upd.damage.toUpperCase().contains('STR')) {
          upd.damage = '${upd.damage}+STR';
        }
        changeEntity('item', i.id, upd.toJson(), reason: L.d('migr_weapons'));
      }
    }
    if (from < 3 &&
        character.slots.isEmpty &&
        character.className.trim().toLowerCase() == 'warlock') {
      // v3 añade la magia: un Brujo recibe sus espacios de pacto (editables en la app).
      final (count, lvl) = warlockPactSlots(character.level);
      character.slots[lvl] = count;
    }
    _changed();
  }

  List<ChangeEntry> _entries(dynamic v) => [
        if (v is List)
          for (final e in v) ChangeEntry.fromJson(Map<String, dynamic>.from(e as Map)),
      ];

  Map<String, dynamic> _toJson() => {
        'dataVersion': dataVersion,
        'settings': settings.toJson(),
        'character': character.toJson(),
        'history': history.map((e) => e.toJson()).toList(),
        'rolls': rolls.map((e) => e.toJson()).toList(),
      };

  Future<void> _save() async {
    try {
      await _file?.writeAsString(jsonEncode(_toJson()));
    } catch (e) {
      debugPrint('No se pudo guardar: $e');
    }
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  // ---------- Ajustes ----------

  void updateSettings({AppLang? lang, bool? logHp, bool? haptics, bool? animations}) {
    if (animations != null) settings.animations = animations;
    if (lang != null) {
      settings.lang = lang;
      L.lang = lang;
    }
    if (logHp != null) settings.logHp = logHp;
    if (haptics != null) settings.haptics = haptics;
    _changed();
  }

  // ---------- Cambios con historial ----------

  /// Los PV y la inspiraciÃ³n solo se registran si el usuario lo activa.
  bool isLogged(String id) {
    if (id == 'inspiration' || id == 'lore' || id == 'castAbility' || id.startsWith('slots:')) {
      return false;
    }
    if (id == 'hp' || id == 'tempHp') return settings.logHp;
    return true;
  }

  void change(String id, dynamic value, {String reason = ''}) {
    final old = character.get(id);
    if (old == value) return;
    character.set(id, value);
    if (isLogged(id)) {
      history.insert(
        0,
        ChangeEntry(
          ts: DateTime.now().millisecondsSinceEpoch,
          kind: 'field',
          target: id,
          before: old,
          after: value,
          reason: reason,
        ),
      );
    }
    _changed();
  }

  void setHp(int value) {
    change('hp', value.clamp(0, character.maxHp < 0 ? 0 : character.maxHp));
  }

  Map<String, dynamic>? _getEntity(String kind, String id) {
    if (kind == 'item') {
      for (final i in character.items) {
        if (i.id == id) return i.toJson();
      }
    } else {
      for (final t in character.traits) {
        if (t.id == id) return t.toJson();
      }
    }
    return null;
  }

  void _putEntity(String kind, String id, Map<String, dynamic>? v) {
    if (kind == 'item') {
      final idx = character.items.indexWhere((e) => e.id == id);
      if (v == null) {
        if (idx >= 0) character.items.removeAt(idx);
      } else {
        final it = Item.fromJson(v);
        if (idx >= 0) {
          character.items[idx] = it;
        } else {
          character.items.add(it);
        }
      }
    } else {
      final idx = character.traits.indexWhere((e) => e.id == id);
      if (v == null) {
        if (idx >= 0) character.traits.removeAt(idx);
      } else {
        final t = Trait.fromJson(v);
        if (idx >= 0) {
          character.traits[idx] = t;
        } else {
          character.traits.add(t);
        }
      }
    }
  }

  /// AÃ±ade, edita (value != null) o elimina (value == null) un objeto o rasgo.
  void changeEntity(String kind, String id, Map<String, dynamic>? value, {String reason = ''}) {
    final before = _getEntity(kind, id);
    if (jsonEncode(before) == jsonEncode(value)) return;
    _putEntity(kind, id, value);
    history.insert(
      0,
      ChangeEntry(
        ts: DateTime.now().millisecondsSinceEpoch,
        kind: kind,
        target: id,
        before: before,
        after: value,
        reason: reason,
      ),
    );
    _changed();
  }

  void undo(ChangeEntry e) {
    final reason = L.t('undo_reason');
    if (e.kind == 'field') {
      change(e.target, e.before, reason: reason);
    } else {
      final before = e.before == null ? null : Map<String, dynamic>.from(e.before as Map);
      changeEntity(e.kind, e.target, before, reason: reason);
    }
  }

  // ---------- Hechizos (no se registran en el historial) ----------

  /// Gasta (o devuelve) un espacio del nivel [lvl].
  void toggleSlot(int lvl, int index) {
    final max = character.slots[lvl] ?? 0;
    final used = character.slotsUsed[lvl] ?? 0;
    // Tocar un espacio libre gasta uno; tocar uno gastado devuelve uno.
    final next = index < max - used ? used + 1 : used - 1;
    character.slotsUsed[lvl] = next.clamp(0, max);
    _changed();
  }

  /// Descanso largo: recupera todos los espacios.
  void restoreSlots() {
    character.slotsUsed.clear();
    _changed();
  }

  bool hasSpell(String id) => character.spells.any((e) => e.id == id);

  void addSpell(SpellEntry e) {
    if (hasSpell(e.id)) return;
    character.spells.add(e);
    _changed();
  }

  void removeSpell(String id) {
    character.spells.removeWhere((e) => e.id == id);
    _changed();
  }

  void setPrepared(String id, bool v) {
    for (final e in character.spells) {
      if (e.id == id) e.prepared = v;
    }
    _changed();
  }

  void touchSpells() => _changed();

  // ---------- Dados ----------

  RollResult? doRoll(
    String formula, {
    String label = '',
    RollMode mode = RollMode.normal,
    String? nat20Note,
  }) {
    final f = expandTokens(character, formula);
    final r = rollDice(f, label: label, mode: mode);
    if (r == null) return null;
    final res = (r.nat20 && nat20Note != null) ? r.withNote(nat20Note) : r;
    rolls.insert(0, res);
    if (rolls.length > 100) rolls.removeRange(100, rolls.length);
    if (settings.haptics) HapticFeedback.mediumImpact();
    _changed();
    return res;
  }

  void clearRolls() {
    rolls.clear();
    _changed();
  }

  // ---------- Exportar / importar ----------

  String exportJson() => const JsonEncoder.withIndent('  ').convert({
        'format': 'dnd-sheet',
        'version': 1,
        'character': character.toJson(),
        'history': history.map((e) => e.toJson()).toList(),
      });

  bool importJson(String text) {
    try {
      final j = Map<String, dynamic>.from(jsonDecode(text) as Map);
      final charJson = j.containsKey('character') ? j['character'] : j;
      final c = Character.fromJson(Map<String, dynamic>.from(charJson as Map));
      character = c;
      history = j.containsKey('character') ? _entries(j['history']) : [];
      _changed();
      return true;
    } catch (_) {
      return false;
    }
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
