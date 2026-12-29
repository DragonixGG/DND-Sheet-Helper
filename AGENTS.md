# AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)

Archivo maestro del proyecto. Lo lee la skill `/estado`. Mantén la sección "Estado" corta; se actualiza solo cuando el usuario lo pide.

## Reglas de trabajo (obligatorias)

### Alcance
- Haz solo lo que se pide. No refactorices, renombres, reorganices ni "mejores" código que no esté relacionado con la petición.
- Si la petición es ambigua o hay más de una forma razonable de hacerla, pregunta antes de escribir código. Si es clara, hazla directamente.
- Si ves un problema fuera del alcance (bug, aviso, código raro), avísame al final en una línea. No lo arregles por tu cuenta.
- No añadas funciones, pantallas, ajustes ni dependencias nuevas que no haya pedido. Antes de tocar `pubspec.yaml`, pregúntame (única excepción: subir `mayor.menor` de la versión al cambiar de fase).
- No implementes fases futuras (4 y 5) por adelantado. Trabaja solo en la fase o tarea que te indico.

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
- Compila con `.\build.ps1` y envía solo el APK arm64 de `dist\`, dentro de un .zip.

### Documentación y seguimiento
- Actualiza `AGENTS.md` y Graphify solo cuando yo lo pida.
- Al terminar, resume en pocas líneas: qué cambiaste, qué archivos tocaste y qué queda pendiente. Sin relatos largos.

### Comunicación
- Si te equivocas o algo falla, dilo directamente y propón la corrección.
- No asumas lo que quiero. Si dudas entre dos opciones, pregunta con las opciones concretas.

## Estado
- **Fase actual:** Fase 3 terminada (bloques 1-6, guía, ajustes y desglose de tiradas; detalle en `lib/CLAUDE.md`), probada por el usuario en el móvil. Pendientes de la 2014 hechos (origen al editar hechizos, calendario en español, hechizos con varios daños), sin probar en el móvil. Guardado seguro hecho (0.3.26), sin probar en el móvil. Lo siguiente: Fase 4, con plan por bloques ya propuesto (ver "Fases"); **no empezar el bloque 1 hasta que el usuario lo diga**. `flutter analyze`: sin errores (solo avisos por `material.dart` deprecado en Flutter 3.50). 159 tests pasan.
- **Versión:** `pubspec.yaml` en 0.3 (Fase 3). Último APK enviado: 0.3.26 (guardado seguro, en .zip; incluye los pendientes de la 2014 del 0.3.25), sin probar en el móvil. El 0.3.23 (multiclase y desglose) lo probó el usuario: funciona. Una sola rama, `main` (la rama `desglose-0.3.20` se unió y se borró).
- **Entorno:** Flutter 3.50.0 en `C:\src\flutter` (no está en el PATH: `$env:Path = "C:\src\flutter\bin;" + $env:Path`). Git 2.56 en `C:\Program Files\Git\cmd` (en terminales viejas añadirlo al PATH igual). SDK de Android mínimo instalado (ver "Cómo compilar").
- **Git y GitHub:** repositorio privado https://github.com/DragonixGG/DND-Sheet-Helper (antes DND-page-helper; GitHub redirige), rama `main` (remoto `origin`). GitHub CLI instalado (`C:\Program Files\GitHub CLI`, sesión iniciada como DragonixGG). Commits y push solo cuando el usuario lo pide ("guarda todo" = AGENTS.md + Graphify + commit + push); la sesión de GitHub está guardada (Git Credential Manager). Los commits salen como `Usuario <usuario@localhost>` (falta el correo noreply del usuario). Mensajes de commit con comillas o acentos: usar `git commit -F archivo` (PowerShell 5.1 rompe los argumentos).
- **Hecho:** modelo, reglas, dados, i18n EN/ES/mixto, guardado JSON local con migraciones (v12), varios personajes, historial con razón y deshacer, pantallas (Hoja con libreta de lore, Combate, Hechizos, Equipo, Dados, Historial, Ajustes con versión), exportar/importar, skill `/estado`, Graphify local, `build.ps1`.
- **Nombre e icono:** la app se llama "DND Sheet Helper" (etiqueta de Android y título); icono del usuario (`mipmap-*`, icono adaptativo con fondo crema `#F3E3C4`). `applicationId` y `name:` de `pubspec.yaml` siguen como `hoja_dnd` (cambiarlos perdería los datos guardados).
- **Por aclarar con el usuario:** dijo que al importar no pasan las notas; en las pruebas sí pasan (libreta, notas de Equipo y reglas de cada objeto). Falta saber qué notas y con qué versiones (antes de la 0.3.20 solo se lee la primera página de la libreta).
- **Pendientes:** fases 4 y 5; bonificadores en cualquier objeto (ataque, daño, CA, salvaciones; propuesto, no confirmado: hoy las "Reglas especiales" son solo texto); las cachés de wikidot y de traducciones aún se guardan con el método antiguo (sin cola ni archivo aparte); botón opcional para tirar la salvación del objetivo (no confirmado); color del dracónido, pacto y recursos (se editan en la app); migrar de `material.dart` a `material_ui` (opcional).
- **Nombres de hechizos en español:** se quedan como están (decisión del usuario, 2026-12-23).
- **Detalle de cada función ya hecha:** en `lib/CLAUDE.md` (se carga al trabajar en `lib/`). Al documentar una función, su detalle va allí; aquí solo el estado.

## Graphify (local)
Grafo en `graphify-out/` (no editar a mano). Actualizar solo cuando el usuario lo pida: `python -m graphify update .` (solo AST, sin LLM). El servidor MCP de la nube no tiene repositorios: usar el grafo local.

