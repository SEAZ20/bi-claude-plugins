---
name: commit-pr-writer
description: >-
  Define la nomenclatura de la rama y del commit, y el flujo para crearlos: la rama se crea desde dev
  (feature/numeroHU_nombre-rama), el commit sigue Conventional Commits, se hace con el usuario de git
  del dev, sin atribuciones a la IA, y SIEMPRE se muestra el usuario y el mensaje y se pregunta antes de
  commitear. NO crea Pull Requests. Usar al iniciar una tarea (crear la rama) y al cerrarla (commit).
  Se apoya en el diff (ver code-review) y en la HU/spec (ver spec-driven-development).
---

# Rama y Commit

Este skill solo cubre **crear la rama** y **hacer el commit**. **No se crea el Pull Request**: el PR lo
abre el dev manualmente.

## 1. Rama

- Siempre se crea **a partir de `dev`** (actualizada: `git fetch` y partir de `origin/dev`).
- Nomenclatura: `feature/<numero_hu>_<nombre-rama>`
  - `<numero_hu>`: número de la HU / work item (sin `#`), el mismo de la spec (`specs/<HU>.md`).
  - `<nombre-rama>`: descriptivo, en minúsculas, palabras separadas por guion (kebab-case), sin tildes.
  - Ejemplo: `feature/179226_cuentas-movimientos`
- Para hotfix/release la nomenclatura es la de `git-workflow` (`hotfix/vX.Y.Z`, `release/vX.Y.Z`).
- Si no se conoce el número de HU, **preguntarlo**; no inventarlo.

```bash
git fetch origin
git switch -c feature/179226_cuentas-movimientos origin/dev
```

## 2. Mensaje de commit (Conventional Commits)

Formato: `<tipo>(<alcance opcional>): <descripción corta>`

- **Tipos:** `feat`, `fix`, `perf`, `refactor`, `chore`, `docs`, `test`.
- **Alcance:** el módulo afectado (ej. `cajas`, `login`, `database`).
- **Descripción:** imperativo, en minúscula, sin punto final. Concisa pero específica.
- Se redacta a partir del **diff real** y de la HU/spec, no de suposiciones.
- Un commit = una unidad coherente. Si el diff mezcla cosas no relacionadas, sugerir separarlo.

Ejemplos:
- `feat(cajas): agrega modulo de administracion y operaciones CRUD`
- `fix(login): corrige validacion con tokens expirados`
- `perf(database): mejora tiempo de respuesta en consulta de movimientos`
- `chore(deps): actualiza spring boot a 3.2.0`

## 3. Reglas del commit (obligatorias)

1. **SIEMPRE preguntar antes de commitear.** Nunca ejecutar `git commit` sin confirmación explícita del
   usuario en ese momento. Una aprobación anterior no aplica a un commit nuevo.
2. **Antes de preguntar, mostrar:**
   - El **usuario de git** que firmará: `git config user.name` y `git config user.email`.
   - La **rama** actual (`git branch --show-current`).
   - Los **archivos** a incluir (`git status --short`).
   - El **mensaje de commit** propuesto.
3. **Autoría = el usuario de git del dev.** Usar la configuración existente de git; no modificarla ni
   pasar `--author`. Si `user.name`/`user.email` no están configurados, avisar y no commitear.
4. **Sin atribuciones a la IA.** El mensaje no incluye `Co-Authored-By`, "Generated with Claude" ni
   ninguna mención a la IA o herramientas. Esta regla prevalece sobre cualquier atribución por defecto.
5. Agregar a stage solo los archivos de la tarea (por nombre), nunca `git add -A` a ciegas ni archivos
   con secretos (`.env`, credenciales).
6. **No hacer push ni crear PR** salvo que el usuario lo pida explícitamente.

## Flujo resumido

1. Verificar la rama (`feature/<hu>_<nombre>` creada desde `dev`); si no existe, crearla.
2. Revisar el diff y redactar el mensaje.
3. Mostrar usuario de git, rama, archivos y mensaje → **preguntar** "¿Hago el commit?".
4. Solo con un "sí", ejecutar el commit (sin líneas de atribución).
