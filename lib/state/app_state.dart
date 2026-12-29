import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../data/translator.dart';
import '../data/wikidot.dart';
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
    this.spellCards = true,
    this.palette = 'classic',
    this.guideSeen = false,
    Set<String>? hiddenDecks,
  }) : hiddenDecks = hiddenDecks ?? {};
  AppLang lang;
  bool logHp;
  bool haptics;
  bool animations;

  /// Pestaña Hechizos: vista de cartas (true) o de lista.
  bool spellCards;

  /// Paleta del modo claro (`ui/palettes.dart`).
  String palette;

  /// Guía de la app vista (o saltada). Solo se muestra sola en una instalación nueva.
  bool guideSeen;

  /// Mazos de cartas plegados: tipos de elección de la Hoja y 'grimoire' (Hechizos).
  Set<String> hiddenDecks;

  Map<String, dynamic> toJson() => {
        'lang': lang.name,
        'logHp': logHp,
        'haptics': haptics,
        'animations': animations,
        'spellCards': spellCards,
        'palette': palette,
        'guideSeen': guideSeen,
        'hiddenDecks': hiddenDecks.toList(),
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        lang: AppLang.values.firstWhere(
          (e) => e.name == j['lang'],
          orElse: () => AppLang.mixed,
        ),
        logHp: j['logHp'] == true,
        haptics: j['haptics'] != false,
        animations: j['animations'] != false,
        spellCards: j['spellCards'] != false,
        palette: j['palette'] is String ? j['palette'] as String : 'classic',
        guideSeen: j['guideSeen'] == true,
        hiddenDecks: {
          if (j['hiddenDecks'] is List)
            for (final k in j['hiddenDecks'] as List)
              if (k is String) k,
        },
      );
}

/// Un personaje con su historial de cambios y su historial de tiradas.
class Profile {
  Profile(this.character, {List<ChangeEntry>? history, List<RollResult>? rolls})
      : history = history ?? [],
        rolls = rolls ?? [];
  Character character;
  List<ChangeEntry> history;
  List<RollResult> rolls;

  Map<String, dynamic> toJson() => {
        'character': character.toJson(),
        'history': history.map((e) => e.toJson()).toList(),
        'rolls': rolls.map((e) => e.toJson()).toList(),
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        Character.fromJson(Map<String, dynamic>.from(j['character'] as Map)),
        history: _entries(j['history']),
        rolls: _rolls(j['rolls']),
      );
}

List<ChangeEntry> _entries(dynamic v) => [
      if (v is List)
        for (final e in v) ChangeEntry.fromJson(Map<String, dynamic>.from(e as Map)),
    ];

List<RollResult> _rolls(dynamic v) => [
      if (v is List)
        for (final e in v) RollResult.fromJson(Map<String, dynamic>.from(e as Map)),
    ];

/// Primer objeto JSON completo de [text], sin lo que venga detrás (restos de otra escritura).
/// null si no hay ninguno completo.
@visibleForTesting
String? firstJsonObject(String text) {
  final start = text.indexOf('{');
  if (start < 0) return null;
  var depth = 0;
  var inString = false;
  for (var i = start; i < text.length; i++) {
    final ch = text[i];
    if (inString) {
      if (ch == r'\') {
        i++;
      } else if (ch == '"') {
        inString = false;
      }
    } else if (ch == '"') {
      inString = true;
    } else if (ch == '{') {
      depth++;
    } else if (ch == '}' && --depth == 0) {
      return text.substring(start, i + 1);
    }
  }
  return null;
}

class AppState extends ChangeNotifier {
  AppState() {
    // Cuando llega una traducción automática se redibuja lo que muestra hechizos.
    AutoTranslator.instance.addListener(notifyListeners);
  }

  /// Todos los personajes guardados en este móvil. Una instalación nueva empieza vacía.
  List<Profile> profiles = [];
  int _current = 0;
  Settings settings = Settings();
  File? _file;

  bool get hasCharacter => profiles.isNotEmpty;
  int get currentIndex => _current;

