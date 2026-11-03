---
name: scan
description: Genera o refresca el mapa del repo en .ai/project-map/ (módulos, endpoints, puertos, auditoría). Invocar a mano con /bi-backend:scan, opcionalmente con --base-package.
disable-model-invocation: true
argument-hint: "[--base-package ec.com.bancointernacional.<servicio>]"
---

Cargá la skill `project-knowledge-graph` y corré el barrido del repo actual siguiendo sus instrucciones.

Argumentos extra para el script: `$ARGUMENTS`. Si ese texto aparece literal o vacío, usá lo que el usuario
escribió después del comando (puede no haber nada).

Después del barrido:
1. Leé `.ai/project-map/overview.md` (no las fichas de todos los módulos).
2. Mostrá un resumen corto: cantidad de módulos, endpoints por módulo y los desvíos que marcó la auditoría.
3. Si el script falla (por ejemplo, no encuentra `src/main/java` o detecta mal el paquete base), explicá la causa
   y proponé el comando con `--base-package` correcto en vez de leer el código a mano.

No hagas commit; avisá que el mapa está listo para commitear.
