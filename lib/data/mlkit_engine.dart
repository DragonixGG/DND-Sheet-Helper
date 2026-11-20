import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import 'translator.dart';

/// Motor de traducción con Google ML Kit, en el propio móvil (sin enviar textos fuera).
/// La primera vez descarga el modelo de español (~30 MB, también con datos móviles);
/// después funciona sin internet.
TranslateEngine mlKitEngine() {
  OnDeviceTranslator? translator;
  var ready = false;
  return (english) async {
    if (!ready) {
      final models = OnDeviceTranslatorModelManager();
      final es = TranslateLanguage.spanish.bcpCode;
      if (!await models.isModelDownloaded(es)) {
        final ok = await models.downloadModel(es, isWifiRequired: false);
        if (!ok) return null;
      }
      translator = OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: TranslateLanguage.spanish,
      );
      ready = true;
    }
    final out = await translator!.translateText(english);
    return out.trim().isEmpty ? null : out;
  };
}
