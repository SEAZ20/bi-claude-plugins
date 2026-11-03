---
name: code-review
description: >-
  Revisión de código acotada SOLO a los cambios aplicados en el PR (el diff contra la rama destino), no al
  repo completo. Aplica un checklist alineado a las convenciones del equipo (contrato correcto service/BFF,
  ResponseEnum, hexagonal, tests, seguridad, performance, logging) y produce una evaluación con veredicto.
  Usar antes de abrir un PR (auto-review) o al revisar el PR de otra persona. Para el mensaje de commit y
  el template usar commit-pr-writer.
---

# Code Review (acotado al diff)

Revisá **solo el diff** del PR contra la rama destino, no todo el repo:

```bash
git diff --merge-base origin/dev    # o la rama destino que corresponda
```

## Checklist

**Contrato**
- ¿Usa el contrato correcto del repo? Service → `ResponseDto`/`ErrorResponseDto`; BFF → `data`/`error`/`displayMessage`. Sin mezclar.
- Códigos de error desde `ResponseEnum` (no hardcodeados). Error de negocio → `422`.

**Arquitectura (hexagonal)**
- Dependencias hacia adentro; `domain` sin imports de framework/JPA.
- Lógica de negocio en `application`, no en controllers ni adapters.
- Acceso a datos detrás de un puerto `out`.

**Tests**
- ¿Hay tests para el comportamiento nuevo/modificado? ¿Cubren los caminos de error?
- ¿Pasan? ¿Se mantiene la cobertura en módulos críticos?

**Seguridad**
- Sin secretos hardcodeados (env vars). Sin stack traces/SQL en respuestas. Datos sensibles ofuscados en logs.
- Input validado y sanitizado.

**Performance**
- Sin N+1 ni queries en loops. Índices en FKs/campos consultados. Colección adecuada (ver java-collections-guide).

**Logging y convenciones**
- Eventos a core/externos con `LOG_BI`. Niveles de log correctos. Naming (interfaces con `I`).
- Endpoints públicos documentados (OpenAPI). Versionado en path.

## Evaluación (output)

Devolvé un resumen así:

```
Veredicto: APROBAR | CAMBIOS REQUERIDOS | BLOQUEANTE

Por categoría (✅/⚠️/❌):
- Contrato:      ✅
- Arquitectura:  ⚠️  <detalle + archivo:línea>
- Tests:         ❌  <falta test del caso 422>
- Seguridad:     ✅
- Performance:   ✅
- Convenciones:  ⚠️  <detalle>

Hallazgos accionables (priorizados):
1. [BLOQUEANTE] ...
2. [MAYOR] ...
3. [MENOR] ...
```

## Reglas
- No revises ni comentes código fuera del diff.
- Cada hallazgo apunta a `archivo:línea` y propone el arreglo concreto.
- Separá lo bloqueante (rompe contrato/seguridad/tests) de lo opinable (estilo).
