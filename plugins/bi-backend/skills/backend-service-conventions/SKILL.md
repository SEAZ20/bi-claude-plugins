---
name: backend-service-conventions
description: >-
  Convenciones del backend service interno/core: patrón Result (ResponseDto<T> / ErrorResponseDto), códigos
  desde ResponseEnum, errores de negocio en HTTP 422, headers de core, logging con ofuscación, hexagonal y
  naming de interfaces. Usar al implementar o modificar código en un repo de tipo service (no BFF).
---

# Backend service conventions

> ⚠️ **PENDIENTE DE COMPLETAR.** Esta skill es un borrador: solo contiene las reglas que ya están en el
> estándar del equipo. Faltan la estructura exacta de `ResponseDto`/`ErrorResponseDto`, la lista de headers
> de core, el formato de logging y ejemplos. **No inventes esos detalles**: copiá el patrón de un módulo
> existente del repo (ver `.ai/project-map/`) y, si no hay ninguno, preguntale al dev.

## Reglas

- **Patrón Result**: toda respuesta es `ResponseDto<T>` (éxito) o `ErrorResponseDto` (error). Nunca devolver
  tipos crudos ni `Map`.
- **Códigos solo desde `ResponseEnum`**. Si falta el código que necesitás, agregalo al enum primero y usalo
  desde ahí. Nunca strings ni números sueltos.
- **Errores de negocio → HTTP `422`** con el código de `ResponseEnum` correspondiente.
- **Hexagonal**: `domain` sin imports de framework ni JPA; `application` con puertos `in`/`out` y casos de uso;
  el framework vive solo en `adapter/` (`adapter/in/web`, `adapter/out/...`).
- **Controllers finos**: sin lógica de negocio; delegan en el puerto de entrada.
- **Interfaces** con prefijo `I` (`IUserService`); la implementación va sin prefijo.
- **Seguridad**: secretos por variables de entorno; sin stack traces ni SQL en las respuestas; datos sensibles
  ofuscados en logs.

## Cómo aplicarla sin la parte pendiente

1. Abrí la ficha del módulo en `.ai/project-map/modules/` y elegí un endpoint existente parecido.
2. Replicá su forma de armar `ResponseDto`, sus headers y su logging.
3. Si el repo no tiene ningún ejemplo, pedile al dev el contrato antes de escribir código.
