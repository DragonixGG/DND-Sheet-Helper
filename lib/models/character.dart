import 'spell.dart';

const abilityKeys =['str', 'dex', 'con', 'int', 'wis', 'cha'];

class SkillDef {
  const SkillDef(this.key, this.ability);
  final String key;
  final String ability;
}

const skillDefs = [
  SkillDef('acrobatics', 'dex'),
  SkillDef('animal_handling', 'wis'),
  SkillDef('arcana', 'int'),
  SkillDef('athletics', 'str'),
  SkillDef('deception', 'cha'),
  SkillDef('history', 'int'),
  SkillDef('insight', 'wis'),
  SkillDef('intimidation', 'cha'),
  SkillDef('investigation', 'int'),
  SkillDef('medicine', 'wis'),
  SkillDef('nature', 'int'),
  SkillDef('perception', 'wis'),
  SkillDef('performance', 'cha'),
  SkillDef('persuasion', 'cha'),
  SkillDef('religion', 'int'),
  SkillDef('sleight_of_hand', 'dex'),
  SkillDef('stealth', 'dex'),
  SkillDef('survival', 'wis'),
];

int _counter = 0;
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${(_counter++).toRadixString(36)}';

int _int(dynamic v, int def) => v is num ? v.toInt() : def;
String _str(dynamic v) => v is String ? v : '';

/// Objeto libre: arma, armadura, equipo... Todo es texto editable a mano.
class Item {
  Item({
    required this.id,
    this.name = '',
    this.kind = 'gear',
    this.description = '',
    this.damage = '',
    this.attackFormula = '',
    this.notes = '',
    this.quantity = 1,
    this.equipped = false,
    this.nat20Damage,
    this.acFormula = '',
  });

  String id;
  String name;
  String kind; // weapon | armor | gear | magic | other
  String description;
  String damage; // fórmula, ej. 1d6 o 1d8+STR
  String attackFormula; // ej. CHA + PROF
  String notes; // reglas especiales en texto libre
  int quantity;
  bool equipped;
  int? nat20Damage; // daño fijo con 20 natural (opcional)

  /// CA de una armadura o escudo, ej. "14 + DEX MAX 2" o "2" (escudo). Vacía = no cuenta.
  String acFormula;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind,
        'description': description,
        'damage': damage,
        'attackFormula': attackFormula,
        'notes': notes,
        'quantity': quantity,
        'equipped': equipped,
        'nat20Damage': nat20Damage,
        'acFormula': acFormula,
      };

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: _str(j['id']).isEmpty ? newId() : _str(j['id']),
        name: _str(j['name']),
        kind: _str(j['kind']).isEmpty ? 'gear' : _str(j['kind']),
        description: _str(j['description']),
        damage: _str(j['damage']),
        attackFormula: _str(j['attackFormula']),
        notes: _str(j['notes']),
        quantity: _int(j['quantity'], 1),
        equipped: j['equipped'] == true,
        nat20Damage: j['nat20Damage'] is num ? (j['nat20Damage'] as num).toInt() : null,
        acFormula: _str(j['acFormula']),
      );
}

class Trait {
  Trait({required this.id, this.name = '', this.description = ''});
  String id;
  String name;
  String description;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'description': description};

  factory Trait.fromJson(Map<String, dynamic> j) => Trait(
        id: _str(j['id']).isEmpty ? newId() : _str(j['id']),
        name: _str(j['name']),
        description: _str(j['description']),
      );
}

/// Página (pestaña) de la libreta del jugador. El título vacío se muestra como "Notas" o "Página N".
class LorePage {
  LorePage({String? id, this.title = '', this.text = ''}) : id = id ?? newId();
  String id;
  String title;
  String text;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'text': text};

  factory LorePage.fromJson(Map<String, dynamic> j) => LorePage(
        id: _str(j['id']).isEmpty ? newId() : _str(j['id']),
        title: _str(j['title']),
        text: _str(j['text']),
      );
}

/// Elección de clase hecha al subir de nivel: pacto, invocación, maniobra, metamagia,
/// estilo de combate, mejora de característica o dote, u otra escrita a mano.
/// La subclase no va aquí (es el campo `subclass`) y las pericias tampoco (son `skillProf`).
class ClassChoice {
  ClassChoice({
    required this.id,
    required this.kind,
    this.name = '',
    this.cls = '',
    this.level = 0,
    this.source = '',
    this.path = '',
    this.prerequisite = '',
    this.text = '',
    this.detail = '',
    this.note = '',
  });

