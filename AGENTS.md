# AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)

Archivo maestro del proyecto. Lo lee la skill `/estado`. Mantén la sección "Estado" corta y actualizada en cada avance.

## Reglas de trabajo (obligatorias)

### Alcance
- Haz solo lo que se pide. No refactorices, renombres, reorganices ni "mejores" código que no esté relacionado con la petición.
- Si la petición es ambigua o hay más de una forma razonable de hacerla, pregunta antes de escribir código. Si es clara, hazla directamente.
- Si ves un problema fuera del alcance (bug, aviso, código raro), avísame al final en una línea. No lo arregles por tu cuenta.
- No añadas funciones, pantallas, ajustes ni dependencias nuevas que no haya pedido. Antes de tocar `pubspec.yaml`, pregúntame.
- No implementes fases futuras (2 a 5) por adelantado. Trabaja solo en la fase o tarea que te indico.

### Archivos y carpetas
- No edites nunca a mano: `build/`, `.dart_tool/`, `.idea/`, `graphify-out/`, `android/.gradle/`, `pubspec.lock`.
- No borres ni muevas archivos sin pedírmelo. Si hace falta, dime cuáles y por qué.
- No toques `android/gradle.properties` ni la configuración de firma sin avisarme.
- No hagas commits, push ni cambios en git salvo que lo pida explícitamente.

### Datos y reglas del juego
- Todo se puede escribir a mano: nunca añadas validación que impida un valor. El DM inventa cosas.
- Todo valor calculado debe tener un campo de sobrescritura manual. No recalcules ni "corrijas" valores que puse a mano (por ejemplo, modificadores manuales de atributos).
- No cambies valores de datos de mi personaje, ni las notas, ni textos que escribí, salvo que lo pida.
- Si cambias el modelo de datos (`Character`, `Spell`, etc.), añade una migración en `AppState.migrate` y un test. Nunca rompas los guardados existentes.
- Edición de reglas: la app usa contenido 2014 por ahora. No mezcles contenido 2014 y 2024 sin preguntarme.
- Contenido: solo SRD (CC-BY-4.0) empaquetado. No copies ni incluyas texto con copyright dentro de la app.

### Idiomas
- Todo texto visible va por `L.t` / `L.d` en `i18n/l10n.dart`, en inglés y español. Nunca texto fijo en la interfaz.
- Textos en español neutro. Mantén los nombres de reglas y hechizos como ya están en el proyecto.

### Calidad
- Antes de dar algo por terminado: `flutter analyze` sin errores nuevos y `flutter test` en verde. Si falla algo, dímelo; no lo ocultes ni borres el test.
- No marques nada como "funciona" si no lo probaste. Distingue entre "compila", "pasan los tests" y "probado en el móvil" (esto último solo lo confirmo yo).
- Si no puedes verificar algo (por ejemplo, la animación en el móvil), dilo claramente.
- Cambios pequeños y enfocados. Si una tarea es grande, propón un plan corto y espera mi visto bueno.

### Compilar y enviar
- La ruta tiene "ó": compila siempre desde la unidad `subst` sin acentos (ver "Cómo compilar").
- No envíes el APK salvo en actualizaciones grandes o funciones que quiera probar, o si lo pido.
- Usa `--split-per-abi` y envía solo `app-arm64-v8a-release.apk`.

### Documentación y seguimiento
- Actualiza `AGENTS.md` y Graphify solo cuando yo lo pida.
- Al terminar, resume en pocas líneas: qué cambiaste, qué archivos tocaste y qué queda pendiente. Sin relatos largos.

### Comunicación
- Si te equivocas o algo falla, dilo directamente y propón la corrección.
- No asumas lo que quiero. Si dudas entre dos opciones, pregunta con las opciones concretas.

