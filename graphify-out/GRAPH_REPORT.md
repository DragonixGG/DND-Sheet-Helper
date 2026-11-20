# Graph Report - proyect 2  (2026-11-20)

## Corpus Check
- 41 files · ~74,495 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 13 file(s) not represented in the graph (top: .xml 7, (none) 3, .properties 2)

## Summary
- 721 nodes · 898 edges · 35 communities (26 shown, 9 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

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

## God Nodes (most connected - your core abstractions)
1. `Spell` - 6 edges
2. `Fases` - 6 edges
3. `hoja_dnd` - 6 edges
4. `AppState` - 5 edges
5. `dependencies` - 5 edges
6. `Item` - 4 edges
7. `SpellEntry` - 4 edges
8. `_RollingDieState` - 4 edges
9. `AppLang` - 3 edges
10. `AppScope` - 3 edges

## Surprising Connections (you probably didn't know these)
- `RollingDie` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/die_widget.dart → None  _Bridges community 24 → community 20_
- `ItemEditPage` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/item_edit_page.dart → None  _Bridges community 24 → community 4_
- `_LoreNotebook` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/sheet_tab.dart → None  _Bridges community 24 → community 3_
- `SpellCatalogPage` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/spell_catalog_page.dart → None  _Bridges community 24 → community 26_
- `SpellFormPage` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/ui/spell_form_page.dart → None  _Bridges community 24 → community 27_

## Import Cycles
- None detected.

## Communities (35 total, 9 thin omitted)

### Community 0 - "widgets.dart"
Cohesion: 0.04
Nodes (45): animate, askReason, _bools, build, changed, _content, createState, ctl (+37 more)

### Community 1 - "character.dart"
Cohesion: 0.04
Nodes (42): ability, abilityKeys, after, attackFormula, before, castAbility, ChangeEntry, Character (+34 more)

### Community 2 - "app_state.dart"
Cohesion: 0.05
Nodes (41): addSpell, animations, change, _changed, changeEntity, character, clearRolls, dataVersion (+33 more)

### Community 3 - "sheet_tab.dart"
Cohesion: 0.11
Nodes (17): SkillDef, _AbilityCard, build, createState, _ctl, didChangeDependencies, dispose, k (+9 more)

### Community 4 - "item_edit_page.dart"
Cohesion: 0.05
Nodes (35): action, addItem, build, descCtl, editItem, _editTrait, GearTab, isNew (+27 more)

### Community 5 - "dice.dart"
Cohesion: 0.09
Nodes (22): detail, dieSides, dieValue, formula, fromJson, label, mode, nat1 (+14 more)

### Community 6 - "rules.dart"
Cohesion: 0.04
Nodes (50): ab, abilityMod, _abilityNames, altDamage, armorClass, attackBonus, base, beamCount (+42 more)

### Community 7 - "settings_page.dart"
Cohesion: 0.08
Nodes (17): AppLang, d, fieldLabel, L, lang, _ovrName, _s, t (+9 more)

### Community 9 - "pubspec.yaml"
Cohesion: 0.10
Nodes (19): dependencies, file_picker, flutter, path_provider, share_plus, description, dev_dependencies, flutter_lints (+11 more)

### Community 10 - "dice_tab.dart"
Cohesion: 0.09
Nodes (18): build, _chips, _count, createState, _d20, dispose, _formula, label (+10 more)

### Community 11 - "AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)"
Cohesion: 0.12
Nodes (15): Cómo compilar, Decisiones tomadas, Estado, Estructura del código (lib/), Fase 1: hoja viva con historial, Fase 2: hechizos (hecha), Fase 3: creador de personajes paso a paso (2014), Fase 4: edición 2024, alternancia con un botón e importación entre ediciones (asistente de conversión que marca lo que requiere decisión manual) (+7 more)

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
Cohesion: 0.20
Nodes (12): DiceTab, _DiceTabState, HomePage, _HomePageState, _DraggableCard, _DraggableCardState, _FieldsDialog, _FieldsDialogState (+4 more)

### Community 25 - "package:flutter/material.dart"
Cohesion: 0.08
Nodes (13): main, main, main, main, skill, main, main, class (+5 more)

### Community 26 - "spell_catalog_page.dart"
Cohesion: 0.05
Nodes (30): build, openSpellEntry, _add, build, _busy, castTime, _class, classes (+22 more)

### Community 27 - "spell_form_page.dart"
Cohesion: 0.06
Nodes (28): Spell, base, _beige, build, _cream, _ink, school, schoolColor (+20 more)

### Community 28 - "spell_board.dart"
Cohesion: 0.06
Nodes (31): build, c, cantrip, color, _cream, createState, dispose, _drop (+23 more)

### Community 29 - "spell.dart"
Cohesion: 0.07
Nodes (21): all, byId, classes, custom, damage, fromJson, higher, id (+13 more)

### Community 30 - "spells_tab.dart"
Cohesion: 0.15
Nodes (9): SpellEntry, build, e, level, openSpellCatalog, _pickAbility, _SlotRow, SpellsTab (+1 more)

### Community 31 - "StatelessWidget"
Cohesion: 0.15
Nodes (12): _SpellRollCard, _Stepper, _WeaponRow, DieButton, DieShape, _EmptySlot, _Grimoire, _SlotSection (+4 more)

## Knowledge Gaps
- **482 isolated node(s):** `WikiSpellRow`, `Wikidot`, `wikidotBase`, `wikidotClasses`, `level` (+477 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 564 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Spell` connect `spell_form_page.dart` to `dice_tab.dart`, `spell_catalog_page.dart`, `spell_board.dart`, `spell.dart`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **What connects `WikiSpellRow`, `Wikidot`, `wikidotBase` to the rest of the system?**
  _482 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `widgets.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0425531914893617 - nodes in this community are weakly interconnected._
- **Why does `Item` connect `combat_tab.dart` to `character.dart`, `dice_tab.dart`, `item_edit_page.dart`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Should `character.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.044444444444444446 - nodes in this community are weakly interconnected._
- **Why does `RollResult` connect `dice.dart` to `widgets.dart`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Should `app_state.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.045454545454545456 - nodes in this community are weakly interconnected._