## Cómo compilar
- `.\build.ps1` (hacer el commit antes, si el usuario lo ha pedido). La "ó" de la ruta rompe el compilador de Dart: analyze, tests y build siempre desde una unidad `subst` sin acentos.
- El detalle (SDK, firma, plugins, envío en .zip) está en la skill `compilar`.

## Registro de desarrollo
- 2026-12-23: pendientes de la 2014: el hechizo editado conserva su libro de origen, calendario y textos de Flutter en español (`flutter_localizations`), un botón por daño en hechizos con varios (Ice Knife) y dados corregidos de Flame Strike, Ice Storm y Meteor Swarm. APK 0.3.25. 154 tests.
- 2026-12-29: el usuario perdió sus personajes tras actualizar (los recuperó por su cuenta). Causa probable: dos guardados a la vez dejaban el archivo ilegible (reproducido en una prueba aparte, 73 de 300; no confirmado en su móvil). Guardado de uno en uno, con archivo aparte y recuperación. Plan de la Fase 4 propuesto. APK 0.3.26. 159 tests.
- Entradas anteriores: `REGISTRO.md`. Aquí quedan solo las dos últimas; al añadir una, pasa la más antigua allí.

## Decisiones tomadas
- **Plataforma:** Flutter, solo Android por ahora.
- **Contenido:** SRD 5.1 de serie (licencia CC-BY-4.0; el 5.2, en la Fase 4) + importar datos propios por archivo JSON. No se empaqueta contenido con copyright.
- **Fuente 2014 del grupo:** dnd5e.wikidot.com. La app lo lee en el móvil a petición del usuario y lo guarda en caché local (hechizos, clases, razas, trasfondos, opciones y objetos). Nunca se empaqueta ni se sube al repositorio.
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
- **Wikidot en la hoja:** el selector de identidad solo escribe el nombre; el creador paso a paso aplica datos con casillas. Las sugerencias de objetos solo rellenan campos vacíos.

## Fases
### Fase 1: hoja viva con historial (hecha)

### Fase 2: hechizos (hecha)
Catálogo por clase (SRD + wikidot), espacios visuales, preparar arrastrando cartas a huecos tipo videojuego, cartas de hechizo, tiradas de hechizos escaladas al nivel. Detalle y formato de las cartas en `lib/CLAUDE.md`.

### Fase 3: creador de personajes paso a paso (2014)
### Fase 4: edición 2024, alternancia con un botón e importación entre ediciones (asistente de conversión que marca lo que requiere decisión manual)
Plan propuesto el 2026-12-29 (sin empezar; parar al final de cada bloque para que el usuario lo revise):
1. Edición en cada personaje: los guardados quedan en 2014 (migración y test); cálculos según la edición (espacios de Paladín y Explorador desde nivel 1, tabla del Brujo, multiclase); caché de wikidot separada por edición.
2. Hechizos 2024: SRD 5.2.1 en inglés y español oficial (CC-BY-4.0, PDF en dndbeyond.com/srd; pedir permiso antes de descargarlos), wikidot 2024 y las frases nuevas ("Using a Higher-Level Spell Slot", "Cantrip Upgrade").
3. Lector de 2024: clases, subclases, especies, trasfondos, dotes, invocaciones y armas.
4. Creador, subir de nivel y elecciones: subclase a nivel 3, aumentos y dote desde el trasfondo, maestrías de armas, don épico a nivel 19.
5. Cambio de edición: botón con asistente de casillas, en los dos sentidos.
6. Cierre: guía, textos y repaso en el móvil.

- **Fuente 2024:** `dnd2024.wikidot.com`, con otro formato. Probado con páginas de muestra, el lector de 2014 entiende la dote, las armaduras y parte del trasfondo; falla con clase, especie, invocaciones y armas, y en los hechizos pierde nivel, clases y mejora por espacio. Incluye contenido no oficial.
- **Opciones por defecto (propuestas, el usuario aún no las ha confirmado):** edición por personaje; convertir crea una copia y no toca el original; wikidot 2024 se lee en el móvil y nunca se empaqueta; el contenido de 2014 en una hoja 2024 se conserva con una marca (Hexblade no está en wikidot 2024).

### Fase 5: mejoras de compartir (opcional)

## Personaje de prueba: Khorath
- Brujo (Warlock) nivel 5, Hexblade, Pacto de la Hoja, Dracónido, Haunted One. Bonificador de competencia +3. PV máx. 30.
- Atributos (valor / modificador): FUE 18 / **+6 manual** (bonificador de objeto del DM), DES 14 / **+0 manual**, CON 17 / +3, INT 18 / +4, SAB 14 / **+0 manual**, CAR 13 / +1. **Destreza y Sabiduría siempre en +0: no recalcular con la regla normal.**
- Salvaciones con competencia: Sabiduría, Carisma. Habilidades con competencia: Arcanos, Engaño, Sigilo, Supervivencia. Sin pericias.
- CA: armadura de placas **16 + mod. de Fuerza = 22** (regla de la casa). Velocidad 30. **Iniciativa +0.**
- Armas: 2 espadas cortas (1d6 + FUE), Palito (1d2 + FUE; con 20 natural hace 20 de daño). Ataque FUE + COMP = +9.
- Equipo: armadura de placas, 2 espadas cortas, Palito. Bolsa de monedas eliminada.
- Valores esperados: salvación Sab +3 y Car +4, Arcanos +7, Engaño +4, Sigilo +3, Supervivencia +3.