## Estado
- **Fase actual:** Fase 3 en curso: bloque 1 (varios personajes) hecho; antes de seguir se hizo la traducción de hechizos al español. `flutter analyze`: sin errores (solo avisos por `material.dart` deprecado en Flutter 3.50). 54 tests pasan.
- **Versión:** la de este commit (ver Ajustes), enviada en .zip al usuario, pendiente de que la pruebe. `pubspec.yaml` sigue en 0.2 (pasar a 0.3 por la Fase 3 si el usuario lo aprueba).
- **Entorno:** Flutter 3.50.0 en `C:\src\flutter` (no está en el PATH: `$env:Path = "C:\src\flutter\bin;" + $env:Path`). Git 2.56 en `C:\Program Files\Git\cmd` (en terminales viejas añadirlo al PATH igual). SDK de Android mínimo instalado (ver "Cómo compilar").
- **Git y GitHub:** repositorio privado https://github.com/DragonixGG/DND-page-helper, rama `main` (remoto `origin`). Commits y push solo cuando el usuario lo pide ("guarda todo" = AGENTS.md + Graphify + commit + push); la sesión de GitHub está guardada (Git Credential Manager). Los commits salen como `Usuario <usuario@localhost>` (falta el correo noreply del usuario). Mensajes de commit con comillas o acentos: usar `git commit -F archivo` (PowerShell 5.1 rompe los argumentos).
- **Hecho:** modelo, reglas, dados, i18n EN/ES/mixto, guardado JSON local con migraciones (v6), varios personajes, historial con razón y deshacer, pantallas (Hoja con libreta de lore, Combate, Hechizos, Equipo, Dados, Historial, Ajustes con versión), exportar/importar, skill `/estado`, Graphify local, `build.ps1`.
- **Interacción:** Hoja y Combate solo editan al tocar (sin tiradas). **Todas las tiradas están en la pestaña Dados**: ventaja/desventaja global, tiradas rápidas (iniciativa, atributos, salvaciones, habilidades), ataque y daño de cada arma, hechizos preparados, dados libres (d4..d100 dibujados, cantidad, modificador, fórmula) e historial de tiradas. El resultado sale en una ventana con un dado dibujado que cae, rebota y gira en 3D (halo con 20/1 natural; se desactiva en Ajustes). Se dibujan **todos** los dados de la tirada (6d4 = seis d4, más pequeños cuantos más hay; con ventaja solo el d20 que cuenta) con `DiceTray`. Varias tiradas a la vez (`showRolls`) ruedan juntas y muestran el total.
- **Libreta (Hoja):** campo `lore` de texto libre, se guarda solo y no entra en el historial.
- **Armas:** ataque `FUE + COMP` (+9), daño dado + FUE (`1d6+STR`); el Palito hace 20 con 20 natural. Botón "Añadir arma" en Combate (por defecto `STR + PROF`). Migración de datos v1→v2 (en `AppState.migrate`) corrige las guardadas con `CAR + COMP`.
- **Equipo:** lista simple sin interruptores; todo lo anotado se considera equipado y todas las armas salen en Ataques. Notas sin cambios (no tocar).
- **Hechizos (pestaña Hechizos):** característica de lanzamiento (CAR), ataque = competencia + CAR (+4) y CD = 8 + competencia + CAR (12), ambos con valor manual. Espacios por nivel como círculos (tocar gasta/recupera, "Descanso largo"); Khorath: 2 de nivel 3 (pacto). Dos vistas (Ajustes guarda la elegida):
  - **Cartas** (la que quiere el usuario): huecos con forma de carta para trucos (3) y preparados (6, conocidos del Brujo 5), editables (0 = sin límite); grimorio deslizable debajo. Pulsación larga y arrastrar a un hueco = preparar, soltar sobre otra = intercambiar, devolver al grimorio = quitar. La página se desplaza sola al arrastrar al borde. Tocar un hueco vacío = elegir de lista.
  - **Lista:** Trucos / Preparados / Libro con interruptor.
  - Carta grande con el formato del PDF (abajo) desde cualquier hechizo, también desde Dados.
