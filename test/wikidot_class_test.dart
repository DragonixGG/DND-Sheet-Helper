import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/data/wikidot_class.dart';

// HTML con la misma estructura que las páginas de clase de dnd5e.wikidot.com, con texto inventado.
const classHtml = '''
<div class="page-title page-header"><span>Hexer</span></div>
<div id="page-content">
<p><strong><em>Hexers bargain with odd things.</em></strong></p>
<p><em>You must have a Charisma score of 13 or higher in order to multiclass in or out of this class.</em></p>
<table class="wiki-content-table">
<tr>
<th colspan="3">The Hexer</th>
<th colspan="2">Spell Slots per Spell Level</th>
</tr>
<tr>
<th>Level</th>
<th>Proficiency Bonus</th>
<th>Features</th>
<th>1st</th>
<th>2nd</th>
</tr>
<tr><td>1st</td><td>+2</td><td>Strange Patron, Hexing</td><td>2</td><td>-</td></tr>
<tr><td>2nd</td><td>+2</td><td>Odd Gifts</td><td>3</td><td>-</td></tr>
<tr><td>3rd</td><td>+2</td><td><em>Quiet Step (Optional)</em></td><td>4</td><td>2</td></tr>
<tr><td>4th</td><td>+2</td><td>Ability Score Improvement</td><td>4</td><td>3</td></tr>
<tr><td>5th</td><td>+3</td><td></td><td>4</td><td>3</td></tr>
</table>
<div class="feature">
<h1 id="toc0"><span>Class Features</span></h1>
<p>As a hexer, you gain the following class features.</p>
<h5 id="toc1"><span>Hit Points</span></h5>
<p><strong>Hit Dice:</strong> 1d8 per hexer level<br />
<strong>Hit Points at 1st Level:</strong> 8 + your Constitution modifier</p>
<h5 id="toc2"><span>Proficiencies</span></h5>
<p><strong>Armor:</strong> Light armor<br />
<strong>Weapons:</strong> Simple weapons<br />
<strong>Tools:</strong> None<br />
<strong>Saving Throws:</strong> Wisdom, Charisma<br />
<strong>Skills:</strong> Choose two from Arcana, Deception, Sleight of Hand, and Religion</p>
<h5 id="toc3"><span>Equipment</span></h5>
<p>You start with the following equipment:</p>
<ul>
<li>(a) a light crossbow and 20 bolts or (b) any simple weapon</li>
<li>Leather armor and two daggers</li>
</ul>
<h3 id="toc4"><span>Strange Patron</span></h3>
<p>At 1st level, you strike a bargain with a strange being.</p>
<table class="wiki-content-table">
<tr><th>Patron</th><th>Source</th></tr>
<tr><td><a href="/hexer:gloom">Gloom</a></td><td>Test Book</td></tr>
<tr><td><a href="/hexer:the-spark">Spark</a></td><td>Other Book</td></tr>
<tr><th colspan="2">Unearthed Arcana</th></tr>
<tr><td><a href="/multisubclass:mist-ua">Mist</a></td><td><a href="https://example.com/ua.pdf">Unearthed Arcana 1 - Tests</a></td></tr>
</table>
<h3 id="toc5"><span>Hexing</span></h3>
<p>You can cast hexes.</p>
<h5 id="toc6"><span>Cantrips</span></h5>
<p>You know two cantrips.</p>
<h3 id="toc7"><span>Odd Gifts</span></h3>
<p>At 2nd level, you gain odd gifts.</p>
<h3 id="toc8"><span>Quiet Step (Optional)</span></h3>
<p>You move quietly.</p>
<h3 id="toc9"><span>Ability Score Improvement</span></h3>
<p>When you reach 4th level, you can increase one ability score by 2.</p>
<h3 id="toc10"><span>Late Trick</span></h3>
<p>Starting at 9th level, you learn a late trick.</p>
</div>
</div>
<div id="wad-dnd5e-floating-video" style="position: fixed;"></div>
<script>window['nitroAds'].createAd('x');</script>
<div class="page-tags"></div>
''';

const subclassHtml = '''
<div class="page-title page-header"><span>Hexer: Gloom</span></div>
<div id="page-content">
<p><strong><em>Your patron lives in the dark.</em></strong></p>
<div class="feature">
<p>Source: Test Book</p>
<h3 id="toc0"><span>Expanded Spell List</span></h3>
<p>The following spells are added to the hexer spell list for you.</p>
<table class="wiki-content-table">
<tr><th colspan="2">Gloom Expanded Spells</th></tr>
<tr><th>Spell Level</th><th>Spells</th></tr>
<tr><td>1st</td><td><a href="http://dnd5e.wikidot.com/spell:shield">Shield</a>, <a href="http://dnd5e.wikidot.com/spell:fog-cloud">Fog Cloud</a></td></tr>
<tr><td>2nd</td><td><a href="http://dnd5e.wikidot.com/spell:darkness">Darkness</a></td></tr>
</table>
<h3 id="toc1"><span>Gloom Touch</span></h3>
<p>Starting at 1st level, your touch chills.</p>
<ul><li>First benefit.</li><li>Second benefit.</li></ul>
<h3 id="toc2"><span>Deep Gloom</span></h3>
<p>At 6th level, the dark obeys you.</p>
</div>
</div>
<div id="wad-dnd5e-floating-video"></div>
<script>window['nitroAds'];</script>
''';

