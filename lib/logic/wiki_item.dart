import '../data/wikidot.dart';
import '../models/character.dart';
import 'rules.dart';

/// Datos que una sugerencia de wikidot propone para un objeto. Quien la usa solo
/// rellena los campos vacíos: lo que el usuario ya escribió no se toca.
class ItemSuggestion {
  ItemSuggestion({required this.kind, this.damage = '', this.attack = '', this.ac = '', this.description = ''});
  final String kind, damage, attack, ac, description;
}

/// Armas: daño = dado + modificador; ataque = modificador + competencia. A distancia usa DEX;
/// sutil (finesse) usa el mejor de FUE y DES del personaje; el resto, FUE.
/// Armaduras: CA como fórmula ("14 + DEX MAX 2"). Mágicos: solo tipo y sintonía.
ItemSuggestion suggestFrom(Character c, WikiItem w) {
  switch (w.kind) {
    case 'weapon':
      final dice = RegExp(r'^(\d+d\d+|\d+)').firstMatch(w.damage)?.group(1) ?? '';
      final finesse = w.props.toLowerCase().contains('finesse');
      final mod = w.ranged || (finesse && abilityMod(c, 'dex') > abilityMod(c, 'str')) ? 'DEX' : 'STR';
      final desc = [w.damage, w.props, w.extra].where((e) => e.isNotEmpty).join(' · ');
      return ItemSuggestion(
        kind: 'weapon',
        damage: dice.isEmpty ? '' : '$dice+$mod',
        attack: dice.isEmpty ? '' : '$mod + PROF',
        description: desc,
      );
    case 'armor':
      return ItemSuggestion(
        kind: 'armor',
        ac: armorFormulaFrom(w.ac) ?? '',
        description: [if (w.ac.isNotEmpty) 'AC ${w.ac}', w.extra].where((e) => e.isNotEmpty).join(' · '),
      );
    default:
      return ItemSuggestion(kind: 'magic', description: w.extra);
  }
}