  Profile get _p {
    if (profiles.isEmpty) profiles.add(Profile(Character()));
    if (_current >= profiles.length) _current = 0;
    return profiles[_current];
  }

  /// Personaje activo (y su historial y tiradas): el resto de la app trabaja solo con este.
  Character get character => _p.character;
  set character(Character c) => _p.character = c;
  List<ChangeEntry> get history => _p.history;
  set history(List<ChangeEntry> h) => _p.history = h;
  List<RollResult> get rolls => _p.rolls;
  set rolls(List<RollResult> r) => _p.rolls = r;

  // ---------- Persistencia ----------

  /// Versión del formato guardado. Subirla al añadir una migración en [migrate].
  /// v5: lista de personajes (antes había uno solo).
  /// v6: los hechizos guardados pueden llevar su traducción ('es'); los anteriores siguen igual.
  /// v7: los personajes llevan 'creating' (hoja en creación) y 'slotsAuto' (espacios según
  /// clase y nivel); los guardados ya están en juego y conservan sus espacios escritos a mano.
  /// v8: los objetos pueden llevar 'acFormula' (CA de armaduras y escudos); los guardados no
  /// tienen y la CA sigue saliendo de la fórmula del personaje.
  /// v9: los personajes llevan 'choices' (elecciones de clase), 'choiceSlots' y 'halfProf';
  /// los guardados empiezan sin elecciones y con los cálculos en automático.
  /// v10: los ajustes llevan 'guideSeen'; quien ya usaba la app no ve la guía al abrirla.
  /// v11: la libreta pasa a tener páginas ('lorePages'); el texto de 'lore' es la primera
  /// (la conversión la hace `Character.fromJson`, aquí no hay nada que corregir).
  /// v12: multiclase. Los personajes llevan 'classes' (clase, subclase, nivel y característica
  /// de cada una), los espacios de pacto aparte ('pactSlots', 'pactLevel', 'pactUsed') y los
  /// hechizos su clase ('cls'). `Character.fromJson` convierte 'className', 'subclass', 'level'
  /// y 'castAbility' en la primera clase; los espacios y los hechizos quedan igual.
  static const dataVersion = 12;

  Future<void> load() async {
    await SpellCatalog.load();
    await SpellCatalogEs.load();
    await Wikidot.instance.loadCache();
    await AutoTranslator.instance.loadCache();
    try {
      final dir = await getApplicationDocumentsDirectory();
      await loadFile(File('${dir.path}/dnd_sheet.json'));
    } catch (e) {
      debugPrint('No se pudo cargar: $e');
    }
    L.lang = settings.lang;
  }

  /// Carga el guardado de [file] y lo usa desde ahora para guardar. Si está dañado, conserva
  /// una copia y recupera lo que pueda: el principio del propio archivo o, si no, la copia
  /// de la última vez que se abrió bien (`.prev`).
  @visibleForTesting
  Future<void> loadFile(File file) async {
    _file = file;
    final prev = File('${file.path}.prev');
    int? from; // null = nada cargado (instalación nueva): nada que migrar
    if (await file.exists()) {
      try {
        from = _readSaved(await file.readAsString());
        try {
          await file.copy(prev.path);
        } catch (_) {}
      } catch (e) {
        debugPrint('Guardado dañado: $e');
        // Con fecha: no pisa el '.bak' ni otras copias anteriores.
        try {
          await file.copy('${file.path}.${DateTime.now().millisecondsSinceEpoch}.bak');
        } catch (_) {}
        try {
          final text = utf8.decode(await file.readAsBytes(), allowMalformed: true);
          from = _readSaved(firstJsonObject(text) ?? '');
        } catch (_) {}
      }
    }
    if (from == null && await prev.exists()) {
      try {
        from = _readSaved(await prev.readAsString());
      } catch (e) {
        debugPrint('Copia anterior dañada: $e');
      }
    }
    if (from != null && from < dataVersion) migrate(from);
  }

  /// Lee el texto de un guardado y devuelve su versión. Lanza una excepción si no es válido.
  int _readSaved(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    loadSaved(j);
    settings = Settings.fromJson(Map<String, dynamic>.from(j['settings'] as Map? ?? {}));
    return j['dataVersion'] is int ? j['dataVersion'] as int : 1;
  }

