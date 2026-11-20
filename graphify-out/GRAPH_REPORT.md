# Graph Report - proyect 2  (2026-11-20)

## Corpus Check
- 52 files · ~134,553 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 13 file(s) not represented in the graph (top: .xml 7, (none) 3, .properties 2)

## Summary
- 915 nodes · 1156 edges · 39 communities (33 shown, 6 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `9706d2b5`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- widgets.dart
- character.dart
- app_state.dart
- sheet_tab.dart
- item_edit_page.dart
- dice.dart
- rules.dart
- settings_page.dart
- characters.dart
- pubspec.yaml
- dice_tab.dart
- AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)
- wikidot.dart
- analysis_options.yaml
- MainActivity.kt
- /estado
- hoja_dnd
- die_widget.dart
- history_tab.dart
- spell_es.dart
- combat_tab.dart
- State
- package:flutter/material.dart
- spell_catalog_page.dart
- spell_form_page.dart
- spell_board.dart
- spell.dart
- spells_tab.dart
- StatelessWidget
- AppState
- @visibleForTesting
- gear_tab.dart
- spell_view.dart
- translator.dart
- mlkit_engine.dart

## God Nodes (most connected - your core abstractions)
1. `Reglas de trabajo (obligatorias)` - 9 edges
2. `Spell` - 6 edges
3. `dependencies` - 6 edges
4. `Fases` - 6 edges
5. `hoja_dnd` - 6 edges
6. `AppState` - 5 edges
7. `SpellEntry` - 4 edges
8. `_RollingDieState` - 4 edges
9. `Item` - 4 edges
10. `AppLang` - 3 edges

## Surprising Connections (you probably didn't know these)
- `DndApp` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/main.dart → None  _Bridges community 27 → community 31_
- `_NewCharacterOptions` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/characters.dart → None  _Bridges community 31 → community 8_
- `CombatTab` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/combat_tab.dart → None  _Bridges community 31 → community 23_
- `GearTab` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/gear_tab.dart → None  _Bridges community 31 → community 35_
- `HistoryTab` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/history_tab.dart → None  _Bridges community 31 → community 21_

## Import Cycles
- None detected.

## Communities (39 total, 6 thin omitted)

### Community 0 - "widgets.dart"
Cohesion: 0.04
Nodes (50): animate, askReason, _bools, build, changed, _content, createState, ctl (+42 more)

### Community 1 - "character.dart"
Cohesion: 0.04
Nodes (42): ability, abilityKeys, after, attackFormula, before, castAbility, ChangeEntry, Character (+34 more)

### Community 2 - "app_state.dart"
Cohesion: 0.04
Nodes (49): addCharacter, addSpell, animations, change, _changed, changeEntity, character, clearRolls (+41 more)

### Community 3 - "sheet_tab.dart"
Cohesion: 0.11
Nodes (17): SkillDef, _AbilityCard, build, createState, _ctl, didChangeDependencies, dispose, k (+9 more)

### Community 4 - "item_edit_page.dart"
Cohesion: 0.10
Nodes (20): _attack, build, createState, _damage, delete, _desc, dispose, _equipped (+12 more)

### Community 5 - "dice.dart"
Cohesion: 0.07
Nodes (26): allSides, allValues, detail, diceSides, diceValues, dieSides, dieValue, formula (+18 more)

### Community 6 - "rules.dart"
Cohesion: 0.02
Nodes (79): ab, abilityMod, _abilityNames, above, _addDice, altDamage, anyLevel, armorClass (+71 more)

### Community 7 - "settings_page.dart"
Cohesion: 0.07
Nodes (22): AppLang, d, fieldLabel, L, lang, _ovrName, _s, t (+14 more)

### Community 8 - "characters.dart"
Cohesion: 0.06
Nodes (20): after, build, characterTitle, cls, _confirmDelete, host, name, _NewCharacterOptions (+12 more)

### Community 9 - "pubspec.yaml"
Cohesion: 0.10
Nodes (20): dependencies, file_picker, flutter, google_mlkit_translation, path_provider, share_plus, description, dev_dependencies (+12 more)

### Community 10 - "dice_tab.dart"
Cohesion: 0.08
Nodes (21): build, _chips, _count, createState, _d20, dispose, _formula, label (+13 more)

### Community 11 - "AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)"
Cohesion: 0.08
Nodes (24): Alcance, Archivos y carpetas, Calidad, Compilar y enviar, Comunicación, Cómo compilar, Datos y reglas del juego, Decisiones tomadas (+16 more)

