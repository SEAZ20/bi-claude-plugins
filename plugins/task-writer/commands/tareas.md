---
description: Genera las tareas del tablero (principal + subtareas o solo tareas) a partir de lo trabajado en este chat
argument-hint: "[hu|tareas]"
---

Cargá la skill `task-writer` y seguila al pie de la letra para generar las tareas de lo trabajado en esta
conversación.

Modo pedido por el usuario: `$ARGUMENTS`

- Si es `hu` → generá tarea principal + subtareas.
- Si es `tareas` → generá solo tareas (sin tarea principal).
- Si está vacío → clasificá según la skill, decí en una línea qué detectaste y por qué, y preguntá con
  AskUserQuestion si genera "Tarea principal + subtareas" o "Solo tareas" (la opción detectada primero,
  marcada como recomendada). Después generá.
- Si hubo desarrollo (cambios de código), preguntá además (en la misma llamada a AskUserQuestion si
  corresponde) si agregar las tareas de cierre "Versionamiento DEV y QA" y "Pruebas funcionales", según la
  sección 2.1 de la skill. Esto aplica en cualquier modo, también con `hu` o `tareas`.

La salida final es un único bloque de texto plano listo para copiar, sin nada más alrededor salvo esa línea
de clasificación.