  String id;

  /// `pact`, `invocation`, `maneuver`, `metamagic`, `style`, `asi` (mejora o dote) u `other`.
  String kind;
  String name;

  /// Clase que la da (para la multiclase) y nivel en que se ganó (0 = sin anotar).
  String cls;
  int level;

  /// Libro y enlace de wikidot (`feat:alert`); vacíos si se escribió a mano.
  String source, path;

  /// Requisito y texto tal como estaban al elegirla (para verla sin conexión).
  String prerequisite, text;

  /// Lo elegido dentro de la opción (mejora de característica: "STR +2", "STR +1, DEX +1").
  String detail;
  String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'name': name,
        if (cls.isNotEmpty) 'cls': cls,
        if (level > 0) 'level': level,
        if (source.isNotEmpty) 'source': source,
        if (path.isNotEmpty) 'path': path,
        if (prerequisite.isNotEmpty) 'prerequisite': prerequisite,
        if (text.isNotEmpty) 'text': text,
        if (detail.isNotEmpty) 'detail': detail,
        if (note.isNotEmpty) 'note': note,
      };

  factory ClassChoice.fromJson(Map<String, dynamic> j) => ClassChoice(
        id: _str(j['id']).isEmpty ? newId() : _str(j['id']),
        kind: _str(j['kind']).isEmpty ? 'other' : _str(j['kind']),
        name: _str(j['name']),
        cls: _str(j['cls']),
        level: _int(j['level'], 0),
        source: _str(j['source']),
        path: _str(j['path']),
        prerequisite: _str(j['prerequisite']),
        text: _str(j['text']),
        detail: _str(j['detail']),
        note: _str(j['note']),
      );
}

/// Una clase del personaje (multiclase): nombre, subclase, nivel en esa clase y su
/// característica de lanzamiento. El nivel del personaje es la suma de todas.
class ClassLevel {
  ClassLevel({String? id, this.name = '', this.subclass = '', this.level = 1, this.castAbility = 'cha'})
      : id = id ?? newId();

  String id;
  String name, subclass, castAbility;
  int level;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subclass': subclass,
        'level': level,
        'castAbility': castAbility,
      };

  factory ClassLevel.fromJson(Map<String, dynamic> j) => ClassLevel(
        id: _str(j['id']).isEmpty ? newId() : _str(j['id']),
        name: _str(j['name']),
        subclass: _str(j['subclass']),
        level: _int(j['level'], 1),
        castAbility: abilityKeys.contains(j['castAbility']) ? j['castAbility'] as String : 'cha',
      );
}

/// Una entrada del historial de cambios importantes.
class ChangeEntry {
  ChangeEntry({
    required this.ts,
    required this.kind,
    required this.target,
    this.before,
    this.after,
    this.reason = '',
  });

  final int ts; // milisegundos desde epoch
  final String kind; // field | item | trait
  final String target; // id de campo o id de objeto/rasgo
  final dynamic before;
  final dynamic after;
  final String reason;

  Map<String, dynamic> toJson() => {
        'ts': ts,
        'kind': kind,
        'target': target,
        'before': before,
        'after': after,
        'reason': reason,
      };

  factory ChangeEntry.fromJson(Map<String, dynamic> j) => ChangeEntry(
        ts: _int(j['ts'], 0),
        kind: _str(j['kind']),
        target: _str(j['target']),
        before: j['before'],
        after: j['after'],
        reason: _str(j['reason']),
      );
}