### Community 12 - "wikidot.dart"
Cohesion: 0.04
Nodes (51): body, cantripRe, classes, classList, classLists, _clean, contains, desc (+43 more)

### Community 13 - "analysis_options.yaml"
Cohesion: 0.29
Nodes (6): analyzer, exclude, include, linter, rules, avoid_print

### Community 16 - "hoja_dnd"
Cohesion: 0.29
Nodes (6): Disclaimer, Features, Getting started, hoja_dnd, Roadmap, Rules and content

### Community 20 - "die_widget.dart"
Cohesion: 0.06
Nodes (32): angle, animate, blur, build, c, color, createState, _DiePainter (+24 more)

### Community 21 - "history_tab.dart"
Cohesion: 0.20
Nodes (7): build, describe, _entityName, _fmt, HistoryTab, s, what

### Community 22 - "spell_es.dart"
Cohesion: 0.07
Nodes (26): amount, castTimeEs, componentsEs, conc, d, _distance, durationEs, feetToMeters (+18 more)

### Community 23 - "combat_tab.dart"
Cohesion: 0.25
Nodes (5): Item, build, CombatTab, w, _WeaponCard

### Community 24 - "State"
Cohesion: 0.20
Nodes (12): DiceTab, _DiceTabState, _DraggableCard, _DraggableCardState, DiceTray, _DiceTrayState, _FieldsDialog, _FieldsDialogState (+4 more)

### Community 25 - "package:flutter/material.dart"
Cohesion: 0.07
Nodes (20): app, main, main, main, main, main, main, skill (+12 more)

### Community 26 - "spell_catalog_page.dart"
Cohesion: 0.06
Nodes (27): _add, _busy, castTime, _class, classes, _classSlugs, createState, didChangeDependencies (+19 more)

### Community 27 - "spell_form_page.dart"
Cohesion: 0.05
Nodes (34): build, DndApp, load, main, state, Spell, base, _beige (+26 more)

### Community 28 - "spell_board.dart"
Cohesion: 0.06
Nodes (31): build, c, cantrip, color, _cream, createState, dispose, _drop (+23 more)

### Community 29 - "spell.dart"
Cohesion: 0.06
Nodes (29): all, byId, _byName, classes, custom, damage, es, fromJson (+21 more)

### Community 30 - "spells_tab.dart"
Cohesion: 0.15
Nodes (8): SpellEntry, build, e, level, openSpellCatalog, _pickAbility, _SlotRow, _SpellTile

### Community 31 - "StatelessWidget"
Cohesion: 0.15
Nodes (12): _Stepper, _WeaponRow, DieButton, DieShape, _EmptySlot, _Grimoire, _SlotSection, SpellBoard (+4 more)

### Community 32 - "AppState"
Cohesion: 0.40
Nodes (3): AutoTranslator, AppScope, AppState

### Community 33 - "@visibleForTesting"
Cohesion: 0.40
Nodes (4): clearForTest, loadSaved, migrate, toSaveJson

### Community 35 - "gear_tab.dart"
Cohesion: 0.12
Nodes (15): action, addItem, build, descCtl, editItem, _editTrait, GearTab, isNew (+7 more)

### Community 36 - "spell_view.dart"
Cohesion: 0.07
Nodes (22): auto, c, comps, comps0, english, es, material, missing (+14 more)

### Community 37 - "translator.dart"
Cohesion: 0.10
Nodes (13): _cache, cached, engine, _file, instance, isPending, _key, lastError (+5 more)

### Community 38 - "mlkit_engine.dart"
Cohesion: 0.29
Nodes (3): mlKitEngine, ready, translator

## Knowledge Gaps
- **623 isolated node(s):** `translator`, `ready`, `mlKitEngine`, `TranslateEngine`, `instance` (+618 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 725 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Spell` connect `spell_form_page.dart` to `dice_tab.dart`, `spell_catalog_page.dart`, `spell_board.dart`, `spell.dart`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **What connects `translator`, `ready`, `mlKitEngine` to the rest of the system?**
  _623 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `widgets.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.038461538461538464 - nodes in this community are weakly interconnected._
- **Why does `Item` connect `combat_tab.dart` to `character.dart`, `dice_tab.dart`, `item_edit_page.dart`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Should `character.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.044444444444444446 - nodes in this community are weakly interconnected._
- **Why does `SpellEntry` connect `spells_tab.dart` to `spell_form_page.dart`, `spell_board.dart`, `spell.dart`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Should `app_state.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.03773584905660377 - nodes in this community are weakly interconnected._