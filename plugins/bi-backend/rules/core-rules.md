# Estándar backend del equipo (plugin bi-backend)

## Contexto
- Java con **Spring Boot** y **Quarkus**, **arquitectura hexagonal**, paquete base `ec.com.bancointernacional.*`.
- Dominio bancario. Un repo es **service** interno/core **o** **BFF** del canal mobile. **No comparten contrato.**

## Antes de tocar código
1. Leé `.ai/project-map/overview.md` para ubicarte en el repo.
2. Abrí la ficha del módulo afectado en `.ai/project-map/modules/<modulo>.md` antes de modificarlo.
3. Cargá la skill que corresponda (lista abajo). No reimplementes lo que ya está en una skill.

## Reglas siempre activas
- **Patrón Result**: respuestas con `ResponseDto<T>` / `ErrorResponseDto`. Nunca tipos crudos ni mapas.
- **Códigos solo desde `ResponseEnum`**. Si falta el que necesitás, agregalo al enum primero. Error de negocio → HTTP `422`.
- **Hexagonal**: las dependencias apuntan hacia adentro. El `domain` no importa framework ni JPA. El framework vive solo en `adapter/`.
- **No mezclar contratos**: el service interno usa `ResponseDto` + headers de core; el BFF usa `data`/`error.displayMessage` + headers de app + fechas ISO 8601. Usá la skill correcta según el repo.
- **Seguridad**: secretos por variables de entorno (nunca hardcode); sin stack traces ni SQL en las respuestas; ofuscar datos sensibles en logs.
- **Interfaces** prefijadas con `I` (`IUserService`); la implementación va sin prefijo.
- **Tests**: TDD; unit test en la capa de aplicación; ≥80% en módulos críticos.
- **Commits** en Conventional Commits; rama desde `dev` y commit con confirmación previa, sin PR (`commit-pr-writer`).

## Qué camino según la tarea
| Tipo de tarea | Camino |
| :--- | :--- |
| Feature / HU nueva | Exploración (`bi-explorer`) → spec y plan (`bi-planner`, `spec-driven-development`) → mapa → test primero e implementación (`bi-implementer`, (`tdd-java`) → implementación (`backend-service-conventions` / `bff-mobile-contract` / `java-collections-guide`) → auto-review (`bi-reviewer`, `code-review`) → Sonar/Checkmarx → rama desde `dev` y commit con confirmación previa, sin PR (`commit-pr-writer`) → merge (`git-workflow`). No se codea sin spec aprobada. |
| Bugfix | Test que reproduce el bug → mapa → fix → review → estática → commit/PR → merge. Sin spec de HU; referenciá el bug. |
| Hotfix de producción | Rama `hotfix/` desde `master` → test → fix mínimo → review → commit/PR → merge a `master`+`dev`+`testing`. |
| Refactor / deuda técnica | Sin spec nueva; apoyate en tests existentes (agregá si faltan) → refactor → review → commit `refactor:`. No cambia comportamiento. |
| Remediar Sonar / Checkmarx | Hallazgo → fix de la causa → corré tests → review → commit `fix:`/`chore:`. |
| Revisar PR ajeno | Solo `code-review` sobre el diff → veredicto. No implementás. |
| Repo nuevo / desconocido | `project-knowledge-graph` primero: mapeá antes de codear. |
| Docs / chore menor | Cambio → commit `docs:`/`chore:`. Sin spec ni tests. |

Siempre: si tocaste código de negocio → tests + auto-review. ¿Service o BFF? Si dudás, resolvelo con
`project-knowledge-graph` (o mirá el `CLAUDE.md` del repo) antes de elegir el contrato.

## Agentes y modelo por fase
Delegá cada fase al agente del plugin; cada uno corre con su modelo fijo.

| Agente | Modelo | Fase |
| :--- | :--- | :--- |
| `bi-planner` | Opus | Plan, spec (`specs/<HU>.md`) y decisiones de diseño. No implementa. |
| `bi-explorer` | Haiku | Explorar/leer el repo (solo lectura). |
| `bi-reviewer` | Haiku | Revisar el diff contra `dev` y dar veredicto (solo lectura). |
| `bi-implementer` | Sonnet | Implementar con TDD a partir de la spec aprobada. No commitea. |

Orden: `bi-explorer` → `bi-planner` (el dev aprueba la spec) → `bi-implementer` → `bi-reviewer` → la
sesión principal crea la rama y hace el commit con `commit-pr-writer` (muestra usuario de git y mensaje, y
pregunta antes). Ningún agente hace commit, push ni PR.

## Skills del plugin (se cargan on-demand)
`backend-service-conventions`, `bff-mobile-contract`, `spec-driven-development`, `tdd-java`, `git-workflow`,
`commit-pr-writer`, `code-review`, `java-collections-guide`, `project-knowledge-graph`,
`sonarqube-remediation`, `checkmarx-remediation`.

Comandos (se invocan a mano): `/bi-backend:init` (prepara el repo), `/bi-backend:scan` (regenera el mapa), `/bi-backend:spec <HU>` (crea la spec).
