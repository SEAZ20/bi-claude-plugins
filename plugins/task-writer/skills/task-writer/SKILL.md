---
name: task-writer
description: >-
  Genera en texto plano las tareas para el tablero a partir del trabajo realizado en el chat, con el formato
  "BMP - <micro>: <título>" y una descripción breve. Decide si es un cambio pequeño (solo tareas) o una HU
  (tarea principal + subtareas). Usar cuando el usuario pide crear/redactar las tareas de lo trabajado o
  ejecuta /tareas.
---

# Task Writer

Convierte lo que se hizo en la conversación en tareas listas para copiar al tablero.

## 1. Reunir lo trabajado
- Fuente principal: la conversación actual (análisis, archivos modificados, clases, campos, tests, pruebas).
- Si hay repo git, confirmá los micros tocados con `git status --short`, `git diff --stat` y
  `git log --oneline -10` (solo lectura). No inventes trabajo que no ocurrió.
- Nombre del micro: el del repo trabajado, legible y en el idioma en que lo nombra el equipo
  (ej. `Transfers Service`, `Transfer BFF`). Deducilo del `artifactId` del `pom.xml` o del nombre de la carpeta.
  Para tareas transversales (análisis, mapeo, especificación, pruebas funcionales) usá el nombre de la
  funcionalidad (ej. `Transferencias al exterior`).

## 2. Clasificar
- **HU** (tarea principal + subtareas) si se cumple alguno: hay spec `specs/<HU>.md` o número de HU
  mencionado; se tocaron varios micros (ej. service + BFF); el trabajo tiene varias fases (análisis, mapeo,
  implementación, pruebas unitarias, pruebas funcionales).
- **Cambio pequeño** (solo tareas): bugfix, ajuste puntual, un solo micro, sin spec. Normalmente 1 a 3 tareas.
- Si el usuario forzó el modo (`hu` / `tareas`), respetalo.

## 2.1 Tareas de cierre de desarrollo (versionamiento y pruebas funcionales)
Si en el trabajo hubo **desarrollo** (cambios de código en algún micro), en ambos modos (HU o tareas)
SIEMPRE preguntá con AskUserQuestion (multiSelect) qué tareas de cierre agregar, con estas dos opciones,
ambas marcadas como "(Recomendado)":
- **Versionamiento DEV y QA**: una sola tarea por micro desarrollado que cubre el despliegue/versionamiento
  en ambos ambientes (no una tarea por ambiente).
- **Pruebas funcionales**: una tarea de pruebas funcionales de la funcionalidad.

Se puede combinar en la misma llamada de AskUserQuestion con la pregunta de modo (HU / solo tareas).
Si el usuario no responde o pide no preguntar, agregá ambas por defecto.

Reglas:
- Si ya existe en lo trabajado una tarea de pruebas funcionales, no la dupliques: usá esa.
- Van al final, en este orden: primero versionamiento, después pruebas funcionales.
- Versionamiento usa el nombre del micro; pruebas funcionales usa el nombre de la funcionalidad.
- Si no se hicieron todavía, redactá la descripción igual en pasado impersonal (es lo que se registrará
  al completarla), usando los nombres reales del micro y la funcionalidad.

Formato:
```
BMP - <micro>: Versionamiento en ambientes DEV y QA
Se realizó el versionamiento y despliegue de <micro> en los ambientes de DEV y QA con los cambios de <funcionalidad o ajuste>.

BMP - <funcionalidad>: Pruebas funcionales de <funcionalidad o ajuste>
Se realizaron las pruebas funcionales de <qué se probó>, validando <resultados/escenarios principales>.
```

## 3. Formato (texto plano, sin markdown, sin viñetas, sin numeración)

**Tarea principal (solo en modo HU):** una sola línea, sin número de HU y sin descripción.
```
BMP - <Funcionalidad>: <título de la HU>
```

**Subtarea / tarea:** título + descripción en la línea siguiente; una línea en blanco entre tareas.
```
BMP - <micro o funcionalidad>: <título>
<descripción>
```

