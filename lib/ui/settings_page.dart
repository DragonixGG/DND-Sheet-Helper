import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../i18n/l10n.dart';
import '../state/app_state.dart';

/// Versión y commit de Git: los pone `build.ps1` al compilar (--dart-define).
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');
const gitSha = String.fromEnvironment('GIT_SHA');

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

  Future<bool> _confirmReplace(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(L.t('import_confirm')),
        content: Text(L.d('import_confirm_d')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(L.t('ok'))),
        ],
      ),
    );
    return ok == true;
  }

  void _snack(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _importFile(BuildContext context) async {
    final st = AppScope.of(context);
    final files = await FilePicker.pickFiles();
    final path = files.isEmpty ? null : files.first.path;
    if (path == null || !context.mounted) return;
    final text = await File(path).readAsString();
    if (!context.mounted) return;
    if (!await _confirmReplace(context)) return;
    final ok = st.importJson(text);
    if (context.mounted) _snack(context, ok ? L.t('import_ok') : L.t('import_fail'));
  }

  Future<void> _importPasted(BuildContext context) async {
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
    if (!await _confirmReplace(context)) return;
    final ok = st.importJson(text);
    if (context.mounted) _snack(context, ok ? L.t('import_ok') : L.t('import_fail'));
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
            child: Text(L.d('lang_mixed_d'), style: Theme.of(context).textTheme.bodySmall),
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
            onTap: () => _importFile(context),
          ),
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
            onTap: () => _importPasted(context),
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