  /// Lee el archivo guardado. Hasta la v4 había un solo personaje ('character');
  /// desde la v5 una lista ('profiles'). El personaje antiguo pasa a ser el primero.
  @visibleForTesting
  void loadSaved(Map<String, dynamic> j) {
    if (j['profiles'] is List) {
      profiles = [
        for (final p in j['profiles'] as List) Profile.fromJson(Map<String, dynamic>.from(p as Map)),
      ];
      final cur = j['current'];
      _current = cur is int && cur >= 0 && cur < profiles.length ? cur : 0;
    } else if (j['character'] is Map) {
      profiles = [Profile.fromJson(j)];
      _current = 0;
    }
  }

  /// Corrige datos guardados por versiones anteriores. Cada cambio queda en el historial.
  @visibleForTesting
  void migrate(int from) {
    // v10 (guía): si ya había un guardado, el usuario no es nuevo.
    if (from < 10) settings.guideSeen = true;
    // v1-v4 tenían un solo personaje: las correcciones solo se aplican a él.
    if (!hasCharacter) {
      _changed();
      return;
    }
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
    if (from < 4 &&
        character.cantripSlots == 0 &&
        character.preparedSlots == 0 &&
        character.className.trim().toLowerCase() == 'warlock') {
      // v4 añade la vista de cartas: huecos según trucos y hechizos conocidos del Brujo.
      final (cantrips, known) = warlockKnown(character.level);
      character.cantripSlots = cantrips;
      character.preparedSlots = known;
    }
    // v6 (traducción por hechizo): no hay nada que convertir; un hechizo sin 'es'
    // usa la traducción de fábrica o la automática.
    if (from < 7) {
      // v7 (hoja en creación): los personajes que ya existían están en juego y piden razón.
      for (final p in profiles) {
        p.character
          ..creating = false
          ..slotsAuto = false;
      }
    }
    // v8 (CA de armaduras): nada que convertir; un objeto sin 'acFormula' no cuenta para la CA.
    // v9 (elecciones de clase): nada que convertir; los rasgos escritos a mano (p. ej. el pacto)
    // se quedan como están y la lista de elecciones empieza vacía.
    if (from < 12) {
      // v12 (multiclase): la clase de antes ya es la primera de 'classes' (lo hace fromJson).
      // Un Brujo de una sola clase sigue con sus espacios de pacto en 'slots': no se tocan.
      for (final p in profiles) {
        final c = p.character;
        if (c.classes.isEmpty) c.classes.add(ClassLevel());
      }
    }
    _changed();
  }

  @visibleForTesting
  Map<String, dynamic> toSaveJson() => {
        'dataVersion': dataVersion,
        'settings': settings.toJson(),
        'current': _current,
        'profiles': profiles.map((e) => e.toJson()).toList(),
      };

  Future<void>? _saving;
  bool _dirty = false;

  /// Termina cuando no queda ningún guardado en marcha.
  @visibleForTesting
  Future<void> get saved => _saving ?? Future.value();

  /// Guarda de uno en uno: dos escrituras a la vez dejaban el archivo mezclado e ilegible.
  /// Los cambios que llegan mientras se escribe se guardan juntos al terminar.
  Future<void> _save() {
    if (_file == null) return Future.value();
    _dirty = true;
    return _saving ??= _saveLoop();
  }

