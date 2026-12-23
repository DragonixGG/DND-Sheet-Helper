# Graph Report - proyect 2  (2026-12-23)

## Corpus Check
- 94 files · ~182,096 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: .xml 9, (none) 3, .properties 2)

## Summary
- 1928 nodes · 2540 edges · 82 communities (66 shown, 16 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ab46bd67`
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
- combat_tab.dart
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
- multiclass_test.dart
- wikidot_origin.dart
- wikidot_options.dart
- CreatorPage
- choices_test.dart
- level_up_page.dart
- level_up.dart
- guide.dart
- palettes.dart
- classes_dialog.dart
- package:hoja_dnd/models/character.dart
- LevelUpPage
- history_tab.dart
- foreground_keeper.dart
- AppState
- breakdown.dart
- creator_test.dart
- wiki_options_test.dart
- Map
- CustomPainter
- Detalle de las funciones hechas (hoja de personaje D&D)
- _RollingDieState
- compilar/SKILL.md
- REGISTRO.md

## God Nodes (most connected - your core abstractions)
1. `Reglas de trabajo (obligatorias)` - 9 edges
2. `dependencies` - 7 edges
3. `Fases` - 6 edges
4. `DND Sheet Helper` - 6 edges
5. `Spell` - 6 edges
6. `WikiClass` - 5 edges
7. `AppState` - 5 edges
8. `_RollingDieState` - 4 edges
9. `SpellEntry` - 4 edges
10. `RollMode` - 4 edges

## Surprising Connections (you probably didn't know these)
- `_FakeKeepAlive` --implements--> `BulkKeepAlive`  [EXTRACTED]
  test/bulk_spells_test.dart → lib/data/bulk_spells.dart
- `ForegroundKeeper` --implements--> `BulkKeepAlive`  [EXTRACTED]
  lib/data/foreground_keeper.dart → lib/data/bulk_spells.dart

## Import Cycles
- None detected.

## Communities (82 total, 16 thin omitted)

### Community 0 - "widgets.dart"
Cohesion: 0.03
Nodes (58): animate, askReason, _bools, breakdown, _breakdownText, build, changed, _content (+50 more)

### Community 1 - "character.dart"
Cohesion: 0.03
Nodes (63): ability, abilityKeys, acFormula, after, attackFormula, before, castAbility, ChangeEntry (+55 more)

### Community 2 - "app_state.dart"
Cohesion: 0.03
Nodes (62): addCharacter, addLorePage, addSpell, animations, _applyAutoSlots, _applyPact, _applySlots, change (+54 more)

### Community 3 - "sheet_tab.dart"
Cohesion: 0.06
Nodes (26): SkillDef, _addPage, build, createState, _ctl, _ctlChar, _ctlPage, _delete (+18 more)

### Community 4 - "item_edit_page.dart"
Cohesion: 0.04
Nodes (44): WikiItem, action, addItem, build, descCtl, editItem, _editTrait, GearTab (+36 more)

### Community 5 - "dice.dart"
Cohesion: 0.04
Nodes (42): allSides, allValues, detail, diceSides, diceValues, dieSides, dieValue, formula (+34 more)

### Community 6 - "rules.dart"
Cohesion: 0.02
Nodes (115): ab, abilityMod, _abilityNames, above, _addDice, altDamage, any, anyLevel (+107 more)

### Community 7 - "settings_page.dart"
Cohesion: 0.08
Nodes (19): appVersion, b, BulkSpellsDialog, bulkStatus, ctl, _export, files, gitSha (+11 more)

### Community 8 - "characters.dart"
Cohesion: 0.12
Nodes (13): after, characterTitle, cls, _confirmDelete, host, name, nav, _NewCharacterOptions (+5 more)

### Community 9 - "pubspec.yaml"
Cohesion: 0.09
Nodes (21): dependencies, file_picker, flutter, flutter_foreground_task, google_mlkit_translation, path_provider, share_plus, description (+13 more)

### Community 10 - "dice_tab.dart"
Cohesion: 0.10
Nodes (19): build, _chips, _count, createState, _d20, DiceTab, _DiceTabState, dispose (+11 more)

### Community 11 - "AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)"
Cohesion: 0.09
Nodes (21): Alcance, Archivos y carpetas, Calidad, Compilar y enviar, Comunicación, Cómo compilar, Datos y reglas del juego, Decisiones tomadas (+13 more)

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
Cohesion: 0.07
Nodes (28): angle, animate, blur, build, c, color, createState, DieButton (+20 more)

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
Nodes (26): AbilityRollDialog, _AbilityRollDialogState, ChoiceBoard, _ChoiceBoardState, _KindSection, _KindSectionState, _OptionPicker, _OptionPickerState (+18 more)

### Community 25 - "choice_board.dart"
Cohesion: 0.03
Nodes (55): actions, _addKind, _askText, auto, build, card, choice, choiceColor (+47 more)

### Community 26 - "spell_catalog_page.dart"
Cohesion: 0.06
Nodes (29): _add, _busy, castTime, classes, _classMatch, _classSlugs, createState, didChangeDependencies (+21 more)

### Community 27 - "spell_form_page.dart"
Cohesion: 0.11
Nodes (15): SpellEntry, _base, build, _c, _classes, createState, dispose, entry (+7 more)

### Community 28 - "spell_board.dart"
Cohesion: 0.06
Nodes (32): build, c, cantrip, casters, color, _cream, createState, dispose (+24 more)

### Community 29 - "spell.dart"
Cohesion: 0.06
Nodes (30): all, byId, _byName, classes, cls, custom, damage, es (+22 more)

### Community 30 - "spells_tab.dart"
Cohesion: 0.07
Nodes (26): auto, build, c, _castRow, computed, computedPact, createState, _ctl (+18 more)

### Community 31 - "StatelessWidget"
Cohesion: 0.10
Nodes (20): ChoiceMiniCard, _EmptySlot, _HalfProfSwitches, ProposalTile, DieShape, PaletteSwatch, _AbilityCard, _SaveTile (+12 more)

### Community 33 - "@visibleForTesting"
Cohesion: 0.33
Nodes (5): resetForTest, clearForTest, loadSaved, migrate, toSaveJson

### Community 35 - "combat_tab.dart"
Cohesion: 0.17
Nodes (6): RollMode, build, CombatTab, _CombatTabState, createState, _mode

### Community 36 - "spell_view.dart"
Cohesion: 0.07
Nodes (23): auto, c, comps, comps0, english, es, lang0, material (+15 more)

### Community 37 - "translator.dart"
Cohesion: 0.09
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
Nodes (14): _assign, build, createState, dispose, _formula, _invalid, res, rng (+6 more)

### Community 42 - "creator.dart"
Cohesion: 0.03
Nodes (60): applyProposals, averageHp, backgroundProposals, base, baseOf, before, best, _blank (+52 more)

### Community 43 - "wikidot_test.dart"
Cohesion: 0.29
Nodes (6): class, href, id, listHtml, main, pageHtml

### Community 44 - "package:hoja_dnd/models/character.dart"
Cohesion: 0.13
Nodes (8): main, main, slots, main, main, main, daggers, main

### Community 45 - "combat_rolls.dart"
Cohesion: 0.15
Nodes (9): Item, build, cls, createState, mode, _slot, spell, w (+1 more)

### Community 46 - "formula_items_test.dart"
Cohesion: 0.18
Nodes (6): _armor, colspan, href, _magic, main, _weapons

### Community 48 - "spell_card.dart"
Cohesion: 0.12
Nodes (13): Spell, base, _beige, build, _cream, _ink, school, schoolColor (+5 more)

### Community 49 - "../i18n/l10n.dart"
Cohesion: 0.15
Nodes (4): createState, HomePage, _HomePageState, _index

### Community 50 - "../state/app_state.dart"
Cohesion: 0.17
Nodes (5): build, DndApp, load, main, state

### Community 51 - "choices.dart"
Cohesion: 0.05
Nodes (40): add, asi, cached, cachedClassData, cachedClassDataOf, choiceCounts, choiceKinds, choiceSlotCount (+32 more)

### Community 52 - "package:hoja_dnd/i18n/l10n.dart"
Cohesion: 0.17
Nodes (9): bulk, calls, main, pages, start, stop, tr, update (+1 more)

### Community 53 - "wikidot_class_test.dart"
Cohesion: 0.09
Nodes (20): class, classHtml, colspan, href, id, main, subclassHtml, class (+12 more)

### Community 54 - "MaterialPageRoute"
Cohesion: 0.22
Nodes (8): build, startCreator, _spellsStep, build, build, build, openSpellEntry, build

### Community 55 - "package:flutter/material.dart"
Cohesion: 0.10
Nodes (11): main, main, main, _pump, pumpAndSettle, pumpWidget, st, tap (+3 more)

### Community 56 - "multiclass_test.dart"
Cohesion: 0.22
Nodes (6): _gloom, _hexer, main, _hexer, main, _mc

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
Cohesion: 0.04
Nodes (48): WikiSubclassRef, abilityModOf, _apply, build, _busy, _cls, _clsNew, _clsOld (+40 more)

### Community 62 - "level_up.dart"
Cohesion: 0.06
Nodes (30): _advance, after, before, bumpHitDice, choosing, classFeaturesAt, field, found (+22 more)

### Community 63 - "guide.dart"
Cohesion: 0.11
Nodes (16): createState, _ctl, dispose, _done, _GuideCard, GuideListPage, GuidePage, _GuidePageState (+8 more)

### Community 66 - "palettes.dart"
Cohesion: 0.15
Nodes (11): darkTheme, id, lightTheme, p, Palette, paletteOf, palettes, scheme (+3 more)

### Community 67 - "classes_dialog.dart"
Cohesion: 0.11
Nodes (16): ClassLevel, _add, build, ClassesDialog, classesLine, classFieldSpecs, createState, dispose (+8 more)

### Community 68 - "package:hoja_dnd/models/character.dart"
Cohesion: 0.11
Nodes (9): main, main, main, app, main, main, main, main (+1 more)

### Community 70 - "history_tab.dart"
Cohesion: 0.12
Nodes (14): build, createState, describe, _entityName, filterHistory, _fmt, _from, HistoryTab (+6 more)

### Community 71 - "foreground_keeper.dart"
Cohesion: 0.18
Nodes (8): BulkKeepAlive, ForegroundKeeper, _init, _ready, start, stop, update, _FakeKeepAlive

### Community 73 - "breakdown.dart"
Cohesion: 0.12
Nodes (15): _ability, capped, f, formulaBreakdown, join, _manual, parts, _prof (+7 more)

### Community 74 - "creator_test.dart"
Cohesion: 0.29
Nodes (4): _acolyte, _elf, _hexer, main

### Community 75 - "wiki_options_test.dart"
Cohesion: 0.33
Nodes (5): _front, href, id, _lineage, main

### Community 76 - "Map"
Cohesion: 0.18
Nodes (8): AppLang, d, fieldLabel, L, lang, _ovrName, _s, t

### Community 77 - "CustomPainter"
Cohesion: 0.50
Nodes (3): _DiePainter, _GlowPainter, _DashedRRect

### Community 78 - "Detalle de las funciones hechas (hoja de personaje D&D)"
Cohesion: 0.50
Nodes (3): Detalle de las funciones hechas (hoja de personaje D&D), Formato de carta de hechizo (de Tarjetas_de_hechizos.pdf), Funciones y decisiones

## Knowledge Gaps
- **1373 isolated node(s):** `animate`, `askReason`, `_bools`, `breakdown`, `_breakdownText` (+1368 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1558 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **16 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `WikiOption` connect `wikidot_options.dart` to `choice_board.dart`?**
  _High betweenness centrality (0.036) - this node is a cross-community bridge._
- **What connects `animate`, `askReason`, `_bools` to the rest of the system?**
  _1373 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `widgets.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.03389830508474576 - nodes in this community are weakly interconnected._
- **Why does `WikiClass` connect `choices_test.dart` to `creator_page.dart`, `choice_board.dart`, `level_up_page.dart`, `wikidot_class.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `character.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.02857142857142857 - nodes in this community are weakly interconnected._
- **Why does `BulkKeepAlive` connect `foreground_keeper.dart` to `bulk_spells.dart`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `app_state.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.03076923076923077 - nodes in this community are weakly interconnected._