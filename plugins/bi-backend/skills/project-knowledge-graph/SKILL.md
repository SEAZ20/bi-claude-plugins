---
name: project-knowledge-graph
description: >-
  Barre un repositorio de backend Java hexagonal y genera un mapa de conocimiento compacto y versionado
  en .ai/project-map/ (overview.md, graph.mmd, index.json y modules/<modulo>.md). Usar SIEMPRE al
  empezar a trabajar en un repo (sobre todo uno avanzado/desconocido) para ubicarse sin leer todo el
  código, y para refrescar el mapa después de cambios estructurales. El barrido lo hace el script
  determinístico scripts/scan.sh (no se leen los archivos uno por uno: ahorra tokens). En tareas
  posteriores, leer primero .ai/project-map/overview.md y luego solo la ficha del módulo afectado en
  .ai/project-map/modules/, en vez de re-escanear el repo.
---

# Project Knowledge Graph

Genera y mantiene un **mapa del repo** que sirve de base de conocimiento para las demás tareas. La idea
central: un **script determinístico** (`scripts/scan.sh`) extrae la estructura y emite archivos
compactos; el modelo lee esos archivos, no el código fuente completo. Eso es lo que ahorra tokens.

## Cuándo correr el barrido

- La primera vez que se trabaja en el repo (especialmente uno avanzado o que no conocés).
- Después de cambios estructurales: módulos nuevos, endpoints nuevos, cambios de puertos/adapters.
- Si `.ai/project-map/overview.md` no existe o su `commit` no coincide con el `HEAD` actual.

## Cómo generar el mapa

El script vive en esta skill, no en el repo. Corrélo desde la raíz del repo con la ruta del
**directorio base de esta skill** (Claude Code la informa al cargarla):

```bash
bash "<directorio base de esta skill>/scripts/scan.sh" --root .
# si no detecta bien el paquete base:
bash "<directorio base de esta skill>/scripts/scan.sh" --root . --base-package ec.com.bancointernacional.<servicio>
```

El script detecta el paquete base (`ec.com.bancointernacional.*`), descubre los módulos, clasifica los
archivos por capa hexagonal y escribe en `.ai/project-map/`:

- `overview.md` — índice chico del repo. **Leer primero.**
- `graph.mmd` — grafo Mermaid de módulos, flujo hexagonal y llamadas a core/DB.
- `index.json` — índice máquina por módulo (capas, endpoints, códigos, dependencias, punteros a archivos).
- `modules/<modulo>.md` — ficha por módulo. **Abrir solo la del módulo de la tarea.**

## Cómo usar el mapa en tareas posteriores

1. Leé `.ai/project-map/overview.md` para ubicarte.
2. Abrí únicamente `.ai/project-map/modules/<modulo>.md` del módulo que vas a tocar.
3. Si necesitás el panorama de dependencias, mirá `graph.mmd`; para consultas programáticas, `index.json`.
4. **No** re-escanees el repo entero para una tarea puntual.

## Refresh

El script no tiene modo incremental: siempre regenera `.ai/project-map/` completo. Es rápido (solo
`find`/`grep`), así que después de cambios estructurales simplemente volvé a correrlo.

## Auditoría incluida

El barrido marca desvíos de convención en el `overview.md`/`index.json`:
- archivos de `domain/` que importan framework o JPA (rompen la regla de dependencia hexagonal),
- posible lógica de negocio en controllers (`adapter/in/`).

No detecta endpoints sin OpenAPI ni códigos fuera de `ResponseEnum`: eso se revisa con `code-review`.

## Carpetas excluidas del barrido

El script ignora automáticamente todas las carpetas ocultas y las carpetas de herramientas de IA,
evitando que artefactos de configuración contaminen el mapa del código fuente:

| Tipo | Ejemplos |
| :--- | :--- |
| Carpetas ocultas (`.` prefix) | `.git`, `.idea`, `.vscode`, cualquier otra `.*` |
| Herramientas de IA | `.claude`, `.gemini`, `.kilo`, `.ai` |
| CI/CD | `.github` |

Estas exclusiones aplican en todos los niveles del árbol de directorios: si `src/main/java` aparece
dentro de una de estas carpetas, también se descarta.

## Notas

- El mapa se **commitea** al repo. Así cualquier sesión o cualquier IA lo reusa (el chat no tiene memoria
  entre conversaciones).
- El script usa solo herramientas POSIX (bash, find, grep, sed, awk); en Windows corre en Git Bash. No
  requiere instalar nada.
- Para repos BFF, el mismo barrido aplica; la diferencia de contrato la maneja la skill `bff-mobile-contract`.
