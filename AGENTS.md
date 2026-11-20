# AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)

Archivo maestro del proyecto. Lo lee la skill `/estado`. Mantén la sección "Estado" corta y actualizada en cada avance.

## Estado
- **Fase actual:** Fase 2 (hechizos) hecha y probada por el usuario ("funciona bastante bien"); se pule según sus pruebas. `flutter analyze`: sin errores (solo avisos por `material.dart` deprecado en Flutter 3.50). 35 tests pasan.
- **Versión:** 0.2.6 (commit `49a81aa`), última enviada al usuario.
- **Entorno:** Flutter 3.50.0 en `C:\src\flutter` (no está en el PATH: `$env:Path = "C:\src\flutter\bin;" + $env:Path`). Git 2.56 en `C:\Program Files\Git\cmd` (en terminales viejas añadirlo al PATH igual). SDK de Android mínimo instalado (ver "Cómo compilar").
- **Git y GitHub:** repositorio privado https://github.com/DragonixGG/DND-page-helper, rama `main` (remoto `origin`). Un commit por bloque de trabajo y `git push` después; la sesión de GitHub está guardada (Git Credential Manager). Los commits salen como `Usuario <usuario@localhost>` (falta el correo noreply del usuario). Mensajes de commit con comillas o acentos: usar `git commit -F archivo` (PowerShell 5.1 rompe los argumentos).
- **Hecho:** modelo, reglas, dados, i18n EN/ES/mixto, guardado JSON local con migraciones (v4), historial con razón y deshacer, pantallas (Hoja con libreta de lore, Combate, Hechizos, Equipo, Dados, Historial, Ajustes con versión), exportar/importar, skill `/estado`, Graphify local, `build.ps1`.
- **Interacción:** Hoja y Combate solo editan al tocar (sin tiradas). **Todas las tiradas están en la pestaña Dados**: ventaja/desventaja global, tiradas rápidas (iniciativa, atributos, salvaciones, habilidades), ataque y daño de cada arma, hechizos preparados, dados libres (d4..d100 dibujados, cantidad, modificador, fórmula) e historial de tiradas. El resultado sale en una ventana con un dado dibujado que cae, rebota y gira en 3D (halo con 20/1 natural; se desactiva en Ajustes). Varias tiradas a la vez (`showRolls`) ruedan juntas y muestran el total.
- **Libreta (Hoja):** campo `lore` de texto libre, se guarda solo y no entra en el historial.
- **Armas:** ataque `FUE + COMP` (+9), daño dado + FUE (`1d6+STR`); el Palito hace 20 con 20 natural. Botón "Añadir arma" en Combate (por defecto `STR + PROF`). Migración de datos v1→v2 (en `AppState.migrate`) corrige las guardadas con `CAR + COMP`.
- **Equipo:** lista simple sin interruptores; todo lo anotado se considera equipado y todas las armas salen en Ataques. Notas sin cambios (no tocar).
- **Hechizos (pestaña Hechizos):** característica de lanzamiento (CAR), ataque = competencia + CAR (+4) y CD = 8 + competencia + CAR (12), ambos con valor manual. Espacios por nivel como círculos (tocar gasta/recupera, "Descanso largo"); Khorath: 2 de nivel 3 (pacto). Dos vistas (Ajustes guarda la elegida):
  - **Cartas** (la que quiere el usuario): huecos con forma de carta para trucos (3) y preparados (6, conocidos del Brujo 5), editables (0 = sin límite); grimorio deslizable debajo. Pulsación larga y arrastrar a un hueco = preparar, soltar sobre otra = intercambiar, devolver al grimorio = quitar. La página se desplaza sola al arrastrar al borde. Tocar un hueco vacío = elegir de lista.
  - **Lista:** Trucos / Preparados / Libro con interruptor.
  - Carta grande con el formato del PDF (abajo) desde cualquier hechizo, también desde Dados.
