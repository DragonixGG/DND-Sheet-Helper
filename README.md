# DND Sheet Helper

A digital D&D character sheet for Android, built with Flutter. It keeps your character in one place, tracks every important change, and puts all your dice rolls and spells a tap away.

## Features

- **Live character sheet**: ability scores, saving throws, skills, AC, HP, initiative, traits and notes. Every calculated value can be overridden by hand, so house rules and DM-granted bonuses just work.
- **Combat tab**: weapons with attack and damage formulas (for example `1d6+STR`), plus custom rules noted on each weapon.
- **Spells**: browse a catalog by class and level (bundled SRD plus an on-demand reader for dnd5e.wikidot.com), prepare spells on a board, and view them as printable-style spell cards colored by school.
- **Dice roller**: d4 to d100, multiple dice, modifiers and custom formulas, advantage and disadvantage, natural 20 and 1 detection, animated rolls and a separate roll history.
- **Change history**: important changes (level, ability scores, items, traits) are logged with a reason and can be undone.
- **Languages**: English, Spanish, or mixed (English titles, Spanish descriptions).
- **Export and import**: share a character as a JSON file. No account or server needed.
- **Local-first**: everything is stored on your device.

## Rules and content

Targets D&D 5e (2014 rules). The app bundles only SRD content (CC-BY-4.0); other spell data is downloaded on demand and cached locally. Support for the 2024 rules is planned.

## Getting started

Requirements: Flutter SDK (Dart ^3.4.0) and the Android SDK.

```bash
git clone https://github.com/DragonixGG/DND-Sheet-Helper.git
cd DND-Sheet-Helper
flutter pub get
flutter run
```

To build a release APK:

```bash
flutter build apk --release --split-per-abi
```

Run the tests with `flutter test`.

The internal package name and Android application id are still `hoja_dnd` (changing them would make Android treat it as a different app and lose the saved characters).

## Roadmap

- Step-by-step character creator
- 2024 rules edition, with import between editions
- More sharing options

## Disclaimer

Dungeons & Dragons is a trademark of Wizards of the Coast. This is a non-commercial fan project and is not affiliated with or endorsed by them.
