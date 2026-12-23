---
name: compilar
description: Compilar, probar y enviar el APK de la hoja de personaje D&D (build.ps1, unidad subst, SDK de Android, firma, plugins, envío en .zip). Úsala antes de ejecutar flutter o de generar o enviar un APK.
---

# Cómo compilar
- SDK de Android mínimo (sin Android Studio) en `%LOCALAPPDATA%\Android\Sdk`: cmdline-tools, platform-tools, platforms;android-36, build-tools;36.0.0, ndk;28.2.13676358, CMake 3.22.1 (este último lo bajó Gradle). Instalar paquetes con `cmdline-tools\latest\bin\android.exe sdk install '<paquete>'` (sdkmanager.bat parte los nombres por el `;`).
- **Compilar con `.\build.ps1`** (desde la carpeta del proyecto): monta `P:`, calcula la versión desde Git (`mayor.menor` de `pubspec.yaml` + número de commits, ej. `0.2.6`; `-mod` en el código si hay cambios sin commit), compila arm64 y copia el APK a `dist\dnd-sheet-helper-<versión>-<commit>.apk`. `-Universal` para todas las arquitecturas. Hacer el commit **antes** de compilar para que la versión sea limpia. La versión y el commit llegan a la app por `--dart-define` (`APP_VERSION`, `GIT_SHA`) y se ven en Ajustes. Cambiar `mayor.menor` en `pubspec.yaml` al pasar de fase.
- La ruta tiene "ó" (Programación): el compilador de Dart falla. Por eso se compila desde una unidad `subst` sin acentos (lo hace `build.ps1`; a mano, para tests o analyze):
```
subst P: "C:\Users\Usuario\Documents\Programación\opencode proyects"
cd "P:\proyect 2"; flutter test
subst P: /D
```
- `android/gradle.properties` lleva `android.overridePathCheck=true` y `kotlin.incremental=false` por lo mismo.
- APK firmado con clave de depuración (`~/.android/debug.keystore`; decisión del usuario: se queda así, también para los amigos; si se pierde esa clave, las actualizaciones no se instalan encima). Enviar el de `dist\` (arm64). Desde el traductor de Google pesa ~34 MB (`libtranslate_jni.so` va sin comprimir) y supera el límite de 30 MB: **se envía dentro de un .zip** (~16 MB), por decisión del usuario.
- Plugins: flutter_foreground_task 11.0.3 (descarga en lote en segundo plano: `data/foreground_keeper.dart`, servicio `dataSync` con `stopWithTask`, permisos `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_DATA_SYNC`, `POST_NOTIFICATIONS`, `WAKE_LOCK` en el manifiesto), google_mlkit_translation 1.0.3 (`OnDeviceTranslator`, `OnDeviceTranslatorModelManager().downloadModel('es', isWifiRequired: false)`), file_picker 13 (`FilePicker.pickFiles()` devuelve lista) y share_plus 13 (`SharePlus.instance.share(ShareParams(...))`). Sin paquete http: `dart:io` `HttpClient`. `AndroidManifest.xml` lleva el permiso `INTERNET` (wikidot).
- `flutter analyze`: se esperan solo avisos por `material.dart` deprecado.
