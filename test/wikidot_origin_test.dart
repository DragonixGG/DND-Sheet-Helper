import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/data/wikidot_class.dart';

// HTML con la misma estructura que las páginas de raza y trasfondo de dnd5e.wikidot.com, con texto inventado.
const raceHtml = '''
<div class="page-title page-header"><span>Glimmerkin</span></div>
<div id="page-content">
<div class="toc">Table of Contents</div>
<h1 id="toc0"><span>Test Handbook</span></h1>
<p><strong><em>Glimmerkin shine faintly.</em></strong></p>
<ul><li><strong>Ability Score Increase.</strong> Your Dexterity score increases by 2, and your Charisma score increases by 1.</li></ul>
<ul><li><strong>Size.</strong> Glimmerkin are short. Your size is Small.</li></ul>
<ul><li><strong>Speed.</strong> Your base walking speed is 25 feet.</li></ul>
<ul><li><strong>Glow Kind.</strong> Choose a glow from the table.</li></ul>
<table class="wiki-content-table">
<tr><th>Glow</th><th>Damage Type</th></tr>
<tr><td>Blue</td><td>Cold</td></tr>
<tr><td>Red</td><td>Fire</td></tr>
</table>
<ul><li><strong>Flash.</strong> You can flash once per rest.</li></ul>
<h2 id="toc1"><span>Deep Glimmerkin</span></h2>
<p><strong><em>They live underground.</em></strong></p>
<ul><li><strong>Ability Score Increase.</strong> Your Wisdom score increases by 1.</li></ul>
<ul><li><strong>Fleet.</strong> Your base walking speed increases to 30 feet.</li></ul>
<h1 id="toc2"><span>Other Guide</span></h1>
<h2 id="toc3"><span>Pale Glimmerkin</span></h2>
<ul><li><strong>Ability Score Increase.</strong> Your Intelligence score increases by 1.</li></ul>
<h1 id="toc4"><span>Unearthed Arcana</span></h1>
<ul><li><strong>Ability Score Increase.</strong> Increase one ability score by 2 and a different one by 1.</li></ul>
<ul><li><strong>Speed.</strong> Your walking speed is 30 feet.</li></ul>
</div>
<div id="wad-dnd5e-floating-video"></div>
<script>window['nitroAds'];</script>
''';

const backgroundHtml = '''
<div class="page-title page-header"><span>Background: Night Watch</span></div>
<div id="page-content">
<p><strong><em>You kept the city safe at night.</em></strong></p>
<p>Source: Test Book</p>
<p><strong>Skill Proficiencies:</strong> Choose two of Perception, Insight, or Sleight of Hand<br />
<strong>Tool Proficiencies:</strong> None<br />
<strong>Languages:</strong> One of your choice<br />
<strong>Equipment:</strong> A lantern, a set of <span class="hover">common clothes<span>Value:5sp Weight:3lbs</span></span>, and 10gp</p>
<h1 id="toc0"><span><span style="font-size:80%;">Features</span></span></h1>
<h2 id="toc1"><span><span style="font-size:80%;">Night Eyes</span></span></h2>
<p>You know every alley of your city.</p>
<h1 id="toc2"><span>Suggested Characteristics</span></h1>
<h2 id="toc3"><span>Personality Traits</span></h2>
<p>d8 | Trait</p>
<p><strong>Languages:</strong> otra línea que no es la del trasfondo</p>
</div>
''';

const fixedBackgroundHtml = '''
<div class="page-title page-header"><span>Background: Bell Ringer</span></div>
<div id="page-content">
<p><strong>Skill Proficiencies:</strong> Insight, Religion<br />
<strong>Tool Proficiencies:</strong> None</p>
</div>
''';