- **Personajes (Fase 3, bloque 1):** la app guarda una lista de personajes (`Profile`: personaje + historial + tiradas). Instalación nueva = pantalla de bienvenida vacía (Hoja en blanco / Importar archivo / Pegar texto); Khorath no viene de serie. Selector tocando el nombre arriba o el icono de personas: cambiar, crear, borrar (con confirmación). Importar añade un personaje nuevo. Si el guardado no se puede leer, se copia a `dnd_sheet.json.bak`.
- **Traducción de hechizos:** el texto en inglés nunca se sustituye; **la lógica (espacio superior, escalado, salvaciones, daño) siempre lee el inglés** y la traducción solo se muestra. Prioridad: manual (sección "Traducción al español" al editar el hechizo) > fábrica (`assets/spells_srd_es.json`, los 319 del SRD, traducidos por agentes con una guía de términos oficiales; también para hechizos de wikidot que estén en el SRD, buscados por nombre) > automática (Google ML Kit en el móvil, solo wikidot/propios, se traduce al abrir y se guarda en `translations_cache.json`; la carta lo indica). Campos cortos por reglas (`spell_es.dart`: "1 action" → "1 acción", duración, alcance) y distancias en metros (5 pies = 1,5 m; 1 milla = 1,5 km). Español: nombre traducido con el inglés debajo; Mixto: nombre en inglés y lo demás en español. Notas de nivel: casos conocidos con frases de la app (daño, objetivos, proyectiles), trucos del SRD desde el texto de fábrica ("nivel 5"), el resto con Google.
- **Catálogo:** SRD 5.1 empaquetado (319, `assets/spells_srd.json`) + **dnd5e.wikidot.com** (fuente del grupo, 2014): el móvil descarga la lista (574 hechizos), las listas por clase y cada página al abrirla, con caché local `wikidot_cache.json`; también importa por nombre o enlace. Nada de wikidot se empaqueta (copyright). Hechizos propios con formulario; editar uno del catálogo guarda una copia en la hoja.
- **Hechizos en Dados:** todos los preparados, cada uno con botón "Ataque" (d20 + ataque de hechizo): relleno si el texto pide "spell attack", con borde en los demás. **Espacio superior automático** (`upcastSpell`): se lanza con el espacio más bajo de la hoja que sirva (Khorath: 3; si hay varios niveles, se elige con botones) y el daño se escala leyendo "At Higher Levels" de cualquier hechizo (dados por nivel, cada dos niveles, más rayos/dardos; lo demás como nota). Cloud of Daggers con espacio 3 = 6d4. Si un hechizo usa otra redacción, se añade la frase a la función, no se corrige el hechizo. Los trucos escalan con el nivel (5/11/17): más dados (Fire Bolt 2d10) o más rayos (Eldritch Blast: un botón tira los 2 ataques y los 2 daños juntos). Nota en cursiva con lo que gana el truco a ese nivel (del texto "At Higher Levels"). Hechizos de salvación: etiqueta "SAB salvación · CD 12" (la tira el objetivo); daño alternativo leído del texto (Toll the Dead 2d12 "si está herido").
- **Reglas de trabajo del usuario:** ver "Reglas de trabajo (obligatorias)" arriba.
- **Siguiente:** pruebas del usuario (varios personajes y traducción); luego Fase 3 bloque 2: lector de wikidot para clases, subclases, especies y trasfondos (mismo lector + caché).
- **Pendientes:** Fase 3 bloques 2-4 (lector de wikidot para clases/especies/trasfondos, creador paso a paso con equipo inicial, multiclase y hechizos, aplicar el nivel), fases 4 y 5; revisar nombres oficiales en español de algunos hechizos del SRD (Blink, Blur, Sending, Weird, Vicious Mockery...); al editar un hechizo se pierde su `source` (fallo anterior, sin tocar); botón opcional para tirar la salvación del objetivo (no confirmado); daño alternativo de hechizos con dos daños distintos (Ice Knife: el dato `damage` de wikidot es el primer dado del texto); color del dracónido, pacto y recursos (se editan en la app); migrar de `material.dart` a `material_ui` (opcional).

