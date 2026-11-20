---
name: estado
description: Resumen corto del avance del proyecto de la hoja de personaje D&D (lo hecho y lo pendiente), leyendo AGENTS.md y el grafo local de Graphify. Úsalo cuando el usuario escriba /estado.
disable-model-invocation: true
---

# /estado

Da un resumen **corto** (máximo ~10 líneas) de lo hecho y lo que queda. Gasta pocos tokens: no leas código ni archivos grandes.

## Pasos
1. Lee solo las secciones `## Estado` y `## Registro de desarrollo` de `AGENTS.md` (usa Grep con contexto o Read con `limit`, no el archivo entero).
2. Graphify es **local**: si existe `graphify-out/GRAPH_REPORT.md`, lee solo sus primeras ~25 líneas (Read con `limit: 25`) para el tamaño del grafo y los nodos principales. No uses el servidor MCP de Graphify (no tiene repositorios). Si el archivo no existe, di "Graphify: sin grafo (ejecuta `python -m graphify update .`)".
3. Responde en español con este formato:
   - **Hecho:** viñetas cortas.
   - **Pendiente:** viñetas cortas, la siguiente acción primero.
   - **Graphify:** una línea.
4. No modifiques archivos. Si algo en AGENTS.md parece desactualizado, dilo en una línea al final.
