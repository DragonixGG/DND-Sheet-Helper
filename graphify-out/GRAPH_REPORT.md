# Graph Report - proyect 2  (2026-11-24)

## Corpus Check
- 87 files · ~176,767 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: .xml 9, (none) 3, .properties 2)

## Summary
- 1818 nodes · 2393 edges · 73 communities (59 shown, 14 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `48912391`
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
- bulk_spells.dart
- spell_es.dart
- wikidot_class.dart
- State
- choice_board.dart
- spell_catalog_page.dart
- spell_form_page.dart
- spell_board.dart
- spell.dart
- spells_tab.dart
- StatelessWidget
- ChangeNotifier
- @visibleForTesting
- gear_tab.dart
- spell_view.dart
- translator.dart
- mlkit_engine.dart
- formula.dart
- creator_page.dart
- ability_roll.dart
- creator.dart
- wikidot_test.dart
- package:hoja_dnd/models/character.dart
- combat_rolls.dart
- formula_items_test.dart
- ../models/character.dart
- spell_card.dart
- ../i18n/l10n.dart
- ../state/app_state.dart
- choices.dart
- package:hoja_dnd/i18n/l10n.dart
- wikidot_class_test.dart
- MaterialPageRoute
- package:flutter/material.dart
- creator_test.dart
- wikidot_origin.dart
- wikidot_options.dart
- CreatorPage
- choices_test.dart
- level_up_page.dart
- level_up.dart
- guide.dart
- palettes.dart
- Map
- package:hoja_dnd/models/character.dart
- LevelUpPage
- history_tab.dart
- foreground_keeper.dart
- AppState

## God Nodes (most connected - your core abstractions)
1. `Reglas de trabajo (obligatorias)` - 9 edges
2. `dependencies` - 7 edges
3. `Fases` - 6 edges
4. `DND Sheet Helper` - 6 edges
5. `Spell` - 6 edges
6. `AppState` - 5 edges
7. `WikiClass` - 5 edges
8. `WikiSubclass` - 5 edges
9. `Item` - 4 edges
10. `_RollingDieState` - 4 edges

## Surprising Connections (you probably didn't know these)
- `_FakeKeepAlive` --implements--> `BulkKeepAlive`  [EXTRACTED]
  test/bulk_spells_test.dart → lib/data/bulk_spells.dart
- `ForegroundKeeper` --implements--> `BulkKeepAlive`  [EXTRACTED]
  lib/data/foreground_keeper.dart → lib/data/bulk_spells.dart

## Import Cycles
- None detected.

## Communities (73 total, 14 thin omitted)

### Community 0 - "widgets.dart"
Cohesion: 0.03
Nodes (56): animate, askReason, _bools, build, changed, _content, createState, ctl (+48 more)

### Community 1 - "character.dart"
Cohesion: 0.03
Nodes (58): ability, abilityKeys, acFormula, after, attackFormula, before, castAbility, ChangeEntry (+50 more)

### Community 2 - "app_state.dart"
Cohesion: 0.03
Nodes (59): addCharacter, addLorePage, addSpell, animations, _applySlots, change, _changed, changeEntity (+51 more)

### Community 3 - "sheet_tab.dart"
Cohesion: 0.06
Nodes (26): SkillDef, _addPage, build, createState, _ctl, _ctlChar, _ctlPage, _delete (+18 more)

### Community 4 - "item_edit_page.dart"
Cohesion: 0.06
Nodes (29): WikiItem, _ac, _applySuggestion, _attack, build, _builderButton, createState, _damage (+21 more)

### Community 5 - "dice.dart"
Cohesion: 0.08
Nodes (25): allSides, allValues, detail, diceSides, diceValues, dieSides, dieValue, formula (+17 more)

### Community 6 - "rules.dart"
Cohesion: 0.02
Nodes (103): ab, abilityMod, _abilityNames, above, _addDice, altDamage, any, anyLevel (+95 more)

### Community 7 - "settings_page.dart"
Cohesion: 0.09
Nodes (18): appVersion, b, bulkStatus, ctl, _export, files, gitSha, importCharacterFile (+10 more)

### Community 8 - "characters.dart"
Cohesion: 0.11
Nodes (13): after, characterTitle, cls, _confirmDelete, host, name, nav, _NewCharacterOptions (+5 more)

### Community 9 - "pubspec.yaml"
Cohesion: 0.09
Nodes (21): dependencies, file_picker, flutter, flutter_foreground_task, google_mlkit_translation, path_provider, share_plus, description (+13 more)

### Community 10 - "dice_tab.dart"
Cohesion: 0.10
Nodes (17): build, _chips, _count, createState, _d20, dispose, _formula, label (+9 more)

### Community 11 - "AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)"
Cohesion: 0.08
Nodes (24): Alcance, Archivos y carpetas, Calidad, Compilar y enviar, Comunicación, Cómo compilar, Datos y reglas del juego, Decisiones tomadas (+16 more)

### Community 12 - "wikidot.dart"
Cohesion: 0.02
Nodes (96): ac, _addUnique, armorFormulaFrom, backgroundPage, backgroundPages, backgrounds, body, cantripRe (+88 more)

### Community 13 - "analysis_options.yaml"
Cohesion: 0.29
Nodes (6): analyzer, exclude, include, linter, rules, avoid_print

### Community 16 - "hoja_dnd"
Cohesion: 0.29
Nodes (6): Disclaimer, DND Sheet Helper, Features, Getting started, Roadmap, Rules and content

### Community 20 - "die_widget.dart"
Cohesion: 0.06
Nodes (32): angle, animate, blur, build, c, color, createState, _DiePainter (+24 more)

### Community 21 - "bulk_spells.dart"
Cohesion: 0.09
Nodes (18): BulkPhase, _cancel, done, error, failed, instance, keepAlive, _lastNotified (+10 more)

### Community 22 - "spell_es.dart"
Cohesion: 0.07
Nodes (26): amount, castTimeEs, componentsEs, conc, d, _distance, durationEs, feetToMeters (+18 more)

### Community 23 - "wikidot_class.dart"
Cohesion: 0.03
Nodes (54): _abilityNames, armor, cell, _classTable, columns, body, equipment, features (+46 more)

### Community 24 - "State"
Cohesion: 0.10
Nodes (26): ChoiceBoard, _ChoiceBoardState, _KindSection, _KindSectionState, _OptionPicker, _OptionPickerState, _ScrollingDraggable, _ScrollingDraggableState (+18 more)

### Community 25 - "choice_board.dart"
Cohesion: 0.03
Nodes (54): actions, _addKind, _askText, auto, build, card, choice, choiceColor (+46 more)

### Community 26 - "spell_catalog_page.dart"
Cohesion: 0.06
Nodes (31): _add, _busy, castTime, classes, _classMatch, _classSlugs, createState, didChangeDependencies (+23 more)

### Community 27 - "spell_form_page.dart"
Cohesion: 0.11
Nodes (17): SpellEntry, _base, build, _c, _classes, createState, dispose, entry (+9 more)

### Community 28 - "spell_board.dart"
Cohesion: 0.06
Nodes (33): build, c, cantrip, color, _cream, createState, dispose, _DraggableCard (+25 more)

### Community 29 - "spell.dart"
Cohesion: 0.06
Nodes (29): all, byId, _byName, classes, custom, damage, es, fromJson (+21 more)

### Community 30 - "spells_tab.dart"
Cohesion: 0.08
Nodes (22): auto, build, computed, createState, _ctl, dispose, e, editSlots (+14 more)

### Community 31 - "StatelessWidget"
Cohesion: 0.10
Nodes (19): ChoiceMiniCard, _EmptySlot, _HalfProfSwitches, ProposalTile, DieButton, DieShape, BulkSpellsDialog, PaletteSwatch (+11 more)

### Community 33 - "@visibleForTesting"
Cohesion: 0.33
Nodes (5): resetForTest, clearForTest, loadSaved, migrate, toSaveJson

### Community 35 - "gear_tab.dart"
Cohesion: 0.12
Nodes (15): action, addItem, build, descCtl, editItem, _editTrait, GearTab, isNew (+7 more)

### Community 36 - "spell_view.dart"
Cohesion: 0.04
Nodes (40): auto, c, comps, comps0, english, es, lang0, material (+32 more)

### Community 37 - "translator.dart"
Cohesion: 0.08
Nodes (18): _cache, cached, engine, _failedAt, _file, hasFailed, instance, isPending (+10 more)

### Community 38 - "mlkit_engine.dart"
Cohesion: 0.18
Nodes (6): mlKitEngine, once, queue, ready, translate, translator

### Community 39 - "formula.dart"
Cohesion: 0.05
Nodes (33): _abbr, ability, _alias, b, FormulaTerm, formulaText, kind, max (+25 more)

### Community 40 - "creator_page.dart"
Cohesion: 0.03
Nodes (65): _abilitiesStep, _alignCtl, _applyStep, _back, _backgroundStep, _base, _bg, _bgEqInit (+57 more)

### Community 41 - "ability_roll.dart"
Cohesion: 0.12
Nodes (16): AbilityRollDialog, _AbilityRollDialogState, _assign, build, createState, dispose, _formula, _invalid (+8 more)

### Community 42 - "creator.dart"
Cohesion: 0.03
Nodes (59): applyProposals, averageHp, backgroundProposals, base, baseOf, before, best, _blank (+51 more)

### Community 43 - "wikidot_test.dart"
Cohesion: 0.29
Nodes (6): class, href, id, listHtml, main, pageHtml

### Community 44 - "package:hoja_dnd/models/character.dart"
Cohesion: 0.13
Nodes (8): main, main, slots, main, main, main, daggers, main

### Community 45 - "combat_rolls.dart"
Cohesion: 0.11
Nodes (12): RollMode, Item, build, createState, mode, _slot, spell, w (+4 more)

### Community 46 - "formula_items_test.dart"
Cohesion: 0.18
Nodes (6): _armor, colspan, href, _magic, main, _weapons

### Community 48 - "spell_card.dart"
Cohesion: 0.12
Nodes (13): Spell, base, _beige, build, _cream, _ink, school, schoolColor (+5 more)

### Community 50 - "../state/app_state.dart"
Cohesion: 0.15
Nodes (5): build, DndApp, load, main, state

### Community 51 - "choices.dart"
Cohesion: 0.05
Nodes (38): add, asi, cached, cachedClassData, choiceCounts, choiceKinds, choiceSlotCount, classSlug (+30 more)

### Community 52 - "package:hoja_dnd/i18n/l10n.dart"
Cohesion: 0.12
Nodes (10): bulk, calls, main, pages, start, stop, tr, update (+2 more)

### Community 53 - "wikidot_class_test.dart"
Cohesion: 0.09
Nodes (20): class, classHtml, colspan, href, id, main, subclassHtml, class (+12 more)

### Community 54 - "MaterialPageRoute"
Cohesion: 0.22
Nodes (8): build, startCreator, _spellsStep, build, build, build, openSpellEntry, build

### Community 55 - "package:flutter/material.dart"
Cohesion: 0.10
Nodes (11): main, main, main, _pump, pumpAndSettle, pumpWidget, st, tap (+3 more)

### Community 56 - "creator_test.dart"
Cohesion: 0.14
Nodes (7): _acolyte, _elf, _hexer, main, _gloom, _hexer, main

### Community 57 - "wikidot_origin.dart"
Cohesion: 0.04
Nodes (51): abilities, abilityIncreases, abilityText, _abilityWord, any, asi, baseOf, books (+43 more)

### Community 58 - "wikidot_options.dart"
Cohesion: 0.06
Nodes (34): ability, abilityAmount, abilityChoices, body, _bullets, flush, fromJson, heads (+26 more)

### Community 60 - "choices_test.dart"
Cohesion: 0.14
Nodes (11): WikiClass, WikiSubclass, class, colspan, gloom, gloomHtml, hexer, hexerHtml (+3 more)

### Community 61 - "level_up_page.dart"
Cohesion: 0.05
Nodes (35): WikiSubclassRef, abilityModOf, _apply, build, _busy, _cls, createState, didChangeDependencies (+27 more)

### Community 62 - "level_up.dart"
Cohesion: 0.08
Nodes (21): _advance, after, before, choosing, classFeaturesAt, field, hd, hitDieOf (+13 more)

### Community 63 - "guide.dart"
Cohesion: 0.11
Nodes (16): createState, _ctl, dispose, _done, _GuideCard, GuideListPage, GuidePage, _GuidePageState (+8 more)

### Community 66 - "palettes.dart"
Cohesion: 0.15
Nodes (11): darkTheme, id, lightTheme, p, Palette, paletteOf, palettes, scheme (+3 more)

### Community 67 - "Map"
Cohesion: 0.18
Nodes (8): AppLang, d, fieldLabel, L, lang, _ovrName, _s, t

### Community 68 - "package:hoja_dnd/models/character.dart"
Cohesion: 0.11
Nodes (12): main, main, app, main, main, main, main, _front (+4 more)

### Community 70 - "history_tab.dart"
Cohesion: 0.13
Nodes (12): build, createState, describe, _entityName, filterHistory, _fmt, _from, _pick (+4 more)

### Community 71 - "foreground_keeper.dart"
Cohesion: 0.18
Nodes (8): BulkKeepAlive, ForegroundKeeper, _init, _ready, start, stop, update, _FakeKeepAlive

## Knowledge Gaps
- **1284 isolated node(s):** `BulkPhase`, `instance`, `pause`, `maxFailsInRow`, `phase` (+1279 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1462 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `WikiOption` connect `wikidot_options.dart` to `choice_board.dart`?**
  _High betweenness centrality (0.027) - this node is a cross-community bridge._
- **What connects `BulkPhase`, `instance`, `pause` to the rest of the system?**
  _1284 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `widgets.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.034482758620689655 - nodes in this community are weakly interconnected._
- **Why does `AppScope` connect `AppState` to `app_state.dart`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Should `character.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.031746031746031744 - nodes in this community are weakly interconnected._
- **Why does `WikiSubclass` connect `choices_test.dart` to `creator_page.dart`, `choices.dart`, `level_up_page.dart`, `wikidot_class.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `app_state.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.03225806451612903 - nodes in this community are weakly interconnected._