void main() {
  test('aumentos de atributos: fijos, todos y a elegir', () {
    expect(abilityIncreases('Your Strength score increases by 2, and your Charisma score increases by 1.'),
        {'str': 2, 'cha': 1});
    expect(abilityIncreases('Your ability scores each increase by 1.').length, 6);
    expect(abilityIncreases('Your Strength and Constitution scores each increase by 1.'), {'str': 1, 'con': 1});
    expect(
        abilityIncreases(
            'Your Wisdom score increases by 2, and one other Ability Score of your choice increases by 1.'),
        {'wis': 2});
    expect(abilityIncreases('Two different ability scores of your choice increase by 1.'), isEmpty);
  });

  test('raza: base de cada libro, subrazas y Unearthed Arcana', () {
    final r = parseRacePage(raceHtml, 'glimmerkin')!;
    expect(r.name, 'Glimmerkin');
    expect([for (final v in r.versions) '${v.book}/${v.subrace}'], [
      'Test Handbook/',
      'Test Handbook/Deep Glimmerkin',
      'Other Guide/Pale Glimmerkin',
      'Unearthed Arcana/',
    ]);
    final base = r.versions[0];
    expect(base.abilities, {'dex': 2, 'cha': 1});
    expect(base.size, 'Small');
    expect(base.speed, 25);
    expect([for (final t in base.traits) t.name], ['Ability Score Increase', 'Size', 'Speed', 'Glow Kind', 'Flash']);
    // La tabla va con su rasgo y la viñeta siguiente no se pega.
    final glow = base.traits.firstWhere((t) => t.name == 'Glow Kind').text;
    expect(glow, contains('Red | Fire'));
    expect(glow, isNot(contains('Flash')));

    final deep = r.versions[1];
    expect(deep.abilities, {'wis': 1});
    expect(deep.speed, 30); // "increases to 30 feet"
    expect(r.baseOf(deep), same(base));
    expect(r.baseOf(r.versions[2]), isNull); // libro sin base propia

    final ua = r.versions[3];
    expect(ua.ua, isTrue);
    expect(ua.abilities, isEmpty);
    expect(ua.abilityText, startsWith('Increase one ability score'));
    expect(ua.speed, 30);
    expect(ua.traits.last.text, isNot(contains('nitroAds')));
  });

  test('trasfondo a elegir: habilidades, idiomas, equipo sin cuadros emergentes y rasgos', () {
    final b = parseBackgroundPage(backgroundHtml, 'night-watch')!;
    expect(b.name, 'Night Watch');
    expect(b.source, 'Test Book');
    expect(b.skills, isEmpty);
    expect(b.skillCount, 2);
    expect(b.skillOptions, ['perception', 'insight', 'sleight_of_hand']);
    expect(b.tools, 'None');
    expect(b.languages, 'One of your choice');
    expect(b.equipment, 'A lantern, a set of common clothes, and 10gp');
    expect([for (final f in b.features) f.name], ['Night Eyes']);
    expect(b.features.first.text, 'You know every alley of your city.');
  });

  test('trasfondo con habilidades fijas; páginas que no son de raza o trasfondo: null', () {
    final b = parseBackgroundPage(fixedBackgroundHtml, 'bell-ringer')!;
    expect(b.skills, ['insight', 'religion']);
    expect(b.skillCount, 2);
    expect(b.skillOptions, isEmpty);
    expect(parseBackgroundPage('<div id="page-content"><p>Nada</p></div>', 'x'), isNull);
    expect(parseRacePage('<div id="page-content"><p>Nada</p></div>', 'x'), isNull);
  });

  test('JSON de ida y vuelta y descarga con caché', () async {
    final r = parseRacePage(raceHtml, 'glimmerkin')!;
    expect(WikiRace.fromJson(r.toJson()).toJson(), r.toJson());
    final b = parseBackgroundPage(backgroundHtml, 'night-watch')!;
    expect(WikiBackground.fromJson(b.toJson()).toJson(), b.toJson());

    final asked = <String>[];
    final wd = Wikidot.instance
      ..racePages = {}
      ..backgroundPages = {}
      ..fetcher = (uri) async {
        asked.add(uri.path);
        return uri.path.startsWith('/lineage:') ? raceHtml : backgroundHtml;
      };
    await wd.racePage('Glimmerkin');
    await wd.racePage('glimmerkin');
    await wd.backgroundPage('Night Watch');
    await wd.backgroundPage('night-watch');
    expect(asked, ['/lineage:glimmerkin', '/background:night-watch']);
  });
}
