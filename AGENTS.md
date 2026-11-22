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
- **Fase actual:** Fase 3 en curso. Lista de cambios A-G terminada; **bloques 2 (lector de wikidot), 3 (elecciones de clase), 4 (creador paso a paso) y 5 (subir de nivel) hechos**, más la guía para nuevos usuarios; lo siguiente es el bloque 6 (multiclase). `flutter analyze`: sin errores (solo avisos por `material.dart` deprecado en Flutter 3.50). 125 tests pasan.
- **Versión:** `pubspec.yaml` en 0.3 (Fase 3). APK 0.3.15 (A-G + lectores del bloque 2) enviado en .zip; el usuario lo probó (paletas incluidas) y funciona bien. APK 0.3.18 (bloques 3 y 4) enviado en .zip; el usuario comprobó el bloque 4. APK 0.3.19 (guía + bloque 5) enviado en .zip para el usuario y sus amigos; sin probar en el móvil.
- **Entorno:** Flutter 3.50.0 en `C:\src\flutter` (no está en el PATH: `$env:Path = "C:\src\flutter\bin;" + $env:Path`). Git 2.56 en `C:\Program Files\Git\cmd` (en terminales viejas añadirlo al PATH igual). SDK de Android mínimo instalado (ver "Cómo compilar").
- **Git y GitHub:** repositorio privado https://github.com/DragonixGG/DND-Sheet-Helper (antes DND-page-helper; GitHub redirige), rama `main` (remoto `origin`). GitHub CLI instalado (`C:\Program Files\GitHub CLI`, sesión iniciada como DragonixGG). Commits y push solo cuando el usuario lo pide ("guarda todo" = AGENTS.md + Graphify + commit + push); la sesión de GitHub está guardada (Git Credential Manager). Los commits salen como `Usuario <usuario@localhost>` (falta el correo noreply del usuario). Mensajes de commit con comillas o acentos: usar `git commit -F archivo` (PowerShell 5.1 rompe los argumentos).
- **Hecho:** modelo, reglas, dados, i18n EN/ES/mixto, guardado JSON local con migraciones (v8), varios personajes, historial con razón y deshacer, pantallas (Hoja con libreta de lore, Combate, Hechizos, Equipo, Dados, Historial, Ajustes con versión), exportar/importar, skill `/estado`, Graphify local, `build.ps1`.
- **Nombre e icono:** la app se llama "DND Sheet Helper" (etiqueta de Android y título); icono del usuario (`mipmap-*`, icono adaptativo con fondo crema `#F3E3C4`). `applicationId` y `name:` de `pubspec.yaml` siguen como `hoja_dnd` (cambiarlos perdería los datos guardados).
- **Interacción:** la Hoja solo edita al tocar. **Combate** edita (CA, iniciativa, PV...) y además tiene todo lo de pelear: ventaja/desventaja, ataque y daño de cada arma (tocar el nombre edita el arma), espacios disponibles/totales con "Descanso largo" y los hechizos preparados con sus tiradas (`combat_rolls.dart`). **Dados**: ventaja/desventaja, tiradas rápidas (iniciativa, atributos, salvaciones, habilidades), dados libres (d4..d100 dibujados, cantidad, modificador, fórmula) e historial de tiradas; ya no tiene armas ni hechizos. El resultado sale en una ventana con un dado dibujado que cae, rebota y gira en 3D (halo con 20/1 natural; se desactiva en Ajustes). Se dibujan **todos** los dados de la tirada (6d4 = seis d4, más pequeños cuantos más hay; con ventaja solo el d20 que cuenta) con `DiceTray`. Varias tiradas a la vez (`showRolls`) ruedan juntas y muestran el total.
- **Libreta (Hoja):** campo `lore` de texto libre, se guarda solo y no entra en el historial.
- **Armas:** ataque `FUE + COMP` (+9), daño dado + FUE (`1d6+STR`); el Palito hace 20 con 20 natural. Botón "Añadir arma" en Combate (por defecto `STR + PROF`). Migración de datos v1→v2 (en `AppState.migrate`) corrige las guardadas con `CAR + COMP`.
- **Equipo:** lista simple sin interruptores; todo lo anotado se considera equipado y todas las armas salen en Ataques. Notas sin cambios (no tocar).
  - **Sugerencias de wikidot** al escribir el nombre de un objeto (en inglés, desde 2 letras): 39 armas, 14 armaduras y 912 objetos mágicos (`/weapons`, `/armor`, `/wondrous-items`, se bajan con un botón la primera vez y quedan en la caché). Al elegir: nombre y tipo, y **solo se rellenan los campos vacíos** (armas: `dado+FUE`, a distancia DES, sutil el mejor de FUE/DES; armaduras: CA como fórmula).
  - **Constructor de fórmulas por bloques** (botón 🔧): dados, modificador de atributo con máximo opcional, competencia y número; tocar un bloque cambia +/−. Se guarda como texto (`1d6 + STR + PROF`), lo escrito a mano sigue valiendo. En daño y ataque de armas, CA del personaje y CA de armaduras.
  - **CA:** manual > fórmula del personaje > armaduras del equipo (`Item.acFormula`, datos v8: la mejor de 10 o más + extras como el escudo 2) > 10 + DES. Las fórmulas aceptan tope: `14 + DEX MAX 2`. Khorath sigue en `16 + STR` = 22.
