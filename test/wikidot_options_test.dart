import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/data/wikidot.dart';
import 'package:hoja_dnd/data/wikidot_class.dart';

// HTML con la misma estructura que las páginas de opciones de dnd5e.wikidot.com, con texto inventado.
const optionsHtml = '''
<div id="page-content">
<div class="toc">Table of Contents</div>
<h2 id="toc0"><span><span style="font-size:70%;">Sharp Blast</span></span></h2>
<p>Source: Test Handbook<br />
<strong><em>Prerequisite:</em> <a href="/spell:spark-flick">spark flick</a> <em>cantrip</em></strong></p>
<p>When you cast <em>spark flick</em>, it hurts more.</p>
<h2 id="toc1"><span><span style="font-size:70%;">High Step</span></span></h2>
<p>Source: Test Handbook<br />
<strong><em>Prerequisite: 9th level, Pact of the Blade feature</em></strong></p>
<p>You can float.</p>
<ul><li>Even upside down.</li></ul>
<h2 id="toc2"><span><span style="font-size:70%;">Plain Trick</span></span></h2>
<p>You do a plain trick.</p>
<h1 id="toc3"><span>Unearthed Arcana</span></h1>
<h2 id="toc4"><span><span style="font-size:70%;">Odd Gift</span></span></h2>
<p>Source: Unearthed Arcana 1 - Tests</p>
<p>Something odd.</p>
</div>
<div id="wad-dnd5e-floating-video"></div>
''';

const frontHtml = '''
<div id="page-content">
<h1 id="toc70"><span>Feats</span></h1>
<p>• <a href="/feat:keen-eye">Keen Eye</a><br />
• <a href="/feat:strongarm">Strongarm</a><br />
• <a href="/feat:keen-eye">Keen Eye</a></p>
<h6><span>Unearthed Arcana</span></h6>
<p>• <a href="/feat:odd-luck-ua">Odd Luck</a></p>
<p><a href="/spell:spark-flick">Spark Flick</a></p>
</div>
''';

const featHtml = '''
<div class="page-title page-header"><span>Strongarm</span></div>
<div id="page-content">
<p>Souce: Test Handbook</p>
<p><em>Prerequisite: Strength 13 or higher</em></p>
<p>You are very strong. You gain the following benefits:</p>
<ul><li>Increase your Strength or Constitution score by 1, to a maximum of 20.</li></ul>
<ul><li>You can lift more.</li></ul>
</div>
''';

void main() {
  test('página de opciones: libro, requisitos leídos y Unearthed Arcana', () {
    final list = parseOptionPage(optionsHtml);
    expect([for (final o in list) o.name], ['Sharp Blast', 'High Step', 'Plain Trick', 'Odd Gift']);

    final blast = list[0];
    expect(blast.source, 'Test Handbook');
    expect(blast.prerequisite, 'spark flick cantrip');
    expect(blast.prereqSpell, 'spark flick');
    expect(blast.text, 'When you cast spark flick, it hurts more.');

    final step = list[1];
    expect(step.minLevel, 9);
    expect(step.prereqPact, 'Blade');
    expect(step.text, contains('• Even upside down.'));

    expect(list[2].prerequisite, isEmpty);
    expect(list[2].source, isEmpty);
    expect([for (final o in list) o.ua], [false, false, false, true]);
  });

  test('opciones en viñetas de un rasgo: libro entre paréntesis y viñetas internas', () {
    final f = WikiFeature(name: 'Fighting Style', text: '''
You adopt a style. Choose one of the following options.

• Archery (PHB). You gain a +2 bonus to attack rolls you make with ranged weapons.

• Far Reach. When you cast a spell with a range of 5 feet or greater, you can double the range.
• When you cast a spell that has a range of touch, you can make the range of the spell 30 feet.

• Odd Style (UA). Something odd.''');
    final list = optionsFromFeature(f);
    expect([for (final o in list) '${o.name}/${o.source}/${o.ua}'],
        ['Archery/PHB/false', 'Far Reach//false', 'Odd Style/UA/true']);
    expect(list[1].text, contains('range of touch')); // la viñeta larga va con la opción anterior
  });

  test('dotes: lista de la portada sin repetidas y página con requisito y aumento', () {
    final list = parseFeatList(frontHtml);
    expect([for (final o in list) o.path], ['feat:keen-eye', 'feat:strongarm', 'feat:odd-luck-ua']);
    expect([for (final o in list) o.ua], [false, false, true]);
    expect(list[0].name, 'Keen Eye');

    final f = parseFeatPage(featHtml, 'feat:strongarm')!;
    expect(f.name, 'Strongarm');
    expect(f.source, 'Test Handbook'); // "Souce:" con la errata de wikidot
    expect(f.prerequisite, 'Strength 13 or higher');
    expect(f.prereqAbility, {'str': 13});
    expect(f.abilityChoices, ['str', 'con']);
    expect(f.abilityAmount, 1);
    expect(f.text, startsWith('You are very strong.'));
    expect(parseFeatPage('<div id="page-content"><p>The page feat:x you want to access does not exist.</p></div>', 'feat:x'),
        isNull);
  });

  test('JSON de ida y vuelta y descarga con caché', () async {
    for (final o in [...parseOptionPage(optionsHtml), parseFeatPage(featHtml, 'feat:strongarm')!]) {
      expect(WikiOption.fromJson(o.toJson()).toJson(), o.toJson());
    }
    final asked = <String>[];
    final wd = Wikidot.instance
      ..optionPages = {}
      ..featList = []
      ..featPages = {}
      ..fetcher = (uri) async {
        asked.add(uri.path);
        if (uri.path == '/') return frontHtml;
        return uri.path.startsWith('/feat:') ? featHtml : optionsHtml;
      };
    await wd.optionPage(wikiOptionPages['invocations']!);
    await wd.optionPage('warlock:eldritch-invocations');
    await wd.refreshFeatList();
    await wd.featPage('Strongarm');
    await wd.featPage('feat:strongarm');
    expect(asked, ['/warlock:eldritch-invocations', '/', '/feat:strongarm']);
    expect(wd.featList.length, 3);
  });
}