  Future<void> _saveLoop() async {
    await null; // que _saving quede asignado antes de empezar
    while (_dirty) {
      _dirty = false;
      try {
        // Archivo aparte y cambio de nombre: si la app se cierra a medias, queda el anterior.
        final tmp = File('${_file!.path}.tmp');
        await tmp.writeAsString(jsonEncode(toSaveJson()), flush: true);
        await tmp.rename(_file!.path);
      } catch (e) {
        debugPrint('No se pudo guardar: $e');
      }
    }
    _saving = null;
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  // ---------- Personajes ----------

  void switchTo(int i) {
    if (i < 0 || i >= profiles.length || i == _current) return;
    _current = i;
    _changed();
  }

  /// Añade un personaje (en blanco o hecho con el creador) y lo deja activo.
  void addCharacter(Character c) {
    profiles.add(Profile(c));
    _current = profiles.length - 1;
    _changed();
  }

  /// Aprendiz de todo (`jack`) o Atleta notable (`athlete`): true/false a mano, null = automático.
  void setHalfProf(String key, bool? value) {
    if (value == null) {
      character.halfProf.remove(key);
    } else {
      character.halfProf[key] = value;
    }
    _changed();
  }

  /// Termina la creación de la hoja: desde ahora los cambios piden razón.
  void finishCreation() {
    if (!character.creating) return;
    character.creating = false;
    _changed();
  }

  /// Borra un personaje con su historial. Si no queda ninguno, se vuelve a la pantalla de inicio.
  void deleteCharacter(int i) {
    if (i < 0 || i >= profiles.length) return;
    profiles.removeAt(i);
    if (i < _current) _current--;
    if (_current >= profiles.length) _current = profiles.isEmpty ? 0 : profiles.length - 1;
    _changed();
  }

  // ---------- Ajustes ----------

  void updateSettings({
    AppLang? lang,
    bool? logHp,
    bool? haptics,
    bool? animations,
    bool? spellCards,
    String? palette,
    bool? guideSeen,
  }) {
    if (animations != null) settings.animations = animations;
    if (spellCards != null) settings.spellCards = spellCards;
    if (palette != null) settings.palette = palette;
    if (guideSeen != null) settings.guideSeen = guideSeen;
    if (lang != null) {
      settings.lang = lang;
      L.lang = lang;
    }
    if (logHp != null) settings.logHp = logHp;
    if (haptics != null) settings.haptics = haptics;
    _changed();
  }

  /// Libreta: añade una página vacía y devuelve su id (sin historial, como el texto).
  String addLorePage() {
    final p = LorePage();
    character.lorePages.add(p);
    _changed();
    return p.id;
  }

  void deleteLorePage(String id) {
    character.lorePages.removeWhere((p) => p.id == id);
    _changed();
  }

  /// Pliega o despliega un mazo de cartas (se recuerda).
  void toggleDeck(String key) {
    if (!settings.hiddenDecks.remove(key)) settings.hiddenDecks.add(key);
    _changed();
  }

  // ---------- Cambios con historial ----------

  /// Los PV y la inspiraciÃ³n solo se registran si el usuario lo activa.
  bool isLogged(String id) {
    if (id == 'inspiration' ||
        id == 'lore' ||
        id.startsWith('loreText:') ||
        id.startsWith('loreTitle:') ||
        id == 'castAbility' ||
        (id.startsWith('cls:') && id.endsWith(':cast')) ||
        id == 'cantripSlots' ||
        id == 'preparedSlots' ||
        id == 'pactSlots' ||
        id == 'pactLevel' ||
        id.startsWith('choiceSlots:') ||
        id.startsWith('slots:')) {
      return false;
    }
    if (id == 'hp' || id == 'tempHp') return settings.logHp;
    return true;
  }

  void change(String id, dynamic value, {String reason = ''}) {
    final old = character.get(id);
    if (old == value) return;
    character.set(id, value);
    if (character.slotsAuto &&
        (id == 'className' || id == 'subclass' || id == 'level' || (id.startsWith('cls:') && !id.endsWith(':cast')))) {
      _applyAutoSlots();
    }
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
    } else if (kind == 'choice') {
      for (final ch in character.choices) {
        if (ch.id == id) return ch.toJson();
      }
    } else if (kind == 'class') {
      return character.classById(id)?.toJson();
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
    } else if (kind == 'choice') {
      final idx = character.choices.indexWhere((e) => e.id == id);
      if (v == null) {
        if (idx >= 0) character.choices.removeAt(idx);
      } else {
        final ch = ClassChoice.fromJson(v);
        if (idx >= 0) {
          character.choices[idx] = ch;
        } else {
          character.choices.add(ch);
        }
      }
    } else if (kind == 'class') {
      // Multiclase: añadir, editar o quitar una clase. Siempre queda al menos una.
      final idx = character.classes.indexWhere((e) => e.id == id);
      if (v == null) {
        if (idx >= 0 && character.classes.length > 1) character.classes.removeAt(idx);
      } else {
        final k = ClassLevel.fromJson(v);
        if (idx >= 0) {
          character.classes[idx] = k;
        } else {
          character.classes.add(k);
        }
      }
      if (character.slotsAuto) _applyAutoSlots();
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

  void _applySlots(Map<int, int> next) {
    final c = character;
    c.slots
      ..clear()
      ..addAll({for (final e in next.entries) if (e.value > 0) e.key: e.value});
    c.slotsUsed.removeWhere((lvl, _) => !c.slots.containsKey(lvl));
    c.slotsUsed.updateAll((lvl, used) => used.clamp(0, c.slots[lvl]!));
  }

  /// Pacto aparte (multiclase de Brujo): cantidad y nivel; lo gastado no pasa del máximo.
  void _applyPact(int count, int level) {
    final c = character;
    c.pactSlots = count < 0 ? 0 : count;
    c.pactLevel = c.pactSlots == 0 ? 0 : level;
    c.pactUsed = c.pactUsed.clamp(0, c.pactSlots);
  }

  /// Espacios automáticos: los de las clases y el pacto aparte.
  void _applyAutoSlots() {
    _applySlots(slotsForClass(character));
    final (count, level) = pactSlotsFor(character);
    _applyPact(count, level);
  }

  /// Fija los espacios máximos. [auto]: se recalculan solos al cambiar clase, subclase o nivel
  /// (y [slots] y el pacto se ignoran); si no, quedan los escritos a mano.
  /// [pact] = (cantidad, nivel) de los espacios de pacto aparte; null = no se tocan.
  void setSlots(Map<int, int> slots, {required bool auto, (int, int)? pact}) {
    character.slotsAuto = auto;
    if (auto) {
      _applyAutoSlots();
    } else {
      _applySlots(slots);
      if (pact != null) _applyPact(pact.$1, pact.$2);
    }
    _changed();
  }

  /// Gasta (o devuelve) un espacio de pacto aparte.
  void togglePact(int index) {
    final c = character;
    final next = index < c.pactSlots - c.pactUsed ? c.pactUsed + 1 : c.pactUsed - 1;
    c.pactUsed = next.clamp(0, c.pactSlots);
    _changed();
  }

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
    character.pactUsed = 0;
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

  SpellEntry? entry(String id) {
    for (final e in character.spells) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Hechizos preparados de un tipo (trucos o de nivel 1+), en el orden de la hoja.
  List<SpellEntry> preparedOf({required bool cantrip}) => [
        for (final e in character.spells)
          if (e.prepared && e.spell != null && (e.spell!.level == 0) == cantrip) e,
      ];

  /// Hechizos del grimorio (conocidos pero no preparados) de un tipo.
  List<SpellEntry> grimoire({required bool cantrip}) => [
        for (final e in character.spells)
          if (!e.prepared && e.spell != null && (e.spell!.level == 0) == cantrip) e,
      ];

  /// Cambia una carta de un hueco por otra del grimorio, manteniendo su posición.
  void swapPrepared(String outId, String inId) {
    final list = character.spells;
    final a = list.indexWhere((e) => e.id == outId);
    final b = list.indexWhere((e) => e.id == inId);
    if (a < 0 || b < 0) return;
    final wasPrepared = list[b].prepared;
    list[a].prepared = wasPrepared;
    list[b].prepared = true;
    final tmp = list[a];
    list[a] = list[b];
    list[b] = tmp;
    _changed();
  }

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

  /// Importa un personaje como uno nuevo de la lista (no sustituye a ninguno).
  bool importJson(String text) {
    try {
      final j = Map<String, dynamic>.from(jsonDecode(text) as Map);
      final charJson = j.containsKey('character') ? j['character'] : j;
      final c = Character.fromJson(Map<String, dynamic>.from(charJson as Map));
      profiles.add(Profile(c, history: j.containsKey('character') ? _entries(j['history']) : []));
      _current = profiles.length - 1;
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