## Graphify (local)
Grafo en `graphify-out/` (no editar a mano). Actualizar tras cambios de código: `python -m graphify update .` (solo AST, sin LLM). El servidor MCP de la nube no tiene repositorios: usar el grafo local.

## Estructura del código (lib/)
- `models/character.dart`: Character (incl. `lore`, `castAbility`, `slots`/`slotsUsed`, `cantripSlots`/`preparedSlots`, `spells`), Item, Trait, ChangeEntry (JSON y get/set por id de campo).
- `models/spell.dart`: Spell (claves JSON cortas: n, l, s, t, r, c, m, d, k, rt, x, h, cl, dm, src), SpellEntry (id + preparado + hechizo propio/importado completo), SpellCatalog (SRD), `SpellEs` (traducción: n, x, h, m, t, r, d + origen `TrOrigin` manual/srd/auto; va en el hechizo como 'es'), `SpellCatalogEs` (traducciones de fábrica, `of(spell)` por id o nombre).
- `data/translator.dart`: `AutoTranslator` (caché `translations_cache.json`, `request`, `cached`, motor inyectable). `data/mlkit_engine.dart`: motor Google ML Kit (descarga el modelo de español la primera vez).
- `i18n/spell_es.dart`: reglas de campos cortos (`castTimeEs`, `rangeEs`, `durationEs`, `componentsEs`) y metros (`feetToMeters`, `metersInEnglish`). `i18n/spell_view.dart`: `spellView` (textos a mostrar según idioma y prioridad), `spellTranslation`, `spellName`, `noteText`.
- `data/wikidot.dart`: lector de dnd5e.wikidot.com (`parseSpellList`, `parseSpellPage`, `htmlToText`) y `Wikidot` (descarga con `HttpClient`, caché local, `slugFrom`). Ids importados: `wd:<slug>`.
- `logic/rules.dart`: cálculos (modificadores, CA, salvaciones, habilidades, fórmulas STR/DEX/PROF), magia (`spellAttackBonus`, `spellSaveDc`, `warlockPactSlots`, `warlockKnown`, `cantripTier`, `scaledDamage`, `isBeamSpell`, `beamCount`, `isAttackSpell`, `spellSaveAbility`, `altDamage`, `cantripLevelNote`, espacio superior: `castSlotOptions`, `defaultCastSlot`, `upcastSpell` → `Upcast`, `upcastFormula`). `logic/dice.dart`: tirador; `RollResult` guarda `dieSides`/`dieValue` (primer dado) y `diceSides`/`diceValues` (todos los dados, para dibujarlos).
- `state/app_state.dart`: AppState (ChangeNotifier), AppScope, Settings (incl. `spellCards`), guardado en `dnd_sheet.json`, lista de personajes `profiles` (`Profile`, `switchTo`, `addCharacter`, `deleteCharacter`, `loadSaved`, `toSaveJson`), migraciones (`dataVersion` 6: v5 lista de personajes, v6 traducción por hechizo), historial, tiradas, hechizos (`toggleSlot`, `restoreSlots`, `addSpell`, `setPrepared`, `swapPrepared`, `preparedOf`, `grimoire`). Los cambios de magia y la libreta no van al historial.
- `i18n/l10n.dart`: textos EN/ES; `L.t` = títulos, `L.d` = descripciones (mixto: títulos EN, texto ES).
- `ui/`: `characters` (`WelcomePage`, `showCharacterPicker`), `home_page` (sin personajes → bienvenida; 6 pestañas: Hoja, Combate, Hechizos, Equipo, Dados, Historial), `sheet_tab` (+ libreta), `combat_tab`, `spells_tab`, `spell_board` (vista de cartas, `SpellMiniCard`, `openSpellEntry`), `spell_card` (carta grande, `showSpellDialog`, `schoolColor`), `spell_catalog_page`, `spell_form_page`, `gear_tab` + `item_edit_page`, `dice_tab` (todas las tiradas), `history_tab`, `settings_page` (versión), `widgets.dart` (`editFields`, `askReason`, `showRoll`, `showRolls`, `DiceTray`), `die_widget.dart` (dados dibujados `DieShape`/`DieButton` y animación `RollingDie`).
- Tests (`test/`): `rules_test`, `migration_test`, `die_widget_test`, `lore_test`, `spells_test` (catálogo, magia, escalado, salvaciones), `wikidot_test` (lector con HTML inventado, caché, arrastrar cartas), `spell_board_test` (desplazamiento al arrastrar, tirada múltiple), `upcast_test` (espacio superior), `dice_tray_test` (todos los dados), `characters_test` (bienvenida y selector), `translation_test` (reglas, prioridad, traductor falso, v6), `srd_es_test` (archivo real: los 319 traducidos con sus dados).

