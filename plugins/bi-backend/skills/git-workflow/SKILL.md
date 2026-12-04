---
name: git-workflow
description: >-
  Política de ramas y merge del equipo (GitFlow): ramas permanentes master/testing/dev, ramas temporales
  feature/release/hotfix con su nomenclatura, origen y destino, estrategia de merge en un solo commit
  (squash-and-merge), historial lineal, peer review obligatorio y sin auto-merge. Usar al crear ramas,
  preparar releases o hotfixes, y al integrar un PR. Para crear la rama feature y redactar/hacer el
  commit (sin crear PR), usar commit-pr-writer.
---

# Git Workflow (GitFlow)

## Ramas permanentes
| Rama | Ambiente | Uso |
| :--- | :--- | :--- |
| `master` | Producción | Estable y desplegable siempre. |
| `testing` | QA | Validación integral antes de prod. |
| `dev` | Desarrollo | Integración de features. Base del trabajo colaborativo. |

## Ramas temporales (borrar tras el merge)
| Tipo | Nomenclatura | Origen | Destino |
| :--- | :--- | :--- | :--- |
| Feature | `feature/numeroHU_nombre-rama` (ej. `feature/179226_cuentas-movimientos`) | `dev` | `dev` |
| Release | `release/vX.Y.Z` | `dev` | `testing` y `master` |
| Hotfix | `hotfix/vX.Y.Z` | `master` | `master`, `dev`, `testing` |

> Las temporales tienen vida corta y se eliminan inmediatamente después del merge.

## Estrategia de merge: un solo commit
El historial de `dev`/`testing`/`master` debe ser lineal y semántico. **Todo PR se integra como un único commit.**
- Múltiples commits → el revisor usa **"Squash and Merge"**.
- Un solo commit (squash local previo) → **"Merge (No Fast-Forward)"** o **"Rebase and Merge"**.

## Reglas de PR
- **Peer review obligatorio.** No se permite auto-merge.
- El título del commit resultante sigue Conventional Commits (ver `commit-pr-writer`), porque de ahí se
  generan las Release Notes automáticamente. El agente no crea PRs: solo rama y commit.
