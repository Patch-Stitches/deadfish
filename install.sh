#!/usr/bin/env bash

set -e

REPO_URL="https://github.com/Patch-Stitches/deadfish"
DEST_CONFIG="$HOME/.config"
TEMP_DIR=""

# Colors for terminal output
BOLD='\033[1m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
RESET='\033[0m'

# Cleanup temp directory on exit if created
cleanup() {
  if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
  fi
}
trap cleanup EXIT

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
# Box-Drawing Report Function
# ========================================================================
draw_report_box() {
  local funcs=("$@")
  local title="Deadfish Installation Report"
  local subtitle="Added Fish Functions:"
  local box_width=46

  # Adjust width if any function name is unusually long
  for fn in "${funcs[@]}"; do
    local line_len=$((${#fn} + 6))
    if [ "$line_len" -gt "$box_width" ]; then
      box_width=$line_len
    fi
  done

  local border=""
  for ((i = 0; i < box_width; i++)); do border+="━"; done

  printf "\n  ${GREEN}┏%s┓${RESET}\n" "$border"
  printf "  ${GREEN}┃${RESET} ${BOLD}%-$((box_width - 2))s${RESET} ${GREEN}┃${RESET}\n" "$title"
  printf "  ${GREEN}┣%s┫${RESET}\n" "$border"
  printf "  ${GREEN}┃${RESET} %-$((box_width - 2))s ${GREEN}┃${RESET}\n" "$subtitle"

  if [ ${#funcs[@]} -eq 0 ]; then
    printf "  ${GREEN}┃${RESET}   ${YELLOW}%-$((box_width - 4))s${RESET} ${GREEN}┃${RESET}\n" "No .fish files found"
  else
    for fn in "${funcs[@]}"; do
      printf "  ${GREEN}┃${RESET}   ${CYAN}•${RESET} %-$((box_width - 6))s ${GREEN}┃${RESET}\n" "$fn"
    done
  fi

  printf "  ${GREEN}┗%s┛${RESET}\n\n" "$border"
}

# ========================================================================
# 1. Confirmation Prompt
# ========================================================================
printf "\n${BOLD}Deadfish Installer${RESET}\n"
printf "This will copy ${CYAN}.config${RESET} into ${CYAN}%s${RESET} (overwriting matching files).\n" "$DEST_CONFIG"
read -r -p "Do you want to continue? [y/N]: " response </dev/tty

case "$response" in
  [yY][eE][sS]|[yY])
    echo ""
    ;;
  *)
    printf "${YELLOW}Installation cancelled.${RESET}\n"
    exit 0
    ;;
esac

# ========================================================================
# 2. Locate or Fetch Repository Files
# ========================================================================
# Check if script is being run locally inside the cloned repo
if [ -d "./.config/fish" ]; then
  SOURCE_CONFIG="./.config"
  TOTAL_STEPS=3
  CURRENT_STEP=0

  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "Preparing local files..." 0
  sleep 0.2
else
  TOTAL_STEPS=4
  CURRENT_STEP=0

  draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "Cloning deadfish repository..." 0
  TEMP_DIR=$(mktemp -d)
  if ! git clone --quiet "$REPO_URL" "$TEMP_DIR"; then
    printf "\n${RED}Error: Failed to clone repository from %s${RESET}\n" "$REPO_URL"
    exit 1
  fi
  SOURCE_CONFIG="$TEMP_DIR/.config"
fi

# ========================================================================
# 3. Copy .config to ~/.config & Gather Functions
# ========================================================================
CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "Ensuring ~/.config directory exists..." 1
mkdir -p "$DEST_CONFIG"
sleep 0.2

CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "Copying .config files to ~/.config..." 1
cp -R "$SOURCE_CONFIG/"* "$DEST_CONFIG/"
sleep 0.2

CURRENT_STEP=$((CURRENT_STEP + 1))
draw_progress_bar "$CURRENT_STEP" "$TOTAL_STEPS" "Scanning installed Fish functions..." 1

ADDED_FUNCTIONS=()
FUNC_DIR="$SOURCE_CONFIG/fish/functions"

if [ -d "$FUNC_DIR" ]; then
  for file in "$FUNC_DIR"/*.fish; do
    [ -e "$file" ] || continue
    filename=$(basename "$file" .fish)
    ADDED_FUNCTIONS+=("$filename")
  done
fi
sleep 0.2

# Finalize bar label
draw_progress_bar "$TOTAL_STEPS" "$TOTAL_STEPS" "Installation complete!" 1

# ========================================================================
# 4. Output Report Box
# ========================================================================
draw_report_box "${ADDED_FUNCTIONS[@]}"