Reglas:
- Prefijo siempre `BMP - `.
- Título: `<micro>: <acción sustantivada>` → "Análisis de…", "Mapeo de…", "Incorporación de…",
  "Implementación de…", "Propagación de…", "Pruebas funcionales de…".
- Descripción: 1 o 2 oraciones, pasado impersonal ("Se agregó…", "Se realizó…", "Se revisó…"),
  con nombres técnicos reales del chat (clases, campos, archivos, transacciones). Sin relleno.
- Una tarea por unidad lógica: análisis, especificación, cambio por micro, pruebas unitarias,
  pruebas funcionales. No partir de más ni juntar micros distintos en una tarea.
- Orden cronológico del trabajo.
- Español. La salida final va en un único bloque de código ```text para copiar, sin comentarios extra.

## Ejemplo de referencia (modo HU)

```text
BMP - Transferencias al exterior: Monitoreo de transferencias al exterior

BMP - Transferencias al exterior: Análisis de la librería riskfraudmonitor-client y del patrón de monitoreo
Se revisó el funcionamiento de la librería riskfraudmonitor-client, incluyendo el interceptor @Monitor, entidades, fuentes de datos y transformers. También se analizó su implementación en transferencias locales y avances en efectivo, así como el procesamiento de eventos en riskfraudmonitor-service.

BMP - Transferencias al exterior: Mapeo de tramas y definición de especificación de monitoreo HU 220305
Se realizó el mapeo de las tramas legacy de transferencias al exterior, tanto exitosas como de error, hacia los campos en inglés del diccionario de monitoreo. Se documentaron las fuentes de información, casos de uso, ejemplos y criterios Gherkin en specs/220305-international-transfer-monitor.md.

BMP - Transfers Service: Incorporación de cuenta contable en la respuesta de transferencias al exterior
Se agregó el campo creditAccountingAccount a la respuesta del servicio para transferencias exitosas. Se actualizaron los mappers y las pruebas unitarias correspondientes.

BMP - Transferencias al exterior: Propagación de cuenta contable y código de error del Core en el BFF
Se incorporaron los campos creditAccountingAccount y coreErrorCode en los DTO y modelos de resultado y excepción, permitiendo propagar la información del Core sin modificar el contrato con la aplicación.

BMP - Transfer BFF: Implementación de entidad de monitoreo e integración con @Monitor
Se creó InternationalTransferMonitorData para la transacción 1068 y sus respectivos transformers. Se extendió IdentificationTransformer, se configuró la anotación @Monitor en el controlador y se implementó el contexto de monitoreo en el caso de uso.

BMP - Transferencias al exterior: Implementación de pruebas unitarias para el mapeo de monitoreo
Se incorporaron pruebas para validar el mapeo de eventos exitosos, errores del Core y bancos no encontrados, utilizando el mapper real de la librería. También se actualizaron las pruebas de transformers, use case y adapter.

BMP - Transferencias al exterior: Pruebas funcionales de registro de monitoreo en BIDATOPO
Se realizaron pruebas de transferencias exitosas, en revisión y con errores, validando el registro en BIDATOPO y la información enviada, incluyendo cuenta contable, datos del banco y beneficiario, fecha, hora y códigos de respuesta. Se compararon los resultados con las tramas legacy.
```

## Ejemplo de referencia (modo tareas, cambio pequeño)

```text
BMP - Transfers Service: Corrección de validación de monto en transferencias al exterior
Se corrigió la validación del monto mínimo en el caso de uso de transferencias al exterior y se agregó la prueba unitaria que reproduce el error.

BMP - Transfers Service: Versionamiento en ambientes DEV y QA
Se realizó el versionamiento y despliegue de Transfers Service en los ambientes de DEV y QA con la corrección de la validación de monto mínimo.

BMP - Transferencias al exterior: Pruebas funcionales de validación de monto
Se realizaron las pruebas funcionales de transferencias al exterior con montos por debajo, igual y por encima del mínimo, validando las respuestas del servicio.
```
