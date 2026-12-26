#!/usr/bin/env bash
# =============================================================================
# Moonphase for BASH — Level 2: INTERMEDIATE (Icon + Illumination %)
# =============================================================================
# Direct replacement for the original FarmSense API prompt output.
# Fetches the zero-API lunar engine from index.html hosted on GitHub Pages,
# caches it locally for offline reliability, and runs it via macOS built-in
# `osascript -l JavaScript` (with automatic `node` fallback on Linux).
#
# Output example: 🌔 78.4%
# =============================================================================

set -euo pipefail

MOON_URL="${MOON_URL:-https://realityexpander.github.io/Moonphase-for-BASH/index.html}"
MOON_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
MOON_ENGINE_CACHE="${MOON_CACHE_DIR}/moonphase_engine.js"
MOON_ENGINE_TTL="${MOON_ENGINE_TTL:-86400}" # Re-fetch index.html every 24h

_moon_ensure_engine() {
  mkdir -p "$MOON_CACHE_DIR"
  local now mtime age
  now=$(date +%s)
  if [[ -s "$MOON_ENGINE_CACHE" && "${MOON_FORCE_REFRESH:-0}" != "1" ]]; then
    if stat -f %m "$MOON_ENGINE_CACHE" >/dev/null 2>&1; then
      mtime=$(stat -f %m "$MOON_ENGINE_CACHE") # macOS BSD stat
    else
      mtime=$(stat -c %Y "$MOON_ENGINE_CACHE") # GNU stat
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
_moon_run_js 'MoonEngine.formatMoonPrompt("intermediate")'
