# Graph Report - proyect 2  (2026-11-21)

## Corpus Check
- 64 files · ~144,468 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: .xml 9, (none) 3, .properties 2)

## Summary
- 1125 nodes · 1448 edges · 48 communities (41 shown, 7 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `21dca2d0`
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
- package:hoja_dnd/models/character.dart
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
- formula.dart
- package:flutter/material.dart
- ability_roll.dart
- formula_builder.dart
- wikidot_test.dart
- package:flutter_test/flutter_test.dart
- combat_rolls.dart
- formula_items_test.dart
- ../models/character.dart

## God Nodes (most connected - your core abstractions)
1. `Reglas de trabajo (obligatorias)` - 9 edges
2. `dependencies` - 6 edges
3. `Fases` - 6 edges
4. `hoja_dnd` - 6 edges
5. `Spell` - 6 edges
6. `AppState` - 5 edges
7. `_RollingDieState` - 4 edges
8. `SpellEntry` - 4 edges
9. `RollMode` - 4 edges
10. `AppLang` - 3 edges

## Surprising Connections (you probably didn't know these)
- `DndApp` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/main.dart → None  _Bridges community 27 → community 31_
- `_NewCharacterOptions` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/characters.dart → None  _Bridges community 31 → community 8_
- `WeaponRollCard` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/combat_rolls.dart → None  _Bridges community 31 → community 45_
- `_Stepper` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/dice_tab.dart → None  _Bridges community 31 → community 10_
- `GearTab` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/gear_tab.dart → None  _Bridges community 31 → community 35_

## Import Cycles
- None detected.

## Communities (48 total, 7 thin omitted)

### Community 0 - "widgets.dart"
Cohesion: 0.04
Nodes (52): animate, askReason, _bools, build, changed, _content, createState, ctl (+44 more)

### Community 1 - "character.dart"
Cohesion: 0.04
Nodes (45): ability, abilityKeys, acFormula, after, attackFormula, before, castAbility, ChangeEntry (+37 more)

### Community 2 - "app_state.dart"
Cohesion: 0.04
Nodes (52): addCharacter, addSpell, animations, _applySlots, change, _changed, changeEntity, character (+44 more)

### Community 3 - "sheet_tab.dart"
Cohesion: 0.11
Nodes (14): SkillDef, build, createState, _ctl, didChangeDependencies, dispose, k, _LoreNotebook (+6 more)

### Community 4 - "item_edit_page.dart"
Cohesion: 0.07
Nodes (29): WikiItem, _ac, _applySuggestion, _attack, build, _builderButton, createState, _damage (+21 more)

### Community 5 - "dice.dart"
Cohesion: 0.08
Nodes (25): allSides, allValues, detail, diceSides, diceValues, dieSides, dieValue, formula (+17 more)

### Community 6 - "rules.dart"
Cohesion: 0.02
Nodes (95): ab, abilityMod, _abilityNames, above, _addDice, altDamage, any, anyLevel (+87 more)

### Community 7 - "settings_page.dart"
Cohesion: 0.07
Nodes (22): AppLang, d, fieldLabel, L, lang, _ovrName, _s, t (+14 more)

### Community 8 - "characters.dart"
Cohesion: 0.07
Nodes (20): after, build, characterTitle, cls, _confirmDelete, host, name, _NewCharacterOptions (+12 more)

### Community 9 - "pubspec.yaml"
Cohesion: 0.10
Nodes (20): dependencies, file_picker, flutter, google_mlkit_translation, path_provider, share_plus, description, dev_dependencies (+12 more)

### Community 10 - "dice_tab.dart"
Cohesion: 0.10
Nodes (19): build, _chips, _count, createState, _d20, DiceTab, _DiceTabState, dispose (+11 more)

### Community 11 - "AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)"
Cohesion: 0.08
Nodes (24): Alcance, Archivos y carpetas, Calidad, Compilar y enviar, Comunicación, Cómo compilar, Datos y reglas del juego, Decisiones tomadas (+16 more)

### Community 12 - "wikidot.dart"
Cohesion: 0.02
Nodes (82): ac, _addUnique, armorFormulaFrom, backgrounds, body, cantripRe, cellRe, classes (+74 more)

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
Cohesion: 0.12
Nodes (14): build, createState, describe, _entityName, filterHistory, _fmt, _from, HistoryTab (+6 more)

### Community 22 - "spell_es.dart"
Cohesion: 0.07
Nodes (26): amount, castTimeEs, componentsEs, conc, d, _distance, durationEs, feetToMeters (+18 more)

### Community 23 - "combat_tab.dart"
Cohesion: 0.17
Nodes (6): RollMode, build, CombatTab, _CombatTabState, createState, _mode

### Community 24 - "State"
Cohesion: 0.23
Nodes (10): SpellFormPage, _SpellFormPageState, DiceTray, _DiceTrayState, _FieldsDialog, _FieldsDialogState, _MultiRollDialog, _MultiRollDialogState (+2 more)

### Community 25 - "package:hoja_dnd/models/character.dart"
Cohesion: 0.15
Nodes (7): main, main, main, main, main, daggers, main

### Community 26 - "spell_catalog_page.dart"
Cohesion: 0.06
Nodes (31): _add, _busy, castTime, classes, _classMatch, _classSlugs, createState, didChangeDependencies (+23 more)

### Community 27 - "spell_form_page.dart"
Cohesion: 0.05
Nodes (33): build, DndApp, load, main, state, Spell, SpellEntry, base (+25 more)

### Community 28 - "spell_board.dart"
Cohesion: 0.06
Nodes (33): build, c, cantrip, color, _cream, createState, dispose, _DraggableCard (+25 more)

### Community 29 - "spell.dart"
Cohesion: 0.06
Nodes (29): all, byId, _byName, classes, custom, damage, es, fromJson (+21 more)

### Community 30 - "spells_tab.dart"
Cohesion: 0.10
Nodes (19): auto, build, computed, createState, _ctl, dispose, e, editSlots (+11 more)

### Community 31 - "StatelessWidget"
Cohesion: 0.12
Nodes (15): DieButton, DieShape, _AbilityCard, _SaveTile, SheetTab, _EmptySlot, _Grimoire, _SlotSection (+7 more)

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
Cohesion: 0.11
Nodes (13): _cache, cached, engine, _file, instance, isPending, _key, lastError (+5 more)

### Community 38 - "mlkit_engine.dart"
Cohesion: 0.29
Nodes (3): mlKitEngine, ready, translator

### Community 39 - "formula.dart"
Cohesion: 0.05
Nodes (33): _abbr, ability, _alias, b, FormulaTerm, formulaText, kind, max (+25 more)

### Community 40 - "package:flutter/material.dart"
Cohesion: 0.12
Nodes (7): main, main, app, main, main, main, slots

### Community 41 - "ability_roll.dart"
Cohesion: 0.11
Nodes (16): AbilityRollDialog, _AbilityRollDialogState, _assign, build, createState, dispose, _formula, _invalid (+8 more)

### Community 42 - "formula_builder.dart"
Cohesion: 0.11
Nodes (17): _add, _addAbility, _addDice, _addNumber, build, buildFormula, createState, dice (+9 more)

### Community 43 - "wikidot_test.dart"
Cohesion: 0.14
Nodes (11): _front, href, id, _lineage, main, class, href, id (+3 more)

### Community 44 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.17
Nodes (5): main, main, main, skill, main

### Community 45 - "combat_rolls.dart"
Cohesion: 0.15
Nodes (10): Item, build, createState, mode, _slot, spell, SpellRollCard, _SpellRollCardState (+2 more)

### Community 46 - "formula_items_test.dart"
Cohesion: 0.18
Nodes (6): _armor, colspan, href, _magic, main, _weapons

## Knowledge Gaps
- **790 isolated node(s):** `WikiSpellRow`, `WikiOptions`, `Wikidot`, `wikidotBase`, `wikidotClasses` (+785 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 907 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `WikiItem` connect `item_edit_page.dart` to `wikidot.dart`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **What connects `WikiSpellRow`, `WikiOptions`, `Wikidot` to the rest of the system?**
  _790 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `widgets.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.037037037037037035 - nodes in this community are weakly interconnected._
- **Why does `Spell` connect `spell_form_page.dart` to `spell_catalog_page.dart`, `combat_rolls.dart`, `spell_board.dart`, `spell.dart`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `character.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.041666666666666664 - nodes in this community are weakly interconnected._
- **Why does `Item` connect `combat_rolls.dart` to `character.dart`, `item_edit_page.dart`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `app_state.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.03571428571428571 - nodes in this community are weakly interconnected._