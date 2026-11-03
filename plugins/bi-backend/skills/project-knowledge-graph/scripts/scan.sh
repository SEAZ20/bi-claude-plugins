#!/usr/bin/env bash
#
# scan.sh - Barrido determinístico de un backend service hexagonal en Java.
# Genera el mapa en .ai/project-map/ (overview.md, graph.mmd, index.json, modules/<m>.md).
# Solo herramientas POSIX (find, grep -E, sed, awk, paste). Compatible con macOS (bash 3.2 / BSD)
# y Linux. Sin dependencias externas. El agente NO lee el código completo: este script extrae la
# estructura y emite archivos compactos.
#
# Uso:
#   bash scan.sh --root .
#   bash scan.sh --root . --base-package ec.com.bancointernacional.userlogin
#
set -eu

ROOT="."
BASE_PKG="auto"
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="${2:-.}"; shift 2 ;;
    --base-package) BASE_PKG="${2:-auto}"; shift 2 ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "arg desconocido: $1" >&2; exit 1 ;;
  esac
done

cd "$ROOT"
ROOT_ABS="$(pwd)"
REPO="$(basename "$ROOT_ABS")"
NOW="$(date -u +%Y-%m-%d)"
NOW_ISO="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
COMMIT="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"

JAVA_ROOT="$(find . -type d -path '*/src/main/java' 2>/dev/null | grep -v '/\.' | head -1)"
[ -n "$JAVA_ROOT" ] || { echo "No se encontró src/main/java. ¿Es un repo Java/Maven/Gradle?" >&2; exit 1; }

# --- paquete base -------------------------------------------------------------
HEXAGONAL_RE='^(domain|application|adapter|adapters|infrastructure|util|utils)$'

