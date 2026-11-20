import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/models/spell.dart';
import 'package:hoja_dnd/state/app_state.dart';
import 'package:hoja_dnd/ui/spell_board.dart';

// HTML con la misma estructura que dnd5e.wikidot.com, con texto inventado.
const listHtml = '''
<div id="page-content">
<div id="wiki-tab-0-0"><table class="wiki-content-table">
<tr><th>Spell Name</th><th>School</th><th>Casting Time</th><th>Range</th><th>Duration</th><th>Components</th></tr>
<tr>
<td><a href="/spell:spark-flick">Spark Flick</a></td>
<td><em>Evocation</em></td>
<td>1 Action</td>
<td>60 Feet</td>
<td>Instantaneous</td>
<td>V, S</td>
</tr>
</table></div>
<div id="wiki-tab-0-1"><table class="wiki-content-table">
<tr><th>Spell Name</th><th>School</th><th>Casting Time</th><th>Range</th><th>Duration</th><th>Components</th></tr>
<tr>
<td><a href="/spell:gloom-mark">Gloom Mark</a></td>
<td><em>Enchantment</em></td>
<td>1 Bonus Action</td>
<td>90 Feet</td>
<td>Concentration, up to 1 hour</td>
<td>V, S, M</td>
</tr>
<tr>
<td><a href="/spell:quiet-sense">Quiet Sense</a> <sup>R</sup></td>
<td><em>Divination (ritual)</em></td>
<td>1 Action</td>
<td>Self</td>
<td>10 minutes</td>
<td>V, S</td>
</tr>
</table></div>
</div>
''';

const pageHtml = '''
<div class="page-title page-header"><span>Gloom Mark</span></div>
<div id="page-content">
<div class="content-separator" style="display: none:"></div>
<p>Source: Test Book</p>
<p><em>1st-level enchantment</em></p>
<p><strong>Casting Time:</strong> 1 bonus action<br />
<strong>Range:</strong> 90 feet<br />
<strong>Components:</strong> V, S, M (a pinch of soot)<br />
<strong>Duration:</strong> Concentration, up to 1 hour</p>
<p>You mark a creature. Your hits deal an extra 1d6 necrotic damage to it.</p>
<ul><li>First option.</li><li>Second &amp; last option.</li></ul>
<p><strong><em>At Higher Levels.</em></strong> The mark lasts longer.</p>
<p><strong><em>Spell Lists.</em></strong> <a href="/spells:warlock">Warlock</a>, <a href="/spells:wizard">Wizard (Optional)</a></p>
<div class="content-separator" style="display: none:"></div>
</div>
<div class="page-tags"></div>
''';

void main() {
  test('lee la lista de hechizos por nivel', () {
    final rows = parseSpellList(listHtml);
    expect(rows.length, 3);
    expect(rows[0].slug, 'spark-flick');
    expect(rows[0].level, 0);
    expect(rows[1].name, 'Gloom Mark');
    expect(rows[1].level, 1);
    expect(rows[1].school, 'enchantment');
    expect(rows[2].school, 'divination');
    expect(rows[2].name, 'Quiet Sense');
  });

  test('lee una página de hechizo', () {
    final s = parseSpellPage(pageHtml, 'gloom-mark')!;
    expect(s.id, 'wd:gloom-mark');
    expect(s.name, 'Gloom Mark');
    expect(s.level, 1);
    expect(s.school, 'enchantment');
    expect(s.castTime, '1 bonus action');
    expect(s.range, '90 feet');
    expect(s.components, 'V, S, M');
    expect(s.material, 'a pinch of soot');
    expect(s.concentration, isTrue);
    expect(s.damage, '1d6');
    expect(s.higher, 'The mark lasts longer.');
    expect(s.classes, ['warlock', 'wizard']);
    expect(s.source, 'Test Book');
    expect(s.desc, contains('• Second & last option.'));
    expect(s.desc, isNot(contains('<')));
  });

  test('nombre o enlace a slug', () {
    expect(Wikidot.slugFrom('Hex'), 'hex');
    expect(Wikidot.slugFrom("Tasha's Hideous Laughter"), 'tashas-hideous-laughter');
    expect(Wikidot.slugFrom('http://dnd5e.wikidot.com/spell:armor-of-agathys'), 'armor-of-agathys');
  });

  test('descarga con caché: la segunda vez no vuelve a pedir la página', () async {
    var calls = 0;
    final wd = Wikidot.instance
      ..fetcher = (uri) async {
        calls++;
        return uri.path.contains('spell:') ? pageHtml : listHtml;
      };
    await wd.refreshList();
    expect(wd.rows.length, 3);
    await wd.spell('gloom-mark');
    await wd.spell('gloom-mark');
    expect(calls, 2);
  });

  testWidgets('vista de cartas: arrastrar del grimorio a un hueco prepara el hechizo', (tester) async {
    final st = AppState()
      ..character = Character.khorath()
      ..settings.haptics = false;
    final s = parseSpellPage(pageHtml, 'gloom-mark')!;
    st.addSpell(SpellEntry(id: s.id, custom: s));
    await tester.binding.setSurfaceSize(const Size(420, 1400));
    await tester.pumpWidget(AppScope(
      state: st,
      child: const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: SpellBoard()))),
    ));
    expect(st.entry(s.id)!.prepared, isFalse);
    // Hay 6 huecos de hechizo (Brujo 5) y 3 de trucos, todos vacíos.
    expect(find.byIcon(Icons.add), findsNWidgets(9));

    final card = find.text('GLOOM MARK');
    final slot = find.byIcon(Icons.add).at(3); // primer hueco de hechizos
    final g = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(milliseconds: 600)); // pulsación larga
    await g.moveTo(tester.getCenter(slot));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    expect(st.entry(s.id)!.prepared, isTrue);

    // Un hechizo de nivel 1 no entra en un hueco de truco.
    st.setPrepared(s.id, false);
    await tester.pumpAndSettle();
    final g2 = await tester.startGesture(tester.getCenter(find.text('GLOOM MARK')));
    await tester.pump(const Duration(milliseconds: 600));
    await g2.moveTo(tester.getCenter(find.byIcon(Icons.add).first));
    await tester.pump();
    await g2.up();
    await tester.pumpAndSettle();
    expect(st.entry(s.id)!.prepared, isFalse);
    await tester.binding.setSurfaceSize(null);
  });

  test('migración v4: huecos de carta del Brujo', () {
    final st = AppState()
      ..character = (Character.khorath()
        ..cantripSlots = 0
        ..preparedSlots = 0);
    st.migrate(3);
    expect(st.character.cantripSlots, 3);
    expect(st.character.preparedSlots, 6);
  });
}