- **Catálogo:** SRD 5.1 empaquetado (319, `assets/spells_srd.json`) + **dnd5e.wikidot.com** (fuente del grupo, 2014): el móvil descarga la lista (574 hechizos), las listas por clase y cada página al abrirla, con caché local `wikidot_cache.json`; también importa por nombre o enlace. Nada de wikidot se empaqueta (copyright). Hechizos propios con formulario; editar uno del catálogo guarda una copia en la hoja.
- **Hechizos en Dados:** solo los preparados. Los trucos escalan con el nivel (5/11/17): más dados (Fire Bolt 2d10) o más rayos (Eldritch Blast: un botón tira los 2 ataques y los 2 daños juntos). Nota en cursiva con lo que gana el truco a ese nivel (del texto "At Higher Levels"). Hechizos de salvación: etiqueta "SAB salvación · CD 12" (la tira el objetivo); daño alternativo leído del texto (Toll the Dead 2d12 "si está herido").
- **Reglas de trabajo del usuario:** enviar el APK solo en actualizaciones grandes o funciones a probar; actualizar AGENTS.md y Graphify solo cuando lo pida.
- **Siguiente:** pruebas del usuario de la 0.2.6; luego Fase 3 (creador de personajes 2014) sacando clases, especies, trasfondos, etc. de wikidot con el mismo lector + caché.
- **Pendientes:** fases 3 a 5; botón opcional para tirar la salvación del objetivo (no confirmado); daño al lanzar con espacio superior; traducir textos de hechizos al español; color del dracónido, pacto y recursos (se editan en la app); migrar de `material.dart` a `material_ui` (opcional).

## Graphify (local)
Grafo en `graphify-out/` (no editar a mano). Actualizar tras cambios de código: `python -m graphify update .` (solo AST, sin LLM). El servidor MCP de la nube no tiene repositorios: usar el grafo local.

