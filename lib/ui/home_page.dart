import 'package:flutter/material.dart';

import '../i18n/l10n.dart';
import '../state/app_state.dart';
import 'characters.dart';
import 'combat_tab.dart';
import 'dice_tab.dart';
import 'gear_tab.dart';
import 'guide.dart';
import 'history_tab.dart';
import 'settings_page.dart';
import 'sheet_tab.dart';
import 'spells_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    // Instalación nueva: primero la guía (se puede saltar), luego la pantalla de inicio.
    if (!st.settings.guideSeen) {
      return GuidePage(onDone: () => st.updateSettings(guideSeen: true));
    }
    // Sin personajes: pantalla de inicio.
    if (!st.hasCharacter) return const WelcomePage();
    return Scaffold(
      appBar: AppBar(
        // Tocar el nombre abre la lista de personajes.
        title: InkWell(
          onTap: () => showCharacterPicker(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  st.character.name.isEmpty ? L.t('unnamed') : st.character.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            tooltip: L.t('characters'),
            onPressed: () => showCharacterPicker(context),
          ),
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
      // La clave hace que las pestañas se reconstruyan al cambiar de personaje.
      body: IndexedStack(
        key: ObjectKey(st.character),
        index: _index,
        children: const [
          SheetTab(),
          CombatTab(),
          SpellsTab(),
          GearTab(),
          DiceTab(),
          HistoryTab(),
        ],
      ),
      floatingActionButton: _index == 2
          ? FloatingActionButton(
              tooltip: L.t('add_spell'),
              onPressed: () => openSpellCatalog(context),
              child: const Icon(Icons.auto_stories),
            )
          : (_index == 3
              ? FloatingActionButton(
                  onPressed: () => addItem(context),
                  child: const Icon(Icons.add),
                )
              : null),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.person), label: L.t('tab_sheet')),
          NavigationDestination(icon: const Icon(Icons.shield), label: L.t('tab_combat')),
          NavigationDestination(icon: const Icon(Icons.auto_stories), label: L.t('tab_spells')),
          NavigationDestination(icon: const Icon(Icons.backpack), label: L.t('tab_gear')),
          NavigationDestination(icon: const Icon(Icons.casino), label: L.t('tab_dice')),
          NavigationDestination(icon: const Icon(Icons.history), label: L.t('tab_history')),
        ],
      ),
    );
  }
}
