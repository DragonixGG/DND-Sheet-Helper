import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/bulk_spells.dart';
import '../data/wikidot.dart';
import '../i18n/l10n.dart';
import '../state/app_state.dart';
import 'guide.dart';
import 'palettes.dart';

/// Versión y commit de Git: los pone `build.ps1` al compilar (--dart-define).
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');
const gitSha = String.fromEnvironment('GIT_SHA');

void _snack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

/// Importa un personaje desde un archivo; se añade como personaje nuevo.
Future<void> importCharacterFile(BuildContext context) async {
  final st = AppScope.of(context);
  final files = await FilePicker.pickFiles();
  final path = files.isEmpty ? null : files.first.path;
  if (path == null || !context.mounted) return;
  final text = await File(path).readAsString();
  if (!context.mounted) return;
  final ok = st.importJson(text);
  if (context.mounted) _snack(context, ok ? L.t('import_ok') : L.t('import_fail'));
}

/// Importa un personaje pegando el JSON; se añade como personaje nuevo.
Future<void> importCharacterPasted(BuildContext context) async {
  final st = AppScope.of(context);
  final ctl = TextEditingController();
  final text = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(L.t('paste_json')),
      content: TextField(
        controller: ctl,
        minLines: 4,
        maxLines: 10,
        decoration: InputDecoration(hintText: L.d('paste_here')),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(L.t('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(c, ctl.text), child: Text(L.t('ok'))),
      ],
    ),
  );
  if (text == null || text.trim().isEmpty || !context.mounted) return;
  final ok = st.importJson(text);
  if (context.mounted) _snack(context, ok ? L.t('import_ok') : L.t('import_fail'));
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _export(BuildContext context) async {
    final st = AppScope.of(context);
    final dir = await getTemporaryDirectory();
    final safe = st.character.name.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final f = File('${dir.path}/${safe.isEmpty ? 'character' : safe}.dnd.json');
    await f.writeAsString(st.exportJson());
    await SharePlus.instance.share(
      ShareParams(files: [XFile(f.path)], text: '${st.character.name}.dnd.json'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.settings;
    return Scaffold(
      appBar: AppBar(title: Text(L.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(L.t('language'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<AppLang>(
            segments: [
              ButtonSegment(value: AppLang.en, label: Text(L.t('lang_en'))),
              ButtonSegment(value: AppLang.es, label: Text(L.t('lang_es'))),
              ButtonSegment(value: AppLang.mixed, label: Text(L.t('lang_mixed'))),
            ],
            selected: {s.lang},
            onSelectionChanged: (v) => st.updateSettings(lang: v.first),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(L.d('lang_${s.lang.name}_d'), style: Theme.of(context).textTheme.bodySmall),
          ),
          const Divider(height: 32),
          Text(L.t('palette'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final p in palettes)
                PaletteSwatch(
                  palette: p,
                  selected: s.palette == p.id,
                  onTap: () => st.updateSettings(palette: p.id),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(L.d('palette_d'), style: Theme.of(context).textTheme.bodySmall),
          ),
          const Divider(height: 32),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(L.t('log_hp')),
            subtitle: Text(L.d('log_hp_d')),
            value: s.logHp,
            onChanged: (v) => st.updateSettings(logHp: v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(L.t('animations')),
            subtitle: Text(L.d('animations_d')),
            value: s.animations,
            onChanged: (v) => st.updateSettings(animations: v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(L.t('haptics')),
            value: s.haptics,
            onChanged: (v) => st.updateSettings(haptics: v),
          ),
          const Divider(height: 32),
          // Exportar solo si hay un personaje (en la pantalla de inicio no hay ninguno).
          if (st.hasCharacter)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share),
            title: Text(L.t('export')),
            subtitle: Text(L.d('export_d')),
            onTap: () => _export(context),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.file_open),
            title: Text(L.t('import')),
            onTap: () => importCharacterFile(context),
          ),
          if (st.hasCharacter)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.copy),
            title: Text(L.t('copy_json')),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: st.exportJson()));
              if (context.mounted) _snack(context, L.t('copied'));
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.paste),
            title: Text(L.t('paste_json')),
            onTap: () => importCharacterPasted(context),
          ),
          const Divider(),
          ListenableBuilder(
            listenable: BulkSpells.instance,
            builder: (context, _) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cloud_download),
              title: Text(L.t('bulk_spells')),
              subtitle: Text(bulkStatus()),
              onTap: () => showDialog<void>(context: context, builder: (_) => const BulkSpellsDialog()),
            ),
          ),
          const Divider(),
          ListTile(
            key: const Key('open_guide'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.help_outline),
            title: Text(L.t('guide')),
            subtitle: Text(L.d('guide_open_d')),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuideListPage())),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: Text('${L.t('version')} $appVersion'),
            subtitle: Text(gitSha.isEmpty ? L.d('version_dev') : 'Git $gitSha'),
          ),
        ],
      ),
    );
  }
}

