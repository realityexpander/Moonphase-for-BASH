#!/usr/bin/env bash
# =============================================================================
# Moonphase for BASH — Level 3: ADVANCED
# =============================================================================
# Location precedence (highest to lowest):
#   1. CLI flags:    --lat 19.4326 --lon -99.1332 [--date <unix_ts>] [--json]
#   2. URL params:   MOON_URL="...?lat=19.4326&lon=-99.1332"
#   3. Env vars:     MOON_LAT=19.4326 MOON_LON=-99.1332
#   4. Defaults:     37.7749, -122.4194
#
# Toggleable extras (env vars or URL params ?age=0&next=1&super=1&anomaly=1):
#   MOON_SHOW_AGE=1     -> Lunar age in days (e.g. 11.2d)
#   MOON_SHOW_NEXT=1    -> Countdown to next Full or New Moon (e.g. 🌕3d)
#   MOON_SHOW_SUPER=1   -> Supermoon / Micromoon indicator (⚡Super / ·Micro)
#   MOON_SHOW_ANOMALY=1 -> Full/New Moon Code anomaly warning badge (⚠)
#
# Output example: 🌔 78.4% ↑14:22 ↓03:48 11.2d 🌕3d
# =============================================================================

set -euo pipefail

MOON_URL="${MOON_URL:-https://realityexpander.github.io/Moonphase-for-BASH/index.html}"
MOON_LAT="${MOON_LAT:-37.7749}"
MOON_LON="${MOON_LON:--122.4194}"

MOON_SHOW_AGE="${MOON_SHOW_AGE:-1}"
MOON_SHOW_NEXT="${MOON_SHOW_NEXT:-1}"
MOON_SHOW_SUPER="${MOON_SHOW_SUPER:-1}"
MOON_SHOW_ANOMALY="${MOON_SHOW_ANOMALY:-1}"

MOON_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
MOON_ENGINE_CACHE="${MOON_CACHE_DIR}/moonphase_engine.js"
MOON_ENGINE_TTL="${MOON_ENGINE_TTL:-86400}"

CLI_LAT="" CLI_LON="" CLI_DATE="" CLI_LEVEL=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lat)     CLI_LAT="$2"; shift 2 ;;
    --lon)     CLI_LON="$2"; shift 2 ;;
    -d|--date) CLI_DATE="$2"; shift 2 ;;
    --url)     MOON_URL="$2"; shift 2 ;;
    --json)    CLI_LEVEL="json"; shift ;;
    *) shift ;;
  esac
done

_moon_bool() { [[ "$1" == "1" || "$1" == "true" ]] && echo "true" || echo "false"; }

_moon_ensure_engine() {
  mkdir -p "$MOON_CACHE_DIR"
  local now mtime age
  now=$(date +%s)
  if [[ -s "$MOON_ENGINE_CACHE" && "${MOON_FORCE_REFRESH:-0}" != "1" ]]; then
    if stat -f %m "$MOON_ENGINE_CACHE" >/dev/null 2>&1; then
      mtime=$(stat -f %m "$MOON_ENGINE_CACHE")
    else
      mtime=$(stat -c %Y "$MOON_ENGINE_CACHE")
    fi
    age=$((now - mtime))
    if (( age < MOON_ENGINE_TTL )); then
      return 0
    fi
  fi

  local fetch_url="$MOON_URL"
  [[ "$fetch_url" == file://* ]] && fetch_url="${fetch_url%%\?*}"

  local tmp="${MOON_ENGINE_CACHE}.tmp.$$"
  if curl -fsSL --max-time 3 "$fetch_url" 2>/dev/null \
      | sed -n '/MOON_ENGINE_START/,/MOON_ENGINE_END/p' > "$tmp" && [[ -s "$tmp" ]]; then
    mv "$tmp" "$MOON_ENGINE_CACHE"
  else
    rm -f "$tmp"
  fi
}

_moon_run_js() {
  local expr="$1"
  if command -v osascript >/dev/null 2>&1; then
    { cat "$MOON_ENGINE_CACHE"; printf '\n%s\n' "$expr"; } | osascript -l JavaScript
  elif command -v node >/dev/null 2>&1; then
    { cat "$MOON_ENGINE_CACHE"; printf '\nconsole.log(%s);\n' "$expr"; } | node
  else
    echo "Error: requires macOS osascript or node" >&2
    return 1
  fi
}

_moon_ensure_engine
[[ -s "$MOON_ENGINE_CACHE" ]] || { echo "🌑 --%"; exit 0; }

EFFECTIVE_URL="$MOON_URL"
SEP="?"; [[ "$EFFECTIVE_URL" == *"?"* ]] && SEP="&"
[[ -n "$CLI_LAT" ]]   && { EFFECTIVE_URL="${EFFECTIVE_URL}${SEP}lat=${CLI_LAT}"; SEP="&"; }
[[ -n "$CLI_LON" ]]   && { EFFECTIVE_URL="${EFFECTIVE_URL}${SEP}lon=${CLI_LON}"; SEP="&"; }
[[ -n "$CLI_DATE" ]]  && { EFFECTIVE_URL="${EFFECTIVE_URL}${SEP}d=${CLI_DATE}"; SEP="&"; }
[[ -n "$CLI_LEVEL" ]] && { EFFECTIVE_URL="${EFFECTIVE_URL}${SEP}level=${CLI_LEVEL}"; SEP="&"; }

SAFE_URL="${EFFECTIVE_URL//\'/\\\'}"
OPTS="{showAge:$(_moon_bool "$MOON_SHOW_AGE"),showNext:$(_moon_bool "$MOON_SHOW_NEXT"),showSuper:$(_moon_bool "$MOON_SHOW_SUPER"),showAnomaly:$(_moon_bool "$MOON_SHOW_ANOMALY")}"
_moon_run_js "MoonEngine.runFromUrl('${SAFE_URL}', 'advanced', ${MOON_LAT}, ${MOON_LON}, ${OPTS})"