- **Hechizos (pestaña Hechizos):** característica de lanzamiento (CAR), ataque = competencia + CAR (+4) y CD = 8 + competencia + CAR (12), ambos con valor manual. Espacios por nivel como círculos (tocar gasta/recupera, "Descanso largo"); Khorath: 2 de nivel 3 (pacto). Dos vistas (Ajustes guarda la elegida):
  - **Cartas** (la que quiere el usuario): huecos con forma de carta para trucos (3) y preparados (6, conocidos del Brujo 5), editables (0 = sin límite); grimorio deslizable debajo. Pulsación larga y arrastrar a un hueco = preparar, soltar sobre otra = intercambiar, devolver al grimorio = quitar. La página se desplaza sola al arrastrar al borde. Tocar un hueco vacío = elegir de lista.
  - **Lista:** Trucos / Preparados / Libro con interruptor.
  - Carta grande con el formato del PDF (abajo) desde cualquier hechizo, también desde Combate.
  - **Espacios:** "Editar espacios" con +/−, número escrito e interruptor **Automático** (tabla del SRD por clase, subclase y nivel: lanzadores completos, Paladín/Explorador, Artífice, Caballero arcano/Embaucador arcano, pacto del Brujo; nombres en inglés o español; `slotsForClass`). Cambiar un número a mano apaga el automático (`slotsAuto`, datos v7). Hojas nuevas en automático; las guardadas, no.
  - **Catálogo:** filtros múltiples de clase, nivel y escuela (varios valores en cada uno).
- **Personajes (Fase 3, bloque 1):** la app guarda una lista de personajes (`Profile`: personaje + historial + tiradas). Instalación nueva = pantalla de bienvenida vacía (Hoja en blanco / Importar archivo / Pegar texto); Khorath no viene de serie. Selector tocando el nombre arriba o el icono de personas: cambiar, crear, borrar (con confirmación). Importar añade un personaje nuevo. Si el guardado no se puede leer, se copia a `dnd_sheet.json.bak`.
  - **Hoja en creación** (`creating`, datos v7): una hoja nueva no pide razón de cambio (sí entra en el historial) hasta pulsar "Terminar creación" en el aviso de la Hoja. Mientras tanto, botón **"Tirar atributos"**: 6 valores con 1d20 (fórmula editable), repetir uno o todos, asignar cada uno a un atributo; solo cambia puntuaciones, no los modificadores manuales.
  - **Identidad desde wikidot:** Clase, Subclase, Raza y Trasfondo tienen un botón 📖 con lista y buscador (portada y `/lineage`: 17 clases, 108 trasfondos, 78 razas; subclases de la clase escrita). Solo escribe el nombre en inglés (decisión del usuario); se sigue pudiendo escribir a mano.
  - **Habilidades:** tocar el círculo cambia ninguna → competente → pericia; la fila abre el diálogo con el bonificador manual (se mantiene: hay casos reales como Aprendiz de todo, Atleta notable u objetos con +X).
