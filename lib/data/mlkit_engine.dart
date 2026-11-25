import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import 'translator.dart';

/// Motor de traducción con Google ML Kit, en el propio móvil (sin enviar textos fuera).
/// La primera vez descarga el modelo de español (~30 MB, también con datos móviles);
/// después funciona sin internet.
///
/// Las peticiones van de una en una (en cola): antes, varias a la vez podían bajar el
/// modelo en paralelo o usar el traductor a medio preparar, y unas salían y otras no.
/// Si una falla, se rehace el traductor y se intenta otra vez.
TranslateEngine mlKitEngine() {
  OnDeviceTranslator? translator;
  Future<void> queue = Future.value();

  Future<OnDeviceTranslator?> ready() async {
    if (translator != null) return translator;
    final models = OnDeviceTranslatorModelManager();
    final es = TranslateLanguage.spanish.bcpCode;
    if (!await models.isModelDownloaded(es)) {
      final ok = await models.downloadModel(es, isWifiRequired: false);
      if (!ok) return null;
    }
    return translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.spanish,
    );
  }

  Future<String?> once(String english) async {
    final t = await ready();
    if (t == null) return null;
    final out = await t.translateText(english);
    return out.trim().isEmpty ? null : out;
  }

  Future<String?> translate(String english) async {
    try {
      final out = await once(english);
      if (out != null) return out;
    } catch (_) {}
    // Segundo intento con un traductor nuevo.
    try {
      await translator?.close();
    } catch (_) {}
    translator = null;
    return once(english);
  }

  return (english) {
    final result = queue.then((_) => translate(english));
    queue = result.then((_) {}, onError: (_) {});
    return result;
  };
}
