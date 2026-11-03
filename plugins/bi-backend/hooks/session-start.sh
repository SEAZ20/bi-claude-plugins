#!/usr/bin/env bash
# session-start.sh - Inyecta las reglas del equipo como contexto al iniciar la sesión.
# Solo actúa en repos Java (Maven o Gradle); en cualquier otro proyecto no imprime nada.
# Devuelve JSON con hookSpecificOutput.additionalContext, el mismo formato que usan los
# plugins oficiales de Claude Code.

PROJECT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cd "$PROJECT" 2>/dev/null || exit 0

if [ ! -f pom.xml ] && [ ! -f build.gradle ] && [ ! -f build.gradle.kts ]; then
  exit 0
fi

PLUGIN_DIR="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"

context() {
  cat "$PLUGIN_DIR/rules/core-rules.md"
  echo
  echo "## Estado de este repo"

  MAP=".ai/project-map/index.json"
  if [ ! -f "$MAP" ]; then
    echo "- No existe \`.ai/project-map/\`. Antes de codear, sugerí correr \`/bi-backend:scan\` (o \`/bi-backend:init\` si el repo todavía no está preparado)."
  else
    MAP_COMMIT="$(grep -Eo '"commit": *"[^"]*"' "$MAP" | head -1 | sed -E 's/.*"([^"]*)"$/\1/')"
    HEAD_COMMIT="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
    if [ "$MAP_COMMIT" != "$HEAD_COMMIT" ]; then
      echo "- El mapa se generó en el commit \`$MAP_COMMIT\` y HEAD es \`$HEAD_COMMIT\`. Si hubo cambios estructurales (módulos, endpoints, puertos), sugerí \`/bi-backend:scan\`."
    else
      echo "- Mapa al día (commit \`$HEAD_COMMIT\`). Empezá por \`.ai/project-map/overview.md\`."
    fi
  fi

  if [ -f AGENTS.md ] && [ ! -f CLAUDE.md ]; then
    echo "- El repo tiene \`AGENTS.md\` propio: leelo; sus reglas específicas del repo complementan las de arriba."
  fi
}

# Escapa el texto para un string JSON (\, ", tab, CR) y une las líneas con \n.
ESCAPED="$(context | awk '{ gsub(/\r/, ""); gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }')"

printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$ESCAPED"
exit 0