if [ "$BASE_PKG" = "auto" ]; then
  BASE_DIR="$JAVA_ROOT"
  while :; do
    subs="$(find "$BASE_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | grep -v '/\.')"
    nsub="$(printf '%s\n' "$subs" | grep -c . || true)"
    nfile="$(find "$BASE_DIR" -mindepth 1 -maxdepth 1 -type f 2>/dev/null | grep -c . || true)"
    if [ "$nsub" -eq 1 ] && [ "$nfile" -eq 0 ]; then
      BASE_DIR="$subs"
    else
      break
    fi
  done
  # Si todos los subdirs son capas hexagonales, este dir ES el módulo; subir un nivel
  all_hex=true; sub_count=0
  for d in $(find "$BASE_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | grep -v '/\.' | sort); do
    sub_count=$((sub_count + 1))
    if ! printf '%s' "$(basename "$d")" | grep -Eq "$HEXAGONAL_RE"; then all_hex=false; fi
  done
  if [ "$all_hex" = "true" ] && [ "$sub_count" -gt 0 ]; then
    BASE_DIR="$(dirname "$BASE_DIR")"
  fi
  rel="${BASE_DIR#"$JAVA_ROOT"/}"
  BASE_PKG="$(printf '%s' "$rel" | tr '/' '.')"
else
  BASE_DIR="$JAVA_ROOT/$(printf '%s' "$BASE_PKG" | tr '.' '/')"
fi

OUT=".ai/project-map"
rm -rf "$OUT"
mkdir -p "$OUT/modules"

SKIP_RE='^(common|shared|config|infrastructure|util|utils)$'
AI_DIRS_RE='^(\.|\.claude|\.gemini|\.kilo|\.ai|\.github|\.idea|\.vscode|\.git)$'

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
: > "$TMP/idx_modules"; : > "$TMP/idx_warnings"
: > "$TMP/ov_rows"; : > "$TMP/ov_entrypoints"; : > "$TMP/ov_warnings"
: > "$TMP/graph_nodes"; : > "$TMP/graph_edges"

MOD_COUNT=0

for MOD_DIR in $(find "$BASE_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | grep -v '/\.' | sort); do
  MOD="$(basename "$MOD_DIR")"
  if printf '%s' "$MOD" | grep -Eq "$SKIP_RE"; then continue; fi
  if printf '%s' "$MOD" | grep -Eq "$AI_DIRS_RE"; then continue; fi
  MOD_COUNT=$((MOD_COUNT + 1))

  FILES="$(find "$MOD_DIR" -name '*.java' -type f | sort)"

  # --- endpoints --------------------------------------------------------------
  : > "$TMP/eps"
  for f in $FILES; do
    cls="$(basename "$f" .java)"
    base="$(grep -Eo '@RequestMapping[[:space:]]*\([^)]*"[^"]*"' "$f" 2>/dev/null | head -1 | grep -Eo '"[^"]*"' | head -1 | tr -d '"' || true)"
    grep -Eo '@(Get|Post|Put|Delete|Patch)Mapping[[:space:]]*\([^)]*"[^"]*"' "$f" 2>/dev/null | while IFS= read -r line; do
      verb="$(printf '%s' "$line" | sed -E 's/^@([A-Za-z]+)Mapping.*/\1/' | tr '[:lower:]' '[:upper:]')"
      p="$(printf '%s' "$line" | grep -Eo '"[^"]*"' | head -1 | tr -d '"')"
      printf '%s|%s|%s\n' "$verb" "${base}${p}" "$cls" >> "$TMP/eps"
    done
    # JAX-RS: solo en adapter/in; combina @Path de clase con verbo + @Path de método
    if ! printf '%s' "$f" | grep -q '/adapter/out/'; then
      class_path="$(grep -m1 -Eo '@Path[[:space:]]*\([[:space:]]*"[^"]*"' "$f" 2>/dev/null | grep -Eo '"[^"]*"' | tr -d '"' || true)"
      if [ -n "$class_path" ]; then
        # verbs en orden de aparición
        grep -Eo '@(POST|GET|PUT|DELETE|PATCH)' "$f" 2>/dev/null | tr -d '@' > "$TMP/verbs_ep" || true
        # method-level @Path (omitir el primero que es class-level)
        grep -Eo '@Path[[:space:]]*\([[:space:]]*"[^"]*"' "$f" 2>/dev/null \
          | tail -n +2 | grep -Eo '"[^"]*"' | tr -d '"' > "$TMP/paths_ep" || true
        paste "$TMP/verbs_ep" "$TMP/paths_ep" 2>/dev/null \
          | awk -v base="$class_path" -v cls="$cls" \
              '{ print $1 "|" base $2 "|" cls }' >> "$TMP/eps" || true
      fi
    fi
  done
  EP_COUNT="$(grep -c . "$TMP/eps" || true)"

  # --- puertos ----------------------------------------------------------------
  PORT_IN="$(printf '%s\n' "$FILES" | grep -E '/application/ports?/in/' || true)"
  PORT_OUT="$(printf '%s\n' "$FILES" | grep -E '/application/ports?/out/' || true)"

  # --- códigos de error -------------------------------------------------------
  CODES="$(grep -Eoh 'RESPONSE_[0-9]+' $FILES 2>/dev/null | sed 's/RESPONSE_//' | sort -un | tr '\n' ' ' || true)"

  # --- llamadas externas ------------------------------------------------------
  : > "$TMP/calls"
  for f in $FILES; do
    cls="$(basename "$f" .java)"
    for url in $(grep -Eoh 'https?://svc-[A-Za-z0-9._-]+:[0-9]+' "$f" 2>/dev/null | sort -u || true); do
      printf '%s|%s\n' "$url" "$cls" >> "$TMP/calls"
    done
  done
  HAS_CORE="no"; if [ -s "$TMP/calls" ]; then HAS_CORE="si"; fi

  # --- auditoría --------------------------------------------------------------
  : > "$TMP/warn"
  for f in $(printf '%s\n' "$FILES" | grep -E '/domain/' || true); do
    [ -n "$f" ] || continue
    if grep -Eq 'import[[:space:]]+(jakarta\.persistence|javax\.persistence|org\.springframework|io\.quarkus)' "$f"; then
      printf '%s|domain importa framework/JPA (rompe hexagonal)\n' "${f#"$MOD_DIR"/}" >> "$TMP/warn"
    fi
  done
  for f in $(printf '%s\n' "$FILES" | grep -E '/adapter/in/' || true); do
    [ -n "$f" ] || continue
    if grep -Eq 'if[[:space:]]*\(|for[[:space:]]*\(' "$f" && ! grep -qi 'service' "$f"; then
      printf '%s|posible lógica de negocio en controller\n' "${f#"$MOD_DIR"/}" >> "$TMP/warn"
    fi
  done

  # --- ficha del módulo -------------------------------------------------------
  {
    echo "# Módulo: $MOD"
    echo
    echo "## Endpoints"
    if [ "$EP_COUNT" -gt 0 ]; then
      while IFS='|' read -r m p h; do echo "- \`$m $p\` → \`$h\`"; done < "$TMP/eps"
    else echo "- (ninguno)"; fi
    echo
    echo "## Puertos"
    ports_any=0
    for p in $PORT_IN;  do echo "- in: \`${p#"$MOD_DIR"/}\`";  ports_any=1; done
    for p in $PORT_OUT; do echo "- out: \`${p#"$MOD_DIR"/}\`"; ports_any=1; done
    if [ "$ports_any" = "0" ]; then echo "- (ninguno)"; fi
    echo
    echo "## Códigos de error usados (ResponseEnum)"
    if [ -n "$CODES" ]; then for c in $CODES; do echo "- \`$c\`"; done; else echo "- (ninguno)"; fi
    echo
    echo "## Llamadas externas"
    if [ -s "$TMP/calls" ]; then
      while IFS='|' read -r u v; do echo "- \`$u\` (vía \`$v\`)"; done < "$TMP/calls"
    else echo "- (ninguna)"; fi
    if [ -s "$TMP/warn" ]; then
      echo; echo "## Auditoría"
      while IFS='|' read -r fl is; do echo "- ⚠️ $is ($fl)"; done < "$TMP/warn"
    fi
  } > "$OUT/modules/$MOD.md"

  # --- acumular overview ------------------------------------------------------
  echo "| \`$MOD\` | $EP_COUNT | $HAS_CORE | \`modules/$MOD.md\` |" >> "$TMP/ov_rows"
  while IFS='|' read -r m p h; do echo "- \`$m $p\` → \`$MOD\` · \`$h\`"; done < "$TMP/eps" >> "$TMP/ov_entrypoints"
  while IFS='|' read -r fl is; do echo "- ⚠️ \`$MOD\`: $is ($fl)"; done < "$TMP/warn" >> "$TMP/ov_warnings"

  # --- acumular grafo ---------------------------------------------------------
  MID="$(printf '%s' "$MOD" | tr 'a-z-' 'A-Z_')"
  {
    echo "    subgraph ${MID}[\"modulo: $MOD\"]"
    echo "      ${MID}_IN[\"adapter/in/web\"]"
    echo "      ${MID}_UC[\"application\"]"
    echo "      ${MID}_OUT[\"adapter/out\"]"
    echo "      ${MID}_IN --> ${MID}_UC --> ${MID}_OUT"
    echo "    end"
  } >> "$TMP/graph_nodes"
  while IFS='|' read -r u v; do echo "  ${MID}_OUT --> EXT_${MID}[\"$u\"]"; done < "$TMP/calls" >> "$TMP/graph_edges"

  # --- acumular index.json ----------------------------------------------------
  eps_json="$(awk -F'|' '{if(NR>1)printf",";printf"{\"method\":\"%s\",\"path\":\"%s\",\"handler\":\"%s\"}",$1,$2,$3}' "$TMP/eps")"
  calls_json="$(awk -F'|' '{if(NR>1)printf",";printf"{\"url\":\"%s\",\"via\":\"%s\"}",$1,$2}' "$TMP/calls")"
  warn_json="$(awk -F'|' '{if(NR>1)printf",";printf"{\"file\":\"%s\",\"issue\":\"%s\"}",$1,$2}' "$TMP/warn")"
  codes_json="$(printf '%s' "$CODES" | tr ' ' '\n' | grep -E '^[0-9]+$' | paste -sd ',' - || true)"
  awk -F'|' -v m="$MOD" '{printf"{\"module\":\"%s\",\"file\":\"%s\",\"issue\":\"%s\"}\n",m,$1,$2}' "$TMP/warn" >> "$TMP/idx_warnings"
  printf '{"name":"%s","package":"%s.%s","endpoints":[%s],"errorCodes":[%s],"externalCalls":[%s],"warnings":[%s]}\n' \
    "$MOD" "$BASE_PKG" "$MOD" "$eps_json" "$codes_json" "$calls_json" "$warn_json" >> "$TMP/idx_modules"
done

# --- index.json ---------------------------------------------------------------
modules_joined="$(paste -sd ',' "$TMP/idx_modules")"
warnings_joined="$(paste -sd ',' "$TMP/idx_warnings")"
cat > "$OUT/index.json" <<EOF
{
  "repo": "$REPO",
  "type": "backend-service",
  "scannedAt": "$NOW_ISO",
  "commit": "$COMMIT",
  "stack": { "language": "java", "architecture": "hexagonal", "basePackage": "$BASE_PKG" },
  "modules": [${modules_joined}],
  "audit": { "warnings": [${warnings_joined}] }
}
EOF

# --- overview.md --------------------------------------------------------------
{
  echo "# Project Map - overview"
  echo
  echo "> Generado por project-knowledge-graph (scan.sh). Leé esto primero; para una tarea, abrí solo la ficha del módulo."
  echo
  echo "- **Repo:** \`$REPO\`  ·  **Tipo:** backend-service"
  echo "- **Stack:** Java · hexagonal · paquete base \`$BASE_PKG\`"
  echo "- **Último barrido:** $NOW · commit \`$COMMIT\`"
  echo
  echo "## Módulos"
  echo
  echo "| Módulo | Endpoints | Llama a core | Ficha |"
  echo "| :--- | :---: | :---: | :--- |"
  cat "$TMP/ov_rows"
  echo
  echo "## Entrypoints (REST)"
  echo
  if [ -s "$TMP/ov_entrypoints" ]; then cat "$TMP/ov_entrypoints"; else echo "- (ninguno)"; fi
  echo
  echo "## Auditoría de convenciones"
  echo
  if [ -s "$TMP/ov_warnings" ]; then cat "$TMP/ov_warnings"; else echo "- ✅ Sin desvíos detectados."; fi
} > "$OUT/overview.md"

# --- graph.mmd ----------------------------------------------------------------
{
  echo "%% Project Map - grafo de dependencias (generado por scan.sh)"
  echo "flowchart LR"
  echo "  subgraph SVC[\"$REPO\"]"
  echo "    direction TB"
  cat "$TMP/graph_nodes"
  echo "  end"
  cat "$TMP/graph_edges"
} > "$OUT/graph.mmd"

echo "Mapa generado en $OUT · $MOD_COUNT módulos · commit $COMMIT"