class Character {
  Character({
    this.name = '',
    String className = '',
    String subclass = '',
    List<ClassLevel>? classes,
    this.race = '',
    this.background = '',
    this.alignment = '',
    this.hitDice = '',
    this.acFormula = '',
    this.notes = '',
    int level = 1,
    this.xp = 0,
    this.maxHp = 10,
    this.hp = 10,
    this.tempHp = 0,
    this.speed = 30,
    this.inspiration = false,
    Map<String, int>? scores,
    Map<String, int>? overrides,
    Set<String>? saveProf,
    Map<String, int>? skillProf,
    List<Item>? items,
    List<Trait>? traits,
    String lore = '',
    List<LorePage>? lorePages,
    String castAbility = 'cha',
    this.cantripSlots = 0,
    this.preparedSlots = 0,
    Map<int, int>? slots,
    Map<int, int>? slotsUsed,
    this.pactSlots = 0,
    this.pactLevel = 0,
    this.pactUsed = 0,
    List<SpellEntry>? spells,
    this.creating = false,
    this.slotsAuto = false,
    List<ClassChoice>? choices,
    Map<String, int>? choiceSlots,
    Map<String, bool>? halfProf,
  })  : classes = classes != null && classes.isNotEmpty
            ? classes
            : [ClassLevel(name: className, subclass: subclass, level: level, castAbility: castAbility)],
        lorePages = lorePages ?? [if (lore.isNotEmpty) LorePage(text: lore)],
        choices = choices ?? [],
        choiceSlots = choiceSlots ?? {},
        halfProf = halfProf ?? {},
        slots = slots ?? {},
        slotsUsed = slotsUsed ?? {},
        spells = spells ?? [],
        scores = scores ?? {for (final k in abilityKeys) k: 10},
        overrides = overrides ?? {},
        saveProf = saveProf ?? {},
        skillProf = skillProf ?? {},
        items = items ?? [],
        traits = traits ?? [];

  String name, race, background, alignment, hitDice, acFormula, notes;

  /// Clases del personaje (al menos una). La primera es la principal: `className`,
  /// `subclass` y `castAbility` son los suyos. Desde la v12 (multiclase).
  List<ClassLevel> classes;

  bool get isMulticlass => classes.length > 1;

  String get className => classes.first.name;
  set className(String v) => classes.first.name = v;
  String get subclass => classes.first.subclass;
  set subclass(String v) => classes.first.subclass = v;

  /// Característica de lanzamiento de la clase principal (cada clase tiene la suya).
  String get castAbility => classes.first.castAbility;
  set castAbility(String v) => classes.first.castAbility = v;

  /// Nivel del personaje: la suma de los niveles de sus clases. Escribirlo cambia el
  /// de la clase principal (las demás se quedan igual).
  int get level => classes.fold(0, (s, k) => s + k.level);
  set level(int v) => classes.first.level = v - (level - classes.first.level);

  ClassLevel? classById(String id) {
    for (final k in classes) {
      if (k.id == id) return k;
    }
    return null;
  }

  /// Libreta libre del jugador (historia, lore, apuntes), en varias páginas con pestañas.
  /// No se registra en el historial. Hasta la v10 era un solo texto ('lore').
  List<LorePage> lorePages;

  /// Texto de la primera página (la libreta de antes de las pestañas).
  String get lore => lorePages.isEmpty ? '' : lorePages.first.text;
  set lore(String v) {
    if (lorePages.isEmpty) {
      if (v.isEmpty) return;
      lorePages.add(LorePage());
    }
    lorePages.first.text = v;
  }

