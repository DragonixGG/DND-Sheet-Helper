# AGENTS.md: Hoja de personaje D&D digital (Android, Flutter)

Archivo maestro del proyecto. Lo lee la skill `/estado`. Mantén la sección "Estado" corta y actualizada en cada avance.

## Estado
- **Fase actual:** Fase 1 (hoja viva con historial) terminada y en pruebas del usuario. `flutter analyze`: sin errores (solo avisos por `material.dart` deprecado en Flutter 3.50). 17 tests pasan.
- **Entorno:** Flutter 3.50.0 en `C:\src\flutter` (no está en el PATH: `$env:Path = "C:\src\flutter\bin;" + $env:Path`). SDK de Android mínimo instalado (ver "Cómo compilar").
- **Hecho:** modelo, reglas, dados, i18n EN/ES/mixto, guardado JSON local con migraciones, historial con razón y deshacer, pantallas (Hoja, Combate, Equipo, Dados, Historial, Ajustes), exportar/importar, skill `/estado`, Graphify local.
- **APK:** el usuario confirmó que se instala y abre bien (2026-11-19). Última versión enviada: dados dibujados + animación de tirada (sin confirmar su funcionamiento).
- **Interacción:** Hoja y Combate solo editan al tocar (sin tiradas). **Todas las tiradas están en la pestaña Dados**: ventaja/desventaja global, tiradas rápidas (iniciativa, atributos, salvaciones, habilidades), ataque y daño de cada arma, dados libres (d4..d100 dibujados, cantidad, modificador, fórmula) e historial de tiradas. El resultado sale en una ventana con un dado dibujado que rueda (se desactiva en Ajustes).
- **Armas:** ataque `FUE + COMP` (+9), daño dado + FUE (`1d6+STR`); el Palito hace 20 con 20 natural. Botón "Añadir arma" en Combate (por defecto `STR + PROF`). Migración de datos v1→v2 (en `AppState.migrate`) corrige las guardadas con `CAR + COMP`.
- **Equipo:** lista simple sin interruptores; todo lo anotado se considera equipado y todas las armas salen en Ataques. Notas sin cambios (no tocar).
- **Hechizos (info):** el bonificador de competencia también aplica: ataque = competencia + CAR (+4), CD = 8 + competencia + CAR (12). La característica de lanzamiento del Brujo es Carisma. Sin implementar (Fase 2).
- **Reglas de trabajo del usuario:** enviar el APK solo en actualizaciones grandes o funciones a probar; actualizar AGENTS.md y Graphify solo cuando lo pida.
- **Siguiente:** que el usuario pruebe la animación; Fase 2 (hechizos: catálogo, espacios visuales, equipar/preparar, cartas).
- **Pendientes:** fases 2 a 5; color del dracónido, pacto y recursos (se editan en la app); migrar de `material.dart` a `material_ui` (opcional).

## Graphify (local)
Grafo en `graphify-out/` (no editar a mano). Actualizar tras cambios de código: `python -m graphify update .` (solo AST, sin LLM). El servidor MCP de la nube no tiene repositorios: usar el grafo local.

## Estructura del código (lib/)
- `models/character.dart`: Character, Item, Trait, ChangeEntry (JSON y get/set por id de campo).
- `logic/rules.dart`: cálculos (modificadores, CA, salvaciones, habilidades, fórmulas STR/DEX/PROF). `logic/dice.dart`: tirador.
- `state/app_state.dart`: AppState (ChangeNotifier), AppScope, guardado en `dnd_sheet.json`, historial, tiradas.
- `i18n/l10n.dart`: textos EN/ES; `L.t` = títulos, `L.d` = descripciones (mixto: títulos EN, texto ES).
- `ui/`: `home_page` (5 pestañas), `sheet_tab`, `combat_tab`, `gear_tab` + `item_edit_page`, `dice_tab` (todas las tiradas), `history_tab`, `settings_page`, `widgets.dart` (diálogos genéricos `editFields`, `askReason`, `showRoll`), `die_widget.dart` (dados dibujados `DieShape`/`DieButton` y animación `RollingDie`).
- `logic/dice.dart`: `RollResult` guarda `dieSides` y `dieValue` (primer dado) para la animación.
- Tests (`test/`): `rules_test.dart` (valores de Khorath, fórmulas, dados), `migration_test.dart`, `die_widget_test.dart` (dibujo y animación).

