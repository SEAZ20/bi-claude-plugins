---
name: init
description: Prepara el repo actual para el estándar del equipo (tipo service/BFF, comandos, carpeta specs y mapa). Invocar a mano con /bi-backend:init, una vez por repo.
disable-model-invocation: true
---

Prepará el repo actual para trabajar con el plugin `bi-backend`. Hacé esto en orden y mostrá qué encontraste
antes de escribir archivos:

1. **Verificá que sea un repo Java** (`pom.xml`, `build.gradle` o `build.gradle.kts`). Si no lo es, avisá y pará.
2. **Detectá el stack**: Maven o Gradle (y si hay wrapper `mvnw`/`gradlew`), Spring Boot o Quarkus (por las
   dependencias del build), y el paquete base bajo `src/main/java`.
3. **Determiná si es service interno o BFF mobile.** Buscá señales del contrato (uso de `ResponseDto`/
   `ErrorResponseDto` y headers de core → service; `data`/`error.displayMessage` y headers de app → BFF) y el
   nombre del repo. Si no queda claro, preguntá. No asumas.
4. **Escribí la sección del repo en `CLAUDE.md`** (raíz). Si el archivo ya existe, agregá o actualizá solo una
   sección `## Repo (bi-backend)`, sin tocar el resto; si no existe, crealo con esa sección. Contenido:
   - Tipo: `service` o `BFF` → qué skill de contrato aplica (`backend-service-conventions` o `bff-mobile-contract`).
   - Stack detectado y paquete base.
   - Comandos reales de build, test, verify y run local según el build tool y el framework
     (por ejemplo `./mvnw quarkus:dev` en Quarkus, `./mvnw spring-boot:run` en Spring Boot).
   Si `CLAUDE.md` es un symlink a `AGENTS.md` (de la instalación vieja con `install.sh`), avisá antes de editarlo.
5. **Creá `specs/`** con un `.gitkeep` si no existe.
6. **Generá el mapa** cargando la skill `project-knowledge-graph` y corriendo su barrido.
7. Cerrá con la lista de archivos creados o modificados y el commit sugerido:
   `chore(ai): prepara el repo para el estándar bi-backend`. No hagas el commit vos.
