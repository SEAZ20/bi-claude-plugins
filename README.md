# bi-claude-plugins

Marketplace interno de plugins de Claude Code del equipo backend. Contiene:

- **`bi-backend`**: el estándar de IA para los repos Java (Spring Boot / Quarkus, hexagonal, service o BFF).
- **`task-writer`**: redacta las tareas del tablero a partir de lo trabajado en el chat (ver más abajo).

## Instalación (una vez por dev)

En Claude Code:

```
/plugin marketplace add <org>/bi-claude-plugins
/plugin install bi-backend@bi-standards
```

`<org>` es el usuario u organización de GitHub donde está este repo. Reiniciá Claude Code y verificá que
`/bi-backend:` muestre `init`, `scan` y `spec`.

El repo puede ser privado: Claude Code lo clona con tus credenciales de Git. Si `git clone` de este repo funciona
en tu terminal, la instalación también funciona.

Para probarlo sin subir nada: `/plugin marketplace add C:/ruta/a/bi-claude-plugins`.

### Que el equipo lo reciba automáticamente

En cada repo Java del equipo, agregá esto a `.claude/settings.json` y commitealo:

```json
{
  "extraKnownMarketplaces": {
    "bi-standards": {
      "source": { "source": "github", "repo": "<org>/bi-claude-plugins" }
    }
  },
  "enabledPlugins": {
    "bi-backend@bi-standards": true
  }
}
```

Cuando alguien abra ese repo en Claude Code y marque la carpeta como confiable, Claude Code le ofrece instalar el
marketplace y el plugin.

### Actualizar

```
/plugin marketplace update bi-standards
```

Después, en una terminal, `claude plugin update bi-backend@bi-standards`, y reiniciá Claude Code.

## Qué trae

| Pieza | Qué hace |
| :--- | :--- |
| Hook `SessionStart` | Al abrir Claude Code en un repo Java (`pom.xml` / `build.gradle`) inyecta las reglas del equipo y avisa si el mapa del repo falta o está desactualizado. En repos que no son Java no hace nada. |
| 11 skills | `spec-driven-development`, `tdd-java`, `code-review`, `commit-pr-writer`, `git-workflow`, `java-collections-guide`, `project-knowledge-graph`, `sonarqube-remediation`, `checkmarx-remediation`, `backend-service-conventions`*, `bff-mobile-contract`*. Se cargan solas según la tarea, o a mano con `/bi-backend:<skill>`. |
| 4 agentes | Un modelo por fase: `bi-planner` (Opus: plan, spec, decisiones), `bi-explorer` (Haiku: explorar, solo lectura), `bi-reviewer` (Haiku: revisar el diff contra `dev`), `bi-implementer` (Sonnet: implementar con TDD). Ninguno hace commit: lo hace la sesión principal con `commit-pr-writer`. |
| `/bi-backend:init` | Prepara un repo: detecta stack y tipo (service/BFF), escribe los comandos reales en `CLAUDE.md`, crea `specs/` y genera el mapa. |
| `/bi-backend:scan` | Regenera `.ai/project-map/`. |
| `/bi-backend:spec <HU>` | Crea `specs/<HU>.md` desde el template y espera aprobación antes de codear. |

\* Borradores: tienen solo las reglas generales. **Hay que completarlos** con el contrato real (estructura de
`ResponseDto`, headers, ejemplos JSON).

## Plugin `task-writer`

Redacta las tareas del tablero a partir de lo trabajado en el chat, en texto plano listo para copiar
(formato `BMP - <micro>: <título>` + descripción breve).

```
/plugin install task-writer@bi-standards
```

- `/task-writer:tareas [hu|tareas]` → `hu`: tarea principal + subtareas; `tareas`: solo tareas; vacío: detecta y pregunta.
- Si hubo desarrollo, pregunta si agregar las tareas de cierre **Versionamiento en ambientes DEV y QA**
  (una por micro) y **Pruebas funcionales** (ambas recomendadas).

## Qué queda en cada repo (no en el plugin)

Lo genera `/bi-backend:init` una vez por repo y se commitea:

- `CLAUDE.md` → sección `## Repo (bi-backend)` con el tipo (service/BFF) y los comandos reales.
- `.ai/project-map/` → mapa del repo (se refresca con `/bi-backend:scan`).
- `specs/` → una spec por HU.

## Cómo publicar cambios

1. Editá lo que corresponda en `plugins/<plugin>/` (en `bi-backend`: reglas en `rules/core-rules.md`, skills en `skills/`).
2. Subí `version` en `plugins/<plugin>/.claude-plugin/plugin.json` (semver).
3. Validá: `claude plugin validate .`
4. PR → merge. Cada dev lo recibe con `/plugin marketplace update bi-standards`.

## Requisitos

- Claude Code con soporte de plugins.
- En Windows, Git Bash (el hook y el mapa son scripts bash).
