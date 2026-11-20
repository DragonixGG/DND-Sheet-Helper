# Graph Report - proyect 2  (2026-11-20)

## Corpus Check
- 43 files · ~77,179 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 13 file(s) not represented in the graph (top: .xml 7, (none) 3, .properties 2)

## Summary
- 773 nodes · 967 edges · 36 communities (28 shown, 8 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `72c44492`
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
- home_page.dart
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
- main.dart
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
- migrate
- gear_tab.dart

## God Nodes (most connected - your core abstractions)
1. `Reglas de trabajo (obligatorias)` - 9 edges
2. `Fases` - 6 edges
3. `hoja_dnd` - 6 edges
4. `Spell` - 6 edges
5. `AppState` - 5 edges
6. `dependencies` - 5 edges
7. `_RollingDieState` - 4 edges
8. `Item` - 4 edges
9. `SpellEntry` - 4 edges
10. `AppLang` - 3 edges

## Surprising Connections (you probably didn't know these)
- `RollingDie` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/die_widget.dart → None  _Bridges community 24 → community 20_
- `HomePage` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/home_page.dart → None  _Bridges community 24 → community 8_
- `ItemEditPage` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/item_edit_page.dart → None  _Bridges community 24 → community 4_
- `_DraggableCard` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/spell_board.dart → None  _Bridges community 24 → community 28_
- `SpellCatalogPage` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/spell_catalog_page.dart → None  _Bridges community 24 → community 26_

## Import Cycles
- None detected.

## Communities (36 total, 8 thin omitted)

### Community 0 - "widgets.dart"
Cohesion: 0.04
Nodes (50): animate, askReason, _bools, build, changed, _content, createState, ctl (+42 more)

### Community 1 - "character.dart"
Cohesion: 0.04
Nodes (42): ability, abilityKeys, after, attackFormula, before, castAbility, ChangeEntry, Character (+34 more)

### Community 2 - "app_state.dart"
Cohesion: 0.05
Nodes (41): addSpell, animations, change, _changed, changeEntity, character, clearRolls, dataVersion (+33 more)

### Community 3 - "sheet_tab.dart"
Cohesion: 0.13
Nodes (13): SkillDef, _AbilityCard, build, createState, _ctl, didChangeDependencies, dispose, k (+5 more)

### Community 4 - "item_edit_page.dart"
Cohesion: 0.10
Nodes (20): _attack, build, createState, _damage, delete, _desc, dispose, _equipped (+12 more)

### Community 5 - "dice.dart"
Cohesion: 0.07
Nodes (26): allSides, allValues, detail, diceSides, diceValues, dieSides, dieValue, formula (+18 more)

### Community 6 - "rules.dart"
Cohesion: 0.03
Nodes (74): ab, abilityMod, _abilityNames, above, _addDice, altDamage, armorClass, attackBonus (+66 more)

### Community 7 - "settings_page.dart"
Cohesion: 0.08
Nodes (17): AppLang, d, fieldLabel, L, lang, _ovrName, _s, t (+9 more)

### Community 8 - "home_page.dart"
Cohesion: 0.13
Nodes (7): build, createState, HomePage, _HomePageState, _index, openSpellEntry, build

### Community 9 - "pubspec.yaml"
Cohesion: 0.10
Nodes (19): dependencies, file_picker, flutter, path_provider, share_plus, description, dev_dependencies, flutter_lints (+11 more)

### Community 10 - "dice_tab.dart"
Cohesion: 0.08
Nodes (19): build, _chips, _count, createState, _d20, dispose, _formula, label (+11 more)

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
Cohesion: 0.05
Nodes (32): angle, animate, blur, build, c, color, createState, _DiePainter (+24 more)

### Community 21 - "history_tab.dart"
Cohesion: 0.22
Nodes (7): build, describe, _entityName, _fmt, HistoryTab, s, what

### Community 22 - "main.dart"
Cohesion: 0.25
Nodes (5): build, DndApp, load, main, state

### Community 23 - "combat_tab.dart"
Cohesion: 0.22
Nodes (5): Item, build, CombatTab, w, _WeaponCard

### Community 24 - "State"
Cohesion: 0.17
Nodes (14): DiceTab, _DiceTabState, _SpellRollCard, _SpellRollCardState, _LoreNotebook, _LoreNotebookState, DiceTray, _DiceTrayState (+6 more)

### Community 25 - "package:flutter/material.dart"
Cohesion: 0.08
Nodes (16): main, main, main, main, main, skill, main, main (+8 more)

### Community 26 - "spell_catalog_page.dart"
Cohesion: 0.06
Nodes (27): _add, _busy, castTime, _class, classes, _classSlugs, createState, didChangeDependencies (+19 more)

### Community 27 - "spell_form_page.dart"
Cohesion: 0.06
Nodes (29): Spell, SpellEntry, base, _beige, build, _cream, _ink, school (+21 more)

### Community 28 - "spell_board.dart"
Cohesion: 0.06
Nodes (33): build, c, cantrip, color, _cream, createState, dispose, _DraggableCard (+25 more)

### Community 29 - "spell.dart"
Cohesion: 0.07
Nodes (21): all, byId, classes, custom, damage, fromJson, higher, id (+13 more)

### Community 30 - "spells_tab.dart"
Cohesion: 0.15
Nodes (8): build, e, level, openSpellCatalog, _pickAbility, _SlotRow, SpellsTab, _SpellTile

### Community 31 - "StatelessWidget"
Cohesion: 0.14
Nodes (13): _Stepper, _WeaponRow, DieButton, DieShape, _SaveTile, SheetTab, _EmptySlot, _Grimoire (+5 more)

### Community 35 - "gear_tab.dart"
Cohesion: 0.12
Nodes (15): action, addItem, build, descCtl, editItem, _editTrait, GearTab, isNew (+7 more)

## Knowledge Gaps
- **519 isolated node(s):** `L`, `lang`, `_s`, `t`, `d` (+514 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 606 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Spell` connect `spell_form_page.dart` to `dice_tab.dart`, `spell_catalog_page.dart`, `spell_board.dart`, `spell.dart`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **What connects `L`, `lang`, `_s` to the rest of the system?**
  _519 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `widgets.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.038461538461538464 - nodes in this community are weakly interconnected._
- **Why does `Item` connect `combat_tab.dart` to `character.dart`, `dice_tab.dart`, `item_edit_page.dart`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Should `character.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.044444444444444446 - nodes in this community are weakly interconnected._
- **Why does `SpellEntry` connect `spell_form_page.dart` to `spell_board.dart`, `spell.dart`, `spells_tab.dart`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Should `app_state.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.045454545454545456 - nodes in this community are weakly interconnected._