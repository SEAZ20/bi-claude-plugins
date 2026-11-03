---
name: bff-mobile-contract
description: >-
  Contrato del BFF hacia la app mobile: respuestas con data / error.displayMessage, headers de app, fechas
  ISO 8601 y sin valores null. Usar al implementar o modificar endpoints en un repo de tipo BFF (no en el
  service interno, que usa backend-service-conventions).
---

# BFF mobile contract

> ⚠️ **PENDIENTE DE COMPLETAR.** Esta skill es un borrador: solo contiene las reglas que ya están en el
> estándar del equipo. Faltan el JSON exacto de éxito y error, la lista de headers de app y cómo se mapean
> los errores del service a `displayMessage`. **No inventes esos detalles**: copiá el patrón de un endpoint
> existente del BFF (ver `.ai/project-map/`) y, si no hay ninguno, preguntale al dev.

## Reglas

- **Respuesta de éxito** dentro de `data`.
- **Respuesta de error** con `error.displayMessage`: un texto pensado para mostrarse al usuario final, nunca
  un mensaje técnico, stack trace ni SQL.
- **Headers de app**, no los de core. No reenviar al cliente mobile los headers internos del service.
- **Fechas en ISO 8601**.
- **Sin `null`** en las respuestas: omitir el campo o usar un valor vacío según el patrón del repo.
- **No mezclar contratos**: el BFF no expone `ResponseDto` del service; lo transforma a este contrato.
- Aplican también las reglas generales: hexagonal, códigos desde `ResponseEnum`, interfaces con prefijo `I`,
  secretos por variables de entorno y datos sensibles ofuscados en logs.

## Cómo aplicarla sin la parte pendiente

1. Abrí la ficha del módulo en `.ai/project-map/modules/` y elegí un endpoint existente parecido.
2. Replicá su forma de armar `data` / `error`, sus headers y el formateo de fechas.
3. Si el repo no tiene ningún ejemplo, pedile al dev el contrato antes de escribir código.