/// Línea de estado de la descarga en lote (Ajustes y diálogo).
String bulkStatus() {
  final b = BulkSpells.instance;
  switch (b.phase) {
    case BulkPhase.list:
      return L.d('bulk_list');
    case BulkPhase.download:
      return L.d('bulk_downloading').replaceAll('%a', '${b.done}').replaceAll('%b', '${b.total}');
    case BulkPhase.translate:
      return L.d('bulk_translating').replaceAll('%a', '${b.done}').replaceAll('%b', '${b.total}');
    default:
      final total = b.total > 0 ? b.total : Wikidot.instance.rows.length;
      if (total == 0) return L.d('bulk_none');
      return L
          .d('bulk_counts')
          .replaceAll('%a', '${b.downloadedCount}')
          .replaceAll('%b', '$total')
          .replaceAll('%c', '${b.translatedCount}');
  }
}

/// Diálogo de la descarga en lote: progreso, cancelar y retomar.
/// Cerrarlo no para la descarga (sigue en segundo plano mientras la app esté abierta).
class BulkSpellsDialog extends StatelessWidget {
  const BulkSpellsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final b = BulkSpells.instance;
    return ListenableBuilder(
      listenable: b,
      builder: (context, _) {
        final small = Theme.of(context).textTheme.bodySmall;
        final resume = b.downloadedCount > 0 || b.phase == BulkPhase.cancelled || b.phase == BulkPhase.error;
        return AlertDialog(
          title: Text(L.t('bulk_spells')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(L.d('bulk_d')),
              const SizedBox(height: 16),
              if (b.running)
                LinearProgressIndicator(value: b.total == 0 ? null : b.done / b.total),
              if (b.running) const SizedBox(height: 8),
              Text(bulkStatus()),
              if (b.phase == BulkPhase.done) Text(L.d('bulk_done'), style: small),
              if (b.phase == BulkPhase.cancelled) Text(L.d('bulk_cancelled'), style: small),
              if (b.failed > 0)
                Text(L.d('bulk_failed').replaceAll('%s', '${b.failed}'), style: small),
              if (b.phase == BulkPhase.error)
                Text('${L.d('bulk_error')}\n${b.error}',
                    style: small?.copyWith(color: Theme.of(context).colorScheme.error)),
            ],
          ),
          actions: b.running
              ? [
                  TextButton(onPressed: b.cancel, child: Text(L.t('cancel'))),
                  FilledButton(onPressed: () => Navigator.pop(context), child: Text(L.t('bulk_hide'))),
                ]
              : [
                  TextButton(onPressed: () => Navigator.pop(context), child: Text(L.t('close'))),
                  FilledButton(
                    onPressed: b.start,
                    child: Text(L.t(resume ? 'bulk_resume' : 'bulk_start')),
                  ),
                ],
        );
      },
    );
  }
}

/// Muestra de una paleta: fondo con el color principal encima y el nombre debajo.
class PaletteSwatch extends StatelessWidget {
  const PaletteSwatch({super.key, required this.palette, required this.selected, required this.onTap});
  final Palette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = lightTheme(palette.id).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? scheme.primary : Theme.of(context).colorScheme.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: scheme.primary,
                child: selected ? Icon(Icons.check, size: 16, color: scheme.onPrimary) : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(L.t('pal_${palette.id}'), style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
