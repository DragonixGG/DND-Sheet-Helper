import 'package:flutter/material.dart';

import '../i18n/l10n.dart';

/// Una sección de la guía: icono, título (`guide_<id>`) y texto (`guide_<id>_d`).
class GuideSection {
  const GuideSection(this.id, this.icon);
  final String id;
  final IconData icon;
}

/// Secciones de la guía, en orden.
const guideSections = [
  GuideSection('welcome', Icons.waving_hand),
  GuideSection('characters', Icons.people),
  GuideSection('creator', Icons.auto_fix_high),
  GuideSection('levelup', Icons.trending_up),
  GuideSection('sheet', Icons.person),
  GuideSection('combat', Icons.shield),
  GuideSection('spells', Icons.auto_stories),
  GuideSection('gear', Icons.backpack),
  GuideSection('dice', Icons.casino),
  GuideSection('history', Icons.history),
  GuideSection('wikidot', Icons.cloud_download),
  GuideSection('settings', Icons.settings),
];

/// Guía de la app en pantallas deslizables. Sola la primera vez (instalación nueva) y
/// desde Ajustes > Guía, empezando por la sección elegida ([initial]).
/// [onDone] se llama al terminar o saltarla; sin él, la pantalla se cierra.
class GuidePage extends StatefulWidget {
  const GuidePage({super.key, this.initial = 0, this.onDone});
  final int initial;
  final VoidCallback? onDone;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  late final PageController _ctl = PageController(initialPage: widget.initial);
  late int _page = widget.initial;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _done() {
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final last = _page == guideSections.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(L.t('guide')),
        automaticallyImplyLeading: widget.onDone == null,
        actions: [
          if (!last)
            TextButton(key: const Key('guide_skip'), onPressed: _done, child: Text(L.t('guide_skip'))),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _ctl,
                itemCount: guideSections.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _GuideCard(guideSections[i]),
              ),
            ),
            // Puntos: uno por sección; tocar uno salta a esa sección.
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < guideSections.length; i++)
                  InkWell(
                    onTap: () => _ctl.animateToPage(i,
                        duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _page ? 18 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? cs.primary : cs.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: L.t('cr_back'),
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _page == 0
                        ? null
                        : () => _ctl.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                  ),
                  const Spacer(),
                  FilledButton(
                    key: const Key('guide_next'),
                    onPressed: last
                        ? _done
                        : () => _ctl.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                    child: Text(last ? L.t(widget.onDone != null ? 'guide_start' : 'close') : L.t('guide_next')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard(this.s);
  final GuideSection s;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      children: [
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: cs.primaryContainer,
            child: Icon(s.icon, size: 44, color: cs.onPrimaryContainer),
          ),
        ),
        const SizedBox(height: 24),
        Text(L.t('guide_${s.id}'), textAlign: TextAlign.center, style: tt.headlineSmall),
        const SizedBox(height: 16),
        Text(L.d('guide_${s.id}_d'), style: tt.bodyLarge),
      ],
    );
  }
}

/// Ajustes > Guía: lista de secciones; tocar una abre la guía en esa sección.
class GuideListPage extends StatelessWidget {
  const GuideListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(L.t('guide'))),
      body: ListView(
        children: [
          for (var i = 0; i < guideSections.length; i++)
            ListTile(
              key: Key('guide_section_${guideSections[i].id}'),
              leading: Icon(guideSections[i].icon),
              title: Text(L.t('guide_${guideSections[i].id}')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => GuidePage(initial: i)),
              ),
            ),
        ],
      ),
    );
  }
}
