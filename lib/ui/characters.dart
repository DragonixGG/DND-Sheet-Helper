import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'creator_page.dart';
import 'settings_page.dart';

String characterTitle(Character c) {
  final name = c.name.trim().isEmpty ? L.t('unnamed') : c.name.trim();
  final cls = c.isMulticlass
      ? [for (final k in c.classes) '${k.name.trim()} ${k.level}'.trim()].join(' / ')
      : [c.className.trim(), if (c.className.trim().isNotEmpty) '${c.level}'].join(' ');
  return cls.isEmpty ? name : '$name · $cls';
}

/// Pantalla de inicio cuando el móvil no tiene ningún personaje (instalación nueva).
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('DND Sheet Helper'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: L.t('settings'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(L.t('welcome'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(L.d('welcome_d')),
          const SizedBox(height: 24),
          _NewCharacterOptions(
              onBlank: () => st.addCharacter(Character(creating: true, slotsAuto: true))),
        ],
      ),
    );
  }
}

/// Hoja nueva en creación y el creador paso a paso abierto encima.
void startCreator(BuildContext host) {
  final nav = Navigator.of(host);
  AppScope.of(host).addCharacter(Character(creating: true, slotsAuto: true));
  nav.push(MaterialPageRoute(builder: (_) => const CreatorPage()));
}

class _NewCharacterOptions extends StatelessWidget {
  const _NewCharacterOptions({required this.onBlank, this.after, this.host});
  final VoidCallback onBlank;

  /// Contexto que sigue vivo después de cerrar el menú (para importar).
  final BuildContext? host;

  /// Se llama después de elegir una opción (para cerrar el menú).
  final VoidCallback? after;

  @override
  Widget build(BuildContext context) {
    final host = this.host ?? context;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            key: const Key('new_creator'),
            leading: const Icon(Icons.auto_fix_high),
            title: Text(L.t('creator')),
            subtitle: Text(L.d('creator_new_d')),
            onTap: () {
              after?.call();
              startCreator(host);
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.note_add),
            title: Text(L.t('blank_sheet')),
            subtitle: Text(L.d('blank_sheet_d')),
            onTap: () {
              after?.call();
              onBlank();
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.file_open),
            title: Text(L.t('import')),
            onTap: () {
              after?.call();
              importCharacterFile(host);
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.content_paste),
            title: Text(L.t('paste_json')),
            onTap: () {
              after?.call();
              importCharacterPasted(host);
            },
          ),
        ),
      ],
    );
  }
}

/// Lista de personajes del móvil: cambiar, crear o borrar.
Future<void> showCharacterPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) {
      final st = AppScope.of(sheet);
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(L.t('characters'), style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (var i = 0; i < st.profiles.length; i++)
              ListTile(
                leading: Icon(i == st.currentIndex ? Icons.radio_button_checked : Icons.radio_button_off),
                title: Text(characterTitle(st.profiles[i].character)),
                selected: i == st.currentIndex,
                onTap: () {
                  st.switchTo(i);
                  Navigator.pop(sheet);
                },
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: L.t('delete_character'),
                  onPressed: () => _confirmDelete(sheet, i),
                ),
              ),
            const Divider(),
            Text(L.t('new_character'), style: Theme.of(sheet).textTheme.titleMedium),
            const SizedBox(height: 8),
            _NewCharacterOptions(
              host: context,
              after: () => Navigator.pop(sheet),
              onBlank: () => st.addCharacter(Character(creating: true, slotsAuto: true)),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _confirmDelete(BuildContext context, int i) async {
  final st = AppScope.of(context);
  final name = characterTitle(st.profiles[i].character);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('${L.t('delete_character')}: $name'),
      content: Text(L.d('delete_character_d')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(L.t('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(L.t('delete'))),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  st.deleteCharacter(i);
  if (!st.hasCharacter && context.mounted) Navigator.pop(context);
}