- **Historial:** filtro por fecha y hora (Desde / Hasta). El calendario sale en inglés: falta `flutter_localizations` (pendiente de permiso para tocar `pubspec.yaml`).
- **Traducción de hechizos:** el texto en inglés nunca se sustituye; **la lógica (espacio superior, escalado, salvaciones, daño) siempre lee el inglés** y la traducción solo se muestra. Prioridad: manual (sección "Traducción al español" al editar el hechizo) > fábrica (`assets/spells_srd_es.json`, los 319 del SRD, traducidos por agentes con una guía de términos oficiales; también para hechizos de wikidot que estén en el SRD, buscados por nombre) > automática (Google ML Kit en el móvil, solo wikidot/propios, se traduce al abrir y se guarda en `translations_cache.json`; la carta lo indica). Campos cortos por reglas (`spell_es.dart`: "1 action" → "1 acción", duración, alcance) y distancias en metros (5 pies = 1,5 m; 1 milla = 1,5 km). Español: nombre traducido con el inglés debajo; Mixto: nombre en inglés y lo demás en español. Notas de nivel: casos conocidos con frases de la app (daño, objetivos, proyectiles), trucos del SRD desde el texto de fábrica ("nivel 5"), el resto con Google.
- **Catálogo:** SRD 5.1 empaquetado (319, `assets/spells_srd.json`) + **dnd5e.wikidot.com** (fuente del grupo, 2014): el móvil descarga la lista (574 hechizos), las listas por clase y cada página al abrirla, con caché local `wikidot_cache.json`; también importa por nombre o enlace. Nada de wikidot se empaqueta (copyright). Hechizos propios con formulario; editar uno del catálogo guarda una copia en la hoja.
- **Hechizos en Combate (antes en Dados):** todos los preparados, cada uno con botón "Ataque" (d20 + ataque de hechizo): relleno si el texto pide "spell attack", con borde en los demás. **Espacio superior automático** (`upcastSpell`): se lanza con el espacio más bajo de la hoja que sirva (Khorath: 3; si hay varios niveles, se elige con botones) y el daño se escala leyendo "At Higher Levels" de cualquier hechizo (dados por nivel, cada dos niveles, más rayos/dardos; lo demás como nota). Cloud of Daggers con espacio 3 = 6d4. Si un hechizo usa otra redacción, se añade la frase a la función, no se corrige el hechizo. Los trucos escalan con el nivel (5/11/17): más dados (Fire Bolt 2d10) o más rayos (Eldritch Blast: un botón tira los 2 ataques y los 2 daños juntos). Nota en cursiva con lo que gana el truco a ese nivel (del texto "At Higher Levels"). Hechizos de salvación: etiqueta "SAB salvación · CD 12" (la tira el objetivo); daño alternativo leído del texto (Toll the Dead 2d12 "si está herido").
- **Reglas de trabajo del usuario:** ver "Reglas de trabajo (obligatorias)" arriba.
- **Lista de cambios del usuario (tras probar la app):** todo hecho. A hecho (nombre e icono, hoja en creación, filtros múltiples, +/− en espacios, espacios automáticos); B hecho (tiradas de armas y hechizos en Combate); C hecho (tirar atributos, identidad desde wikidot); ajustes de las pruebas hechos (círculo de habilidades, filtro del historial); D hecho (sugerencias de objetos, constructor de fórmulas, CA por armadura).
  - **E hecho:** Ajustes > "Bajar todos los hechizos de wikidot" (`BulkSpells`): lista, páginas (pausa de 0,3 s) y traducción ML Kit de lo que no tiene traducción manual ni de fábrica; progreso, cancelar, ocultar (sigue en segundo plano) y retomar (lo hecho queda en las cachés, que se guardan por tandas). Se para tras 5 fallos seguidos o sin traductor. Probado por el usuario: funciona.
  - **F hecho:** 6 paletas del modo claro en Ajustes (`ui/palettes.dart`: Clásico por defecto, Pergamino, Bosque, Mar, Arcano, Ceniza; color principal + fondo). El modo oscuro no cambia. `Settings.palette`.
  - **G hecho:** repositorio renombrado a DND-Sheet-Helper, remoto actualizado, README con el nombre nuevo, APK como `dist\dnd-sheet-helper-<versión>-<commit>.apk`. Siguen como `hoja_dnd`: `name:`, `applicationId`, `namespace` y el paquete Kotlin.
  - Pregunta abierta: añadir `flutter_localizations` (calendario en español).
