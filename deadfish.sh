#!/usr/bin/env bash

set -e

REPO_URL="https://github.com/Patch-Stitches/deadfish"
DEST_CONFIG="$HOME/.config"
DEADFISH_LOG="/tmp/deadfishlog/deadfish_install.log"
TEMP_DIR=""
mkdir /tmp/deadfishlog

# Initialize/clear log file
: > "$DEADFISH_LOG"

# Cleanup temp directory on exit and reset terminal color
cleanup() {
  if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
  fi
  printf "\033[0m"
}
trap cleanup EXIT

# Print cancellation box
print_cancel_box() {
  printf "  ┌──────────────────────┬───┐\n"
  printf "  │ Instalation Canceled │  │\n"
  printf "  └──────────────────────┴───┘\n"
}

# Handle Ctrl+C cleanly
handle_sigint() {
  print_cancel_box
  exit 130
}
trap handle_sigint INT

# ==============================================
# [Formula to set hex values as the print color]
# ==============================================
set_hex() {
    local hex="${1#\#}"
    
    local r=$((16#${hex:0:2}))
    local g=$((16#${hex:2:2}))
    local b=$((16#${hex:4:2}))
    
    printf "\033[38;2;%d;%d;%dm" "$r" "$g" "$b"
}

# ========================================================================
# Reusable Box-Drawing Progress Bar Function
# Usage: draw_progress_bar <current> <total> <label> [redraw: 1=yes, 0=no]
# ========================================================================
draw_progress_bar() {
  local current=$1
  local total=$2
  local label=$3
  local redraw=${4:-1}
  local width=40

  local percent=$((current * 100 / total))
  local filled=$((current * width / total))
  local empty=$((width - filled))

  local bar_filled=""
  local bar_empty=""
  for ((i = 0; i < filled; i++)); do bar_filled+="█"; done
  for ((i = 0; i < empty; i++)); do bar_empty+="░"; done

  local border=""
  for ((i = 0; i < width + 2; i++)); do border+="━"; done

  # Prevent line wrapping on the bottom line (box width is 44 chars + 1 space = 45)
  local cols=$(tput cols 2>/dev/null || echo 80)
  local max_label=$((cols - width - 9))
  if [ "$max_label" -gt 3 ] && [ "${#label}" -gt "$max_label" ]; then
    label="${label:0:$((max_label - 3))}..."
  fi

  if [ "$redraw" -eq 1 ]; then
    tput cuu 3
  fi

  printf "  ┏%s┓\033[K\n" "$border"
  printf "  ┃ %s%s ┃ %3d%% (%d/%d)\033[K\n" "$bar_filled" "$bar_empty" "$percent" "$current" "$total"
  printf "  ┗%s┛ %s\033[K\n" "$border" "$label"
}

# ========================================================================
# Install Fish Shell Helper (Cross-Platform)
# ========================================================================
install_fish() {
  local sudo_cmd=""
  if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1; then
    sudo_cmd="sudo"
  fi

  if command -v apt-get >/dev/null 2>&1; then
    $sudo_cmd apt-get update >> "$DEADFISH_LOG" 2>&1 && $sudo_cmd apt-get install -y fish >> "$DEADFISH_LOG" 2>&1
  elif command -v dnf >/dev/null 2>&1; then
    $sudo_cmd dnf install -y fish >> "$DEADFISH_LOG" 2>&1
  elif command -v pacman >/dev/null 2>&1; then
    $sudo_cmd pacman -Sy --noconfirm fish >> "$DEADFISH_LOG" 2>&1
  elif command -v zypper >/dev/null 2>&1; then
    $sudo_cmd zypper --non-interactive install fish >> "$DEADFISH_LOG" 2>&1
  elif command -v apk >/dev/null 2>&1; then
    $sudo_cmd apk add fish >> "$DEADFISH_LOG" 2>&1
  elif command -v brew >/dev/null 2>&1; then
    brew install fish >> "$DEADFISH_LOG" 2>&1
  else
    printf "\n\n [Deadfish]\n[Error]: Unsupported package manager. Please install fish manually and re-run.\n"
    exit 1
  fi
}

# ========================================================================
# Box-Drawing Report Function
# ========================================================================
draw_report_box() {
  local funcs=("$@")
  local title="󰍜 Deadfish Checkout"
  local subtitle="Funktions:"
  local box_width=25

# Helper to pad lines by visual character count rather than byte count
  print_padded_line() {
    local prefix="$1"
    local text="$2"
    # Adjust if your terminal renders Nerd Font icons as 2 columns wide instead of 1
    local icon_extra_width="${3:-0}"

    local current_len=$(( ${#prefix} + ${#text} + icon_extra_width ))
    local pad_len=$(( box_width - current_len ))

    local pad=""
    if [ "$pad_len" -gt 0 ]; then
      printf -v pad "%*s" "$pad_len" ""
    fi

    printf "  ┃%s%s%s┃\n" "$prefix" "$text" "$pad"
  }

  # Adjust width if any function name (+ status tag) is unusually long
  for fn in "${funcs[@]}"; do
    local line_len=$(( ${#fn} + 6 ))
    if [ "$line_len" -gt "$box_width" ]; then
      box_width=$line_len
    fi
  done

  local border=""
  for ((i = 0; i < box_width; i++)); do border+="━"; done

  printf "  ┏%s┓\n" "$border"
  print_padded_line " " "$title" 0
  printf "  ┣%s┫\n" "$border"
  print_padded_line " " "$subtitle" 0

  if [ ${#funcs[@]} -eq 0 ]; then
    print_padded_line "   " "No .fish files found" 0
  else
    for fn in "${funcs[@]}"; do
      print_padded_line "   • " "$fn" 0
    done
  fi

  printf "  ┗%s┛\n\n" "$border"
}

# ========================================================================
# 1. Confirmation Prompt (Enter to confirm, Q or Ctrl+C to quit)
# ========================================================================
set_hex "#cf664e"

# Prints the ASCII art directly to the terminal
printf "\n"
curl -s "https://raw.githubusercontent.com/Patch-Stitches/deadfish/main/.config/fish/ascii/fish.txt"

printf "\n"
printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▀▄ █▀▀ ▄▀█ █▀▄ █▀▀ █ █▀ █ █   █ █▄ █ █▀ ▀█▀ ▄▀█ █   █   █▀▀ █▀█ ┃\n"
printf "  ┃ █▄▀ ██▄ █▀█ █▄▀ █▀  █ ▄█ █▀█   █ █ ▀█ ▄█  █  █▀█ █▄▄ █▄▄ ██▄ █▀▄ ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

printf "  ┏━━━━━━━━━━━━━━━━━━┯━━━┓ ┏━━━━━━━━━━━━━━━━━━━━━━┯━━━┓\n"
printf "  ┃ Enter to confirm │ ↵ ┃ ┃ Q / CTRL + C to quit │  ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━┷━━━┛ ┗━━━━━━━━━━━━━━━━━━━━━━┷━━━┛\n"

while true; do
  IFS= read -rsn1 key </dev/tty
  if [[ -z "$key" ]]; then
    break
  elif [[ "$key" == "q" || "$key" == "Q" ]]; then
    print_cancel_box
    exit 0
  fi
done

# ========================================================================
# 2. Determine Step Count & Verify/Install Fish Shell
# ========================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
mkdir -p "$DEST_CONFIG"
ABS_DEST="$(cd "$DEST_CONFIG" && pwd -P)"

# Determine if using local files or cloning remote repo
USE_LOCAL=0
if [ -d "$SCRIPT_DIR/.config/fish" ] && [ "$SCRIPT_DIR/.config" != "$ABS_DEST" ]; then
  USE_LOCAL=1
  TOTAL_STEPS=4
else
  TOTAL_STEPS=5
fi
CURRENT_STEP=0

# Check if fish is installed
if ! command -v fish >/dev/null 2>&1; then
  # Pre-authenticate sudo before drawing the progress bar so password prompts don't break tput
  if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && ! command -v brew >/dev/null 2>&1; then
    sudo -v
  fi

  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" " Fish not found. Installing fish..." 0
  if ! install_fish; then
    echo -e "\n\n [Deadfish]\n[Error]: Failed to install fish. Check $DEADFISH_LOG for details:"
    tail -n 15 "$DEADFISH_LOG"
    exit 1
  fi
else
  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" " Fish shell detected..." 0
  sleep 0.2
fi

# ========================================================================
# 3. Locate or Fetch Repository Files
# ========================================================================
CURRENT_STEP=$((CURRENT_STEP + 1))

if [ "$USE_LOCAL" -eq 1 ]; then
  SOURCE_CONFIG="$SCRIPT_DIR/.config"
  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" " Preparing local repo files..." 1
  sleep 0.2
else
  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" " Cloning deadfish repository..." 1
  TEMP_DIR=$(mktemp -d)
  if ! git clone "$REPO_URL" "$TEMP_DIR" >> "$DEADFISH_LOG" 2>&1; then
    echo -e "\n\n [Deadfish]\n[Error]: Failed to clone repository from $REPO_URL. Check $DEADFISH_LOG for details:"
    tail -n 15 "$DEADFISH_LOG"
    exit 1
  fi
  SOURCE_CONFIG="$TEMP_DIR/.config"
fi

# ========================================================================
# 4. Check Existing Functions & Copy Repo .config to ~/.config
# ========================================================================
CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" " Checking existing Fish functions..." 1

ADDED_FUNCTIONS=()
SRC_FUNC_DIR="$SOURCE_CONFIG/fish/functions"
DEST_FUNC_DIR="$ABS_DEST/fish/functions"

if [ -d "$SRC_FUNC_DIR" ]; then
  for file in "$SRC_FUNC_DIR"/*.fish; do
    [ -e "$file" ] || continue
    base=$(basename "$file")
    name="${base%.fish}"

    if [ -e "$DEST_FUNC_DIR/$base" ]; then
      ADDED_FUNCTIONS+=("$name ")
    else
      ADDED_FUNCTIONS+=("$name  ")
    fi
  done
fi
sleep 0.2

CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "󰙅 Verifying ~/.config target..." 1
mkdir -p "$ABS_DEST"
sleep 0.2

CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "󱑾 Copying repo .config into ~/.config..." 1
if ! cp -rfv "$SOURCE_CONFIG/." "$ABS_DEST/" >> "$DEADFISH_LOG" 2>&1; then
  echo -e "\n\n [Deadfish]\n[Error]: Failed to copy configuration files to $ABS_DEST. Check $DEADFISH_LOG for details:"
  tail -n 15 "$DEADFISH_LOG"
  exit 1
fi
sleep 0.2

# Finalize bar label
draw_progress_bar "$TOTAL_STEPS" "$TOTAL_STEPS" " Installation complete!" 1


# ========================================================================
# 5. Output Report Box
# ========================================================================
set_hex "#cf4e4e"

draw_report_box "${ADDED_FUNCTIONS[@]}"
