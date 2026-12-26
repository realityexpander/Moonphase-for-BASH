# =============================================================================
# Moonphase for BASH — Zsh / iTerm2 / PowerLevel9k Drop-In Integration
# =============================================================================
# Source this file from your ~/.zshrc:
#   source /path/to/Moonphase-for-BASH/scripts/powerlevel9k_moonphase.zsh
#
# Configuration (override in ~/.zshrc before or after sourcing):
#   export MOON_URL="https://realityexpander.github.io/Moonphase-for-BASH/index.html?lat=19.4326&lon=-99.1332"
#   export MOON_LEVEL="intermediate"   # basic | intermediate | advanced
#   export MOON_LAT="37.7749"          # Fallback latitude  (overridden by ?lat= in MOON_URL)
#   export MOON_LON="-122.4194"        # Fallback longitude (overridden by ?lon= in MOON_URL)
#   export MOON_CACHE_TTL="3600"       # Prompt refresh interval in seconds (60m)
#   export MOON_SHOW_AGE="1"           # Advanced: show lunar age (e.g. 11.2d)
#   export MOON_SHOW_NEXT="1"          # Advanced: show next Full/New countdown
#   export MOON_SHOW_SUPER="1"         # Advanced: show Supermoon/Micromoon tag
#   export MOON_SHOW_ANOMALY="1"       # Advanced: highlight near Full/New Moon
# =============================================================================

: "${MOON_URL:=https://realityexpander.github.io/Moonphase-for-BASH/index.html}"
: "${MOON_LEVEL:=intermediate}"
: "${MOON_LAT:=37.7749}"
: "${MOON_LON:=-122.4194}"
: "${MOON_CACHE_TTL:=3600}"
: "${MOON_ENGINE_TTL:=86400}"
: "${MOON_SHOW_AGE:=1}"
: "${MOON_SHOW_NEXT:=1}"
: "${MOON_SHOW_SUPER:=1}"
: "${MOON_SHOW_ANOMALY:=1}"

_zsh_moon_bool() {
  [[ "$1" == "1" || "$1" == "true" ]] && echo "true" || echo "false"
}

_zsh_moon_ensure_engine() {
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
  local engine_file="${cache_dir}/moonphase_engine.js"
  mkdir -p "$cache_dir"

  local now=$(date +%s)
  if [[ -s "$engine_file" && "${MOON_FORCE_REFRESH:-0}" != "1" ]]; then
    local mtime
    if stat -f %m "$engine_file" >/dev/null 2>&1; then
      mtime=$(stat -f %m "$engine_file")
    else
      mtime=$(stat -c %Y "$engine_file")
    fi
    if (( now - mtime < MOON_ENGINE_TTL )); then
      echo "$engine_file"
      return 0
    fi
  fi

  local fetch_url="$MOON_URL"
  [[ "$fetch_url" == file://* ]] && fetch_url="${fetch_url%%\?*}"

  local tmp="${engine_file}.tmp.$$"
  if curl -fsSL --max-time 3 "$fetch_url" 2>/dev/null \
      | sed -n '/MOON_ENGINE_START/,/MOON_ENGINE_END/p' > "$tmp" 2>/dev/null \
      && [[ -s "$tmp" ]]; then
    mv "$tmp" "$engine_file"
  else
    rm -f "$tmp"
  fi
  echo "$engine_file"
}

zsh_moonphase() {
  # Initialize cache timestamp on first prompt
  if [[ -z ${weather_update+x} ]]; then
    weather_update=0
  fi

  local cur_time=$(date +%s)
  if [[ $weather_update -ne 0 && $cur_time -lt $weather_update && -n "${weather_current_prompt:-}" ]]; then
    echo -n "${weather_current_prompt}${iching:-}"
    return
  fi

  # Schedule next update (default: 60 minutes)
  weather_update=$(( cur_time + MOON_CACHE_TTL ))

  local engine_file
  engine_file=$(_zsh_moon_ensure_engine)
  if [[ ! -s "$engine_file" ]]; then
    weather_current_prompt="%F{grey}🌑 %f"
    echo -n "${weather_current_prompt}${iching:-}"
    return
  fi

  local opts="{showAge:$(_zsh_moon_bool "$MOON_SHOW_AGE"),showNext:$(_zsh_moon_bool "$MOON_SHOW_NEXT"),showSuper:$(_zsh_moon_bool "$MOON_SHOW_SUPER"),showAnomaly:$(_zsh_moon_bool "$MOON_SHOW_ANOMALY")}"
  local safe_url="${MOON_URL//\'/\\\'}"
  local js_expr="MoonEngine.runFromUrl('${safe_url}', '${MOON_LEVEL}', ${MOON_LAT}, ${MOON_LON}, ${opts})"
  local moon_out=""

  if command -v osascript >/dev/null 2>&1; then
    moon_out=$({ cat "$engine_file"; printf '\n%s\n' "$js_expr"; } | osascript -l JavaScript 2>/dev/null)
  elif command -v node >/dev/null 2>&1; then
    moon_out=$({ cat "$engine_file"; printf '\nconsole.log(%s);\n' "$js_expr"; } | node 2>/dev/null)
  fi

  if [[ -z "$moon_out" ]]; then
    moon_out="🌑"
  fi

  # Escape literal '%' as '%%' for Zsh prompt expansion
  local escaped_out="${moon_out//%/%%}"

  # Subtle color highlight when BASH Anomaly Risk warning (⚠) is active
  local color="grey"
  if [[ "$moon_out" == *"⚠"* ]]; then
    color="213"
  fi

  weather_current_prompt="%F{${color}}${escaped_out} %f"
  echo -n "${weather_current_prompt}${iching:-}"
}

# -----------------------------------------------------------------------------
# PowerLevel9k Configuration (matches your existing setup)
# Uncomment or keep in your ~/.zshrc as needed:
# -----------------------------------------------------------------------------
# POWERLEVEL9K_CUSTOM_WEATHER="zsh_moonphase"
# POWERLEVEL9K_CUSTOM_WEATHER_BACKGROUND="black"
# POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(vcs custom_weather newline dir)