- **Fase 3 (plan aprobado):**
  - **Bloque 2 hecho:** lector de wikidot sin pantallas (`data/wikidot_class.dart` con las partes `wikidot_origin.dart` y `wikidot_options.dart`). Clase (`WikiClass`: dado de golpe, salvaciones, competencias, habilidades a elegir, equipo (a)/(b), aviso de multiclase, tabla por nivel con todas las columnas, rasgos con nivel, subclases con libro y UA, nivel de subclase); subclase (`WikiSubclass`: rasgos con nivel, lista ampliada); raza (`WikiRace`: una versión por libro y subraza, aumentos como números, tamaño, velocidad, rasgos con tablas, `baseOf`); trasfondo (`WikiBackground`: habilidades fijas o a elegir, herramientas, idiomas, equipo, rasgos); opciones (`WikiOption`: invocaciones y maniobras por página, metamagia y estilos desde el rasgo con `optionsFromFeature`, dotes de la portada y su página; requisito como texto + nivel, hechizo, pacto y atributo mínimo; aumento de atributo de las dotes). Unearthed Arcana se lee y se marca (`ua`). Caché en `wikidot_cache.json` (`classPage`, `subclassPage`, `racePage`, `backgroundPage`, `optionPage`, `refreshFeatList`, `featPage`). Probado con páginas reales (Warlock, Wizard, Monk, Fighter, Bard, Sorcerer, Hexblade, Battle Master, Dragonborn, Elf, Human, Tiefling, Acolyte, Haunted One, invocaciones, maniobras, dotes).
  - **Bloque 3 hecho:** elecciones de clase como cartas (igual que los hechizos, pedido por el usuario) en la Hoja, debajo de Habilidades (`ui/choice_board.dart`). Modelo `ClassChoice` (tipo `pact`/`invocation`/`metamagic`/`maneuver`/`style`/`asi`/`other`, clase, nivel, libro, enlace, requisito, texto, lo elegido, nota) en `Character.choices`, huecos a mano `choiceSlots`, `halfProf` (datos v9). Las pericias no se guardan aparte: son `skillProf` = 2. Cuántas tocan (`logic/choices.dart`, `choiceCounts`): columna "Invocations Known", Pact Boon, Fighting Style (+ Additional Fighting Style), frases del rasgo (`countFromText`: Metamagic, maniobras de la subclase, Expertise; las frases de dados no cuentan), filas "Ability Score Improvement". Botón "Bajar de wikidot" (`downloadClassData`). Arrastrar del mazo al hueco = elegir (solo en su sección), devolver = quitar, tocar = carta grande; hueco vacío = lista con buscador o a mano. Requisitos solo avisan (`unmetPrereqs`; el pacto escrito como rasgo cuenta). La mejora de característica guarda lo elegido sin tocar puntuaciones. Aprendiz de todo (Bardo 2+) y Atleta notable (Campeón 7+) automáticos con interruptor (`halfProfBonus`, `checkBonus`; iniciativa y pruebas de atributo incluidas; el manual de cada habilidad manda). Cada elección va al historial (`changeEntity('choice', ...)`). La página se desplaza sola al arrastrar una carta cerca del borde.
  - **Bloque 4 hecho:** creador paso a paso (`ui/creator_page.dart`, lógica en `logic/creator.dart`), sobre el personaje activo en creación. Se abre con "Creador paso a paso" al crear personaje (bienvenida y selector) o desde el aviso de "Hoja en creación". 10 pasos: raza (versión/subraza; nombre, velocidad y rasgos), clase y nivel (subclase, dados de golpe, salvaciones, competencias como rasgo, característica de lanzamiento, huecos de trucos y conocidos, rasgos hasta el nivel sin las mejoras), atributos (base escrita o tirada + aumentos de raza con casilla; los "a elegir" a mano), trasfondo (habilidades fijas, herramientas e idiomas, rasgos), habilidades (de la clase y del trasfondo a elegir; el contador solo guía), elecciones (el `ChoiceBoard` de la Hoja), hechizos (abre el catálogo), equipo inicial (opción (a)/(b) por línea y partes del trasfondo; armas y armaduras con datos de wikidot si la lista está bajada), PV (media o tirada + CON, editable) y resumen (nombre, alineamiento, "Terminar creación"). **Cada paso propone cambios con casillas** (`Proposal`); lo que sobrescribiría un valor escrito o un rasgo que ya está sale desmarcado. "Aplicar y seguir" aplica lo marcado (va al historial, sin razón); "Saltar" no aplica nada. Sin cambios en el modelo de datos.
  - **Bloque 5 hecho:** "Subir de nivel" (`ui/level_up_page.dart`, lógica en `logic/level_up.dart`): botón en la tarjeta de identidad de la Hoja (si no está en creación), sube un nivel cada vez. PV: media o tirada del dado + CON (mínimo 1), editable, se suma a máximos y actuales. Propuestas con casillas (`ProposalTile` del creador): nivel, dados de golpe, trucos y conocidos de la tabla, espacios a mano (sin marcar; en automático se recalculan solos), rasgos de la clase y la subclase de ese nivel, subclase si toca y no hay. Lo escrito a mano sale sin marcar. Competencia: muestra el cambio o avisa si es manual. Una sola razón para todo ("Subida a nivel N", editable). Al terminar, elecciones nuevas (`newChoices`) con el `ChoiceBoard`. Sin wikidot: solo nivel, dados y PV. Decisiones por defecto (el usuario no las cambió): la mejora de característica solo se guarda como elección, de uno en uno, PV con la media, deshacer cambio a cambio.
  - **Guía para nuevos usuarios** (`ui/guide.dart`): 12 pantallas deslizables (bienvenida, personajes, creador, subir de nivel, Hoja, Combate, Hechizos, Equipo, Dados, Historial, wikidot y traducción, Ajustes) antes de la bienvenida en una instalación nueva, con Saltar. Ajustes > Guía abre cada sección (`GuideListPage`). `Settings.guideSeen` (datos v10: los guardados existentes la marcan como vista).
  - Bloque 6: **multiclase (decisión: entra en la Fase 3)**: lista de clases con nivel y subclase (migración), nivel de lanzador combinado, pacto aparte, característica por clase, requisito 13 solo aviso.