## Estructura del código (lib/)
- `models/character.dart`: Character (incl. `lore`, `castAbility`, `slots`/`slotsUsed`, `cantripSlots`/`preparedSlots`, `spells`), Item, Trait, ChangeEntry (JSON y get/set por id de campo).
- `models/spell.dart`: Spell (claves JSON cortas: n, l, s, t, r, c, m, d, k, rt, x, h, cl, dm, src), SpellEntry (id + preparado + hechizo propio/importado completo), SpellCatalog (SRD).
- `data/wikidot.dart`: lector de dnd5e.wikidot.com (`parseSpellList`, `parseSpellPage`, `htmlToText`) y `Wikidot` (descarga con `HttpClient`, caché local, `slugFrom`). Ids importados: `wd:<slug>`.
- `logic/rules.dart`: cálculos (modificadores, CA, salvaciones, habilidades, fórmulas STR/DEX/PROF), magia (`spellAttackBonus`, `spellSaveDc`, `warlockPactSlots`, `warlockKnown`, `cantripTier`, `scaledDamage`, `isBeamSpell`, `beamCount`, `isAttackSpell`, `spellSaveAbility`, `altDamage`, `cantripLevelNote`). `logic/dice.dart`: tirador; `RollResult` guarda `dieSides` y `dieValue` (primer dado) para la animación.
- `state/app_state.dart`: AppState (ChangeNotifier), AppScope, Settings (incl. `spellCards`), guardado en `dnd_sheet.json`, migraciones (`dataVersion` 4), historial, tiradas, hechizos (`toggleSlot`, `restoreSlots`, `addSpell`, `setPrepared`, `swapPrepared`, `preparedOf`, `grimoire`). Los cambios de magia y la libreta no van al historial.
- `i18n/l10n.dart`: textos EN/ES; `L.t` = títulos, `L.d` = descripciones (mixto: títulos EN, texto ES).
- `ui/`: `home_page` (6 pestañas: Hoja, Combate, Hechizos, Equipo, Dados, Historial), `sheet_tab` (+ libreta), `combat_tab`, `spells_tab`, `spell_board` (vista de cartas, `SpellMiniCard`, `openSpellEntry`), `spell_card` (carta grande, `showSpellDialog`, `schoolColor`), `spell_catalog_page`, `spell_form_page`, `gear_tab` + `item_edit_page`, `dice_tab` (todas las tiradas), `history_tab`, `settings_page` (versión), `widgets.dart` (`editFields`, `askReason`, `showRoll`, `showRolls`), `die_widget.dart` (dados dibujados `DieShape`/`DieButton` y animación `RollingDie`).
- Tests (`test/`): `rules_test`, `migration_test`, `die_widget_test`, `lore_test`, `spells_test` (catálogo, magia, escalado, salvaciones), `wikidot_test` (lector con HTML inventado, caché, arrastrar cartas), `spell_board_test` (desplazamiento al arrastrar, tirada múltiple).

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
- APK firmado con clave de depuración (vale para uso personal). Enviar el de `dist\` (arm64, ~17 MB; el universal de ~50 MB supera el límite de 30 MB de envío).
- Plugins: file_picker 13 (`FilePicker.pickFiles()` devuelve lista) y share_plus 13 (`SharePlus.instance.share(ShareParams(...))`). Sin paquete http: `dart:io` `HttpClient`. `AndroidManifest.xml` lleva el permiso `INTERNET` (wikidot).
- Tests: `flutter test` (35 pasan). `flutter analyze`: solo avisos por `material.dart` deprecado.
- Enviar APK al usuario solo en actualizaciones grandes o funciones a probar.

## Registro de desarrollo
- 2026-11-18: plan creado y decisiones tomadas; Destreza y Sabiduría confirmadas en +0 manual, iniciativa +0 confirmada; añadido tirador de dados; PLAN.md sustituido por AGENTS.md.
- 2026-11-19: Flutter no estaba instalado; se descarga el SDK oficial a C:\src\flutter. Escrita la Fase 1 completa a mano. Instalado SDK de Android mínimo; plugins actualizados (file_picker 13, share_plus 13); APK release compilado vía `subst`. El usuario instaló y confirmó que funciona.
- 2026-11-19: modo edición con iconos 🎲/✏️ (luego eliminado); armas a `FUE + COMP` y daño + FUE con migración v1→v2; Equipo como lista simple sin interruptores; botón "Añadir arma"; todas las tiradas movidas a la pestaña Dados (Hoja y Combate solo editan); dados dibujados (arregla el texto "d20" partido en "D2"/"0") y animación de tirada con interruptor en Ajustes; 17 tests.
- 2026-11-20: libreta de lore en la Hoja; dados con caras, brillo y animación 3D con rebotes. Fase 2: pestaña Hechizos, catálogo SRD (319), espacios, preparar, cartas (datos v3). Instalado Git; primer commit.
- 2026-11-20: importación de dnd5e.wikidot.com (574 hechizos, caché local, permiso INTERNET) y vista de cartas arrastrables con grimorio (datos v4); desplazamiento automático al arrastrar. El usuario lo probó: funciona bien.
- 2026-11-20: Dados: trucos escalados al nivel (Eldritch Blast 2 rayos con un solo botón y tirada múltiple, Fire Bolt 2d10), carta del hechizo desde Dados, nota de lo que gana el truco a ese nivel, salvación con CD y daño alternativo (Toll the Dead). Repositorio en GitHub; `build.ps1` con versión desde Git (0.2.6 en Ajustes); 35 tests.

## Decisiones tomadas
- **Plataforma:** Flutter, solo Android por ahora.
- **Contenido:** SRD 5.1 y 5.2 de serie (licencia CC-BY-4.0) + importar datos propios por archivo JSON. No se empaqueta contenido con copyright.
- **Fuente 2014 del grupo:** dnd5e.wikidot.com. La app lo lee en el móvil a petición del usuario y lo guarda en caché local (hechizos ya; clases, especies, trasfondos, etc. en la Fase 3). Nunca se empaqueta ni se sube al repositorio.
- **Versiones y respaldo:** Git + GitHub (repositorio privado). Versión del APK automática desde Git (`build.ps1`).
- **Compartir:** exportar/importar personaje como archivo. Sin servidor.
- **Edición inicial:** 2014 (5e). El modelo de datos es neutro para añadir 2024 después.
- **Idiomas:** inglés, español y mixto (título en inglés, descripción en español).
- **Traducción:** el SRD se traduce con IA a archivos de datos editables; se corrige con el tiempo.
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