## Cómo compilar
- SDK de Android mínimo (sin Android Studio) en `%LOCALAPPDATA%\Android\Sdk`: cmdline-tools, platform-tools, platforms;android-36, build-tools;36.0.0, ndk;28.2.13676358, CMake 3.22.1 (este último lo bajó Gradle). Instalar paquetes con `cmdline-tools\latest\bin\android.exe sdk install '<paquete>'` (sdkmanager.bat parte los nombres por el `;`).
- La ruta tiene "ó" (Programación): el compilador de Dart falla. **Compilar siempre desde una unidad `subst` sin acentos**:
```
subst P: "C:\Users\Usuario\Documents\Programación\opencode proyects"
cd "P:\proyect 2"; flutter build apk --release
subst P: /D
```
- `android/gradle.properties` lleva `android.overridePathCheck=true` y `kotlin.incremental=false` por lo mismo.
- APK: `build\app\outputs\flutter-apk\app-release.apk` (firmado con clave de depuración; vale para uso personal).
- Plugins: file_picker 13 (`FilePicker.pickFiles()` devuelve lista) y share_plus 13 (`SharePlus.instance.share(ShareParams(...))`).
- Para el móvil usar `flutter build apk --release --split-per-abi` y enviar `app-arm64-v8a-release.apk` (~16,6 MB; el universal de 47,7 MB supera el límite de 30 MB de envío).
- Tests: `flutter test` (17 pasan). `flutter analyze`: solo avisos por `material.dart` deprecado.
- Enviar APK al usuario solo en actualizaciones grandes o funciones a probar.

## Registro de desarrollo
- 2026-11-18: plan creado y decisiones tomadas; Destreza y Sabiduría confirmadas en +0 manual, iniciativa +0 confirmada; añadido tirador de dados; PLAN.md sustituido por AGENTS.md.
- 2026-11-19: Flutter no estaba instalado; se descarga el SDK oficial a C:\src\flutter. Escrita la Fase 1 completa a mano. Instalado SDK de Android mínimo; plugins actualizados (file_picker 13, share_plus 13); APK release compilado vía `subst`. El usuario instaló y confirmó que funciona.
- 2026-11-19: modo edición con iconos 🎲/✏️ (luego eliminado); armas a `FUE + COMP` y daño + FUE con migración v1→v2; Equipo como lista simple sin interruptores; botón "Añadir arma"; todas las tiradas movidas a la pestaña Dados (Hoja y Combate solo editan); dados dibujados (arregla el texto "d20" partido en "D2"/"0") y animación de tirada con interruptor en Ajustes; 17 tests.

## Decisiones tomadas
- **Plataforma:** Flutter, solo Android por ahora.
- **Contenido:** SRD 5.1 y 5.2 de serie (licencia CC-BY-4.0) + importar datos propios por archivo JSON. No se empaqueta contenido con copyright.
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

### Fase 2: hechizos
Catálogo por clase, espacios visuales, equipar/preparar hechizos tipo videojuego, cartas de hechizo (formato abajo).

### Fase 3: creador de personajes paso a paso (2014)
### Fase 4: edición 2024, alternancia con un botón e importación entre ediciones (asistente de conversión que marca lo que requiere decisión manual)
### Fase 5: mejoras de compartir (opcional)

## Tirador de dados (Fase 1)
- Dados d4, d6, d8, d10, d12, d20, d100; varios dados y modificador (ej. `2d6+3`).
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
- Colores: Evocación rojo, Abjuración azul, Ilusión morado, Encantamiento magenta, Conjuración ámbar, Nigromancia verde (resto por definir).

## Personaje de prueba: Khorath
- Brujo (Warlock) nivel 5, Hexblade, Pacto de la Hoja, Dracónido, Haunted One. Bonificador de competencia +3. PV máx. 30.
- Atributos (valor / modificador): FUE 18 / **+6 manual** (bonificador de objeto del DM), DES 14 / **+0 manual**, CON 17 / +3, INT 18 / +4, SAB 14 / **+0 manual**, CAR 13 / +1. **Destreza y Sabiduría siempre en +0: no recalcular con la regla normal.**
- Salvaciones con competencia: Sabiduría, Carisma. Habilidades con competencia: Arcanos, Engaño, Sigilo, Supervivencia. Sin pericias.
- CA: armadura de placas **16 + mod. de Fuerza = 22** (regla de la casa). Velocidad 30. **Iniciativa +0.**
- Armas: 2 espadas cortas (1d6 + FUE), Palito (1d2 + FUE; con 20 natural hace 20 de daño). Ataque FUE + COMP = +9.
- Equipo: armadura de placas, 2 espadas cortas, Palito. Bolsa de monedas eliminada. Hechizos ignorados por ahora (Fase 2).
- Valores esperados: salvación Sab +3 y Car +4, Arcanos +7, Engaño +4, Sigilo +3, Supervivencia +3.
