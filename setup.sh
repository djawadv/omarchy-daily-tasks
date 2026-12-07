#!/bin/bash
set -euo pipefail

PLUGIN_ID="d4c.daily-tasks"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"
SHELL_JSON="$HOME/.config/omarchy/shell.json"
DEFAULT_TASKS_DIR="~/Documents/djawad-s-vault/01 Daily Notes"
KEEP_SECTION=0

for arg in "$@"; do
  case "$arg" in
    --keep-section) KEEP_SECTION=1 ;;
  esac
done

if command -v gum >/dev/null 2>&1 && [[ -t 0 && -t 1 ]]; then
  TASKS_DIR=$(gum input \
    --header "Where should daily tasks (.md) be saved?" \
    --value "$DEFAULT_TASKS_DIR" \
    --placeholder "$DEFAULT_TASKS_DIR")
  if (( ! KEEP_SECTION )); then
    SECTION=$(printf '%s\n' right centerEnd center centerBegin left tray | \
      gum choose --header "Where on the bar should Daily Tasks appear?" --selected "right")
  fi
elif [[ -t 0 && -t 1 ]]; then
  read -r -p "Where should daily tasks (.md) be saved? [$DEFAULT_TASKS_DIR]: " TASKS_DIR
  if (( ! KEEP_SECTION )); then
    read -r -p "Where on the bar should Daily Tasks appear? (left/centerBegin/center/centerEnd/tray/right) [right]: " SECTION
  fi
else
  TASKS_DIR="${1:-$DEFAULT_TASKS_DIR}"
  SECTION="${2:-right}"
fi

TASKS_DIR="${TASKS_DIR:-$DEFAULT_TASKS_DIR}"
SECTION="${SECTION:-right}"

EXPANDED_DIR="$TASKS_DIR"
if [[ "$EXPANDED_DIR" == "~/"* ]]; then
  EXPANDED_DIR="$HOME/${EXPANDED_DIR#\~/}"
elif [[ "$EXPANDED_DIR" == "~" ]]; then
  EXPANDED_DIR="$HOME"
fi
mkdir -p "$EXPANDED_DIR"

omarchy plugin validate "$PLUGIN_DIR"

if (( ! KEEP_SECTION )); then
  omarchy plugin enable "$PLUGIN_ID"
  omarchy bar put "$PLUGIN_ID" --section "$SECTION"
fi

if command -v jq >/dev/null 2>&1 && [[ -f "$SHELL_JSON" ]]; then
  tmp=$(mktemp)
  jq --arg id "$PLUGIN_ID" --arg dir "$TASKS_DIR" '
    def update_list:
      map(if (type == "object" and .id == $id) then . + {tasksDir: $dir}
          elif (. == $id) then {id: $id, tasksDir: $dir}
          else . end);
    if (.bar.entries? | type) == "object" then
      .bar.entries |= with_entries(.value |= update_list)
    elif (.bar? | type) == "object" then
      .bar |= with_entries(if (.value | type) == "array" then .value |= update_list else . end)
    else . end
  ' "$SHELL_JSON" > "$tmp" && mv "$tmp" "$SHELL_JSON"
fi

echo "Daily Tasks will save .md files to '$TASKS_DIR'."
