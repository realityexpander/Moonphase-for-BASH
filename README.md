# 🌕 Moonphase for BASH

[![GitHub Pages](https://img.shields.io/badge/GitHub%20Pages-Live%20Demo-38bdf8?style=flat-square&logo=github)](https://realityexpander.github.io/Moonphase-for-BASH/)
[![Zero API](https://img.shields.io/badge/External%20APIs-Zero-34d399?style=flat-square)](#how-it-works)
[![macOS Native](https://img.shields.io/badge/macOS-osascript%20JXA-a78bfa?style=flat-square&logo=apple)](#quick-start-curl-one-liners)

A **zero-API, single-file `index.html` lunar phase calculator & dashboard** hosted on **GitHub Pages**, engineered to be both a rich human-readable web UI *and* effortlessly callable from **macOS BASH / Zsh / iTerm2 + PowerLevel9k** prompts—because strange things start happening in code around the Full and New Moon. 🤪

<img width="656" alt="image" src="https://github.com/user-attachments/assets/db6493e8-3a45-4733-9023-a6fd5b0642b6" />

Link to live app: https://realityexpander.github.io/Moonphase-for-BASH/

> [!NOTE]
> Built as a self-reliant replacement for the defunct FarmSense Moon Phase API (`api.farmsense.net`). No third-party APIs, no rate limits, no API keys, and works offline via local caching.

---

## ✨ Features

- **Human-Readable Astronomy Dashboard (`index.html`)**
  - Procedural SVG Moon phase renderer with accurate terminator curve and Northern/Southern hemisphere toggle
  - Illumination %, lunar age (days), cycle progress bar, and Earth–Moon distance (Supermoon / Micromoon detection)
  - Location-aware **Moonrise & Moonset** solver (supports browser Geolocation or manual lat/lon)
  - Upcoming **New Moon**, **1st Quarter**, **Full Moon**, and **3rd Quarter** countdowns
  - Traditional Full Moon name, Brown Lunation Number, ecliptic zodiac sign, and a **Code Anomaly Risk** meter
  - Supports URL query parameters: `?d=<unix_timestamp>&lat=<lat>&lon=<lon>`
- **BASH / Zsh Friendly (`curl` + macOS `osascript`)**
  - Pure Jean Meeus lunar calculation engine lives inside `// === MOON_ENGINE_START ===` … `// === MOON_ENGINE_END ===` in `index.html` with zero browser-DOM dependencies.
  - Runs natively on macOS using built-in **JavaScript for Automation** (`osascript -l JavaScript`)—no Node.js, Python, or Homebrew dependencies required (with automatic `node` fallback on Linux).
  - Three ready-to-use prompt tiers: **Basic**, **Intermediate**, and **Advanced**.
  - Dev Link: https://antigravity.google.com/remote/4ae7eb0e-5904-40ef-a3a4-0f4e4758ffd6?project=bfaef056-48eb-4a37-bdca-8e3c87a4adef

---

## ⚙️ How It Works

Moonphase-for-BASH uses GitHub Pages to distribute a self-contained
JavaScript astronomical calculation engine. All astronomical calculations
are performed locally on your computer.

No external astronomical API, API key, subscription, or server-side
processing is required.

### Execution Flow

```mermaid
flowchart TD
    A["Bash / Zsh Command"] --> B{"Valid cached engine?"}
    B -->|No| C["Download index.html from GitHub Pages"]
    C --> D["Extract JavaScript engine using sed"]
    D --> E["Cache engine if using installed script"]
    B -->|Yes| F["Load cached JavaScript engine"]
    E --> G["Supply latitude, longitude, date and output level"]
    F --> G
    G --> H["Execute JavaScript locally"]
    H --> I["Calculate astronomical results"]
    I --> J["Return formatted output to terminal"]
```

### Step-by-Step Process

1. **Download** — `curl` retrieves `index.html` from GitHub Pages.
2. **Extract** — `sed` extracts the JavaScript calculation engine
   between the `MOON_ENGINE_START` and `MOON_ENGINE_END` markers.
3. **Cache** — The installed Bash scripts save the extracted engine
   locally for subsequent use. The standalone `curl` one-liners skip
   this step.
4. **Configure** — Bash supplies the requested latitude, longitude,
   date, and output level to `MoonEngine.runFromUrl()`.
5. **Execute** — The JavaScript engine runs locally using the
   appropriate JavaScript runtime.
   - **macOS** — Built-in `osascript -l JavaScript` (JXA).
   - **Linux** — Node.js fallback in the installed scripts.
6. **Calculate** — The engine performs the astronomical calculations
   using simplified Jean Meeus astronomical algorithms.
7. **Return** — The formatted results are returned directly to the
   terminal through standard output (`stdout`).

### Standalone vs. Installed Scripts

| Feature | Standalone `curl` | Installed Bash Scripts |
|---|---|---|
| Local calculations | ✅ | ✅ |
| JavaScript downloaded | Every invocation | First run and periodic refresh |
| Persistent engine cache | ❌ | ✅ |
| Offline operation | ❌ | ✅ Once cached |
| Default refresh interval | Every invocation | 24 hours |
| External astronomical API | None | None |
| API key required | No | No |

### What Gets Cached?

The JavaScript calculation engine is cached locally at:

```bash
~/.cache/moonphase_engine.js
```

**The calculation engine is cached, not the astronomical results.**

Every invocation performs fresh calculations using the requested
date, time, and geographic coordinates. This allows the terminal
prompt to display up-to-date astronomical information without
requiring a network request for every calculation.

All astronomical calculations use simplified Jean Meeus (*Astronomical Algorithms*) lunar longitude, latitude, distance, illumination, and altitude-crossing equations—completely independent of any external API.

### Location Privacy

When using the standalone `curl` examples, latitude and longitude
are included in the URL sent to GitHub Pages, even though the
calculations are performed locally.

When using the installed Bash script with `--lat` and `--lon`
arguments, those coordinates are supplied locally after the
engine download and are not included in the download request.

### Why This Architecture?

- No dependency on third-party astronomical API availability.
- No astronomical API rate limits or usage fees.
- No API keys or account registration.
- Offline operation after the initial engine download.
- Automatic calculation engine updates.
- A shared calculation engine for both the web dashboard
  and terminal applications.
- No additional software installation required on macOS.

GitHub Pages serves as a static distribution host for the
JavaScript calculation engine. Your computer performs all
of the astronomical calculations.

---

## 🚀 Hosting on GitHub Pages

1. **Fork or clone** this repository to your GitHub account.
2. Open your repository on GitHub and go to **Settings → Pages**.
3. Under **Build and deployment → Source**, select **Deploy from a branch**.
4. Choose branch **`main`** and folder **`/ (root)`**, then click **Save**.
5. After ~1 minute, your site will be live at:
   ```text
   https://<your-username>.github.io/Moonphase-for-BASH/
   ```
   *(If you fork this repo, set `export MOON_URL="https://<your-username>.github.io/Moonphase-for-BASH/index.html"` in your shell profile to point at your own deployment.)*

---

## ⚡ Quick Start (`curl` One-Liners)

Test directly in macOS Terminal or iTerm2 right now—no installation required. You can pass **`lat`**, **`lon`**, **`level`** (`basic`, `intermediate`, `advanced`, `json`), and optional **`d`** (Unix timestamp) directly in the `curl` URL:

```bash
# Level 1 — Basic (Icon only)
URL="https://realityexpander.github.io/Moonphase-for-BASH/index.html?level=basic"
curl -s "$URL" \
  | sed -n '/MOON_ENGINE_START/,/MOON_ENGINE_END/p' \
  | { cat; echo "MoonEngine.runFromUrl('$URL');"; } \
  | osascript -l JavaScript

# Level 2 — Intermediate (Icon + Illumination %)
URL="https://realityexpander.github.io/Moonphase-for-BASH/index.html?level=intermediate"
curl -s "$URL" \
  | sed -n '/MOON_ENGINE_START/,/MOON_ENGINE_END/p' \
  | { cat; echo "MoonEngine.runFromUrl('$URL');"; } \
  | osascript -l JavaScript

# Level 3 — Advanced (lat & lon passed directly in the curl URL)
URL="https://realityexpander.github.io/Moonphase-for-BASH/index.html?lat=19.4326&lon=-99.1332&level=advanced"
curl -s "$URL" \
  | sed -n '/MOON_ENGINE_START/,/MOON_ENGINE_END/p' \
  | { cat; echo "MoonEngine.runFromUrl('$URL');"; } \
  | osascript -l JavaScript

# Raw JSON (FarmSense-compatible fields + extended lunar stats for any lat/lon)
URL="https://realityexpander.github.io/Moonphase-for-BASH/index.html?lat=19.4326&lon=-99.1332&level=json"
curl -s "$URL" \
  | sed -n '/MOON_ENGINE_START/,/MOON_ENGINE_END/p' \
  | { cat; echo "MoonEngine.runFromUrl('$URL');"; } \
  | osascript -l JavaScript | jq .
```

---

## 📊 Three BASH / Zsh Script Levels

| Level | Script | Example Output | What's Included |
| :--- | :--- | :--- | :--- |
| **Basic** | [`scripts/moonphase_basic.sh`](scripts/moonphase_basic.sh) | `🌔` | Moon phase emoji only (`🌑`–`🌘`) |
| **Intermediate** | [`scripts/moonphase_intermediate.sh`](scripts/moonphase_intermediate.sh) | `🌔 78.4%` | Icon + 1-decimal illumination % (FarmSense drop-in) |
| **Advanced** | [`scripts/moonphase_advanced.sh`](scripts/moonphase_advanced.sh) | `🌔 78.4% ↑14:22 ↓03:48 11.2d 🌕3d` | Icon + % + Moonrise/Moonset + Lunar Age + Next Full/New countdown + Supermoon/Micromoon + Full/New `⚠` warning |

### Standalone BASH Usage

All scripts accept location via **CLI flags** (highest priority), **`?lat=&lon=` in `MOON_URL`**, or **`MOON_LAT`/`MOON_LON` env vars**:

```bash
git clone https://github.com/realityexpander/Moonphase-for-BASH.git ~/.moonphase-for-bash
chmod +x ~/.moonphase-for-bash/scripts/*.sh

# Basic
~/.moonphase-for-bash/scripts/moonphase_basic.sh

# Intermediate
~/.moonphase-for-bash/scripts/moonphase_intermediate.sh

# Advanced via CLI flags
~/.moonphase-for-bash/scripts/moonphase_advanced.sh --lat 19.4326 --lon -99.1332

# Advanced via URL query parameters
MOON_URL="https://realityexpander.github.io/Moonphase-for-BASH/index.html?lat=19.4326&lon=-99.1332" \
  ~/.moonphase-for-bash/scripts/moonphase_advanced.sh

# Raw JSON output for any date & coordinates
~/.moonphase-for-bash/scripts/moonphase_advanced.sh --lat 19.4326 --lon -99.1332 --json | jq .
```

---

## 💻 iTerm2 + Zsh + PowerLevel9k Setup

[`scripts/powerlevel9k_moonphase.zsh`](scripts/powerlevel9k_moonphase.zsh) is a direct drop-in replacement for the old FarmSense `zsh_moonphase()` function, preserving the 60-minute prompt cache, PowerLevel9k segment styling, and `$iching` suffix.

Add this to your **`~/.zshrc`**:

```zsh
# --- Moonphase for BASH (PowerLevel9k) ---
export MOON_LEVEL="intermediate"   # "basic", "intermediate", or "advanced"
export MOON_LAT="37.7749"          # Your latitude  (used in advanced mode)
export MOON_LON="-122.4194"        # Your longitude (used in advanced mode)

# Optional toggles for "advanced" mode (1 = on, 0 = off)
export MOON_SHOW_AGE="1"           # Lunar age in days (e.g. 11.2d)
export MOON_SHOW_NEXT="1"          # Next Full/New Moon countdown (e.g. 🌕3d)
export MOON_SHOW_SUPER="1"         # Supermoon/Micromoon badge
export MOON_SHOW_ANOMALY="1"       # Highlight prompt & show ⚠ near Full/New Moon

source "$HOME/.moonphase-for-bash/scripts/powerlevel9k_moonphase.zsh"

# PowerLevel9k segment configuration
POWERLEVEL9K_CUSTOM_WEATHER="zsh_moonphase"
POWERLEVEL9K_CUSTOM_WEATHER_BACKGROUND="black"
POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(vcs custom_weather newline dir)
```

Reload your shell:

```zsh
source ~/.zshrc
```

---

## ⚙️ Configuration Reference

### Environment Variables

| Variable | Default | Description |
| :--- | :--- | :--- |
| `MOON_URL` | `https://realityexpander.github.io/Moonphase-for-BASH/index.html` | Hosted `index.html` URL to extract the lunar engine from |
| `MOON_LEVEL` | `intermediate` | Prompt verbosity for Zsh: `basic`, `intermediate`, or `advanced` |
| `MOON_LAT` | `37.7749` | Observer latitude in decimal degrees (`+N` / `-S`) for moonrise/moonset |
| `MOON_LON` | `-122.4194` | Observer longitude in decimal degrees (`+E` / `-W`) for moonrise/moonset |
| `MOON_CACHE_TTL` | `3600` | Prompt refresh interval in seconds (`3600` = 60 minutes) |
| `MOON_ENGINE_TTL` | `86400` | How often to re-fetch `index.html` into `~/.cache/moonphase_engine.js` (24h) |
| `MOON_FORCE_REFRESH` | `0` | Set to `1` to force an immediate re-download of `index.html` |
| `MOON_SHOW_AGE` | `1` | Advanced mode: display lunar age in days |
| `MOON_SHOW_NEXT` | `1` | Advanced mode: display countdown to next Full or New Moon |
| `MOON_SHOW_SUPER` | `1` | Advanced mode: display `⚡Super` / `·Micro` near perigee/apogee Full Moon |
| `MOON_SHOW_ANOMALY` | `1` | Advanced mode: display `⚠` (and highlight prompt) within ±1 day of Full/New Moon |

### Web UI URL Query Parameters

You can link directly to any date and location on the hosted page:

```text
https://realityexpander.github.io/Moonphase-for-BASH/?d=1798300800&lat=37.7749&lon=-122.4194
```

- `d`: Unix timestamp in seconds (or milliseconds)
- `lat` / `lon`: Observer latitude and longitude

---

## 🌕 Code Anomaly Risk

A tongue-in-cheek gauge built into both the web dashboard and the Advanced prompt (`⚠`) based on the time-honored developer lore that **strange things start happening in code around the Full Moon and New Moon**.

In astronomy, **syzygy** is the straight-line alignment of the **Sun, Earth, and Moon**—which occurs twice each lunar cycle at the **New Moon** and **Full Moon** (producing spring tides and, allegedly, mysterious code failures). The risk level is calculated from the number of days to or from the nearest Full Moon or New Moon:

| Risk Level | Window Around Full / New Moon | Dashboard Message | What It Means |
| :--- | :--- | :--- | :--- |
| **`LOW`** | More than **2.5 days** away | *"Code should be behaving normally."* | You are safely between syzygies—your builds, deployments, and code are in calm waters. |
| **`ELEVATED`** | Within **±2.5 days** (and > 1.0 day) | *"Approaching syzygy — double-check your quotes and exit codes."* | The Sun, Earth, and Moon are lining up for a Full or New Moon. Time to be extra careful with edge cases, quotes, and exit codes. |
| **`HIGH`** | Within **±1.0 day** | *"Full/New Moon proximity! Watch your code closely."* | Peak syzygy! Full or New Moon is imminent or underway. In **Advanced** prompt mode (when `MOON_SHOW_ANOMALY=1`), a `⚠` badge appears and the PowerLevel9k prompt highlights in magenta. |

---

## 🛠️ Offline Caching & Troubleshooting

- **Offline Resilience:** On first run, the scripts extract the JS engine from `index.html` into `~/.cache/moonphase_engine.js`. Subsequent runs calculate the exact current phase locally with zero network latency, refreshing from GitHub Pages once every 24 hours (with a 3-second `curl` timeout so your prompt never hangs offline).
- **Force Refresh the Cached Engine:**
  ```bash
  MOON_FORCE_REFRESH=1 ~/.moonphase-for-bash/scripts/moonphase_intermediate.sh
  ```
- **Why does Moonrise or Moonset show `--:--` on some days?**
  Because a lunar day is ~24 hours and 50 minutes, roughly once per lunar month the moon skips rising or setting within a single 24-hour calendar date. `--:--` indicates no rise or set event occurs on that local date.

