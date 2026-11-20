# Graph Report - proyect 2  (2026-11-19)

## Corpus Check
- 28 files · ~12,214 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 13 file(s) not represented in the graph (top: .xml 7, (none) 3, .properties 2)

## Summary
- 419 nodes · 496 edges · 26 communities (19 shown, 7 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- widgets.dart
- character.dart
- app_state.dart
- StatelessWidget
- item_edit_page.dart
- dice.dart
- rules.dart
- settings_page.dart
- home_page.dart
- pubspec.yaml
- dice_tab.dart
- AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)
- gear_tab.dart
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

## God Nodes (most connected - your core abstractions)
1. `Fases` - 6 edges
2. `dependencies` - 5 edges
3. `AppState` - 4 edges
4. `_RollingDieState` - 4 edges
5. `Item` - 4 edges
6. `AppLang` - 3 edges
7. `AppScope` - 3 edges
8. `DiceTab` - 3 edges
9. `_DiceTabState` - 3 edges
10. `RollingDie` - 3 edges

## Surprising Connections (you probably didn't know these)
- `CombatTab` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/combat_tab.dart → None  _Bridges community 23 → community 3_
- `DndApp` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/main.dart → None  _Bridges community 3 → community 22_
- `HistoryTab` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/history_tab.dart → None  _Bridges community 3 → community 21_
- `SettingsPage` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/ui/settings_page.dart → None  _Bridges community 3 → community 7_
- `RollingDie` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/die_widget.dart → None  _Bridges community 24 → community 20_

## Import Cycles
- None detected.

## Communities (26 total, 7 thin omitted)

### Community 0 - "widgets.dart"
Cohesion: 0.05
Nodes (40): animate, askReason, _bools, build, changed, _content, createState, ctl (+32 more)

### Community 1 - "character.dart"
Cohesion: 0.05
Nodes (35): ability, abilityKeys, after, attackFormula, before, ChangeEntry, _counter, damage (+27 more)

### Community 2 - "app_state.dart"
Cohesion: 0.05
Nodes (33): Character, animations, AppScope, AppState, change, _changed, changeEntity, character (+25 more)

### Community 3 - "StatelessWidget"
Cohesion: 0.13
Nodes (15): SkillDef, _Stepper, _WeaponRow, DieButton, DieShape, GearTab, _AbilityCard, build (+7 more)

### Community 4 - "item_edit_page.dart"
Cohesion: 0.10
Nodes (20): _attack, build, createState, _damage, delete, _desc, dispose, _equipped (+12 more)

### Community 5 - "dice.dart"
Cohesion: 0.06
Nodes (25): detail, dieSides, dieValue, formula, fromJson, label, mode, nat1 (+17 more)

### Community 6 - "rules.dart"
Cohesion: 0.08
Nodes (23): ab, abilityMod, armorClass, attackBonus, evalFormula, expandTokens, initiative, lvl (+15 more)

### Community 7 - "settings_page.dart"
Cohesion: 0.08
Nodes (15): AppLang, d, fieldLabel, L, lang, _ovrName, _s, t (+7 more)

### Community 8 - "home_page.dart"
Cohesion: 0.17
Nodes (5): build, createState, HomePage, _HomePageState, _index

### Community 9 - "pubspec.yaml"
Cohesion: 0.11
Nodes (18): dependencies, file_picker, flutter, path_provider, share_plus, description, dev_dependencies, flutter_lints (+10 more)

### Community 10 - "dice_tab.dart"
Cohesion: 0.10
Nodes (17): build, _chips, _count, createState, _d20, dispose, _formula, label (+9 more)

### Community 11 - "AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)"
Cohesion: 0.12
Nodes (15): Cómo compilar, Decisiones tomadas, Estado, Estructura del código (lib/), Fase 1: hoja viva con historial, Fase 2: hechizos, Fase 3: creador de personajes paso a paso (2014), Fase 4: edición 2024, alternancia con un botón e importación entre ediciones (asistente de conversión que marca lo que requiere decisión manual) (+7 more)

### Community 12 - "gear_tab.dart"
Cohesion: 0.12
Nodes (14): action, addItem, build, descCtl, editItem, _editTrait, isNew, _kindIcon (+6 more)

### Community 13 - "analysis_options.yaml"
Cohesion: 0.29
Nodes (6): analyzer, exclude, include, linter, rules, avoid_print

### Community 20 - "die_widget.dart"
Cohesion: 0.06
Nodes (26): angle, animate, build, c, color, createState, _DiePainter, dispose (+18 more)

### Community 21 - "history_tab.dart"
Cohesion: 0.22
Nodes (7): build, describe, _entityName, _fmt, HistoryTab, s, what

### Community 22 - "main.dart"
Cohesion: 0.25
Nodes (5): build, DndApp, load, main, state

### Community 23 - "combat_tab.dart"
Cohesion: 0.25
Nodes (5): Item, build, CombatTab, w, _WeaponCard

### Community 24 - "State"
Cohesion: 0.32
Nodes (6): DiceTab, _DiceTabState, _FieldsDialog, _FieldsDialogState, _RollDialog, _RollDialogState

## Knowledge Gaps
- **252 isolated node(s):** `L`, `lang`, `_s`, `t`, `d` (+247 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 319 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Item` connect `combat_tab.dart` to `character.dart`, `dice_tab.dart`, `item_edit_page.dart`?**
  _High betweenness centrality (0.048) - this node is a cross-community bridge._
- **What connects `L`, `lang`, `_s` to the rest of the system?**
  _252 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `widgets.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.045454545454545456 - nodes in this community are weakly interconnected._
- **Why does `RollResult` connect `dice.dart` to `widgets.dart`?**
  _High betweenness centrality (0.033) - this node is a cross-community bridge._
- **Should `character.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05263157894736842 - nodes in this community are weakly interconnected._
- **Why does `RollMode` connect `dice.dart` to `dice_tab.dart`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Should `app_state.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05128205128205128 - nodes in this community are weakly interconnected._