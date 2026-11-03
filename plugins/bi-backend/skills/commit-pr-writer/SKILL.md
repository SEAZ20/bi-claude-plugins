---
name: commit-pr-writer
description: >-
  Redacta el mensaje de commit en Conventional Commits a partir de los cambios aplicados y completa el
  template de Pull Request del equipo (descripción, tipo de cambio, work items #US, request/response de
  ejemplo). Usar al cerrar una tarea, antes de abrir o actualizar un PR. Se apoya en el diff (ver
  code-review) y en la HU/spec (ver spec-driven-development). Respeta la estrategia de un commit por PR de
  git-workflow.
---

# Commit & PR Writer

Convierte lo que se hizo en (a) un mensaje de commit estándar y (b) el template de PR completo. La
descripción sale del **diff real** y de la **HU/spec**, no de suposiciones.

## Conventional Commits
Formato: `<tipo>(<alcance opcional>): <descripción corta>`

- **Tipos:** `feat`, `fix`, `perf`, `refactor`, `chore`, `docs`, `test`.
- **Alcance:** el módulo afectado (ej. `cajas`, `login`, `database`).
- **Descripción:** imperativo, en minúscula, sin punto final. Concisa pero específica.

Es obligatorio porque de estos títulos se **generan las Release Notes automáticamente**.

Ejemplos:
- `feat(cajas): agrega modulo de administracion y operaciones CRUD`
- `fix(login): corrige validacion con tokens expirados`
- `perf(database): mejora tiempo de respuesta en consulta de movimientos`
- `chore(deps): actualiza spring boot a 3.2.0`

## Template de PR
Completar siempre:

```markdown
## Descripción
[Qué hace este PR, en claro. Derivado del diff y la HU.]

## Tipo de cambio
- [ ] Nueva funcionalidad (feature)
- [ ] Corrección de bug (fix)
- [ ] Cambio que rompe compatibilidad (breaking change)
- [ ] Mantenimiento / Tarea técnica (chore)

## Work Items relacionados
- Feature: #[Número]
- Task/User Story: #[Número]

## Pruebas
**Request de ejemplo:**
`{ ... }`
**Response esperado:**
`{ "code": "200", "message": "Operación exitosa" }`

## Capturas de pantalla (si aplica)
[...]
```

## Reglas
- Un PR = una unidad coherente. Si el diff mezcla cosas no relacionadas, sugerí separarlo.
- El `#US` del template y de la rama (`feature/#US_...`) deben coincidir con la HU/spec.
- Marcá "breaking change" si el cambio rompe compatibilidad (dispara nueva versión de API; ver versionado).
- Tomá los ejemplos de request/response de la spec o de los tests, no inventados.