  LorePage? lorePage(String id) {
    for (final p in lorePages) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Hoja en creación: no se pide la razón de los cambios hasta pulsar "Terminar creación".
  bool creating;

  /// Magia: espacios máximos y gastados por nivel (1-9) y la lista de hechizos
  /// (preparados o solo en el libro).

  /// Espacios de pacto del Brujo aparte de los demás (multiclase con otra clase lanzadora):
  /// cuántos, de qué nivel y cuántos gastados. 0 = sin espacios de pacto aparte
  /// (un Brujo sin otra clase lanzadora los tiene en `slots`, como siempre).
  int pactSlots, pactLevel, pactUsed;

  /// Huecos con forma de carta (vista de cartas): trucos y hechizos preparados.
  /// 0 = sin límite fijado (se muestra siempre un hueco libre de más).
  int cantripSlots, preparedSlots;
  Map<int, int> slots;
  Map<int, int> slotsUsed;

  /// Espacios automáticos según clase y nivel. Al editarlos a mano se apaga.
  bool slotsAuto;
  List<SpellEntry> spells;
  int xp, maxHp, hp, tempHp, speed;
  bool inspiration;
  Map<String, int> scores;

  /// Valores manuales que sustituyen al cálculo automático.
  /// Claves: mod:str, save:wis, skill:arcana, ac, init, pb, passive.
  Map<String, int> overrides;
  Set<String> saveProf;
  Map<String, int> skillProf; // 0 ninguna, 1 competencia, 2 pericia
  List<Item> items;
  List<Trait> traits;

  /// Elecciones de clase (invocaciones, dotes...). Ver [ClassChoice].
  List<ClassChoice> choices;

  /// Huecos de cada tipo de elección escritos a mano (0 o sin clave = según la clase).
  Map<String, int> choiceSlots;

  /// Aprendiz de todo (`jack`) y Atleta notable (`athlete`): true/false fija el valor;
  /// sin clave = automático según clase, subclase y nivel.
  Map<String, bool> halfProf;

  /// Personaje de prueba del usuario.
  factory Character.khorath() => Character(
        name: 'Khorath',
        className: 'Warlock',
        subclass: 'Hexblade',
        race: 'Dragonborn',
        background: 'Haunted One',
        level: 5,
        maxHp: 30,
        hp: 30,
        speed: 30,
        hitDice: '5d8',
        acFormula: '16 + STR',
        scores: {'str': 18, 'dex': 14, 'con': 17, 'int': 18, 'wis': 14, 'cha': 13},
        // Fuerza +6 (objeto del DM); Destreza y Sabiduría siempre +0.
        overrides: {'mod:str': 6, 'mod:dex': 0, 'mod:wis': 0},
        castAbility: 'cha',
        cantripSlots: 3, // Brujo nivel 5: 3 trucos y 6 hechizos conocidos
        preparedSlots: 6,
        slots: {3: 2}, // Brujo nivel 5: 2 espacios de pacto de nivel 3
        saveProf: {'wis', 'cha'},
        skillProf: {'arcana': 1, 'deception': 1, 'stealth': 1, 'survival': 1},
        items: [
          Item(
            id: newId(),
            name: 'Plate armor',
            kind: 'armor',
            equipped: true,
            description: 'Armadura de placas.',
            notes: 'Regla de la casa: CA 16 + modificador de Fuerza.',
          ),
          Item(
            id: newId(),
            name: 'Shortsword',
            kind: 'weapon',
            equipped: true,
            damage: '1d6+STR',
            attackFormula: 'STR + PROF',
          ),
          Item(
            id: newId(),
            name: 'Shortsword',
            kind: 'weapon',
            equipped: true,
            damage: '1d6+STR',
            attackFormula: 'STR + PROF',
          ),
          Item(
            id: newId(),
            name: 'Palito',
            kind: 'weapon',
            equipped: true,
            damage: '1d2+STR',
            attackFormula: 'STR + PROF',
            nat20Damage: 20,
            notes: 'Con un 20 natural hace 20 de daño.',
          ),
        ],
      );

  dynamic get(String id) {
    switch (id) {
      case 'name':
        return name;
      case 'className':
        return className;
      case 'subclass':
        return subclass;
      case 'race':
        return race;
      case 'background':
        return background;
      case 'alignment':
        return alignment;
      case 'hitDice':
        return hitDice;
      case 'acFormula':
        return acFormula;
      case 'notes':
        return notes;
      case 'lore':
        return lore;
      case 'castAbility':
        return castAbility;
      case 'cantripSlots':
        return cantripSlots;
      case 'preparedSlots':
        return preparedSlots;
      case 'pactSlots':
        return pactSlots;
      case 'pactLevel':
        return pactLevel;
      case 'level':
        return level;
      case 'xp':
        return xp;
      case 'maxHp':
        return maxHp;
      case 'hp':
        return hp;
      case 'tempHp':
        return tempHp;
      case 'speed':
        return speed;
      case 'inspiration':
        return inspiration;
    }
    final i = id.indexOf(':');
    if (i < 0) return null;
    final p = id.substring(0, i);
    final k = id.substring(i + 1);
    switch (p) {
      case 'loreText':
        return lorePage(k)?.text ?? '';
      case 'loreTitle':
        return lorePage(k)?.title ?? '';
      case 'cls':
        // cls:<id>:name | subclass | level | cast
        final j = k.lastIndexOf(':');
        final cl = j < 0 ? null : classById(k.substring(0, j));
        if (cl == null) return null;
        return switch (k.substring(j + 1)) {
          'name' => cl.name,
          'subclass' => cl.subclass,
          'level' => cl.level,
          'cast' => cl.castAbility,
          _ => null,
        };
      case 'slots':
        return slots[int.tryParse(k)] ?? 0;
      case 'choiceSlots':
        return choiceSlots[k] ?? 0;
      case 'score':
        return scores[k];
      case 'ovr':
        return overrides[k];
      case 'saveProf':
        return saveProf.contains(k);
      case 'skillProf':
        return skillProf[k] ?? 0;
    }
    return null;
  }

  void set(String id, dynamic v) {
    switch (id) {
      case 'name':
        name = _str(v);
        return;
      case 'className':
        className = _str(v);
        return;
      case 'subclass':
        subclass = _str(v);
        return;
      case 'race':
        race = _str(v);
        return;
      case 'background':
        background = _str(v);
        return;
      case 'alignment':
        alignment = _str(v);
        return;
      case 'hitDice':
        hitDice = _str(v);
        return;
      case 'acFormula':
        acFormula = _str(v);
        return;
      case 'notes':
        notes = _str(v);
        return;
      case 'lore':
        lore = _str(v);
        return;
      case 'castAbility':
        if (abilityKeys.contains(v)) castAbility = v as String;
        return;
      case 'cantripSlots':
        cantripSlots = _int(v, 0).clamp(0, 30);
        return;
      case 'preparedSlots':
        preparedSlots = _int(v, 0).clamp(0, 60);
        return;
      case 'pactSlots':
        pactSlots = _int(v, 0) < 0 ? 0 : _int(v, 0);
        if (pactUsed > pactSlots) pactUsed = pactSlots;
        return;
      case 'pactLevel':
        pactLevel = _int(v, 0) < 0 ? 0 : _int(v, 0);
        return;
      case 'level':
        level = _int(v, level);
        return;
      case 'xp':
        xp = _int(v, xp);
        return;
      case 'maxHp':
        maxHp = _int(v, maxHp);
        return;
      case 'hp':
        hp = _int(v, hp);
        return;
      case 'tempHp':
        tempHp = _int(v, tempHp);
        return;
      case 'speed':
        speed = _int(v, speed);
        return;
      case 'inspiration':
        inspiration = v == true;
        return;
    }
    final i = id.indexOf(':');
    if (i < 0) return;
    final p = id.substring(0, i);
    final k = id.substring(i + 1);
    switch (p) {
      case 'loreText':
        lorePage(k)?.text = _str(v);
        return;
      case 'loreTitle':
        lorePage(k)?.title = _str(v);
        return;
      case 'cls':
        final j = k.lastIndexOf(':');
        final cl = j < 0 ? null : classById(k.substring(0, j));
        if (cl == null) return;
        switch (k.substring(j + 1)) {
          case 'name':
            cl.name = _str(v);
          case 'subclass':
            cl.subclass = _str(v);
          case 'level':
            cl.level = _int(v, cl.level);
          case 'cast':
            if (abilityKeys.contains(v)) cl.castAbility = v as String;
        }
        return;
      case 'choiceSlots':
        final n = _int(v, 0);
        if (n <= 0) {
          choiceSlots.remove(k);
        } else {
          choiceSlots[k] = n;
        }
        break;
      case 'slots':
        final lvl = int.tryParse(k);
        if (lvl == null) break;
        final n = _int(v, 0);
        if (n <= 0) {
          slots.remove(lvl);
          slotsUsed.remove(lvl);
        } else {
          slots[lvl] = n;
          if ((slotsUsed[lvl] ?? 0) > n) slotsUsed[lvl] = n;
        }
        break;
      case 'score':
        scores[k] = _int(v, scores[k] ?? 10);
        break;
      case 'ovr':
        if (v == null) {
          overrides.remove(k);
        } else {
          overrides[k] = _int(v, 0);
        }
        break;
      case 'saveProf':
        if (v == true) {
          saveProf.add(k);
        } else {
          saveProf.remove(k);
        }
        break;
      case 'skillProf':
        final n = _int(v, 0);
        if (n <= 0) {
          skillProf.remove(k);
        } else {
          skillProf[k] = n > 2 ? 2 : n;
        }
        break;
    }
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        // Clase principal y nivel total también sueltos, para versiones anteriores de la app.
        'className': className,
        'subclass': subclass,
        'classes': classes.map((e) => e.toJson()).toList(),
        'race': race,
        'background': background,
        'alignment': alignment,
        'hitDice': hitDice,
        'acFormula': acFormula,
        'notes': notes,
        'lore': lore, // primera página, para versiones anteriores de la app
        'lorePages': lorePages.map((e) => e.toJson()).toList(),
        'creating': creating,
        'castAbility': castAbility,
        'cantripSlots': cantripSlots,
        'preparedSlots': preparedSlots,
        'slots': {for (final e in slots.entries) '${e.key}': e.value},
        'slotsUsed': {for (final e in slotsUsed.entries) '${e.key}': e.value},
        'slotsAuto': slotsAuto,
        if (pactSlots > 0) 'pactSlots': pactSlots,
        if (pactLevel > 0) 'pactLevel': pactLevel,
        if (pactUsed > 0) 'pactUsed': pactUsed,
        'spells': spells.map((e) => e.toJson()).toList(),
        'level': level,
        'xp': xp,
        'maxHp': maxHp,
        'hp': hp,
        'tempHp': tempHp,
        'speed': speed,
        'inspiration': inspiration,
        'scores': scores,
        'overrides': overrides,
        'saveProf': saveProf.toList(),
        'skillProf': skillProf,
        'items': items.map((e) => e.toJson()).toList(),
        'traits': traits.map((e) => e.toJson()).toList(),
        'choices': choices.map((e) => e.toJson()).toList(),
        'choiceSlots': choiceSlots,
        'halfProf': halfProf,
      };

  factory Character.fromJson(Map<String, dynamic> j) {
    Map<String, int> intMap(dynamic v) => v is Map
        ? {for (final e in v.entries) e.key.toString(): _int(e.value, 0)}
        : <String, int>{};
    Map<int, int> levelMap(dynamic v) => {
          if (v is Map)
            for (final e in v.entries)
              if (int.tryParse(e.key.toString()) != null) int.parse(e.key.toString()): _int(e.value, 0),
        };
    final scores = intMap(j['scores']);
    for (final k in abilityKeys) {
      scores.putIfAbsent(k, () => 10);
    }
    return Character(
      name: _str(j['name']),
      // Hasta la v11 había una sola clase ('className', 'subclass', 'level', 'castAbility').
      className: _str(j['className']),
      subclass: _str(j['subclass']),
      classes: [
        if (j['classes'] is List)
          for (final e in j['classes'] as List)
            if (e is Map) ClassLevel.fromJson(Map<String, dynamic>.from(e)),
      ],
      race: _str(j['race']),
      background: _str(j['background']),
      alignment: _str(j['alignment']),
      hitDice: _str(j['hitDice']),
      acFormula: _str(j['acFormula']),
      notes: _str(j['notes']),
      lore: _str(j['lore']),
      lorePages: j['lorePages'] is List
          ? [
              for (final e in j['lorePages'] as List)
                if (e is Map) LorePage.fromJson(Map<String, dynamic>.from(e)),
            ]
          : null,
      creating: j['creating'] == true,
      castAbility: abilityKeys.contains(j['castAbility']) ? j['castAbility'] as String : 'cha',
      cantripSlots: _int(j['cantripSlots'], 0),
      preparedSlots: _int(j['preparedSlots'], 0),
      slots: levelMap(j['slots']),
      slotsUsed: levelMap(j['slotsUsed']),
      slotsAuto: j['slotsAuto'] == true,
      pactSlots: _int(j['pactSlots'], 0),
      pactLevel: _int(j['pactLevel'], 0),
      pactUsed: _int(j['pactUsed'], 0),
      spells: [
        if (j['spells'] is List)
          for (final e in j['spells'] as List)
            SpellEntry.fromJson(Map<String, dynamic>.from(e as Map)),
      ],
      level: _int(j['level'], 1),
      xp: _int(j['xp'], 0),
      maxHp: _int(j['maxHp'], 10),
      hp: _int(j['hp'], 10),
      tempHp: _int(j['tempHp'], 0),
      speed: _int(j['speed'], 30),
      inspiration: j['inspiration'] == true,
      scores: scores,
      overrides: intMap(j['overrides']),
      saveProf: {
        if (j['saveProf'] is List) for (final e in j['saveProf'] as List) e.toString(),
      },
      skillProf: intMap(j['skillProf']),
      items: [
        if (j['items'] is List)
          for (final e in j['items'] as List) Item.fromJson(Map<String, dynamic>.from(e as Map)),
      ],
      traits: [
        if (j['traits'] is List)
          for (final e in j['traits'] as List) Trait.fromJson(Map<String, dynamic>.from(e as Map)),
      ],
      choices: [
        if (j['choices'] is List)
          for (final e in j['choices'] as List) ClassChoice.fromJson(Map<String, dynamic>.from(e as Map)),
      ],
      choiceSlots: intMap(j['choiceSlots']),
      halfProf: {
        if (j['halfProf'] is Map)
          for (final e in (j['halfProf'] as Map).entries)
            if (e.value is bool) e.key.toString(): e.value as bool,
      },
    );
  }
}
