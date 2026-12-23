#!/usr/bin/env bash

set -e

REPO_URL="https://github.com/Patch-Stitches/deadfish"
DEST_CONFIG="$HOME/.config"
TEMP_DIR=""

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
  printf "  ┌──────────────────────┐   ┌───┐\n"
  printf "  │ Instalation Canceled │   │  │\n"
  printf "  └──────────────────────┘   └───┘\n"
  printf "\n"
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
  printf "  ┃ %s%s ┃   %3d%% (%d/%d)\033[K\n" "$bar_filled" "$bar_empty" "$percent" "$current" "$total"
  printf "  ┗%s┛ %s\033[K\n" "$border" "$label"
}

# ========================================================================
# Box-Drawing Report Function
# ========================================================================
draw_report_box() {
  local funcs=("$@")
  local title="󰍜 Deadfish Checkout"
  local subtitle=" Funktions:"
  local box_width=28

  # Adjust width if any function name (+ status tag) is unusually long
  for fn in "${funcs[@]}"; do
    local line_len=$((${#fn} + 6))
    if [ "$line_len" -gt "$box_width" ]; then
      box_width=$line_len
    fi
  done

  local border=""
  for ((i = 0; i < box_width; i++)); do border+="━"; done

  printf "\n  ┏%s┓\n" "$border"
  printf "  ┃ %-$((box_width + 1))s ┃\n" "$title"
  printf "  ┣%s┫\n" "$border"
  printf "  ┃ %-$((box_width - 0))s ┃\n" "$subtitle"

  if [ ${#funcs[@]} -eq 0 ]; then
    printf "  ┃   %-$((box_width - 0))s ┃\n" "No .fish files found"
  else
    for fn in "${funcs[@]}"; do
      printf "  ┃   • %-$((box_width - 3))s ┃\n" "$fn"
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

printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▀▀ █▄ █ ▀█▀ █▀▀ █▀█   ▀█▀ █▀█   █▀▀ █▀█ █▄ █ █▀▀ █ █▀█ █▀▄▀█ ┃\n"
printf "  ┃ ██▄ █ ▀█  █  ██▄ █▀▄    █  █▄█   █▄▄ █▄█ █ ▀█ █▀  █ █▀▄ █ ▀ █ ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▀█   █  █▀▀ ▀█▀ █▀█ █    ▄█▄  █▀▀   ▀█▀ █▀█   █▀█ █ █ █ ▀█▀ ┃\n"
printf "  ┃ ▀▀█  █   █▄▄  █  █▀▄ █▄▄   ▀   █▄▄    █  █▄█   ▀▀█ █▄█ █  █  ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

while true; do
  IFS= read -rsn1 key </dev/tty
  if [[ -z "$key" ]]; then
    # Enter key pressed
    #printf "\n\n"
    break
  elif [[ "$key" == "q" || "$key" == "Q" ]]; then
    print_cancel_box
    exit 0
  fi
done

# ========================================================================
# 2. Locate or Fetch Repository Files
# ========================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
mkdir -p "$DEST_CONFIG"
ABS_DEST="$(cd "$DEST_CONFIG" && pwd -P)"

# Only use local .config if it exists next to the script AND is not ~/.config itself
if [ -d "$SCRIPT_DIR/.config/fish" ] && [ "$SCRIPT_DIR/.config" != "$ABS_DEST" ]; then
  SOURCE_CONFIG="$SCRIPT_DIR/.config"
  TOTAL_STEPS=3
  CURRENT_STEP=0

  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" " Preparing local repo files..." 0
  sleep 0.2
else
  TOTAL_STEPS=4
  CURRENT_STEP=0

  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" " Cloning deadfish repository..." 0
  TEMP_DIR=$(mktemp -d)
  if ! git clone --quiet "$REPO_URL" "$TEMP_DIR"; then
    printf "\n Error: Failed to clone repository from %s\n" "$REPO_URL"
    exit 1
  fi
  SOURCE_CONFIG="$TEMP_DIR/.config"
fi

# ========================================================================
# 3. Check Existing Functions & Copy Repo .config to ~/.config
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
      ADDED_FUNCTIONS+=("$name 󰚰")
    else
      ADDED_FUNCTIONS+=("$name")
    fi
  done
fi
sleep 0.2

CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "󰥨 Verifying ~/.config target..." 1
mkdir -p "$ABS_DEST"
sleep 0.2

CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "󱑾 Copying repo .config into ~/.config..." 1
cp -rf "$SOURCE_CONFIG/." "$ABS_DEST/"
sleep 0.2

# Finalize bar label
draw_progress_bar "$TOTAL_STEPS" "$TOTAL_STEPS" " Installation complete!" 1

# ========================================================================
# 4. Output Report Box
# ========================================================================
set_hex "#cf4e4e"

draw_report_box "${ADDED_FUNCTIONS[@]}"