- **Pendientes:** fases 4 y 5; revisar nombres oficiales en español de algunos hechizos del SRD (Blink, Blur, Sending, Weird, Vicious Mockery...); al editar un hechizo se pierde su `source` (fallo anterior, sin tocar); botón opcional para tirar la salvación del objetivo (no confirmado); daño alternativo de hechizos con dos daños distintos (Ice Knife: el dato `damage` de wikidot es el primer dado del texto); color del dracónido, pacto y recursos (se editan en la app); migrar de `material.dart` a `material_ui` (opcional).
- **Elecciones de clase por nivel (Fase 3, bloque 3; pedido por el usuario).** Muchas clases eligen cosas al subir de nivel y la app tiene que contemplarlo (en el creador y al subir de nivel), de forma general y no clase por clase:
  - Brujo: Pacto (Pact Boon) a nivel 3 (Hoja, Cadena, Tomo) e Invocaciones sobrenaturales desde nivel 2, con un número que crece por nivel (columna "Invocations Known" de la tabla) y requisitos (nivel, pacto, hechizo).
  - Otros casos parecidos a revisar: subclase (nivel 1-3 según la clase), estilo de combate (Guerrero, Paladín, Explorador), maniobras (Battle Master), metamagia (Hechicero), pericias (Pícaro, Bardo), enemigo predilecto y terreno (Explorador), mejoras de característica o dotes (niveles 4, 8, 12, 16, 19; más en Guerrero y Pícaro), trucos y hechizos conocidos.
  - Idea: sacar de wikidot la tabla de la clase (columnas con números por nivel) y las páginas de opciones (p. ej. las invocaciones), con el mismo lector y caché; guardar lo elegido en el personaje (con migración y test); todo editable a mano y sin validación (el DM puede saltarse requisitos).

