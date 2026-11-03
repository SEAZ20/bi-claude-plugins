---
name: spec
description: Crea la spec de una HU en specs/<HU>.md a partir del template del equipo (SDD) y espera aprobación antes de codear. Invocar a mano con /bi-backend:spec <HU-id> [título].
disable-model-invocation: true
argument-hint: "<HU-id> [título corto]"
---

Cargá la skill `spec-driven-development` y creá la spec de la HU indicada.

HU y título: `$ARGUMENTS`. Si ese texto aparece literal o vacío, usá lo que el usuario escribió después del comando.

Pasos:
1. Si no vino el id de la HU, pedilo y no sigas.
2. Para completar la spec necesitás las cuatro piezas que define la skill: narrativa de la HU, casos de uso,
   request de ejemplo y response de ejemplo (success + errores). Si no están en la conversación, pedilas
   en un solo mensaje antes de escribir.
3. Ubicate con `.ai/project-map/overview.md` y la ficha del módulo afectado para completar el contexto.
4. Creá `specs/<HU-id>-<titulo-en-kebab-case>.md` usando `references/spec-template.md` de la skill
   `spec-driven-development`, con estado **borrador**. Los códigos de error tienen que existir en
   `ResponseEnum`; si alguno falta, anotalo en "Preguntas abiertas" en vez de inventarlo.
5. Mostrá las preguntas abiertas y esperá la aprobación. **No escribas tests ni código hasta que el dev apruebe.**