## Cómo compilar
- SDK de Android mínimo (sin Android Studio) en `%LOCALAPPDATA%\Android\Sdk`: cmdline-tools, platform-tools, platforms;android-36, build-tools;36.0.0, ndk;28.2.13676358, CMake 3.22.1 (este último lo bajó Gradle). Instalar paquetes con `cmdline-tools\latest\bin\android.exe sdk install '<paquete>'` (sdkmanager.bat parte los nombres por el `;`).
- **Compilar con `.\build.ps1`** (desde la carpeta del proyecto): monta `P:`, calcula la versión desde Git (`mayor.menor` de `pubspec.yaml` + número de commits, ej. `0.2.6`; `-mod` en el código si hay cambios sin commit), compila arm64 y copia el APK a `dist\hoja-dnd-<versión>-<commit>.apk`. `-Universal` para todas las arquitecturas. Hacer el commit **antes** de compilar para que la versión sea limpia. La versión y el commit llegan a la app por `--dart-define` (`APP_VERSION`, `GIT_SHA`) y se ven en Ajustes. Cambiar `mayor.menor` en `pubspec.yaml` al pasar de fase.
- La ruta tiene "ó" (Programación): el compilador de Dart falla. Por eso se compila desde una unidad `subst` sin acentos (lo hace `build.ps1`; a mano, para tests o analyze):
```
subst P: "C:\Users\Usuario\Documents\Programación\opencode proyects"
cd "P:\proyect 2"; flutter test
subst P: /D
```
- `android/gradle.properties` lleva `android.overridePathCheck=true` y `kotlin.incremental=false` por lo mismo.
- APK firmado con clave de depuración (vale para uso personal). Enviar el de `dist\` (arm64). Desde el traductor de Google pesa ~34 MB (`libtranslate_jni.so` va sin comprimir) y supera el límite de 30 MB: **se envía dentro de un .zip** (~16 MB), por decisión del usuario.
- Plugins: google_mlkit_translation 1.0.3 (`OnDeviceTranslator`, `OnDeviceTranslatorModelManager().downloadModel('es', isWifiRequired: false)`), file_picker 13 (`FilePicker.pickFiles()` devuelve lista) y share_plus 13 (`SharePlus.instance.share(ShareParams(...))`). Sin paquete http: `dart:io` `HttpClient`. `AndroidManifest.xml` lleva el permiso `INTERNET` (wikidot).
- Tests: `flutter test` (54 pasan). `flutter analyze`: solo avisos por `material.dart` deprecado.
- Enviar APK al usuario solo en actualizaciones grandes o funciones a probar.

## Registro de desarrollo
- 2026-11-18: plan creado y decisiones tomadas; Destreza y Sabiduría confirmadas en +0 manual, iniciativa +0 confirmada; añadido tirador de dados; PLAN.md sustituido por AGENTS.md.
- 2026-11-19: Flutter no estaba instalado; se descarga el SDK oficial a C:\src\flutter. Escrita la Fase 1 completa a mano. Instalado SDK de Android mínimo; plugins actualizados (file_picker 13, share_plus 13); APK release compilado vía `subst`. El usuario instaló y confirmó que funciona.
- 2026-11-19: modo edición con iconos 🎲/✏️ (luego eliminado); armas a `FUE + COMP` y daño + FUE con migración v1→v2; Equipo como lista simple sin interruptores; botón "Añadir arma"; todas las tiradas movidas a la pestaña Dados (Hoja y Combate solo editan); dados dibujados (arregla el texto "d20" partido en "D2"/"0") y animación de tirada con interruptor en Ajustes; 17 tests.
- 2026-11-20: libreta de lore en la Hoja; dados con caras, brillo y animación 3D con rebotes. Fase 2: pestaña Hechizos, catálogo SRD (319), espacios, preparar, cartas (datos v3). Instalado Git; primer commit.
- 2026-11-20: importación de dnd5e.wikidot.com (574 hechizos, caché local, permiso INTERNET) y vista de cartas arrastrables con grimorio (datos v4); desplazamiento automático al arrastrar. El usuario lo probó: funciona bien.
- 2026-11-20: Dados: trucos escalados al nivel (Eldritch Blast 2 rayos con un solo botón y tirada múltiple, Fire Bolt 2d10), carta del hechizo desde Dados, nota de lo que gana el truco a ese nivel, salvación con CD y daño alternativo (Toll the Dead). Repositorio en GitHub; `build.ps1` con versión desde Git (0.2.6 en Ajustes); 35 tests.
- 2026-11-20: espacio superior automático leído de "At Higher Levels" (`upcastSpell`; Cloud of Daggers 6d4 con espacio 3), ataque d20 en todos los hechizos preparados, animación con todos los dados (`DiceTray`). APK 0.2.10. Reglas de trabajo obligatorias añadidas a AGENTS.md; commits y push solo cuando el usuario lo pide. 41 tests. Fase 2 cerrada.
- 2026-11-20: Fase 3 bloque 1: varios personajes (datos v5), instalación nueva vacía con bienvenida, selector. Traducción de hechizos (datos v6): reglas de campos cortos y metros, traducciones de fábrica de los 319 del SRD (8 agentes en paralelo, revisadas con script y tests), Google ML Kit para wikidot/propios con caché, edición manual; la lógica siempre en inglés. Frase de ayuda del idioma según la opción elegida. APK enviado en .zip. 54 tests.

## Decisiones tomadas
- **Plataforma:** Flutter, solo Android por ahora.
- **Contenido:** SRD 5.1 y 5.2 de serie (licencia CC-BY-4.0) + importar datos propios por archivo JSON. No se empaqueta contenido con copyright.
- **Fuente 2014 del grupo:** dnd5e.wikidot.com. La app lo lee en el móvil a petición del usuario y lo guarda en caché local (hechizos ya; clases, especies, trasfondos, etc. en la Fase 3). Nunca se empaqueta ni se sube al repositorio.
- **Versiones y respaldo:** Git + GitHub (repositorio privado). Versión del APK automática desde Git (`build.ps1`).
- **Compartir:** exportar/importar personaje como archivo. Sin servidor.
- **Edición inicial:** 2014 (5e). El modelo de datos es neutro para añadir 2024 después.
- **Idiomas:** inglés, español y mixto (título en inglés, descripción en español).
- **Traducción:** el SRD viene traducido de fábrica (IA, archivo de datos editable, se corrige con el tiempo); wikidot y propios con Google ML Kit en el móvil; la corrección manual gana. La lógica de reglas usa siempre el texto en inglés.
- **Historial:** solo cambios importantes (nivel, atributos, objetos, estados, rasgos). PV y recursos de uso corriente quedan fuera; hay un interruptor en Ajustes ("Registrar cambios de PV"). Equipar/desequipar y la inspiración no se registran.
- **Principio rector:** todo se puede escribir a mano; el catálogo es opcional. Sin validación de reglas (el DM inventa cosas). Todo valor calculado tiene un campo de sobrescritura manual.
- **Seguimiento:** Graphify para el registro del código; `/estado` para un resumen corto.

## Fases
### Fase 1: hoja viva con historial
1. Proyecto Flutter y estructura (datos, dominio, interfaz).
2. Modelo de personaje y base de datos local (SQLite/drift o Isar).
3. Pantallas: resumen, atributos y salvaciones, habilidades, combate (CA, PV, iniciativa), ataques, inventario, rasgos y notas.
4. Editor con diálogo de "razón del cambio" y pantalla de historial con deshacer.
5. Idiomas EN / ES / mixto.
6. Exportar e importar personaje.
7. Dados (ver abajo).

### Fase 2: hechizos (hecha)
Catálogo por clase (SRD + wikidot), espacios visuales, preparar arrastrando cartas a huecos tipo videojuego, cartas de hechizo (formato abajo), tiradas de hechizos escaladas al nivel. Detalle en "Estado".

### Fase 3: creador de personajes paso a paso (2014)
### Fase 4: edición 2024, alternancia con un botón e importación entre ediciones (asistente de conversión que marca lo que requiere decisión manual)
### Fase 5: mejoras de compartir (opcional)

## Tirador de dados (Fase 1)
- Dados d4, d6, d8, d10, d12, d20, d100; varios dados y modificador (ej. `2d6+3`). Las fórmulas aceptan STR, DEX... CHA y PROF (ej. `1d10+CHA`).
- Ventaja y desventaja en d20.
- Todo se tira desde la pestaña Dados: salvaciones, habilidades, atributos, iniciativa y ataque/daño de cada arma con su modificador. Hoja y Combate no tiran.
- Los dados libres son dados dibujados; la tirada se anima (dado que gira y rebota) y se puede desactivar.
- Fórmulas personalizadas por objeto (ej. Palito: `1d2`).
- Detección de 20 y 1 naturales; regla especial anotada en el arma (Palito: con 20 natural hace 20 de daño).
- Historial de tiradas, separado del historial de cambios, con opción de borrarlo.
- Animación y vibración opcionales (Ajustes).

## Formato de carta de hechizo (de Tarjetas_de_hechizos.pdf)
- Carta vertical, fondo crema, borde grueso de color por escuela.
- Cabecera: nombre en inglés en mayúsculas (serif) + círculo con el nivel 0-9.
- Subtítulo: "TRUCO DE EVOCACIÓN" o "ABJURACIÓN · NIVEL 1".
- Cuadrícula 2x2: Tiempo de lanzamiento, Alcance, Componentes, Duración.
- Descripción + recuadro beige "A niveles superiores.".
- Pie: clases (subclase entre paréntesis) y libro de origen en cursiva.
- Colores: Evocación rojo, Abjuración azul, Ilusión morado, Encantamiento magenta, Conjuración ámbar, Nigromancia verde; Adivinación turquesa y Transmutación marrón (elegidos por Claude, el usuario puede cambiarlos).
- Pie: si no hay libro de origen y es del SRD, pone "SRD 5.1".

## Personaje de prueba: Khorath
- Brujo (Warlock) nivel 5, Hexblade, Pacto de la Hoja, Dracónido, Haunted One. Bonificador de competencia +3. PV máx. 30.
- Atributos (valor / modificador): FUE 18 / **+6 manual** (bonificador de objeto del DM), DES 14 / **+0 manual**, CON 17 / +3, INT 18 / +4, SAB 14 / **+0 manual**, CAR 13 / +1. **Destreza y Sabiduría siempre en +0: no recalcular con la regla normal.**
- Salvaciones con competencia: Sabiduría, Carisma. Habilidades con competencia: Arcanos, Engaño, Sigilo, Supervivencia. Sin pericias.
- CA: armadura de placas **16 + mod. de Fuerza = 22** (regla de la casa). Velocidad 30. **Iniciativa +0.**
- Armas: 2 espadas cortas (1d6 + FUE), Palito (1d2 + FUE; con 20 natural hace 20 de daño). Ataque FUE + COMP = +9.
- Equipo: armadura de placas, 2 espadas cortas, Palito. Bolsa de monedas eliminada. Hechizos ignorados por ahora (Fase 2).
- Valores esperados: salvación Sab +3 y Car +4, Arcanos +7, Engaño +4, Sigilo +3, Supervivencia +3.
