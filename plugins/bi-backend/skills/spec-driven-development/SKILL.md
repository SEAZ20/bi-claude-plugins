---
name: spec-driven-development
description: >-
  Metodología spec-driven: no se escribe código sin una spec aprobada. Define cómo el dev pasa la Historia
  de Usuario (HU), los casos de uso y los ejemplos de request/response, y cómo eso se vuelca a una spec
  versionada en specs/<HU>.md (con criterios de aceptación en Gherkin) que guía la implementación y los
  tests. Usar SIEMPRE al iniciar una feature/HU, antes de tocar código, y para validar que lo implementado
  cumple los criterios de aceptación. Se conecta con tdd-java (los criterios se vuelven tests) y con
  commit-pr-writer (los work items #US).
---

# Spec-Driven Development (SDD)

**Regla central: no se escribe código de negocio sin una spec aprobada.** La spec es la fuente de verdad
de qué hay que construir; el test (TDD) y la implementación derivan de ella.

## Cómo se pasa la información de la HU

El dev provee (pegado en el chat o como link al ticket) cuatro cosas:

1. **HU** — id y narrativa (`Como <rol>, quiero <objetivo>, para <beneficio>`).
2. **Casos de uso** — los escenarios a cubrir (happy path + alternativos + errores).
3. **Request** — ejemplo(s) de entrada (path, headers relevantes, body).
4. **Response** — ejemplo(s) de salida: success y errores, con sus códigos de `ResponseEnum`.

Con eso, la IA **completa el template** de `specs/<HU>.md` (ver `references/spec-template.md`), incluyendo
los criterios de aceptación en Gherkin. El dev **revisa y aprueba**. Recién ahí se pasa a TDD + implementación.

Si falta algo (un caso de error, un campo del response), la IA lo marca como pregunta en la spec en vez
de inventarlo.

## Dónde viven

- Una spec por HU en `specs/<HU>.md` (ej. `specs/179226-cuentas-movimientos.md`), versionada en el repo.
- El `<HU>` usa el mismo número de work item que después va en la rama (`feature/#179226_...`) y en el PR.

## Estructura de la spec

Ver `references/spec-template.md`. Secciones: HU, contexto, casos de uso, request, response (success +
errores con códigos), criterios de aceptación (Gherkin), fuera de alcance, preguntas abiertas.

## Flujo

1. Dev pasa HU + casos de uso + request/response.
2. IA completa `specs/<HU>.md` y lista preguntas abiertas si las hay.
3. Dev aprueba la spec.
4. Por cada criterio de aceptación, se escribe primero el test (ver `tdd-java`).
5. Se implementa hasta que todos los criterios pasan.
6. El PR referencia la HU y enlaza la spec.

## Por qué

- Evita que la IA "rellene" comportamiento no acordado.
- Da una base estable para los tests y para revisar (la spec es el criterio objetivo de "terminado").
- Documenta la decisión: la spec queda en el repo junto al código.
