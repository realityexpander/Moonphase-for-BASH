#!/usr/bin/env bash
# =============================================================================
# Moonphase for BASH — Level 2: INTERMEDIATE (Icon + Illumination %)
# =============================================================================
# Direct replacement for the original FarmSense API prompt output.
# Supports optional URL query params in MOON_URL (?d=..., ?lat=..., ?lon=...)
# and CLI flags: --lat <deg> --lon <deg> --date <unix_ts> --url <url> --json
#
# Output example: 🌔 78.4%
# =============================================================================

set -euo pipefail

MOON_URL="${MOON_URL:-https://realityexpander.github.io/Moonphase-for-BASH/index.html}"
MOON_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
MOON_ENGINE_CACHE="${MOON_CACHE_DIR}/moonphase_engine.js"
MOON_ENGINE_TTL="${MOON_ENGINE_TTL:-86400}"

CLI_LAT="" CLI_LON="" CLI_DATE="" CLI_LEVEL=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lat)   CLI_LAT="$2"; shift 2 ;;
    --lon)   CLI_LON="$2"; shift 2 ;;
    -d|--date) CLI_DATE="$2"; shift 2 ;;
    --url)   MOON_URL="$2"; shift 2 ;;
    --json)  CLI_LEVEL="json"; shift ;;
    *) shift ;;
  esac
done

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
_moon_run_js "MoonEngine.runFromUrl('${SAFE_URL}', 'intermediate', ${MOON_LAT:-null}, ${MOON_LON:-null})"