void main() {
  test('clase: dado de golpe, competencias, habilidades, equipo y multiclase', () {
    final c = parseClassPage(classHtml, 'hexer')!;
    expect(c.name, 'Hexer');
    expect(c.hitDie, 8);
    expect(c.saves, ['wis', 'cha']);
    expect(c.armor, 'Light armor');
    expect(c.weapons, 'Simple weapons');
    expect(c.tools, 'None');
    expect(c.skillCount, 2);
    expect(c.skillOptions, ['arcana', 'deception', 'sleight_of_hand', 'religion']);
    expect(c.equipment, [
      '(a) a light crossbow and 20 bolts or (b) any simple weapon',
      'Leather armor and two daggers',
    ]);
    expect(c.multiclass, contains('Charisma score of 13'));
  });

  test('clase: tabla por nivel con columnas agrupadas', () {
    final c = parseClassPage(classHtml, 'hexer')!;
    expect(c.columns, [
      'Proficiency Bonus',
      'Features',
      'Spell Slots per Spell Level: 1st',
      'Spell Slots per Spell Level: 2nd',
    ]);
    expect(c.table.keys, [1, 2, 3, 4, 5]);
    expect(c.number(5, 'Proficiency Bonus'), 3);
    expect(c.number(3, 'Spell Slots per Spell Level: 2nd'), 2);
    expect(c.number(1, 'Spell Slots per Spell Level: 2nd'), isNull); // "-"
    expect(c.featuresAt(1), ['Strange Patron', 'Hexing']);
    expect(c.featuresAt(5), isEmpty);
  });

  test('clase: rasgos con su nivel (de la tabla o del texto) y sin anuncios', () {
    final c = parseClassPage(classHtml, 'hexer')!;
    final lv = {for (final f in c.features) f.name: f.level};
    expect(lv, {
      'Strange Patron': 1,
      'Hexing': 1,
      'Odd Gifts': 2,
      'Quiet Step (Optional)': 3, // en la tabla va en cursiva y con "(Optional)"
      'Ability Score Improvement': 4,
      'Late Trick': 9, // no está en la tabla: sale del texto
    });
    final hexing = c.features.firstWhere((f) => f.name == 'Hexing');
    expect(hexing.text, contains('You know two cantrips.'));
    expect(c.features.last.text, 'Starting at 9th level, you learn a late trick.');
  });

  test('clase: subclases con libro, Unearthed Arcana marcado y nivel de elección', () {
    final c = parseClassPage(classHtml, 'hexer')!;
    expect(c.subclassTitle, 'Strange Patron');
    expect(c.subclassLevel, 1);
    expect([for (final s in c.subclasses) s.path], ['hexer:gloom', 'hexer:the-spark', 'multisubclass:mist-ua']);
    expect([for (final s in c.subclasses) s.ua], [false, false, true]);
    expect(c.subclasses[1].name, 'Spark');
    expect(c.subclasses[0].source, 'Test Book');
  });

  test('subclase: nombre, libro, lista ampliada y rasgos con nivel', () {
    final s = parseSubclassPage(subclassHtml, 'hexer:gloom')!;
    expect(s.name, 'Gloom');
    expect(s.source, 'Test Book');
    expect(s.expandedSpells, {
      1: ['Shield', 'Fog Cloud'],
      2: ['Darkness'],
    });
    expect([for (final f in s.features) '${f.name}@${f.level}'],
        ['Expanded Spell List@0', 'Gloom Touch@1', 'Deep Gloom@6']);
    expect(s.features[1].text, contains('• Second benefit.'));
    expect(s.features.last.text, isNot(contains('nitroAds')));
  });

  test('páginas que no son de clase o subclase: null', () {
    expect(parseClassPage('<div id="page-content"><p>Nada</p></div>', 'x'), isNull);
    expect(parseSubclassPage('<div id="page-content"><p>Nada</p></div>', 'x:y'), isNull);
  });

  test('JSON: ida y vuelta sin perder datos', () {
    final c = parseClassPage(classHtml, 'hexer')!;
    final c2 = WikiClass.fromJson(c.toJson());
    expect(c2.toJson(), c.toJson());
    expect(c2.number(3, 'Spell Slots per Spell Level: 2nd'), 2);
    final s = parseSubclassPage(subclassHtml, 'hexer:gloom')!;
    expect(WikiSubclass.fromJson(s.toJson()).toJson(), s.toJson());
  });

  test('descarga con caché: cada página se pide una sola vez', () async {
    final asked = <String>[];
    final wd = Wikidot.instance
      ..classPages = {}
      ..subclassPages = {}
      ..fetcher = (uri) async {
        asked.add(uri.path);
        return uri.path.contains(':') ? subclassHtml : classHtml;
      };
    final c = await wd.classPage('Hexer');
    await wd.classPage('hexer');
    final s = await wd.subclassPage(c.subclasses.first.path);
    await wd.subclassPage('hexer:gloom');
    expect(s.name, 'Gloom');
    expect(asked, ['/hexer', '/hexer:gloom']);

    wd.fetcher = (uri) async => '<div id="page-content"><p>Nada</p></div>';
    expect(() => wd.classPage('rogue'), throwsFormatException);
  });
}