## Graphify (local)
Grafo en `graphify-out/` (no editar a mano). Actualizar tras cambios de código: `python -m graphify update .` (solo AST, sin LLM). El servidor MCP de la nube no tiene repositorios: usar el grafo local.

## Estructura del código (lib/)
- `models/character.dart`: Character (incl. `lore`, `castAbility`, `slots`/`slotsUsed`, `cantripSlots`/`preparedSlots`, `spells`, `choices`, `choiceSlots`, `halfProf`), Item, Trait, ClassChoice, ChangeEntry (JSON y get/set por id de campo).
- `models/spell.dart`: Spell (claves JSON cortas: n, l, s, t, r, c, m, d, k, rt, x, h, cl, dm, src), SpellEntry (id + preparado + hechizo propio/importado completo), SpellCatalog (SRD), `SpellEs` (traducción: n, x, h, m, t, r, d + origen `TrOrigin` manual/srd/auto; va en el hechizo como 'es'), `SpellCatalogEs` (traducciones de fábrica, `of(spell)` por id o nombre).
- `data/translator.dart`: `AutoTranslator` (caché `translations_cache.json`, `request` con `save`, `cached`, `saveCache`, motor inyectable). `data/bulk_spells.dart`: `BulkSpells` (descarga y traducción en lote, `BulkPhase`, `start`, `cancel`, `downloadedCount`, `translatedCount`). `data/mlkit_engine.dart`: motor Google ML Kit (descarga el modelo de español la primera vez).
- `i18n/spell_es.dart`: reglas de campos cortos (`castTimeEs`, `rangeEs`, `durationEs`, `componentsEs`) y metros (`feetToMeters`, `metersInEnglish`). `i18n/spell_view.dart`: `spellView` (textos a mostrar según idioma y prioridad; `lang` opcional), `spellTranslation`, `spellName`, `noteText`.
- `data/wikidot.dart`: lector de dnd5e.wikidot.com (`parseSpellList`, `parseSpellPage`, `htmlToText`; identidad: `parseFrontPage`, `parseLineages`, `WikiOptions`; objetos: `parseWeapons`, `parseArmor`, `parseMagicItems`, `WikiItem`, `armorFormulaFrom`) y `Wikidot` (descarga con `HttpClient`, caché local con `options` e `items`, `refreshOptions`, `refreshItems`, `slugFrom`). Ids importados: `wd:<slug>`. `data/wikidot_class.dart` (+ partes `wikidot_origin.dart`, `wikidot_options.dart`): lectores de clase, subclase, raza, trasfondo y opciones (bloque 2).
- `logic/level_up.dart`: subir de nivel (`levelUpProposals`, `classFeaturesAt`, `subclassFeaturesAt`, `nextHitDice`, `hitDieOf`, `hpGain`, `newChoices`, `profChange`).
- `logic/creator.dart`: creador paso a paso (`Proposal`, `fieldProposal`, `traitProposal`, `applyProposals`, `raceProposals`/`raceIncreases`/`raceSpeed`, `classProposals`/`castAbilityOf`, `backgroundProposals`, `finalScores`, `equipmentOptions`/`equipmentParts`/`itemFromText`/`matchWikiItem`, `averageHp`/`rolledHp`).
- `logic/choices.dart`: elecciones de clase (`choiceKinds`, `classSlug`, `cachedClassData`, `subclassRefOf`, `countFromText`, `choiceCounts`, `choiceSlotCount`, `unmetPrereqs`, `optionsForKind`, `downloadClassData`). `logic/formula.dart`: fórmulas por bloques (`FormulaTerm`, `parseFormula`, `formulaText`). `logic/wiki_item.dart`: `suggestFrom` (datos que propone una sugerencia de objeto).
- `logic/rules.dart`: cálculos (modificadores, CA, salvaciones, habilidades, fórmulas STR/DEX/PROF), magia (`spellAttackBonus`, `spellSaveDc`, `warlockPactSlots`, `warlockKnown`, `cantripTier`, `scaledDamage`, `isBeamSpell`, `beamCount`, `isAttackSpell`, `spellSaveAbility`, `altDamage`, `cantripLevelNote`, espacio superior: `castSlotOptions`, `defaultCastSlot`, `upcastSpell` → `Upcast`, `upcastFormula`; espacios por clase `slotsForClass`; CA `armorClass`/`armorFromItems`; `evalFormula`/`expandTokens` con tope `MAX n`). `logic/dice.dart`: tirador; `RollResult` guarda `dieSides`/`dieValue` (primer dado) y `diceSides`/`diceValues` (todos los dados, para dibujarlos).
- `state/app_state.dart`: AppState (ChangeNotifier), AppScope, Settings (incl. `spellCards`, `palette`, `guideSeen`), guardado en `dnd_sheet.json`, lista de personajes `profiles` (`Profile`, `switchTo`, `addCharacter`, `deleteCharacter`, `loadSaved`, `toSaveJson`), migraciones (`dataVersion` 10: v5 lista de personajes, v6 traducción por hechizo, v7 `creating` y `slotsAuto`, v8 `Item.acFormula`, v9 `choices`, `choiceSlots`, `halfProf`, v10 `Settings.guideSeen`), `finishCreation`, `setSlots`, historial, tiradas, hechizos (`toggleSlot`, `restoreSlots`, `addSpell`, `setPrepared`, `swapPrepared`, `preparedOf`, `grimoire`). Los cambios de magia y la libreta no van al historial.
- `i18n/l10n.dart`: textos EN/ES; `L.t` = títulos, `L.d` = descripciones (mixto: títulos EN, texto ES).
- `ui/` (nuevos): `guide` (`GuidePage`, `GuideListPage`, `guideSections`), `level_up_page` (`LevelUpPage`, `openLevelUp`), `creator_page` (`CreatorPage`, `openCreator`, `creatorSteps`, `ProposalTile`; `characters.dart` tiene `startCreator`), `choice_board` (`ChoiceBoard`, `ChoiceMiniCard`, `showChoiceCard`), `combat_rolls` (`WeaponRollCard`, `SpellRollCard`), `ability_roll` (tirar atributos), `wiki_picker` (lista de wikidot para la identidad), `formula_builder` (constructor por bloques); `spells_tab` tiene `SlotRow`, `editSlots`/`SlotsDialog`; `FieldSpec.pick` añade un botón de lista o constructor a un campo.
- `ui/`: `characters` (`WelcomePage`, `showCharacterPicker`), `home_page` (instalación nueva → guía; sin personajes → bienvenida; 6 pestañas: Hoja, Combate, Hechizos, Equipo, Dados, Historial), `sheet_tab` (+ libreta), `combat_tab`, `spells_tab`, `spell_board` (vista de cartas, `SpellMiniCard`, `openSpellEntry`), `spell_card` (carta grande, `showSpellDialog`, `schoolColor`), `spell_catalog_page`, `spell_form_page`, `gear_tab` + `item_edit_page`, `dice_tab` (todas las tiradas), `history_tab`, `settings_page` (versión, paletas `PaletteSwatch`, `BulkSpellsDialog`), `palettes` (`lightTheme`, `darkTheme`), `widgets.dart` (`editFields`, `askReason`, `showRoll`, `showRolls`, `DiceTray`), `die_widget.dart` (dados dibujados `DieShape`/`DieButton` y animación `RollingDie`).
- Tests (`test/`): `rules_test`, `migration_test`, `die_widget_test`, `lore_test`, `spells_test` (catálogo, magia, escalado, salvaciones), `wikidot_test` (lector con HTML inventado, caché, arrastrar cartas), `spell_board_test` (desplazamiento al arrastrar, tirada múltiple), `upcast_test` (espacio superior), `dice_tray_test` (todos los dados), `characters_test` (bienvenida y selector), `translation_test` (reglas, prioridad, traductor falso, v6), `srd_es_test` (archivo real: los 319 traducidos con sus dados), `slots_test` (tabla de espacios, automático, diálogo), `combat_test` (Combate; tirada sin animación), `ability_roll_test`, `wiki_options_test` (identidad desde wikidot), `adjustments_test` (filtro del historial, círculo de habilidades), `formula_items_test` (bloques, tope, CA por armadura, objetos de wikidot, sugerencias), `bulk_spells_test` (descarga en lote, cancelar y retomar, fallos), `palette_test`, `wikidot_class_test`, `wikidot_origin_test`, `wikidot_options_test` (lectores del bloque 2 con HTML inventado), `choices_test` (migración v9, cuántas tocan, requisitos, Aprendiz de todo y Atleta notable, arrastrar cartas, desplazamiento al arrastrar), `level_up_test` (PV, dados, rasgos del nivel, lo manual sin marcar, espacios, elecciones nuevas, recorrido desde la Hoja), `guide_test` (v10, guía al primer arranque, lista de Ajustes), `creator_test` (propuestas, raza con subraza, clase, aplicar lo marcado, equipo, PV, recorrido completo del creador).

