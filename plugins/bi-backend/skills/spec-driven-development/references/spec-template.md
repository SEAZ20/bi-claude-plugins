# Spec — <HU-id> <título corto>

> Estado: borrador | aprobada · Autor IA + revisor: <nombre> · Fecha: <YYYY-MM-DD>

## Historia de Usuario
- **ID:** #<numero>
- **Narrativa:** Como <rol>, quiero <objetivo>, para <beneficio>.

## Contexto
<2-4 líneas: módulo afectado, por qué, dependencias con otros servicios/core.>

## Casos de uso
- CU1 — <happy path>
- CU2 — <alternativo>
- CU3 — <error: condición → resultado>

## Request
- **Método / Path:** `POST /api/v1/...`
- **Headers relevantes:** <los que apliquen>
- **Body de ejemplo:**
```json
{ }
```

## Response
**Success (`200`/`201`):**
```json
{ }
```

**Errores:** (status HTTP + código de `ResponseEnum`)
| Caso | HTTP | code | message |
| :--- | :---: | :---: | :--- |
| <validación> | 422 | 7026 | CAMPO REQUERIDO |
| <no existe>  | 422 | 7030 | USUARIO NO EXISTE |

> Si algún código no existe en `ResponseEnum`, agregarlo al enum primero (ver backend-service-conventions).

## Criterios de aceptación (Gherkin)
```gherkin
Escenario: <happy path>
  Dado <precondición>
  Cuando <acción>
  Entonces <resultado esperado>

Escenario: <error>
  Dado <precondición>
  Cuando <acción inválida>
  Entonces se devuelve 422 con code 7030
```

## Fuera de alcance
- <lo que esta HU NO cubre>

## Preguntas abiertas
- [ ] <pregunta que bloquea o condiciona la implementación>
