import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoja_dnd/models/character.dart';
import 'package:hoja_dnd/state/app_state.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hoja_dnd_test');
    file = File('${dir.path}/dnd_sheet.json');
  });
  tearDown(() => dir.delete(recursive: true));

  Future<AppState> open() async {
    final st = AppState();
    await st.loadFile(file);
    return st;
  }

  Future<void> saveKhorath() async {
    final st = await open();
    st.addCharacter(Character.khorath());
    await st.saved;
  }

  Iterable<String> backups() =>
      dir.listSync().map((e) => e.path).where((p) => p.endsWith('.bak'));

  test('muchos cambios seguidos, con textos largos y cortos: el archivo siempre se lee', () async {
    final st = await open();
    st.addCharacter(Character.khorath());
    for (var round = 0; round < 40; round++) {
      for (var i = 0; i < 6; i++) {
        st.change('lore', '$round-$i ${'x' * (i.isEven ? 60000 : 20000)}');
        await Future<void>.delayed(Duration.zero); // deja avanzar la escritura en marcha
      }
      if (round.isEven) await st.saved;
      final j = jsonDecode(await file.readAsString()) as Map;
      expect(j['profiles'], hasLength(1));
    }
    await st.saved;
    final back = await open();
    expect(back.character.lore, st.character.lore); // queda el último cambio
    expect(backups(), isEmpty);
  });

  test('archivo con restos de otra escritura detrás: se recupera y se guarda una copia', () async {
    await saveKhorath();
    final good = await file.readAsString();
    // Una llave dentro de un texto no confunde al recuperar.
    final j = jsonDecode(good) as Map<String, dynamic>;
    (((j['profiles'] as List).first as Map)['character'] as Map)['notes'] = 'llave } y comilla " aquí';
    await file.writeAsString('${jsonEncode(j)}po": 3}]}');
    await File('${file.path}.prev').writeAsString('{}');

    final st = await open();
    expect(st.profiles, hasLength(1));
    expect(st.character.name, Character.khorath().name);
    expect(st.character.notes, 'llave } y comilla " aquí');
    expect(backups(), hasLength(1));
  });

  test('archivo cortado o vacío: se usa la copia de la última vez que se abrió bien', () async {
    await saveKhorath();
    await open(); // abre bien: deja la copia
    final good = await file.readAsString();
    for (final broken in [good.substring(0, good.length ~/ 2), '']) {
      await file.writeAsString(broken);
      final st = await open();
      expect(st.profiles, hasLength(1));
      expect(st.character.name, Character.khorath().name);
    }
  });

  test('sin guardado empieza vacía; ilegible y sin copia, conserva el archivo dañado', () async {
    expect((await open()).hasCharacter, isFalse);
    await file.writeAsString('{"profiles": [');
    expect((await open()).hasCharacter, isFalse);
    expect(await File(backups().single).readAsString(), '{"profiles": [');
  });

  test('un guardado antiguo se sigue migrando', () async {
    await file.writeAsString(jsonEncode({
      'dataVersion': 6,
      'profiles': [
        {'character': Character.khorath().toJson()..['creating'] = true},
      ],
    }));
    final st = await open();
    expect(st.character.creating, isFalse);
    await st.saved;
    expect((jsonDecode(await file.readAsString()) as Map)['dataVersion'], AppState.dataVersion);
  });
}
