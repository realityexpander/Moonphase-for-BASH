#!/usr/bin/env bash
# =============================================================================
# Moonphase for BASH — Level 3: ADVANCED
# =============================================================================
# Outputs:
#   - Moon phase icon (🌑..🌘)
#   - Illumination percentage (e.g. 78.4%)
#   - Moonrise & Moonset times (↑HH:MM ↓HH:MM) for MOON_LAT / MOON_LON
#   - Toggleable extras:
#       MOON_SHOW_AGE=1     -> Lunar age in days (e.g. 11.2d)
#       MOON_SHOW_NEXT=1    -> Countdown to next Full or New Moon (e.g. 🌕3d)
#       MOON_SHOW_SUPER=1   -> Supermoon / Micromoon indicator (⚡Super / ·Micro)
#       MOON_SHOW_ANOMALY=1 -> Full/New Moon BASH anomaly warning badge (⚠)
#
# Output example: 🌔 78.4% ↑14:22 ↓03:48 11.2d 🌕3d
# =============================================================================

set -euo pipefail

MOON_URL="${MOON_URL:-https://realityexpander.github.io/Moonphase-for-BASH/index.html}"
MOON_LAT="${MOON_LAT:-37.7749}"    # Set your latitude  (°N, e.g. 37.7749 for SF)
MOON_LON="${MOON_LON:--122.4194}"  # Set your longitude (°E, e.g. -122.4194 for SF)

MOON_SHOW_AGE="${MOON_SHOW_AGE:-1}"
MOON_SHOW_NEXT="${MOON_SHOW_NEXT:-1}"
MOON_SHOW_SUPER="${MOON_SHOW_SUPER:-1}"
MOON_SHOW_ANOMALY="${MOON_SHOW_ANOMALY:-1}"

MOON_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
MOON_ENGINE_CACHE="${MOON_CACHE_DIR}/moonphase_engine.js"
MOON_ENGINE_TTL="${MOON_ENGINE_TTL:-86400}"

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

  local tmp="${MOON_ENGINE_CACHE}.tmp.$$"
  if curl -fsSL --max-time 3 "$MOON_URL" 2>/dev/null \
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

OPTS="{showAge:$(_moon_bool "$MOON_SHOW_AGE"),showNext:$(_moon_bool "$MOON_SHOW_NEXT"),showSuper:$(_moon_bool "$MOON_SHOW_SUPER"),showAnomaly:$(_moon_bool "$MOON_SHOW_ANOMALY")}"
_moon_run_js "MoonEngine.formatMoonPrompt('advanced', Date.now(), ${MOON_LAT}, ${MOON_LON}, ${OPTS})"