## Cómo compilar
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
- Plugins: google_mlkit_translation 1.0.3 (`OnDeviceTranslator`, `OnDeviceTranslatorModelManager().downloadModel('es', isWifiRequired: false)`), file_picker 13 (`FilePicker.pickFiles()` devuelve lista) y share_plus 13 (`SharePlus.instance.share(ShareParams(...))`). Sin paquete http: `dart:io` `HttpClient`. `AndroidManifest.xml` lleva el permiso `INTERNET` (wikidot).
- Tests: `flutter test` (125 pasan). `flutter analyze`: solo avisos por `material.dart` deprecado.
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
- 2026-11-21: el usuario probó la app y pidió una lista de cambios (bloques A-G). Hechos A (nombre "DND Sheet Helper" e icono, hoja en creación sin razón, filtros múltiples, +/− y espacios automáticos por clase; datos v7), B (tiradas de armas y hechizos pasan a Combate), C (tirar atributos 1d20 y asignar, identidad desde wikidot solo con el nombre), arreglo del error de la tirada con la animación apagada, ajustes de las pruebas (círculo de habilidades, filtro del historial) y D (sugerencias de objetos de wikidot, constructor de fórmulas por bloques, tope `MAX n`, CA por armadura; datos v8). APK 0.3.12 enviado (A-C). Plan completo de la Fase 3 aprobado (bloques 2-6, con datos de wikidot por casillas y multiclase). 75 tests.
- 2026-11-21: bloque E (bajar y traducir todos los hechizos de wikidot desde Ajustes; probado: funciona), APK 0.3.14. Bloque F (6 paletas del modo claro). Bloque G (repositorio renombrado a DND-Sheet-Helper con GitHub CLI, README, nombre del APK). Lista A-G terminada. 83 tests.
- 2026-11-21: APK 0.3.15 probado por el usuario (funciona). Fase 3 bloque 2: lectores de wikidot de clase, subclase, raza, trasfondo, invocaciones, maniobras, metamagia, estilos y dotes, con caché y sin pantallas. 100 tests.
- 2026-11-21: Fase 3 bloque 3: elecciones de clase como cartas en la Hoja (datos v9), cuántas tocan según wikidot, requisitos como aviso, Aprendiz de todo y Atleta notable. 107 tests.
- 2026-11-21: bloque 3 cerrado (desplazamiento al arrastrar cartas de elecciones). Fase 3 bloque 4: creador paso a paso de 10 pasos con datos de wikidot aplicados por casillas. APK 0.3.18. 115 tests.
- 2026-11-21: el usuario comprobó el bloque 4. Guía para nuevos usuarios (datos v10) y Fase 3 bloque 5: subir de nivel con casillas. La firma se queda con la clave de depuración. APK 0.3.19 para el usuario y sus amigos. 125 tests.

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
- **Tiradas:** las de pelea (armas, hechizos) solo en Combate; Dados queda para pruebas, salvaciones, habilidades y dados libres.
- **Atributos en el creador:** 1d20 por atributo (fórmula editable), repetir y asignar.
- **Wikidot en la hoja:** el selector de identidad solo escribe el nombre; el creador paso a paso aplicará datos con casillas. Las sugerencias de objetos solo rellenan campos vacíos.
- **Orden:** primero la lista de cambios del usuario (A-G) y luego la Fase 3 (bloques 2-6, multiclase incluida).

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
